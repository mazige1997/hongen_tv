import '../device/device_identity.dart';

/// 通用请求参数运行期状态 —— 等价 com/ihuman/sdk/lib/utils/x.java (IHSdkUtils) + m1。
///
/// 字段来源（证据）:
///   sessionId   x.e() <- x.A(String.valueOf(m1.b()))  首次调用时写入=本地秒级时间戳, 之后不变
///   app_channel 构建注入 (AndroidManifest meta-data "default")
///   platform    固定 "android"
///   brand       Build.BRAND.toLowerCase()
///   sdkversion  "6.7.87" (s2.c.f23488g)
class GeneralParams {
  GeneralParams({
    this.appChannel = 'default',
    String brand = 'android',
    this.sdkVersion = '6.7.87',
    this.appId = '1',
    String? deviceId,
  })  : brand = brand.toLowerCase(),
        deviceId = deviceId ?? DeviceIdentity.generate(),
        clock = ServerClock();

  final String appId;
  final String appChannel;
  final String brand; // 构造时已 lowercase（等价 Build.BRAND.toLowerCase()）
  final String sdkVersion;
  final String deviceId;
  final ServerClock clock;

  /// sessionId: 一次定型（x.A 仅在为空时赋值）。
  String? _sessionStart;
  String get sessionId => _sessionStart ??
      (_sessionStart = (DateTime.now().millisecondsSinceEpoch ~/ 1000).toString());

  /// c7.i 的通用参数集合（缓存：字段不可变，避免每请求重建）。
  Map<String, String>? _generalCache;
  Map<String, String> generalParams() =>
      _generalCache ??= {
        'sessionId': sessionId,
        'app_channel': appChannel,
        'platform': 'android',
        'brand': brand,
        'sdkversion': sdkVersion,
      };

  /// h5.a 头部拦截器的三个参数（GET 并入 query / POST 并入表单，参与签名）。
  /// timestamp 每次变化 —— 不可缓存。
  Map<String, String> common3() => {
        'appid': appId,
        'deviceid': deviceId,
        'timestamp': '${clock.timestamp}',
      };

  /// /currenttime 校准（等价 m1 的 AtomicLong 偏移）。
  void calibrateTime(int serverSeconds) => clock.calibrate(serverSeconds);
}

/// 平滑的设备信息（UI/UA 用）—— TV 场景可接入 device_info_plus 增强。
class DeviceInfo {
  const DeviceInfo({
    this.brand = 'android',
    this.model = 'android-tv',
    this.osRelease = '12',
    this.buildDisplay = '',
    this.langRegion = 'zh-CN',
    this.deviceType = 'phone',
  });

  final String brand;
  final String model;
  final String osRelease;
  final String buildDisplay;
  final String langRegion;
  final String deviceType;
}
