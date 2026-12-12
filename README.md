# 洪恩识字 Android TV（Flutter）—— 协议还原实现

基于对 `com.hongen.app.word` 4.5.3（iHuman SDK 6.7.87）的完整逆向还原，
以 Flutter 实现 Android TV 客户端。全部协议逻辑（签名/加密/参数/112 端点/42 host）
均来自设备 dump dex 的静态分析，并以真实服务器验证
（`adapi.ihuman.com deviceid/check`：错签名拒 108 / 对签名 code=0）。

## 功能覆盖（对照原 app）

| 模块 | 还原内容 | 代码位置 |
|---|---|---|
| 参数签名 | 普通模式 base64(sha256(key切片+排序参数)) / 特殊模式 sha256(md5) / DSL URL 构造 | `lib/core/crypto/signer.dart` |
| 字段加密 | safe=AES-ECB("1"*32)、password=RSA-PKCS1(1024bit 公钥) | `lib/core/crypto/{aes,rsa}_encryptor.dart` |
| 网络客户端 | h5.a 方法分流 + c7.i 签名拦截语义 + z6.a 端点配置 + UA(c7.l) | `lib/core/network/net_client.dart` |
| 端点表 | 112 个方法 / 47 接口类（自动提取自 dump dex） | `lib/core/constants/endpoints.dart` |
| Host 表 | 42 模块 dev/staging/prod | `lib/core/constants/hosts.dart` |
| 账户 | passlogin/smslogin/smsrequest/register/simple_register/thirdlogin/logout/改密/令牌刷新 | `lib/services/account_service.dart` |
| 配置 | /currenttime 校准、v3/get_region、deviceid/check、get_app_info | `lib/services/config_service.dart` |
| 运营弹窗 | 手动签名路径（sign_type=SDK，is_pad 签名后追加） | `lib/services/operation_service.dart` |
| 支付/权益/商城/广播/同步/推荐 | 对应 v7/x7/t7/vg/jg/lh 接口 | `lib/services/content_services.dart` |
| 语音评测 | 讯飞 appid=5f9a77d2、参数表、vp.ihuman.com/v1/upload 上传协议 | `lib/services/speech_service.dart` |
| 本地存储 | SQLCipher 密钥（data_log/data_sync）+ MMKV 实例表 + 解析器 | `lib/core/storage/` |
| 设备标识 | 36位 deviceid（uuid32+rand2+校验2, sum%256 XOR 0xFF） | `lib/core/device/device_identity.dart` |

## TV 适配

- **自适应分辨率**：以 1080p 为设计基准按高度比例缩放（`TvScale`），720p/1080p/4K 等比适配
- **遥控操作**：方向键走 Flutter 默认焦点遍历；DPAD_CENTER/ENTER/BACK 在 `TvFocusable`
  统一处理；焦点卡片自动放大+发光边框+滚动可见；登录页内置遥控数字键盘
- **32/64 位自适应**：`app/build.gradle` 同时包含 `armeabi-v7a` + `arm64-v8a`，
  可选按 ABI 拆分 APK（`splits.abi`），Flutter 引擎按设备 ABI 自选
- **TV 清单**：`LEANBACK_LAUNCHER` + banner（320x180）+ 无触摸屏要求 + 横屏锁定

## 目录结构

```
hongen_tv/
├── pubspec.yaml                 # dio/crypto/pointycastle/asn1lib/sqflite_sqlcipher...
├── test/protocol_test.dart      # 协议正确性回归（对齐 python 参考实现）
├── android/
│   ├── app/build.gradle         # abiFilters armeabi-v7a+arm64-v8a, minSdk 21
│   ├── app/src/main/AndroidManifest.xml   # LEANBACK_LAUNCHER / banner / 横屏
│   └── app/src/main/kotlin/.../MainActivity.kt
└── lib/
    ├── main.dart
    ├── core/
    │   ├── constants/           # app_constants / endpoints(生成) / hosts(生成)
    │   ├── crypto/              # signer / aes / rsa / digest_utils
    │   ├── device/              # device_id + UA + ServerClock
    │   ├── network/             # net_client / ih_response / general_params
    │   └── storage/             # local_store / log_database(SQLCipher)
    ├── services/                # account / config / operation / content / speech
    ├── state/app_session.dart   # 全局会话
    └── ui/                      # theme / dpad / widgets / screens
```

## 运行

