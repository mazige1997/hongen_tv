
import '../core/network/ih_response.dart';
import '../core/network/net_client.dart';
import '../core/crypto/signer.dart';

/// 运营弹窗 —— 对应 com/ihuman/sdk/lib/platform/operation/b.java。
///
/// 该模块走 custom_param client（无 c7.i 签名拦截器），签名由调用方手工构造:
///   TreeMap{appid, deviceid, timestamp, platform, sign_type=SDK[, uid]} -> 签名
///   -> 再追加 sign / app_channel / app_version / is_pad（后两者不参与签名）
class OperationService {
  OperationService(this._client, {this.appVersion = '4.5.3'});

  final IHNetClient _client;
  final String appVersion;

  Map<String, String> _signedCommon({String? uid}) {
    final gp = _client.gp;
    final tree = <String, String>{
      'appid': gp.appId,
      'deviceid': gp.deviceId,
      'timestamp': '${gp.clock.timestamp}',
      'platform': 'android',
      'sign_type': 'SDK',
    };
    if (uid != null && uid.isNotEmpty) tree['uid'] = uid;
    tree['sign'] = Signer.signNormal(tree, key: _client.appKey);
    tree['app_channel'] = gp.appChannel;
    tree['appversion'] = appVersion;
    return tree;
  }

  /// POST v1/get_popup_data (c9.a) —— is_pad 在签名后追加。
  Future<IHResponse> getPopupData({String isPad = '0', String? uid}) async {
    final tree = _signedCommon(uid: uid);
    tree['is_pad'] = isPad;
    final url = _client.baseUrl('operation') + 'v1/get_popup_data';
    return _client.callRawPost(url, tree);
  }

  /// GET v3/get_popup (c9.a) —— popup_id 参与签名（构造顺序在 sign 之前）。
  Future<IHResponse> getPopup(String popupId, {String? uid}) {
    final gp = _client.gp;
    final tree = <String, String>{
      'appid': gp.appId,
      'deviceid': gp.deviceId,
      'timestamp': '${gp.clock.timestamp}',
      'platform': 'android',
      'popup_id': popupId,
      'sign_type': 'SDK',
    };
    if (uid != null && uid.isNotEmpty) tree['uid'] = uid;
    tree['sign'] = Signer.signNormal(tree, key: _client.appKey);
    tree['app_channel'] = gp.appChannel;
    tree['appversion'] = appVersion;
    final url = _client.baseUrl('operation') + 'v3/get_popup';
    return _client.callRawGet(url, tree);
  }
}
