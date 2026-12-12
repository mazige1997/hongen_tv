// AUTO-GENERATED from *HostAdapter.java (dev/staging/productionHost 三方法)。
// 生产缺省 baseUrl = https://api.ihuman.com (u6.k$j)；None = 代码未显式返回(走默认/下发)。

enum Env { dev, staging, production }

const Map<String, List<String?>> kModuleHosts = {
  'account': ['https://api.ihuman.com/', 'https://passport.ihumand.com/', 'https://passport-dev.dev.ihuman.com/'],
  'account_foreign': ['https://fapi.ihuman.com/', 'https://fapistg.ihumand.com/', 'https://fapi-dev.dev.ihuman.com/'],
  'account_sim': ['https://api.ihuman.com/', 'https://passport.ihumand.com/', 'https://passport-dev.dev.ihuman.com/'],
  'wx': ['https://api.ihuman.com/', 'https://passport.ihumand.com/', 'https://10.3.246.58/'],
  'short_url': ['https://t.ihuman.com/', 'https://t.ihumand.com/', 'https://t.ihumand.com/'],
  'abtest': ['https://abtest.ihuman.com/', 'https://abtest.ihumand.com/', 'https://abtest.ihumand.com/'],
  'operation': ['https://appadapi.ihuman.com/', 'https://appadapi.ihumand.com/', null],
  'upload': ['https://avatar.ihuman.com/', 'https://avatarapi.ihumand.com/', 'https://10.3.246.56:8084/'],
  'check_deviceid': ['https://adapi.ihuman.com/', 'https://staging-adapi.ihumand.com/', 'https://staging-adapi.ihumand.com/'],
  'report': ['https://ad.ihuman.com/', 'https://staging-adapi.ihumand.com/', 'http://10.3.246.59:8099/'],
  'oaid': ['https://adapi.ihuman.com/', 'https://staging-adapi.ihumand.com/', 'https://staging-adapi.ihumand.com/'],
  'cos': ['https://cos.ihuman.com/', 'https://staging-api.ihumand.com/', 'http://dev-api.ihuman.com/'],
  'avatar_cos': ['https://avatars.ihuman.com/', 'https://api-test.dev.ihuman.com/', 'https://api-test.dev.ihuman.com/'],
  'data_sync': [null, null, null],
  'feedback': ['https://fbservice.ihuman.com/', 'https://staging-api.ihumand.com/', 'https://staging-api.ihumand.com/'],
  'speech_upload': ['https://vp.ihuman.com/v1/', 'https://voiceupload.ihumand.com/v1/', 'https://10.3.246.56:8084/file/v1/'],
  'app_info': ['https://appadrcmd.ihuman.com/', 'https://appadrcmd.ihumand.com/', 'https://10.3.246.56:8090/'],
  'region': ['https://region.ihuman.com/', 'https://api-test.dev.ihuman.com/ip_analysis/', 'https://api-test.dev.ihuman.com/ip_analysis/'],
  'event': ['https://appadapi.ihuman.com/', 'https://appadapi.ihumand.com/', 'https://appadapi.ihumand.com/'],
  'prepublish_switch': ['https://appadapi.ihuman.com/', 'https://appadapi.ihumand.com/', null],
  'recommend': ['https://appadrcmd.ihuman.com/', 'https://appadrcmd.ihumand.com/', 'https://10.3.246.56:8090/'],
  'ad_launch': ['https://appadapi.ihumand.com/', 'https://appadapi.ihumand.com/', 'https://10.3.246.56:8090/'],
  'ad_client': ['https://ad.ihuman.com/', 'https://ad.ihumand.com/', 'http://10.3.246.59:8099/'],
  'aircraft': ['https://appadapi.ihuman.com/', 'https://appadapi.ihumand.com/', null],
  'multi_aircraft': ['https://appadrcmd.ihuman.com/', 'https://appadrcmd.ihumand.com/', null],
  'benefit': ['https://benefit.ihuman.com/v1/', 'https://benefit.ihumand.com/v1/', 'https://10.3.246.56:9003/v1/'],
  'broadcast': ['https://broadcast.ihuman.com/', 'https://broadcast.ihumand.com/', 'https://broadcast.ihumand.com/'],
  'edu': ['https://mp.ihuman.com/', 'https://pcenter.ihumand.com/', 'https://pcenter.ihumand.com/'],
  'edu_report': ['https://progress.ihuman.com/', 'https://progress.ihumand.com/', 'https://10.3.246.58:8000/'],
  'edu_hw': ['https://huawei.ihuman.com/', 'https://huawei.ihumand.com/', 'https://10.3.246.56:9007/'],
  'mall': ['https://appadapi.ihuman.com/', 'https://appadapi.ihumand.com/', 'http://10.3.246.59:9014/'],
  'privacy': ['https://api.ihuman.com/', 'https://passport.ihumand.com/', 'https://passport-dev.dev.ihuman.com/'],
  'privacy_foreign': ['https://fapi.ihuman.com/', 'https://fapistg.ihumand.com/', 'https://13.58.107.81:443/'],
  'privacy_hw': ['https://huawei.ihuman.com/', 'https://huawei.ihumand.com/', 'https://10.3.246.56:9007/'],
  'privacy_push': ['https://pushapi.ihuman.com/', 'https://pushapi.ihumand.com/', 'https://pushapi.ihumand.com/'],
  'pay': ['https://payapi.ihuman.com/', 'https://pay.ihumand.com/', null],
  'pay_foreign': ['https://fpay.ihuman.com/', 'https://fpaystg.ihumand.com/', null],
  'pay_h5': ['https://ecapi.ihuman.com/', 'https://ecapi.ihumand.com/', null],
  'check_update': ['https://appadapi.ihuman.com/', 'https://config.ihumand.com/', 'https://10.3.246.56:8090/'],
  'batch_log': ['https://logapi.ihuman.com/', 'https://log.ihumand.com/', null],
  'pay_log': ['https://payapi.ihuman.com/v1/', 'https://pay.ihumand.com/v1/', null],
  'black_config': ['https://sdk.ihuman.com/', 'https://sdk.ihumand.com/', null],
  'config': ['https://api.ihuman.com', 'https://api.ihuman.com', 'https://10.3.246.58/'],
  'pay_qr': ['https://payapi.ihuman.com/', 'https://pay.ihumand.com/', null],
};

const String kBaseDefault = 'https://api.ihuman.com';

/// x6.b.a(): 按 SDK 环境选 host；未显式返回的环境走生产/缺省。
String hostFor(String module, Env env) {
  final h = kModuleHosts[module];
  if (h == null || h.isEmpty) return kBaseDefault;
  final chosen = switch (env) {
    Env.production => h[0],
    Env.staging => h.length > 1 ? h[1] : null,
    Env.dev => h.length > 2 ? h[2] : null,
  };
  var host = chosen ?? h[0] ?? kBaseDefault;
  if (!host.endsWith('/')) host += '/';
  return host;
}

/// AccountHostAdapter.productionHost 特例: 海外版(ahaworld)走 passport.ahaworldcn.com。
String accountHost(Env env, {bool isAhaworld = false}) {
  if (env == Env.production && isAhaworld) return 'https://passport.ahaworldcn.com/';
  return hostFor('account', env);
}
