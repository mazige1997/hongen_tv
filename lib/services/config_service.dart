import '../core/network/ih_response.dart';
import '../core/network/net_client.dart';

/// 配置/基础信息服务：服务器时间校准、地区、应用信息、设备ID校验。
class ConfigService {
  ConfigService(this._client);

  final IHNetClient _client;

  /// GET /currenttime (q5.a, IHHostAdapter) —— 时间校准。
  /// unsigned: [appid, deviceid, timestamp] 且通用参数不参与签名（sign 集合为空）。
  Future<IHResponse> serverTime() =>
      _client.callJson('config', '/currenttime');

  /// GET v3/get_region (x8.b, RegionHostAdapter) —— 国内/海外判定。
  /// unsigned: [appid, deviceid, timestamp]
  Future<IHResponse> getRegion() => _client.callJson('region', 'v3/get_region');

  /// GET /sign/device/deviceid/check (j5.a, adapi.ihuman.com) —— 设备ID合法性。
  /// 无注解 → 全 query 参数参与签名（含 h5.a 加的 common3）。
  Future<IHResponse> checkDeviceId(String androidId) =>
      _client.callJson('check_deviceid', '/sign/device/deviceid/check',
          query: {'androidid': androidId});

  /// GET /sign/cert/get (o7.a) —— OAID 证书。
  Future<IHResponse> getCert(String packageName) =>
      _client.callJson('oaid', '/sign/cert/get', query: {'package': packageName});

  /// GET v1/get_app_info (x8.a, appadrcmd.ihuman.com)
  /// unsigned: [] 无注解 → 全 query 参与签名；appids/platform/app_channel
  Future<IHResponse> getAppInfo({String appids = '1'}) {
    return _client.callJson('app_info', 'v1/get_app_info', query: {
      'appids': appids,
      'platform': 'android',
      'app_channel': _client.gp.appChannel,
    });
  }

  /// GET sdk_api/v1/get_is_black_background (z8.a)
  Future<IHResponse> isBlackBackground() =>
      _client.callJson('black_config', 'sdk_api/v1/get_is_black_background');

  /// POST /v1/get_app_update_info (xh.a, 更新检查)
  Future<IHResponse> checkUpdate(Map<String, String> form) =>
      _client.callJson('check_update', '/v1/get_app_update_info', form: form);
}