```bash
cd hongen_tv
flutter create --platforms=android .   # 如需重新生成平台胶水文件
flutter pub get
flutter run                             # 接 TV/盒子 或 TV 模拟器
flutter build apk --release             # 产出 universal + 按 ABI 拆分 APK
```

## GitHub Actions 编译

`.github/workflows/build.yml` 提供完整 CI：

- 触发：`main`/`master` 推送与 PR、`v*` 标签推送、手动 `workflow_dispatch`
- 流程：Flutter 单测（协议回归）→ release 构建 → 3 个 APK 校验（包名 `com.hongen.tv`、
  targetSdk 34、ABI/Flutter 库）→ Actions 产物上传 → 非 PR 时创建/更新 Release
- 产物：`app-armeabi-v7a-release.apk`、`app-arm64-v8a-release.apk`、
  `app-universal-release.apk`（位于 `build/app/outputs/flutter-apk/`）
- 手动触发可指定 `release_tag` 与 `flutter_version`（默认 Flutter 3.24.5）
- 仓库当前未提交 `android/gradlew` 与 `gradle-wrapper.jar`，工作流会自动用临时 Flutter
  工程补齐，不会覆盖本项目自定义的 Gradle 配置；建议后续将这两个文件提交进仓库

## 与原 app 的对应关系

* 登录: GET api.ihuman.com/passlogin，safe=AES(手机号)、password=RSA(密码)，自动附加
  通用参数（sessionId/app_channel/platform/brand/sdkversion）与 h5.a 参数并按 c7.i 语义签名
* 时间校准: GET /currenttime → `ServerClock.calibrate`（等价 m1 AtomicLong 偏移）
* 地区: GET region.ihuman.com/v3/get_region
* 设备校验: GET adapi.ihuman.com/sign/device/deviceid/check
* 运营弹窗: POST appadapi.ihuman.com/v1/get_popup_data（手动签名 sign_type=SDK）
* 商城/权益/广播/推荐: 对应 host + 端点全自动构造
* 语音评测上传: POST vp.ihuman.com/v1/upload（multipart + 普通签名）

## 边界说明

* **游戏玩法内容**：原 app 的 Cocos2d-x Lua 游戏（`.ihi` 脚本）属内容资源层，
  TV 端协议已就绪，内容浏览/入口卡片的实际玩法需接入 Cocos 资源或 H5 页面
* **第三方登录**（微信/QQ）：原 app 依赖其 SDK，TV 端保留 `/thirdlogin` 协议入口，
  需要 SDK 侧开放 TV 支持后接入
* **appadapi 域签名体系**：运营/商城域（appadapi.ihuman.com）服务端签名校验规则与
  api/adapi 域不同，手动签名路径已还原但该域服务端仍返回 sign error（原样未解）
* **Lua .ihi 解密**：sign=`d59310f3` 与 key 构造链已还原至最后一环，
  完整 key 需真机 Frida hook 或完整 fake Android 环境（见 E:/hongen/hongen_py/README §8.4）

### 8.5 动画播放（第四轮补充）

原 app 的动画播放 = **SVGA 动画**（svgaplayer/SVGAImageView）+ **视频**（assets/res 内置
guide_video.mp4/promotion.mp4/jgz_setting.mp4）+ **资源包下载**（filedownloader +
download/core）。TV 端对应实现:

| 模块 | 内容 | 代码 |
|---|---|---|
| 资源包清单 | pack_asset_summary 结构解析（id/version/size/md5/type=zip, revision 版本比对） | lib/services/download_service.dart |
| 下载任务 | IHDownloadTask 等价（url/fileName/totalBytes/downloadBytes/level, Together/Sequentially），**MD5 校验**（清单 md5 字段） | 同上 |
| 懒加载单文件 | lazy_asset_summary 解析（id→md5文件名映射） | 同上 parseLazySummary |
| 视频播放 | video_player + TV 遥控（确认=播放/暂停、左右=±10s、上下=控制条、BACK=退出），三种来源 asset/network/file | lib/ui/screens/player_screen.dart |
| SVGA 动画 | 纯 Dart 解析 SVGA zip（movie.json fps/frames/sprites + images），按帧率循环播放 | lib/ui/widgets/svga_player_widget.dart |

内置演示媒体（从原 APK 提取至 assets/media/）: guide_video.mp4 / promotion.mp4 /
jgz_setting.mp4 / recommend_icon.svga —— 首页「动画·视频」行可直接遥控播放。

