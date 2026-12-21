import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../core/constants/app_constants.dart';
import '../core/network/general_params.dart';
import '../core/network/net_client.dart';
import '../services/account_service.dart';
import '../services/config_service.dart';
import '../services/content_services.dart';
import '../services/operation_service.dart';
import '../services/speech_service.dart';
import '../core/storage/log_database.dart';

/// 已登录会话（TicketInfo 核心字段，按原 app 模型字段兼容解析）。
class UserSession {
  UserSession({
    required this.uid,
    this.ticket = '',
    this.utoken = '',
    this.accessToken = '',
    this.refreshToken = '',
    this.nickname = '',
    this.avatar = '',
    this.isGuest = false,
  });

  final int uid;
  final String ticket;
  final String utoken;
  final String accessToken;
  final String refreshToken;
  final String nickname;
  final String avatar;
  final bool isGuest;

  Map<String, dynamic> toJson() => {
        'uid': uid,
        'ticket': ticket,
        'utoken': utoken,
        'access_token': accessToken,
        'refresh_token': refreshToken,
        'nickname': nickname,
        'avatar': avatar,
        'isGuest': isGuest,
      };

  static UserSession fromJson(Map<String, dynamic> j) => UserSession(
        uid: (j['uid'] as num?)?.toInt() ?? 0,
        ticket: j['ticket']?.toString() ?? '',
        utoken: j['utoken']?.toString() ?? '',
        accessToken: j['access_token']?.toString() ?? '',
        refreshToken: j['refresh_token']?.toString() ?? '',
        nickname: j['nickname']?.toString() ?? '',
        avatar: j['avatar']?.toString() ?? '',
        isGuest: j['isGuest'] == true,
      );

  /// 兼容多种响应结构（result 为对象或含 uid/utoken 的任意层）。
  static UserSession? parse(dynamic result) {
    if (result is! Map<String, dynamic>) return null;
    Map<String, dynamic> m = result;
    for (final key in const ['ticket_info', 'ticketInfo', 'data', 'user']) {
      final inner = m[key];
      if (inner is Map<String, dynamic>) m = inner;
    }
    final uid = m['uid'] ?? m['userid'];
    if (uid == null) return null;
    return UserSession(
      uid: (uid as num).toInt(),
      ticket: m['ticket']?.toString() ?? '',
      utoken: m['utoken']?.toString() ?? m['token']?.toString() ?? '',
      accessToken: m['access_token']?.toString() ?? '',
      refreshToken: m['refresh_token']?.toString() ?? '',
      nickname: m['nickname']?.toString() ?? m['name']?.toString() ?? '',
      avatar: m['icon']?.toString() ?? m['avatar']?.toString() ?? '',
      isGuest: m['is_guest'] == true || m['guest'] == true,
    );
  }
}

/// 全局会话 —— 原理等价 com/ihuman/sdk/lib/utils/x (IHSdkUtils 单例) + 登录态。
class AppSession {
  AppSession._();
  static final AppSession I = AppSession._();

  late GeneralParams gp;
  late IHNetClient client;
  late AccountService account;
  late ConfigService config;
  late OperationService operation;
  late PayService pay;
  late BenefitService benefit;
  late MallService mall;
  late BroadcastService broadcast;
  late DataSyncService dataSync;
  late RecommendService recommend;
  late ReportService report;
  late SpeechUploadService speechUpload;

  /// 本地日志库（SQLCipher data_log）—— 播放/事件日志异步获取。
  Future<LogDatabase> get logDatabase => LogDatabase.instance();

  late SharedPreferences _prefs;
  UserSession? user;
  bool initialized = false;
  String regionName = '';
  String countryCode = '';

  static const _kDeviceId = 'device_id';
  static const _kUser = 'user_session';

  Future<void> init() async {
    if (initialized) return;
    _prefs = await SharedPreferences.getInstance();

    // deviceId: 首次生成后持久化（等价 a0.g 的 MMKV 缓存复用）。
    // 修复: 持久化值损坏(长度!=36)时重新生成并写回 —— 原实现只比较自身恒假不写回。
    final saved = _prefs.getString(_kDeviceId);
    final valid = saved != null && saved.length == 36;
    gp = GeneralParams(
      appChannel: AppConstants.appChannel,
      brand: 'android',
      sdkVersion: AppConstants.sdkVersion,
      appId: AppConstants.appId,
      deviceId: valid ? saved : null,
    );
    if (!valid) {
      await _prefs.setString(_kDeviceId, gp.deviceId);
    }

    client = IHNetClient(gp: gp, deviceInfo: _deviceInfo());
    account = AccountService(client);
    config = ConfigService(client);
    operation = OperationService(client);
    pay = PayService(client);
    benefit = BenefitService(client);
    mall = MallService(client);
    broadcast = BroadcastService(client);
    dataSync = DataSyncService(client);
    recommend = RecommendService(client);
    report = ReportService(client);
    speechUpload = SpeechUploadService(client);

    final u = _prefs.getString(_kUser);
    if (u != null && u.isNotEmpty) {
      try {
        user = UserSession.fromJson(json.decode(u) as Map<String, dynamic>);
      } catch (_) {}
    }
    initialized = true;
  }

  /// 设备信息（UA 用）——TV 场景固定值；可接入 device_info_plus 增强。
  DeviceInfo _deviceInfo() => DeviceInfo(
        brand: 'android',
        model: 'android-tv',
        osRelease: '12',
        buildDisplay: '',
        langRegion: 'zh-CN',
        deviceType: 'phone',
      );

  Future<void> setUser(UserSession? session) async {
    user = session;
    if (session == null) {
      await _prefs.remove(_kUser);
    } else {
      await _prefs.setString(_kUser, json.encode(session.toJson()));
    }
  }

  bool get isLoggedIn => user != null && (user!.uid > 0);
}
