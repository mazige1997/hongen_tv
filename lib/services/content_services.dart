import '../core/network/ih_response.dart';
import '../core/crypto/signer.dart';
import '../core/network/net_client.dart';

/// 支付 —— 对应 t7/c(v1/pay_prepare_ecom)、v7/a(国内)、w7/a(海外)、x7/a(H5)。
class PayService {
  PayService(this._client);

  final IHNetClient _client;

  /// GET v1/pay_prepare_safe (v7.a) —— 游客可用安全下单预览。
  Future<IHResponse> payPrepareSafe({
    required String productName,
    required String productDesc,
    String needUrl = '',
    String appVersion = '4.5.3',
    Map<String, String> extra = const {},
  }) {
    return _client.callJson('pay', 'v1/pay_prepare_safe', query: {
      'product_name': productName,
      'product_desc': productDesc,
      'deviceModel': '',
      'deviceVersion': '',
      'userId': '',
      'carrierId': '',
      'extra': extra.toString(),
      'need_url': needUrl,
      'app_version': appVersion,
    });
  }

  /// GET v1/pay_prepare (v7.a) —— 正式下单预览（需登录）。
  Future<IHResponse> payPrepare({
    required int uid,
    required String orderId,
    required String productName,
    required String productDesc,
    String appVersion = '4.5.3',
    Map<String, String> extra = const {},
  }) {
    return _client.callJson('pay', 'v1/pay_prepare', query: {
      'product_name': productName,
      'product_desc': productDesc,
      'uid': '$uid',
      'order_id': orderId,
      'deviceModel': '',
      'deviceVersion': '',
      'userId': '',
      'carrierId': '',
      'extra': extra.toString(),
      'app_version': appVersion,
    });
  }

  /// GET v1/query_pay_status (t7.c)
  Future<IHResponse> queryPayStatus(Map<String, String> params) =>
      _client.callJson('pay', 'v1/query_pay_status', query: params);

  /// GET v1/app_create_order (x7.a, H5)
  Future<IHResponse> appCreateOrder(Map<String, String> params) =>
      _client.callJson('pay_h5', 'v1/app_create_order', query: params);

  /// GET v2/get_pay_channel (x7.a)
  Future<IHResponse> getPayChannels(Map<String, String> params) =>
      _client.callJson('pay_h5', 'v2/get_pay_channel', query: params);
}

/// 权益/兑换 —— vg/c (BenefitHostAdapter, benefit.ihuman.com/v1/)。
class BenefitService {
  BenefitService(this._client);

  final IHNetClient _client;

  Future<IHResponse> getUserBenefit(
      {required int uid, String appversion = '4.5.3', String? uniondid}) {
    final q = <String, String>{
      'appversion': appversion,
      'uid': '$uid',
      'debug': '',
    };
    if (uniondid != null) q['uniondid'] = uniondid;
    return _client.callJson('benefit', 'get_user_benefit', query: q);
  }

  Future<IHResponse> redeemUserBenefit(
      {required String accessToken, required int uid, Map<String, String> extra = const {}}) {
    return _client.callJson('benefit', 'redeem_user_benefit',
        query: {'access_token': accessToken, 'uid': '$uid', ...extra});
  }

  Future<IHResponse> getUserActivity(
      {required int uid, String appversion = '4.5.3', Map<String, String> extra = const {}}) {
    return _client.callJson('benefit', 'get_user_activity',
        query: {'appversion': appversion, 'uid': '$uid', ...extra});
  }

  Future<IHResponse> redeemUserActivity(
      {required String accessToken, required int uid, required String activityId}) {
    return _client.callJson('benefit', 'redeem_user_activity', query: {
      'activity_id': activityId,
      'access_token': accessToken,
      'uid': '$uid',
    });
  }
}

/// 商城 —— vg/a (IHMallHostAdapter)。
class MallService {
  MallService(this._client);

  final IHNetClient _client;

  /// GET v1/get_mall —— platform/app_channel/appversion/uid/access_token。
  Future<IHResponse> getMall(
      {required int uid,
      required String accessToken,
      String appversion = '4.5.3'}) {
    return _client.callJson('mall', 'v1/get_mall', query: {
      'platform': 'android',
      'app_channel': _client.gp.appChannel,
      'appversion': appversion,
      'uid': '$uid',
      'access_token': accessToken,
    });
  }