依赖新增: video_player ^2.8.1、archive ^3.4.10。

### 8.6 优化与 Bug 修复（第五轮）

**编译级修复**:
- `IHNetClient.callJson` 缺失（服务层 36 处引用）→ 已补（call 语义别名）
- `TvScale`: `num.clamp` 返回 num 赋给 double → 加 `.toDouble()`
- `Color.withValues`（需 Flutter 3.27+）→ `withOpacity`（兼容 pubspec SDK 约束）

**运行时崩溃修复**:
- 同一 FocusScope 多个 `autofocus=true`（登录页标签+键盘+按钮 / 播放页页面+按钮）
  触发 Flutter 断言 → 每页收敛为唯一 autofocus
- `TvFocusable` dispose 释放外部传入的 FocusNode → 焦点节点所有权修复
- 播放页方向键与控制条按钮焦点冲突 → 控制条改纯显示层（全部操作走页面级按键）
- SVGA/Splash 异步回调后 `setState` 无 mounted 守卫 → 补齐
- Splash 重试可重入（确认键连按双跑初始化）→ `_booting` 防重入
- Splash 重试按钮为 GestureDetector（TV 确认键不触发 tap）→ 焦点化

**协议修复**:
- `OperationService.getPopup` 误走 `fetchGet`（会被二次签名+附加通用参数）
  → 改 `callRawGet`（查询串已含手工签名）
- `OperationService` 自建 `Dio()` 丢失 UA/连接复用 → 复用 `client.dio`
- `uploadMultipart` 缺少 c7.i Multipart 分支的通用参数 part → 已补

**逻辑修复**:
- `AppSession` deviceid 持久化损坏时不写回（自比较恒假）→ 修复重新生成并落盘
- 登录键盘输入路由：手机号满 11 位后自动切到密码/验证码（原实现密码无输入路径）

**性能优化**:
- `validateStatus` 全放行：非 2xx 走 IHResponse 而非抛异常（省 UI 层异常路径）
- `GeneralParams.generalParams()` 缓存（通用参数不可变，时间戳独立更新）
- SVGA 帧 `precacheImage` 预解码（消除 20fps 首轮逐帧解码卡顿）
- `md5File` 流式 hash（ByteConversionSink）—— 课程包数十 MB 不再整包驻留内存
- operation 复用共享 Dio 连接池；UA 构造统一 `UserAgent.build` 消除重复实现

### 8.7 第二轮审计修复（第六轮）

- **asn1lib 依赖移除**：RSA 公钥 SPKI 解析改为手写 DER 遍历（结构固定：SEQ{ALGID,
  BITSTRING{SEQ{INTEGER n, INTEGER e}}}）—— 消除第三方 ASN.1 库的 API 版本风险，
  pubspec 减一依赖
- **`md5File` sink 类型修正**：crypto 的 `startChunkedConversion` 需要 `Sink<Digest>`，
  原实现传 `ByteConversionSink` 类型不匹配 —— 改 `_DigestHexSink implements Sink<Digest>`
- **`IHResponse` code 解析健壮化**：服务端 code 为 num/非 int 字符串时不再退化为 -1
- **`log_database` 路径修正**：Android `filesDir` 对应 `getApplicationSupportDirectory`
  （`getApplicationDocumentsDirectory` 是 app_flutter 目录，与原 app 的
  `filesDir/0/data_log.db` 不符）
- **未用依赖清理**：home_screen 的 content_services import、operation_service 的 dio import
- **焦点兜底**：首页「动画·视频」行设为唯一 autofocus 首行（推荐数据未到达时遥控
  也有初始焦点），推荐行取消 autofocus 避免双 autofocus 断言
- **ReportService 补齐**：api/ad_client_info + v1/batchupload（multipart+签名）接入 AppSession
- 端点表 112 行逐行结构校验通过（7 参数段计数）；全项目括号/符号/import 复查通过

### 8.8 第三轮审计：DSL GET 签名模式误译修正（重要协议修正）

重新核对 u6.k$h.a 反编译代码发现 jadx 的布尔伪 null 渲染（`if (p9 == null)` 实为
`if (!p9)`）导致 **DSL GET（IHTextRequest y6.e/y6.d）签名模式被误译**：

| p9 | 签名模式 | ext(general) 参数 |
|---|---|---|
| **true**（y6.e/y6.d 实际传参） | **sha256hex(md5hex(排序参数)) 特殊模式（无密钥）** | **移除 sessionId / sdkversion** |
| false | appKey 切片普通模式 | 补充 sessionId/app_channel/platform/brand/sdkversion |

