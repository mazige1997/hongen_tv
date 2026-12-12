/// 全局常量 —— 全部来自逆向确证。
///
/// 证据: org/cocos2dx/lua/MyApplication.initIhumanSdk()、s2/c.java、
/// com/ihuman/sdk/lib/utils/x.java、com/ihuman/sdk/lib/utils/g.java
class AppConstants {
  AppConstants._();

  /// appId 固定 "1" (MyApplication: c0600b.h("1"); s4.a.f23511c)
  static const String appId = '1';

  /// 生产环境签名字钥 (32 字节) —— 用于 x6.a.c 普通签名切片
  static const String appKeyProduction = 'XEiZxtAXZVvL8yAiPVGe1jPYcazuhxx7';

  /// staging 签名字钥
  static const String appKeyStaging = 'qwertyusdfghjklzxcvbnm1234567890';

  /// appName (x.z / o.a())
  static const String appName = 'HongenWords';

  /// SDK 版本 (s2.c.f23488g = "6.7.87", x.O -> x.o())
  static const String sdkVersion = '6.7.87';

  /// 客户端版本
  static const String appVersion = '4.5.3';

  /// 渠道号 (AndroidManifest meta-data app_channel = "default")
  static const String appChannel = 'default';

  /// platform 值 (c7.j.f857a)
  static const String platform = 'android';

  /// 登录字段加密 RSA 公钥 (生产, MyApplication 常量, 1024bit X.509 SPKI)
  static const String publicKeyProduction =
      '-----BEGIN PUBLIC KEY-----MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCc8LE29SmBELWQjrwICXl/nS/'
      'KBhN/Bm9H+uLI4txnbLReCdDm5YLk9kJz2RcTjG0KgB2yJV+0e95tVwJfWRTcGbj3ispCex0XmgFry0MND/Go+qrKJINz5MK'
      'HgiwfLI/tHQXCPUaOYQx7Uo+VPnjASgTCcL0tHJswBWF6UOip5wIDAQAB-----END PUBLIC KEY-----';

  /// staging 公钥 (MyApplication 常量)
  static const String publicKeyStaging =
      '-----BEGIN PUBLIC KEY-----MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQC1ZIPEQHPHNiE4pB/4m+PPacXV'
      'TXcQ2gytTPNOfwcwCG477uaNG8ByB1tpDZ2bGur/nf23lMiBu83J9K/c6ZO9AIwis1iw6uh63PReTQPY65PrXF+x6zVrT'
      'j4WpQ8bXHar6CALyWG7UyzY28pv/V3cJDciaqN+N6Ne5eSL2gi0RwIDAQAB-----END PUBLIC KEY-----';

  /// 本地日志库 (SQLCipher) —— ub/b.java f24459d / 文件 filesDir/0/data_log.db
  static const String logDbPassword = 'kjas9kffv\$%^!zxg.,';
  static const String logDbName = 'data_log.db';

  /// 数据同步库 —— datasync/manager/a.java f7285d / data_sync.db
  static const String syncDbPassword = 'kjasdj343\$%^!zxg.,';
  static const String syncDbName = 'data_sync.db';

  /// 讯飞评测 appid (h3/e.java: SpeechUtility.createUtility(context, "appid=5f9a77d2"))
  static const String iflytekAppId = '5f9a77d2';
}

/// 签名字段常量 (c7/j.java + utils/g.java)
class SignKeys {
  SignKeys._();

  static const String platform = 'platform';
  static const String sessionId = 'sessionId';
  static const String appChannel = 'app_channel';
  static const String sdkVersion = 'sdkversion';
  static const String brand = 'brand';
  static const String sign = 'sign';
  static const String appid = 'appid';
  static const String deviceid = 'deviceid';
  static const String timestamp = 'timestamp';
}
