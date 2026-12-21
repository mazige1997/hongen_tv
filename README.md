# 洪恩识字 Android TV —— MD3 Compose + Rust

基于对 `com.hongen.app.word` 4.5.3（iHuman SDK 6.7.87）的完整逆向还原，
以 **Jetpack Compose Material 3 for TV + Rust 协议核心** 重写 Android TV 客户端。
全部协议逻辑（签名/加密/参数/112 端点/44 host）由 Rust 实现，UI 层仅做参数组装与结果展示。

> 严格遵守 `E:\build_app` 5 组官方示例的 API 用法；Rust 部分因官方示例未覆盖而联网查证。

## 技术栈与官方示例对照

| 层 | 实现 | 严格对标官方示例 |
|---|---|---|
| TV 主题/导航 | `androidx.tv:tv-material:1.0.0` + `NavHost` | `tv-samples/JetStreamCompose`: `MainActivity.kt` / `presentation/App.kt` / `Screens.kt` |
| 内容卡片/焦点行 | `StandardCardContainer` + `Surface` + `LazyRow` + `FocusRequester.createRefs()` + `focusRestorer` | JetStreamCompose `common/MovieCard.kt` / `common/MoviesRow.kt` |
| 遥控器 D-Pad | `handleDPadKeyEvents` (ACTION_UP 消费) | JetStreamCompose `utils/ModifierUtils.kt` |
| 播放器 | `remember` 持有单一 `ExoPlayer` + `PlayerSurface` + `resizeWithContentScale` | JetStreamCompose `videoPlayer/components/RememberPlayer.kt` / `VideoPlayerScreen.kt`；Jetcaster tv `PlayerScreen.kt` |
| ViewModel/状态 | `StateFlow` + `SharingStarted` 思路 + `collectAsStateWithLifecycle` | JetStreamCompose `HomeScreenViewModel.kt`；KMP `Fruitties/viewmodel/FruittieViewModel.kt` |
| 主题色/排版 | `darkColorScheme` + `Typography(TextMotion.Animated)` | JetStreamCompose `presentation/theme/{Theme,Type,JetStreamFocusTheme}.kt` |
| 性能 | `remember` 复用播放器/焦点请求器、`AnimatedContent`、IO 调度异步 | `performance-samples/JankStatsSample`；`adaptive-apps-samples/AdaptiveJetStream` |
| Rust 协议核心 | 签名/AES/RSA/设备ID/端点表/HTTP | 官方示例未覆盖 → 联网核对 docs.rs (rsa 0.9 / aes 0.8 / ureq 2.12) |

## 目录结构

```
hongen_tv/
├── rust/                        # Rust 协议核心
│   ├── core/src/
│   │   ├── crypto.rs            # md5/sha256/AES-ECB/RSA/Java URL 编码
│   │   ├── signer.rs            # 双模式签名 + DSL URL 构造
│   │   ├── device.rs            # 36 位 deviceid / UA / 服务器时钟
│   │   ├── endpoints.rs         # 112 条端点表
│   │   ├── hosts.rs             # 44 模块 Host 表
│   │   └── net.rs               # HTTP 客户端 / 签名流水线 / 响应解析
│   └── jni/src/lib.rs           # JNI 导出 (com.hongen.tv.core.NativeCore)
├── android/app/src/main/java/com/hongen/tv/
│   ├── MainActivity.kt          # ComponentActivity + setContent (官方模式)
│   ├── HongenTvApplication.kt   # 全局会话初始化
│   ├── core/                    # JNI 门面 + 协议参数
│   ├── data/                    # 服务层 / 会话 / 模型
│   └── ui/                      # 主题 / 组件 / 5 屏 / 导航
├── android/app/src/main/assets/media/  # 3 个内置视频 + SVGA 图标
└── .github/workflows/build.yml  # Rust 单测 + Gradle + 3 APK 校验 + Release
```

## 协议语义（与原始协议逐字节一致）

- **签名**: 普通模式 `base64(sha256(key[2:6]+key[8:15]+key[10:13]+key[25:27]+sorted))`；
  特殊模式 `sha256hex(md5hex(sorted))`。Rust 单元测试逐条对齐协议断言。
