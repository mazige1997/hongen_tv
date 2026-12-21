// AUTO-GENERATED from device-dumped dex (112 methods / 47 Retrofit interfaces).
// Source: E:/hongen/work/extract_endpoints.py -> endpoints_extracted.txt
// 每条 = (module, httpMethod, path, params[(type,name)], generalParamsSign, removeGeneral, unsignedKeys)
// 参数类型: query=URL参数 field=表单字段 part=multipart字段 partmap/querymap=字典 body=请求体
// 语义: isGeneralParamsSign/isRemoveGeneralParams 为注解显式值, Java 默认均为 false;
// 无注解接口 => 通用参数(sessionId等)不参与签名但仍附加到请求。

class EndPoint {
  final String module;
  final String httpMethod;
  final String path;
  final List<MapEntry<String, String>> params;
  final bool generalParamsSign;
  final bool removeGeneral;
  final List<String> unsignedKeys;

  const EndPoint(this.module, this.httpMethod, this.path, this.params,
      this.generalParamsSign, this.removeGeneral, this.unsignedKeys);

  bool get isGet => httpMethod == 'GET';
  bool get isPost => httpMethod == 'POST';
}

const List<EndPoint> kEndpoints = [
  EndPoint('abtest', 'GET', 'abtestsdk/api/v1/compute', [const MapEntry('querymap', '*')], false, false, []),
  EndPoint('operation', 'POST', 'v1/get_popup_data', [], false, false, []),
  EndPoint('operation', 'GET', 'v3/get_popup', [const MapEntry('querymap', '*')], false, false, []),
  EndPoint('upload', 'POST', 'upload', [const MapEntry('partmap', '*')], false, false, []),
  EndPoint('short_url', 'POST', 'sdk/insert_url', [const MapEntry('field', 'complete_url'), const MapEntry('field', 'effective_duration'), const MapEntry('field', 'type')], true, false, []),
  EndPoint('account_foreign', 'GET', '/getaccesstokenbyutoken', [const MapEntry('query', 'utoken'), const MapEntry('query', 'uid')], false, false, []),
  EndPoint('account_foreign', 'POST', '/logout', [const MapEntry('field', 'uid'), const MapEntry('field', 'utoken')], false, false, []),
  EndPoint('account_foreign', 'GET', '/getaccesstoken', [const MapEntry('query', 'refresh_token'), const MapEntry('query', 'uid')], false, false, []),
  EndPoint('account_foreign', 'GET', '/modifypass', [const MapEntry('query', 'safe'), const MapEntry('query', 'uid'), const MapEntry('query', 'newpass'), const MapEntry('query', 'oldpass'), const MapEntry('query', 'pversion')], false, false, ['pversion', 'safe']),
  EndPoint('account_foreign', 'GET', '/getloginorder', [const MapEntry('query', 'appid'), const MapEntry('query', 'deviceid'), const MapEntry('query', 'timestamp')], false, false, []),
  EndPoint('account_foreign', 'GET', '/verifyemailcode', [const MapEntry('query', 'safeemail'), const MapEntry('query', 'ecode')], false, false, []),
  EndPoint('account_foreign', 'GET', '/emailtryregister', [const MapEntry('query', 'safeemail'), const MapEntry('query', 'password'), const MapEntry('query', 'pversion'), const MapEntry('query', 'agreepvc')], false, false, ['pversion', 'agreepvc']),
  EndPoint('account_foreign', 'GET', '/emailcoderequest', [const MapEntry('query', 'safeemail'), const MapEntry('query', 'type'), const MapEntry('query', 'region')], false, false, ['region']),
  EndPoint('account_foreign', 'GET', '/emailretryregister', [const MapEntry('query', 'pticket')], false, false, []),
  EndPoint('account_foreign', 'POST', '/legacythirdbindemail', [const MapEntry('field', 'safeemail'), const MapEntry('field', 'password'), const MapEntry('field', 'channelid'), const MapEntry('field', 'access_token'), const MapEntry('field', 'openid'), const MapEntry('field', 'region')], false, false, ['region']),
  EndPoint('account_foreign', 'GET', '/emailresetpass', [const MapEntry('query', 'safe'), const MapEntry('query', 'safeemail'), const MapEntry('query', 'newpass'), const MapEntry('query', 'pversion'), const MapEntry('query', 'ecode')], false, false, ['pversion', 'safe']),
  EndPoint('account_foreign', 'POST', '/emailreglogin', [const MapEntry('field', 'safeemail'), const MapEntry('field', 'ecode')], false, false, []),
  EndPoint('account_foreign', 'GET', '/v2/emaillogin', [const MapEntry('query', 'safe'), const MapEntry('query', 'safeemail'), const MapEntry('query', 'password'), const MapEntry('query', 'region'), const MapEntry('query', 'agreepvc')], false, false, ['safe', 'region', 'agreepvc']),
  EndPoint('account_foreign', 'GET', '/getemailstatus', [const MapEntry('query', 'pticket')], false, false, []),
  EndPoint('account_foreign', 'POST', '/v2/thirdlogin', [const MapEntry('field', 'safe'), const MapEntry('field', 'channelid'), const MapEntry('field', 'openid'), const MapEntry('field', 'access_token'), const MapEntry('field', 'unionid'), const MapEntry('field', 'loginonly'), const MapEntry('field', 'token_code'), const MapEntry('field', 'agreepvc')], false, false, ['safe', 'unionid', 'loginonly', 'token_code', 'agreepvc']),
  EndPoint('account_foreign', 'GET', '/v2/emailregister', [const MapEntry('query', 'safe'), const MapEntry('query', 'safeemail'), const MapEntry('query', 'password'), const MapEntry('query', 'pversion'), const MapEntry('query', 'agreepvc')], false, false, ['pversion', 'agreepvc', 'safe']),
  EndPoint('account_foreign', 'GET', '/emaillogin', [const MapEntry('query', 'safe'), const MapEntry('query', 'safeemail'), const MapEntry('query', 'password'), const MapEntry('query', 'region'), const MapEntry('query', 'agreepvc')], false, false, ['safe', 'region', 'agreepvc']),
  EndPoint('account_foreign', 'GET', '/emailregister', [const MapEntry('query', 'safe'), const MapEntry('query', 'safeemail'), const MapEntry('query', 'password'), const MapEntry('query', 'pversion'), const MapEntry('query', 'ecode'), const MapEntry('query', 'agreepvc')], false, false, ['pversion', 'agreepvc', 'safe']),
  EndPoint('prepublish_switch', 'GET', 'v1/get_hide_entry', [const MapEntry('querymap', '*')], false, false, []),
  EndPoint('account', 'GET', '/getaccesstokenbyutoken', [const MapEntry('query', 'utoken'), const MapEntry('query', 'uid')], false, false, []),
  EndPoint('account', 'POST', '/logout', [const MapEntry('field', 'uid'), const MapEntry('field', 'utoken')], false, false, []),
  EndPoint('account', 'GET', '/getaccesstoken', [const MapEntry('query', 'refresh_token'), const MapEntry('query', 'uid')], false, false, []),
  EndPoint('account', 'GET', '/modifypass', [const MapEntry('query', 'safe'), const MapEntry('query', 'uid'), const MapEntry('query', 'newpass'), const MapEntry('query', 'oldpass'), const MapEntry('query', 'pversion')], false, false, ['pversion', 'safe']),
  EndPoint('account', 'GET', '/getloginorder', [const MapEntry('query', 'appid'), const MapEntry('query', 'deviceid'), const MapEntry('query', 'timestamp')], false, false, []),
  EndPoint('account', 'GET', '/passlogin', [const MapEntry('query', 'safe'), const MapEntry('query', 'safemobile'), const MapEntry('query', 'password'), const MapEntry('query', 'agreepvc')], false, false, ['agreepvc', 'safe']),
  EndPoint('account', 'GET', '/setpass', [const MapEntry('query', 'safe'), const MapEntry('query', 'safemobile'), const MapEntry('query', 'newpass'), const MapEntry('query', 'sms'), const MapEntry('query', 'pversion')], false, false, ['pversion', 'safe']),
  EndPoint('account', 'POST', '/thirdlogin', [const MapEntry('field', 'safe'), const MapEntry('field', 'channelid'), const MapEntry('field', 'openid'), const MapEntry('field', 'access_token'), const MapEntry('field', 'unionid'), const MapEntry('field', 'loginonly'), const MapEntry('field', 'token_code'), const MapEntry('field', 'agreepvc'), const MapEntry('field', 'seq')], false, false, ['safe', 'unionid', 'loginonly', 'token_code', 'agreepvc', 'seq']),
  EndPoint('account', 'POST', '/getthirdchannel', [const MapEntry('field', 'appid'), const MapEntry('field', 'deviceid'), const MapEntry('field', 'uid'), const MapEntry('field', 'access_token'), const MapEntry('field', 'utoken'), const MapEntry('field', 'timestamp')], false, false, []),
  EndPoint('account', 'GET', '/resetpass', [const MapEntry('query', 'safe'), const MapEntry('query', 'safemobile'), const MapEntry('query', 'newpass'), const MapEntry('query', 'sms'), const MapEntry('query', 'pversion')], false, false, ['pversion', 'safe']),
  EndPoint('account', 'POST', '/reglogin', [const MapEntry('field', 'safe'), const MapEntry('field', 'safemobile'), const MapEntry('field', 'sms'), const MapEntry('field', 'agreepvc')], false, false, ['agreepvc', 'safe']),
  EndPoint('account', 'POST', '/register', [const MapEntry('field', 'safe'), const MapEntry('field', 'safemobile'), const MapEntry('field', 'password'), const MapEntry('field', 'sms'), const MapEntry('field', 'agreepvc'), const MapEntry('field', 'pversion')], false, false, ['agreepvc', 'pversion', 'safe']),
  EndPoint('account', 'POST', '/simpleregister', [const MapEntry('field', 'safe'), const MapEntry('field', 'safemobile'), const MapEntry('field', 'sms'), const MapEntry('field', 'agreepvc')], false, false, ['agreepvc', 'safe']),
  EndPoint('account', 'GET', '/smsrequest', [const MapEntry('query', 'type'), const MapEntry('query', 'safemobile'), const MapEntry('query', 'voice')], false, false, ['voice']),
  EndPoint('account', 'POST', '/smslogin', [const MapEntry('field', 'safe'), const MapEntry('field', 'safemobile'), const MapEntry('field', 'sms')], false, false, ['safe']),
  EndPoint('account', 'POST', '/thirdbinduserid', [const MapEntry('field', 'access_token'), const MapEntry('field', 'userid'), const MapEntry('field', 'channelid'), const MapEntry('field', 'openid'), const MapEntry('field', 'token_code'), const MapEntry('field', 'third_access_token')], false, false, ['openid', 'token_code', 'third_access_token']),
  EndPoint('account', 'POST', '/thirdbindmobile', [const MapEntry('field', 'channelid'), const MapEntry('field', 'openid'), const MapEntry('field', 'userid'), const MapEntry('field', 'access_token'), const MapEntry('field', 'unionid'), const MapEntry('field', 'token_code'), const MapEntry('field', 'safemobile'), const MapEntry('field', 'sms'), const MapEntry('field', 'seq')], false, false, ['unionid', 'token_code', 'seq']),
  EndPoint('account', 'GET', '/duerlogin', [const MapEntry('query', 'safe'), const MapEntry('query', 'access_token'), const MapEntry('query', 'loginonly'), const MapEntry('query', 'agreepvc')], false, false, ['loginonly', 'agreepvc', 'safe']),
  EndPoint('account', 'GET', '/setpassbyticket', [const MapEntry('query', 'safe'), const MapEntry('query', 'safemobile'), const MapEntry('query', 'newpass'), const MapEntry('query', 'ticket')], false, false, ['pversion', 'safe']),
  EndPoint('account', 'POST', '/thirdregister', [const MapEntry('field', 'safe'), const MapEntry('field', 'openid'), const MapEntry('field', 'token_code'), const MapEntry('field', 'access_token'), const MapEntry('field', 'sms'), const MapEntry('field', 'safemobile'), const MapEntry('field', 'channelid'), const MapEntry('field', 'unionid'), const MapEntry('field', 'agreepvc'), const MapEntry('field', 'seq')], false, false, ['safe', 'token_code', 'agreepvc', 'unionid', 'seq']),
  EndPoint('account', 'GET', '/otturllogin', [], false, false, []),
  EndPoint('data_sync', 'POST', 'data_crud', [], false, false, []),
  EndPoint('event', 'GET', '/v1/get_activity_timestamp', [const MapEntry('query', 'appversion'), const MapEntry('query', 'platform'), const MapEntry('query', 'app_channel'), const MapEntry('query', 'uid'), const MapEntry('query', 'sdkversion'), const MapEntry('query', 'access_token')], false, false, ['app_channel', 'appversion']),
  EndPoint('check_deviceid', 'GET', '/sign/device/deviceid/check', [const MapEntry('query', 'appid'), const MapEntry('query', 'androidid'), const MapEntry('query', 'deviceid'), const MapEntry('query', 'timestamp')], false, false, []),
  EndPoint('report', 'POST', 'api/ad_client_info', [const MapEntry('field', 'safeos'), const MapEntry('field', 'safemodel'), const MapEntry('field', 'app_version'), const MapEntry('field', 'lang'), const MapEntry('field', 'langregion'), const MapEntry('field', 'android_id'), const MapEntry('field', 'install_tag'), const MapEntry('field', 'oaid')], false, false, []),
  EndPoint('broadcast', 'GET', '/v3/get_msg', [const MapEntry('query', 'appid'), const MapEntry('query', 'deviceid'), const MapEntry('query', 'timestamp'), const MapEntry('query', 'platform'), const MapEntry('query', 'appversion'), const MapEntry('query', 'lastmsgid'), const MapEntry('query', 'uid')], false, false, []),
  EndPoint('broadcast', 'GET', '/v2/msg_ack', [const MapEntry('query', 'appid'), const MapEntry('query', 'deviceid'), const MapEntry('query', 'timestamp'), const MapEntry('query', 'platform'), const MapEntry('query', 'app_channel'), const MapEntry('query', 'appversion'), const MapEntry('query', 'msgids'), const MapEntry('query', 'uid')], false, false, []),
  EndPoint('account_sim', 'POST', '/flashlogin', [const MapEntry('field', 'safe'), const MapEntry('field', 'flashtoken'), const MapEntry('field', 'loginonly'), const MapEntry('field', 'agreepvc')], false, false, ['loginonly', 'safe', 'agreepvc']),
  EndPoint('account_sim', 'POST', '/flashbindmobile', [const MapEntry('field', 'flashtoken'), const MapEntry('field', 'uid'), const MapEntry('field', 'access_token'), const MapEntry('field', 'utoken')], false, false, []),
  EndPoint('account_sim', 'GET', '/flashenable', [], false, false, []),
  EndPoint('recommend', 'GET', '/v8/get_recommend_app', [const MapEntry('query', 'platform'), const MapEntry('query', 'uid')], false, false, []),
  EndPoint('ad_launch', 'GET', 'v1/get_launch', [const MapEntry('query', 'uid'), const MapEntry('query', 'platform'), const MapEntry('query', 'width'), const MapEntry('query', 'height'), const MapEntry('query', 'app_version')], false, false, []),
  EndPoint('oaid', 'GET', '/sign/cert/get', [const MapEntry('query', 'package')], false, false, []),
  EndPoint('feedback', 'GET', '/kffk/sdk/msg/hasnew', [const MapEntry('query', 'uid')], false, true, []),
  EndPoint('config', 'GET', '/currenttime', [], false, false, ['appid', 'deviceid', 'timestamp']),
  EndPoint('edu_report', 'GET', 'v1/report', [const MapEntry('query', 'uid'), const MapEntry('query', 'roleid'), const MapEntry('query', 'startTime'), const MapEntry('query', 'todayDuration'), const MapEntry('query', 'totalProgress'), const MapEntry('query', 'todayActivity')], false, false, []),
  EndPoint('edu', 'POST', 'studyreport/get_report_mp', [const MapEntry('field', 'uid')], false, false, []),
  EndPoint('edu_hw', 'POST', 'v1/report_progress', [const MapEntry('field', 'uid'), const MapEntry('field', 'unionid'), const MapEntry('field', 'data')], false, false, []),
  EndPoint('aircraft', 'GET', 'v3/get_aircraft_config', [const MapEntry('query', 'appid'), const MapEntry('query', 'deviceid'), const MapEntry('query', 'platform'), const MapEntry('query', 'timestamp'), const MapEntry('query', 'uid')], false, false, []),
  EndPoint('multi_aircraft', 'GET', 'v1/multi_position_aircraft_config', [const MapEntry('query', 'appid'), const MapEntry('query', 'deviceid'), const MapEntry('query', 'platform'), const MapEntry('query', 'timestamp'), const MapEntry('query', 'uid')], false, false, []),
  EndPoint('pay', 'GET', 'v1/pay_prepare_ecom', [const MapEntry('query', 'app_version'), const MapEntry('query', 'access_token'), const MapEntry('query', 'uid'), const MapEntry('query', 'ecom_appid'), const MapEntry('query', 'pay_channel'), const MapEntry('query', 'order_id'), const MapEntry('query', 'product_id'), const MapEntry('query', 'quantity'), const MapEntry('query', 'region'), const MapEntry('query', 'currency'), const MapEntry('query', 'local_price'), const MapEntry('query', 'product_name'), const MapEntry('query', 'product_desc'), const MapEntry('query', 'safe_info'), const MapEntry('query', 'need_url')], false, false, []),
  EndPoint('pay', 'GET', 'v1/bind_guest_order', [const MapEntry('query', 'uid'), const MapEntry('query', 'utoken')], false, false, []),
  EndPoint('pay', 'GET', 'v1/agree_upload_order', [const MapEntry('query', 'order_id'), const MapEntry('query', 'uid'), const MapEntry('query', 'device_sn'), const MapEntry('query', 'tal_id')], false, false, []),
  EndPoint('pay', 'GET', 'v1/report_pay_status', [const MapEntry('query', 'uid'), const MapEntry('query', 'order_id'), const MapEntry('query', 'pay_channel'), const MapEntry('query', 'status')], false, false, []),
  EndPoint('pay', 'GET', 'v1/query_pay_status', [const MapEntry('query', 'uid'), const MapEntry('query', 'order_id'), const MapEntry('query', 'ecom_appid')], false, false, ['ecom_appid']),
  EndPoint('pay', 'GET', 'v1/get_qrpay_url_safe', [const MapEntry('query', 'uid'), const MapEntry('query', 'order_id'), const MapEntry('query', 'product_id'), const MapEntry('query', 'quantity'), const MapEntry('query', 'region'), const MapEntry('query', 'currency'), const MapEntry('query', 'local_price'), const MapEntry('query', 'safe_info'), const MapEntry('query', 'product_name'), const MapEntry('query', 'product_desc'), const MapEntry('query', 'ecom_appid')], false, false, []),
  EndPoint('pay', 'GET', 'v1/pay_prepare_safe', [const MapEntry('query', 'app_version'), const MapEntry('query', 'pay_channel'), const MapEntry('query', 'product_id'), const MapEntry('query', 'local_price'), const MapEntry('query', 'region'), const MapEntry('query', 'currency'), const MapEntry('query', 'quantity'), const MapEntry('query', 'product_name'), const MapEntry('query', 'product_desc'), const MapEntry('query', 'uid'), const MapEntry('query', 'order_id'), const MapEntry('query', 'safe_info'), const MapEntry('query', 'userId'), const MapEntry('query', 'carrierId'), const MapEntry('query', 'deviceModel'), const MapEntry('query', 'deviceVersion'), const MapEntry('query', 'extra'), const MapEntry('query', 'need_url')], false, false, ['product_name', 'product_desc', 'deviceModel', 'deviceVersion', 'userId', 'carrierId', 'extra', 'need_url', 'app_version']),
  EndPoint('pay', 'GET', 'v1/pay_prepare', [const MapEntry('query', 'app_version'), const MapEntry('query', 'pay_channel'), const MapEntry('query', 'product_id'), const MapEntry('query', 'local_price'), const MapEntry('query', 'region'), const MapEntry('query', 'currency'), const MapEntry('query', 'quantity'), const MapEntry('query', 'product_name'), const MapEntry('query', 'product_desc'), const MapEntry('query', 'uid'), const MapEntry('query', 'order_id'), const MapEntry('query', 'userId'), const MapEntry('query', 'carrierId'), const MapEntry('query', 'deviceModel'), const MapEntry('query', 'deviceVersion'), const MapEntry('query', 'extra')], false, false, ['product_name', 'product_desc', 'uid', 'order_id', 'deviceModel', 'deviceVersion', 'userId', 'carrierId', 'extra', 'app_version']),
  EndPoint('account', 'GET', '/getticket', [const MapEntry('query', 'access_token'), const MapEntry('query', 'uid'), const MapEntry('query', 'appversion'), const MapEntry('query', 'debug')], false, false, []),
  EndPoint('benefit', 'GET', 'redeem_user_benefit', [const MapEntry('query', 'access_token'), const MapEntry('query', 'appversion'), const MapEntry('query', 'sdkversion'), const MapEntry('query', 'app_channel'), const MapEntry('query', 'platform'), const MapEntry('query', 'uid'), const MapEntry('query', 'debug')], false, false, []),
  EndPoint('benefit', 'GET', 'get_user_activity', [const MapEntry('query', 'uniondid'), const MapEntry('query', 'appversion'), const MapEntry('query', 'sdkversion'), const MapEntry('query', 'safemodel'), const MapEntry('query', 'uid')], false, false, []),
  EndPoint('benefit', 'GET', 'get_user_benefit', [const MapEntry('query', 'uniondid'), const MapEntry('query', 'appversion'), const MapEntry('query', 'uid'), const MapEntry('query', 'debug')], false, false, []),
  EndPoint('benefit', 'GET', 'get_uniondid_benefit', [const MapEntry('query', 'uniondid'), const MapEntry('query', 'appversion'), const MapEntry('query', 'sdkversion'), const MapEntry('query', 'app_channel'), const MapEntry('query', 'platform'), const MapEntry('query', 'debug')], false, false, []),
  EndPoint('benefit', 'GET', 'redeem_user_activity', [const MapEntry('query', 'activity_id'), const MapEntry('query', 'access_token'), const MapEntry('query', 'uid'), const MapEntry('query', 'uniondid'), const MapEntry('query', 'appversion'), const MapEntry('query', 'sdkversion'), const MapEntry('query', 'safemodel')], false, false, []),
  EndPoint('mall', 'GET', 'v1/get_mall', [const MapEntry('query', 'platform'), const MapEntry('query', 'app_channel'), const MapEntry('query', 'appversion'), const MapEntry('query', 'uid'), const MapEntry('query', 'access_token')], false, false, []),
  EndPoint('mall', 'GET', 'v1/get_mall_sku', [const MapEntry('query', 'platform'), const MapEntry('query', 'app_channel'), const MapEntry('query', 'appversion'), const MapEntry('query', 'uid'), const MapEntry('query', 'access_token'), const MapEntry('query', 'sign_type')], false, false, []),
  EndPoint('speech_upload', 'POST', 'upload', [const MapEntry('partmap', '*')], false, false, []),
  EndPoint('pay_foreign', 'GET', 'v1/pay_prepare_safe', [const MapEntry('query', 'app_version'), const MapEntry('query', 'pay_channel'), const MapEntry('query', 'product_id'), const MapEntry('query', 'local_price'), const MapEntry('query', 'region'), const MapEntry('query', 'currency'), const MapEntry('query', 'quantity'), const MapEntry('query', 'product_name'), const MapEntry('query', 'product_desc'), const MapEntry('query', 'uid'), const MapEntry('query', 'order_id'), const MapEntry('query', 'safe_info'), const MapEntry('query', 'amazon_price'), const MapEntry('query', 'amazon_region')], false, false, ['product_name', 'product_desc', 'amazon_price', 'amazon_region', 'app_version']),
  EndPoint('pay_foreign', 'GET', 'v1/pay_prepare', [const MapEntry('query', 'app_version'), const MapEntry('query', 'pay_channel'), const MapEntry('query', 'product_id'), const MapEntry('query', 'local_price'), const MapEntry('query', 'region'), const MapEntry('query', 'currency'), const MapEntry('query', 'quantity'), const MapEntry('query', 'product_name'), const MapEntry('query', 'product_desc'), const MapEntry('query', 'uid'), const MapEntry('query', 'order_id'), const MapEntry('query', 'extra')], false, false, ['product_name', 'product_desc', 'uid', 'order_id', 'extra', 'app_version']),
  EndPoint('avatar_cos', 'GET', 'avatar/open/v2/get_credential', [const MapEntry('query', 'appid'), const MapEntry('query', 'timestamp'), const MapEntry('query', 'deviceid'), const MapEntry('query', 'uid'), const MapEntry('query', 'show_uid'), const MapEntry('query', 'utoken'), const MapEntry('query', 'access_token')], true, false, []),
  EndPoint('cos', 'GET', 'cos/gateway/open/guest/v1/get_credential', [const MapEntry('query', 'appid'), const MapEntry('query', 'timestamp'), const MapEntry('query', 'deviceid'), const MapEntry('query', 'service_type')], true, false, []),
  EndPoint('cos', 'GET', 'cos/gateway/open/v5/get_credential', [const MapEntry('query', 'appid'), const MapEntry('query', 'timestamp'), const MapEntry('query', 'deviceid'), const MapEntry('query', 'uid'), const MapEntry('query', 'show_uid'), const MapEntry('query', 'utoken'), const MapEntry('query', 'access_token'), const MapEntry('query', 'service_type'), const MapEntry('query', 'review')], true, false, []),
  EndPoint('pay_h5', 'GET', 'v1/app_create_order', [const MapEntry('query', 'product_id'), const MapEntry('query', 'uid'), const MapEntry('query', 'access_token'), const MapEntry('query', 'event'), const MapEntry('query', 'sign_type'), const MapEntry('query', 'addressid')], false, false, []),
  EndPoint('pay_h5', 'GET', 'v2/get_pay_channel', [], false, false, []),
  EndPoint('region', 'GET', 'v3/get_region', [], false, false, []),
  EndPoint('app_info', 'GET', 'v1/get_app_info', [const MapEntry('query', 'appids'), const MapEntry('query', 'platform'), const MapEntry('query', 'app_channel')], false, false, []),
  EndPoint('batch_log', 'POST', 'v1/batchupload', [const MapEntry('partmap', '*')], false, false, []),
  EndPoint('batch_log', 'POST', 'v1/network', [const MapEntry('partmap', '*')], false, false, []),
  EndPoint('pay_log', 'GET', 'report_log', [const MapEntry('query', 'payments')], false, false, []),
  EndPoint('batch_log', 'GET', 'report/logo.png', [const MapEntry('querymap', '*')], false, false, ['appId', 'deviceId', 'eventId', 'safeos', 'safemodel', 'appVersion', 'channel', 'userId', 'data', 'realEventId', 'timestamp', 'lang', 'langregion', 'appChannel', 'groupId', 'network', 'resolution', 'isPad', 'androidUniqueId', 'securityAllianceId', 'sdkComponentVersions']),
  EndPoint('batch_log', 'GET', 'report/error.png', [const MapEntry('querymap', '*')], false, false, ['appId', 'deviceId', 'eventId', 'safeos', 'safemodel', 'appVersion', 'channel', 'userId', 'data', 'realEventId', 'timestamp', 'lang', 'langregion', 'appChannel', 'groupId', 'network', 'resolution', 'isPad', 'androidUniqueId', 'securityAllianceId', 'sdkComponentVersions']),
  EndPoint('pay_log', 'GET', 'report_log', [const MapEntry('query', 'payments')], false, false, []),
  EndPoint('check_update', 'POST', '/v1/get_app_update_info', [const MapEntry('field', 'appid'), const MapEntry('field', 'appversion'), const MapEntry('field', 'deviceid'), const MapEntry('field', 'timestamp'), const MapEntry('field', 'platform')], false, false, []),
  EndPoint('batch_log', 'GET', 'report/error.png', [const MapEntry('querymap', '*')], false, false, ['appId', 'deviceId', 'eventId', 'safeos', 'safemodel', 'appVersion', 'channel', 'userId', 'data', 'realEventId', 'timestamp', 'lang', 'langregion', 'appChannel', 'groupId', 'network', 'resolution', 'isPad', 'androidUniqueId', 'securityAllianceId']),
  EndPoint('wx', 'POST', '/qrlogin', [const MapEntry('field', 'channelid')], false, false, []),
  EndPoint('black_config', 'GET', 'sdk_api/v1/get_is_black_background', [const MapEntry('querymap', '*')], false, false, []),
  EndPoint('privacy_foreign', 'GET', '/userpvcversion', [const MapEntry('query', 'uid')], false, false, []),
  EndPoint('privacy_foreign', 'GET', '/useragreepvc', [const MapEntry('query', 'uid')], false, false, []),
  EndPoint('privacy_foreign', 'GET', '/pvcversion', [], false, false, []),
  EndPoint('privacy_push', 'POST', '/v1/set_agreement', [const MapEntry('field', 'agree'), const MapEntry('field', 'platform'), const MapEntry('field', 'uid')], false, false, []),
  EndPoint('privacy_push', 'POST', '/v1/get_agreement', [const MapEntry('field', 'platform')], false, false, []),
  EndPoint('privacy_push', 'POST', '/v1/get_agreement', [const MapEntry('field', 'platform'), const MapEntry('field', 'uid')], false, false, []),
  EndPoint('privacy_push', 'POST', '/v1/set_agreement', [const MapEntry('field', 'agree'), const MapEntry('field', 'platform')], false, false, []),
  EndPoint('privacy', 'GET', '/userpvcversion', [const MapEntry('query', 'uid')], false, false, []),
  EndPoint('privacy', 'GET', '/useragreepvc', [const MapEntry('query', 'uid')], false, false, []),
  EndPoint('privacy', 'GET', '/pvcversion', [], false, false, []),
  EndPoint('privacy_hw', 'GET', '/v1/get_user_agree', [const MapEntry('query', 'uid')], false, false, []),
  EndPoint('privacy_hw', 'POST', '/v1/set_user_agree', [const MapEntry('field', 'uid'), const MapEntry('field', 'status')], false, false, []),
];

final Map<String, List<EndPoint>> kEndpointsByModule = (() {
  final m = <String, List<EndPoint>>{};
  for (final ep in kEndpoints) {
    (m[ep.module] ??= []).add(ep);
  }
  return m;
})();
