import '../core/constants/app_constants.dart';
import '../core/network/ih_response.dart';
import '../core/network/net_client.dart';
import '../core/crypto/signer.dart';

/// 语音评测上传 —— 对应 w3/a.java + w3/c.java d(File)。
///
/// 评测链路: SpeechUtility.createUtility(context, "appid=5f9a77d2")
///   → SpeechEvaluator(参数见 h3/e.java L530-710)
///   → 结果打包 zip → 本接口上传。
///
/// 上传 multipart 字段（w3/c.d 精确还原）:
///   sign      = x6.a.h(false, {appid,deviceid,timestamp}, appKey)  普通模式
///   appid     = "1"
///   deviceid  = deviceid
///   filetype  = "zip"
///   timestamp = 秒级
///   file      = (文件名去扩展名, 数据)
///   Host: vp.ihuman.com/v1/ (IHSpeechUploadHostAdapter productionHost)
class SpeechUploadService {
  SpeechUploadService(this._client);

  final IHNetClient _client;

  /// 讯飞评测 appid。
  static const String iflytekAppId = AppConstants.iflytekAppId;

  Future<IHResponse> uploadAudioZip(String fileName, List<int> bytes) {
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
      'filetype': 'zip',
      'timestamp': tree['timestamp']!,
    };
    final nameNoExt = fileName.contains('.')
        ? fileName.substring(0, fileName.lastIndexOf('.'))
        : fileName;
    return _client.uploadMultipart('speech_upload', 'upload', fields, 'file',
        fileName: nameNoExt, fileBytes: bytes);
  }
}

/// 评测参数表（h3/e.java 传给 SpeechEvaluator 的集合，供 UI/引擎桥接使用）。
class SpeechEvalParams {
  SpeechEvalParams._();

  static const Map<String, String> common = {
    'TEXT_ENCODING': 'utf-8',
    'AUDIO_FORMAT': 'wav',
    'RESULT_TYPE': 'json',
  };

  static Map<String, String> localEval({required String language, required String category,
      required bool vadEnable, required int vadBos, required int vadEos}) {
    return {
      ...common,
      'ENGINE_TYPE': 'local',
      'LANGUAGE': language,
      'ISE_CATEGORY': category,
      'VAD_ENABLE': vadEnable ? '1' : '0',
      'VAD_BOS': '$vadBos',
      'VAD_EOS': '$vadEos',
    };
  }

  static Map<String, String> cloudEval({required String language, required String category}) {
    return {
      ...common,
      'ENGINE_TYPE': 'cloud',
      'LANGUAGE': language,
      'ISE_CATEGORY': category,
    };
  }
}