- **字段加密**: `safe/safemobile = AES-ECB-PKCS7("1"*32)`；`password = RSA/ECB/PKCS1(1024bit)`。
- **流水线**: `h5.a` common3 并入 → `c7.i` 签名集合(通用参数可选 + unsigned 剔除 + sign 追加) → `c7.l` UA。
- **表驱动**: 112 端点 + 44 Host 均为逆向确证的静态表。
- **JNI 安全**: 每个入口 `catch_unwind`，panic 降级为 null，Kotlin 侧回退。

## 运行与编译

```bash
# 本地需 Android SDK (API 35 / NDK 25.2.9519653) + JDK 17 + Rust 工具链
cd android && ./gradlew assembleRelease
# 产物: app-armeabi-v7a-release.apk / app-arm64-v8a-release.apk / app-release.apk

# Rust 协议回归（CI 自动执行）
cd rust && cargo test -p hongen-core --release --locked
```

GitHub Actions: push main/master 或 `v*` 标签自动执行 Rust 单测 → Gradle 交叉编译 → 3 APK
包名/ABI/JNI 符号校验 → Release 发布。

**签名**: release 使用仓库内公开密钥 `android/app/keystore/hongen-tv-release.jks`
（alias `hongentv` / 密码 `hongentv123456`，与 new_tv 一样的公开签名模式）。
任何人可用同一把签名覆盖安装，保证升级路径一致；keystore 与密码不保密。

## 功能覆盖

| 模块 | 实现 |
|---|---|
| 启动 | deviceId 持久化 → /currenttime 校准 → v3/get_region → 登录态路由 |
| 登录 | 密码/短信双模式；Rust 完成 AES/RSA 加密；遥控数字键盘输入 |
| 首页 | 内置动画/视频行 + 推荐/商城/权益 + 广播消息 + 刷新入口；焦点自动放大 |
| 播放器 | ExoPlayer + PlayerSurface；确认播放/暂停、左右快进/快退、BACK 退出 |
| 设置 | 设备ID/sessionId/渠道/SDK/地区/时间校准/登录态；退出登录/应用 |

## 协议还原要点

- **登录**: GET `api.ihuman.com/passlogin`，`safe`=AES(手机号)、`password`=RSA(密码)，
  自动附加通用参数（sessionId/app_channel/platform/brand/sdkversion）与 h5.a 参数并按 c7.i 语义签名
- **时间校准**: GET `/currenttime` → 服务端时钟偏移
- **地区**: GET `region.ihuman.com/v3/get_region`
- **设备校验**: GET `adapi.ihuman.com/sign/device/deviceid/check`
- **运营弹窗**: POST `appadapi.ihuman.com/v1/get_popup_data`（手工签名 sign_type=SDK）
- **DSL GET 签名**: 特殊模式 `sha256hex(md5hex(排序参数))` 且移除 sessionId/sdkversion；
  Retrofit 路径（c7.i）走 appKey 切片普通模式，两者不可混用
- **Host 表确证**: abtest/pay/pay_foreign/pay_h5/pay_qr/black_config/batch_log/pay_log/
  avatar_cos/feedback/check_update 共 12 个模块从占位值修正为服务端确证的真实域名；
  data_sync 无字面 host（服务端下发，兜底 api.ihuman.com）

## 边界说明

- 游戏玩法内容（Cocos2d-x Lua `.ihi`）属内容资源层，TV 端协议就绪但玩法需接入 Cocos 资源或 H5。
- 第三方登录（微信/QQ）依赖其 SDK，保留 `/thirdlogin` 协议入口，需 SDK TV 支持后接入。
- `appadapi` 域签名体系服务端仍返回 sign error（原样未解，运营弹窗走手工签名路径）。
- SVGA 图标资源已随包携带，Compose 端以占位呈现，未复刻逐帧解析器。
- 未实现 SSL 证书固定；生产部署时应提取服务端证书链并配置可信证书校验。
- 原始协议使用 1024bit RSA（登录加密），低于现代 2048bit 建议，TV 端保持一致。
