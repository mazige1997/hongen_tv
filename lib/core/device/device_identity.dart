import 'dart:convert';
import 'dart:math';

/// 设备标识还原 —— 对应 com/ihuman/sdk/lib/utils/a0.java (IHDeviceUtils)。
class DeviceIdentity {
  DeviceIdentity._();

  /// a0.g(): 36位 deviceid = uuid32 + 随机2 + 校验2。
  /// 校验位 = 前34字节的和 % 256 再 XOR 0xFF。
  /// 实机上首次生成后存 MMKV/文件并复用；此处配合 LocalStore 持久化。
  static String generate({Random? random}) {
    final rnd = random ?? Random.secure();
    final base = _randomHex(rnd, 32);
    final extra = rnd.nextInt(256).toRadixString(16).padLeft(2, '0');
    final core = utf8.encode(base + extra);
    var sum = 0;
    for (final b in core) {
      sum += b;
    }
    final checksum = ((sum % 256) ^ 0xFF).toRadixString(16).padLeft(2, '0');
    return base + extra + checksum;
  }

  static String _randomHex(Random rnd, int len) =>
      List.generate(len, (_) => rnd.nextInt(16).toRadixString(16)).join();
}

/// UA 构造还原 —— 对应 com/ihuman/sdk/lib/utils/o.java (o.a()) + c7.l 拦截器。
class UserAgent {
  UserAgent._();

  /// 格式: {appName}/{version} (android: {osRelease} ; {BRAND}:{MODEL};
  ///        device:{phone|ott}; {Build.DISPLAY}; {lang-region}; {appid}; {sdkversion})
  /// 非法字符 (<=0x1F 或 >=0x7F) 替换为 '0'。
  static String build({
    String appName = 'HongenWords',
    required String appVersion,
    required String sdkVersion,
    required String appid,
    required String brand,
    required String model,
    String osRelease = '12',
    String deviceType = 'phone',
    String buildDisplay = '',
    String langRegion = 'zh-CN',
  }) {
    final ua = '$appName/$appVersion (android: $osRelease ; $brand:$model; '
        'device:$deviceType; $buildDisplay; $langRegion; $appid; $sdkVersion)';
    final sb = StringBuffer();
    for (final c in ua.codeUnits) {
      sb.write((c > 0x1F && c < 0x7F) ? String.fromCharCode(c) : '0');
    }
    return sb.toString();
  }
}

/// m1.d(): 秒级时间戳（可被服务器校准偏移修正；isLocalTimeStamp 时用本地）。
class ServerClock {
  int _offset = 0;
  bool useLocal = false;
  bool calibrated = false;

  int nowSeconds() => (DateTime.now().millisecondsSinceEpoch ~/ 1000);

  int get timestamp {
    final local = nowSeconds();
    return useLocal ? local : local - _offset;
  }

  /// /currenttime 返回后校准（非法值防御）。
  void calibrate(int serverSeconds) {
    if (serverSeconds <= 0) return;
    _offset = nowSeconds() - serverSeconds;
    calibrated = true;
  }
}