  /// GET v1/get_mall_sku —— 含 sign_type=SDK。
  Future<IHResponse> getMallSku(
      {required int uid,
      required String accessToken,
      String appversion = '4.5.3'}) {
    return _client.callJson('mall', 'v1/get_mall_sku', query: {
      'platform': 'android',
      'app_channel': _client.gp.appChannel,
      'appversion': appversion,
      'uid': '$uid',
      'access_token': accessToken,
      'sign_type': 'SDK',
    });
  }
}

/// 广播消息 —— jg/a (broadcast.ihuman.com)。
class BroadcastService {
  BroadcastService(this._client);

  final IHNetClient _client;

  /// GET /v3/get_msg —— unsigned: [appversion, lastmsgid]。
  Future<IHResponse> getMessages({String? lastMsgId, String? uid}) {
    final q = <String, String>{
      'appid': _client.gp.appId,
      'deviceid': _client.gp.deviceId,
      'timestamp': '${_client.gp.clock.timestamp}',
      'platform': 'android',
      'appversion': '4.5.3',
    };
    if (lastMsgId != null && lastMsgId.isNotEmpty) q['lastmsgid'] = lastMsgId;
    if (uid != null && uid.isNotEmpty) q['uid'] = uid;
    return _client.callJson('broadcast', '/v3/get_msg', query: q);
  }

  /// GET /v2/msg_ack —— unsigned: [app_channel, appversion, msgids]。
  Future<IHResponse> ackMessages({required String msgIds, String? uid}) {
    return _client.callJson('broadcast', '/v2/msg_ack', query: {
      'appid': _client.gp.appId,
      'deviceid': _client.gp.deviceId,
      'timestamp': '${_client.gp.clock.timestamp}',
      'platform': 'android',
      'app_channel': _client.gp.appChannel,
      'appversion': '4.5.3',
      'msgids': msgIds,
      if (uid != null && uid.isNotEmpty) 'uid': uid,
    });
  }
}

/// 数据同步 —— g6/b (IHDataSyncHostAdapter, data_crud)。
class DataSyncService {
  DataSyncService(this._client);

  final IHNetClient _client;

  Future<IHResponse> crud(Map<String, String> payload) =>
      _client.callJson('data_sync', 'data_crud', form: payload);
}

/// 推荐位 —— lh/a (/v8/get_recommend_app, appadrcmd.ihuman.com)。
class RecommendService {
  RecommendService(this._client);

  final IHNetClient _client;

  /// platform 取值: "android" / "android-Phone" / "android-Pad" (IHRecommendProxy.L3)。
  Future<IHResponse> getRecommendApp({String platform = 'android-Phone', String? uid}) {
    final q = <String, String>{'platform': platform};
    if (uid != null && uid.isNotEmpty) q['uid'] = uid;
    return _client.callJson('recommend', '/v8/get_recommend_app', query: q);
  }
}

/// 上报 —— 对应 j5/b(api/ad_client_info, IHReportHostAdapter) + xb/a(v1/batchupload)。
class ReportService {
  ReportService(this._client);

  final IHNetClient _client;

  /// POST api/ad_client_info —— 客户端信息上报（j5/b）。
  Future<IHResponse> adClientInfo(Map<String, String> fields) =>
      _client.callJson('report', 'api/ad_client_info', form: fields);

  /// POST v1/batchupload —— 日志批量上报（xb/a, multipart, 无签名拦截路径）。
  /// sign 为普通模式签名（{appid, deviceid, timestamp}），通用参数由拦截器语义附加。
  Future<IHResponse> batchUpload(List<int> zipBytes, {String fileName = 'log.zip'}) {
    final gp = _client.gp;
    final tree = <String, String>{
      'appid': gp.appId,
      'deviceid': gp.deviceId,
      'timestamp': '${gp.clock.timestamp}',
    };
    final sign = Signer.signNormal(tree, key: _client.appKey);
    final fields = <String, String>{
      'sign': sign,
      'appid': tree['appid']!,
      'deviceid': tree['deviceid']!,
      'timestamp': tree['timestamp']!,
    };
    return _client.uploadMultipart('batch_log', 'v1/batchupload', fields, 'file',
        fileName: fileName, fileBytes: zipBytes);
  }
}