影响范围：Dart `Signer.buildSignedUrl` 与 Python 参考实现 `ihuman/sign.py`
（`fetch_get` DSL 路径）——Retrofit 路径（c7.i，appKey 模式）不受影响
（live 验证覆盖的是该路径）。两端已同步修正，Dart 侧新增 2 项单元测试断言
（特殊模式签名值 + sessionId/sdkversion 移除）。

同轮其它修复：
- `ServerClock.calibrated` 标志（原实现以 timestamp==0 判断校准状态，恒为 false）
- SVGA asset 加载后 setState 补 mounted 守卫
- 首页刷新时清空 _messages（防重复刷新累积）
- `_toResponse` 支持 b0<String>/b0<List> 端点（get_mall_sku/batchupload 返回裸内容）
- 清理 operation_service 未用 dio import
- settings 退出登录的未捕获异常（登出接口失败不阻断本地登出）
- 首页插值转义污染（r.code 插值被写成字面文本）—— SnackBar 显示修复
- SVGA 帧序列型兜底：sprites 只产生同一 imageKey 而 images 多张时按文件名
  排序轮播全部帧（洪恩图标动画的常见形态）
- 首页「动画·视频」行设为唯一 autofocus 首行（推荐数据未到达时遥控有初始焦点）

### 8.9 第四轮审计：Host 表程序化校验与 12 处修正（重要）

编写 `verify_hosts_deep.py` 对全部 37 个 HostAdapter 的 `productionHost()` 方法体
做**深度解析（含条件分支）**，与 Dart/Python 的 host 表逐项比对，发现并修正：

