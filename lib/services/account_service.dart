import '../core/constants/app_constants.dart';
import '../core/crypto/aes_encryptor.dart';
import '../core/crypto/rsa_encryptor.dart';
import '../core/network/ih_response.dart';
import '../core/network/net_client.dart';

/// 账户业务流 —— 对应 f4/d.java (AccountHostAdapter) + p4/l.java 调用点。
///
/// 字段加密映射（逆向确证）:
///   safe       = t.a(手机号) = AES-ECB-PKCS5(key = appid"1"循环填 32 字节) -> base64
///   safemobile = t.a(手机号) （与 safe 相同）
///   password   = t.b(密码)   = base64( RSA/ECB/PKCS1( utf8(密码), 生产公钥 ) )
///   appid      = "1"; pversion = 1 (s4.a.f23510b)
class AccountService {
  AccountService(this._client);

  final IHNetClient _client;

  String _encMobile(String mobile) => AesEncryptor.encryptBase64(mobile);

  String _encPassword(String password) =>
      RsaEncryptor.encryptBase64(password, AppConstants.publicKeyProduction);

  /// GET /passlogin (f4.d.f) —— unsigned: [agreepvc, safe]
  Future<IHResponse> passwordLogin(String mobile, String password,
      {int agreePvc = 1}) {
    return _client.callJson('account', '/passlogin', query: {
      'safe': _encMobile(mobile),
      'safemobile': _encMobile(mobile),
      'password': _encPassword(password),
      'agreepvc': '$agreePvc',
    });
  }

  /// POST /smslogin (f4.d.p) —— unsigned: [safe]
  Future<IHResponse> smsLogin(String mobile, String smsCode) {
    return _client.callJson('account', '/smslogin', form: {
      'safe': _encMobile(mobile),
      'safemobile': _encMobile(mobile),
      'sms': smsCode,
    });
  }

  /// GET /smsrequest (f4.d.o) —— 验证码请求（type 语义见服务端定义）
  Future<IHResponse> smsRequest(String mobile, {int type = 1}) {
    return _client.callJson('account', '/smsrequest',
        query: {'safe': _encMobile(mobile), 'type': '$type'});
  }

  /// POST /register (f4.d.l) —— unsigned: [agreepvc, pversion, safe]
  Future<IHResponse> register(String mobile, String password, String smsCode,
      {int agreePvc = 1, int pversion = 1}) {
    return _client.callJson('account', '/register', form: {
      'safe': _encMobile(mobile),
      'safemobile': _encMobile(mobile),
      'password': _encPassword(password),
      'sms': smsCode,
      'agreepvc': '$agreePvc',
      'pversion': '$pversion',
    });
  }

  /// POST /simpleregister (f4.d.m) —— unsigned: [agreepvc, safe]
  Future<IHResponse> simpleRegister(String mobile, String smsCode,
      {int agreePvc = 1}) {
    return _client.callJson('account', '/simpleregister', form: {
      'safe': _encMobile(mobile),
      'safemobile': _encMobile(mobile),
      'sms': smsCode,
      'agreepvc': '$agreePvc',
    });
  }

  /// POST /thirdlogin (f4.d.h) —— NDS retry=false; unsigned: [safe,unionid,loginonly,token_code,agreepvc,seq]
  Future<IHResponse> thirdLogin({
    required String channelId,
    required String openid,
    required String accessToken,
    String unionid = '',
    int loginOnly = 1,
    String tokenCode = '',
    int agreePvc = 1,
    String seq = '',
  }) {
    return _client.callJson('account', '/thirdlogin', form: {
      'safe': _encMobile(openid),
      'channelid': channelId,
      'openid': openid,
      'access_token': accessToken,
      'unionid': unionid,
      'loginonly': '$loginOnly',
      'token_code': tokenCode,
      'agreepvc': '$agreePvc',
      'seq': seq,
    });
  }

  /// GET /getaccesstoken (f4.d.c) —— refresh_token 刷新
  Future<IHResponse> refreshAccessToken(String refreshToken, String uid) {
    return _client.callJson('account', '/getaccesstoken',
        query: {'refresh_token': refreshToken, 'uid': uid});
  }

  /// GET /getaccesstokenbyutoken (f4.d.a)
  Future<IHResponse> accessTokenByUtoken(String utoken, int uid) {
    return _client.callJson('account', '/getaccesstokenbyutoken',
        query: {'utoken': utoken, 'uid': '$uid'});
  }

  /// POST /logout (f4.d.b)
  Future<IHResponse> logout(int uid, String utoken) {
    return _client.callJson('account', '/logout',
        form: {'uid': '$uid', 'utoken': utoken});
  }

  /// GET /modifypass (f4.d.d) —— newpass/oldpass 均为 RSA
  Future<IHResponse> modifyPassword(String mobile, int uid, String newPass,
      String oldPass,
      {int pversion = 1}) {
    return _client.callJson('account', '/modifypass', query: {
      'safe': _encMobile(mobile),
      'uid': '$uid',
      'newpass': _encPassword(newPass),
      'oldpass': _encPassword(oldPass),
      'pversion': '$pversion',
    });
  }

  /// GET /setpass (f4.d.g)
  Future<IHResponse> setPassword(String mobile, String newPass, String sms,
      {int pversion = 1}) {
    return _client.callJson('account', '/setpass', query: {
      'safe': _encMobile(mobile),
      'safemobile': _encMobile(mobile),
      'newpass': _encPassword(newPass),
      'sms': sms,
      'pversion': '$pversion',
    });
  }

  /// GET /resetpass (f4.d.j)
  Future<IHResponse> resetPassword(String mobile, String newPass, String sms,
      {int pversion = 1}) {
    return _client.callJson('account', '/resetpass', query: {
      'safe': _encMobile(mobile),
      'safemobile': _encMobile(mobile),
      'newpass': _encPassword(newPass),
      'sms': sms,
      'pversion': '$pversion',
    });
  }

  /// GET /getloginorder (f4.d.e) —— 登录顺序/绑定查询
  Future<IHResponse> getLoginOrder(
      {required String deviceid, required String timestamp}) {
    return _client.callJson('account', '/getloginorder', query: {
      'appid': _client.gp.appId,
      'deviceid': deviceid,
      'timestamp': timestamp,
    });
  }

  /// POST /getthirdchannel (f4.d.i)
  Future<IHResponse> getThirdChannel({
    required String deviceid,
    required String timestamp,
    String? uid,
    String? accessToken,
    String? utoken,
  }) {
    return _client.callJson('account', '/getthirdchannel', form: {
      'appid': _client.gp.appId,
      'deviceid': deviceid,
      'uid': uid ?? '',
      'access_token': accessToken ?? '',
      'utoken': utoken ?? '',
      'timestamp': timestamp,
    });
  }
}