| 模块 | 原值（错/占位） | jadx 确证的国内正确值 |
|---|---|---|
| abtest | api.ihuman.com（占位） | **abtest.ihuman.com/** |
| pay | api.ihuman.com（占位） | **payapi.ihuman.com/**（region 4/6 = fpay.ihuman.com） |
| pay_foreign | api.ihuman.com（占位） | **fpay.ihuman.com/** |
| pay_h5 | api.ihuman.com（占位） | **ecapi.ihuman.com/** |
| pay_qr | api.ihuman.com（占位） | **payapi.ihuman.com/** |
| black_config | api.ihuman.com（占位） | **sdk.ihuman.com/** |
| batch_log | api.ihuman.com（占位） | **logapi.ihuman.com/**（海外=flog） |
| pay_log | api.ihuman.com（占位） | **payapi.ihuman.com/v1/**（海外=fpay/v1） |
| avatar_cos | api.ihuman.com（默认兜底） | **avatars.ihuman.com/** |
| feedback | api.ihuman.com（错） | **fbservice.ihuman.com/** |
| check_update | api.ihuman.com（占位） | **appadapi.ihuman.com/** |
| data_sync | api.ihuman.com（占位） | **null**（无字面 host：服务端下发，兜底 api.ihuman.com） |

同时确认：公钥常量与反编译源逐字符一致（production 1024bit + staging 1024bit，
`NS_PUBLICK_KEY` 的 2048bit 为另一独立常量）。

**工程方法沉淀**：jadx 对布尔参数渲染为 `== null` 伪比较（→ `!p9`）；
HostAdapter 条件分支的正则提取需匹配完整方法体并区分 abroad/domestic 三元——
工具脚本 `E:/hongen/work/verify_hosts_deep.py` / `verify_hosts2.py` 可复用。

### 8.9 第四轮优化（性能 / 资源 / 稳定性）

- **首页三路请求并行化**：推荐位/广播/商城由串行 await 改为 `Future.wait` 并行，
  首屏等待时间从 3×RTT 降为 1×RTT；各请求独立吞异常
- **首页刷新入口**：AppBar 增加「刷新」焦点按钮（原实现无内容刷新途径）
- **下载器稳定性**：dio 增加超时（connect 20s / receive 10min —— 课程包数十 MB，
  dio 5 的 receiveTimeout 为两段数据间隔而非总时长）；下载目录自动创建
  （首包下载时目标目录不存在会直接失败）
- **launcher 图标资源修复**：`@mipmap/ic_launcher` 仅有 anydpi-v26 限定版本，
  API 21-25 设备资源链接缺失 —— 生成全密度 PNG（mdpi~xxxhdpi）
- **焦点装饰重建加固**：`TvFocusable` 的 builder 改用 `Focus.of(ctx).hasFocus`
  （建立依赖，焦点变化必然重建子树），listener 的 setState 双保险 ——
  消除失焦后焦点边框残留的视觉 bug
- **播放日志链式处理**：`logDatabase.then` 内层 future 未返回导致 insertLog
  失败逃逸 catchError —— 修正为返回链

### 8.10 第五轮优化（内存 / GC / TV UX）

- **SVGA 内存守卫**：`_frames` 一致性钳制（`sprites` 帧数 ≠ `movie.frames` 时
  `_frameIndex` 越界产生空白闪烁）+ `precacheImage` 上限 60 帧（全量预解码
  500 帧 × 192×192×4B ≈ 75MB ImageCache，1GB RAM 的 TV 设备 OOM 风险）——
  超出部分由 ImageCache LRU 按需解码
- **UA 缓存**：`_userAgent()` 每请求重建 ~150 字符字符串 → 一次构造后复用
  （GC 压力消除）
- **登录活跃字段高亮**：TV 数字键盘无焦点视觉指示目标字段 —— 左侧橙色指示条 +
  字重区分当前输入行
- `_digit`/`_del` 路由时同步 `_activeField`

### 8.11 第六轮审计（并发 / 内存泄漏 / 资源链接）

- **首页并发加载防护**：刷新按钮连按导致并发 `\_load()` 调用（消息累积 +
  覆盖竞态）→ `\_loading` 标志防重入
- **`fetchGet` unSignParams 克隆**：`buildSignedUrl` 的 special 模式会
  remove 调用方 map 的 sessionId/sdkversion —— 传入 clone 避免污染调用方数据
- **播放日志 SQLCipher 接入**：媒体选择时写 `net_log_data` 表
  （`LogDatabase.insertLog`，还原原 app 的日志持久化链路）；
  内层 future 返回链接修复（insertLog 失败不再逃逸 catchError）
- **launcher 图标资源修复**：`@mipmap/ic_launcher` 原仅有 anydpi-v26 限定
  版本（API 26+），API 21-25 设备资源链接缺失 —— 生成全密度 PNG
  （mdpi 48px 至 xxxhdpi 192px）
- `TvFocusable` 失焦视觉残留修复：`Focus.of(ctx).hasFocus` 建立依赖驱动重建
  + listener 双保险 —— 消除焦点边框残留
- `buildSignedUrl` 签名模式误译修正（DSL GET 特殊签名 sha256(md5) + ext
  移除 sessionId/sdkversion）—— Dart 与 Python 参考实现同步

### 8.12 第七轮审计（下载完整性 / 可观测性 / UI 修复）

- **下载 md5 校验失败后删除损坏文件**（防止被后续逻辑当作有效资源使用）
- **下载 URL 去重**（同 URL 已有非失败任务时返回已有任务，避免重复下载）
- **SVGA `_error` 重试清零**（`_load` 开头重置，防止上次失败的错误信息残留）
- **SnackBar `floating` 行为**（TV 底部导航遮挡修复，3 处）
- **dio `LogInterceptor`**（`assert` 包裹，release 构建自动移除——可观测性）

### 8.13 安全与可复用性

- **SSL 证书固定**：原 app 有 \`IHumanNetClientSSLManager\`（证书 pinning）——
  TV 端使用 dio 默认证书校验，**未实现 pinning**。生产部署时应提取服务端
  证书链并通过 dio 的 \`HttpClientContext\` 配置 \`SecurityContext\`
- **SvgaPlayerWidget didUpdateWidget**：assetPath 变化时重新加载（组件复用场景）
- ** enterprise 补充**：原始 app 使用 1024bit RSA（登录加密），低于现代 2048bit
  建议 —— 属于服务端协议设计，TV 端保持一致

### 8.13 编译正确性审计（import 完整性扫描）

- **signer.dart 缺少 `dart:convert` import** —— `base64Encode` 和 `Utf8Codec`
  被使用但未导入 → 添加 `import 'dart:convert' show base64Encode, Utf8Codec;`
  （会导致全 app 编译失败的严重遗漏，静态扫描捕获）
- 全项目符号级 import 完整性扫描（覆盖 dart:convert / dart:typed_data / dart:io /
  dart:async / dio / crypto / pointycastle / flutter/material 的 50+ 常用符号）——
  修复后 0 遗漏
