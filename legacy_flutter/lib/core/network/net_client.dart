import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../constants/endpoints.dart';
import '../constants/hosts.dart';
import '../crypto/signer.dart';
import '../device/device_identity.dart';
import 'general_params.dart';
import 'ih_response.dart';

/// IHumanNetClient 还原 —— 逐条对应 u6.k + c7.i(IHumanDefaultSignRuleInterceptor)
/// + h5.a 头部/参数拦截器 + z6.a 端点签名配置。
///
/// 真实流水线:
///   h5.a (方法分流: GET -> appid/deviceid/timestamp 并入 query; POST FormBody -> 并入表单;
///         Multipart -> 通用参数作为 part 附加)
///   c7.i (签名集合 = (若 general_params_sign) 通用参数 + 全部 query/form 参数 - unsigned_keys;
///         query/form 覆盖同名通用参数; sign 最后追加)
///   c7.l (User-Agent 强制 o.a()) / c7.m (重试) / c7.h (DNS 重试)
///
/// 性能: 单 Dio 实例(连接复用)、validateStatus 全放行(错误码走 IHResponse 而非异常、
/// 避免 UI 层高频 try/catch)。
class IHNetClient {
  IHNetClient({
    required this.gp,
    this.env = Env.production,
    this.deviceInfo,
    String? appKey,
    this.appVersion = AppConstants.appVersion,
  }) : appKey = appKey ?? AppConstants.appKeyProduction {
    dio = Dio(BaseOptions(
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 30),
      sendTimeout: const Duration(seconds: 30),
      responseType: ResponseType.json,
      // 非 2xx 也不抛异常 —— 统一进 IHResponse 处理（错误码/HTTP 码均可达 UI）
      validateStatus: (_) => true,
      headers: {'Connection': 'keep-alive'},
    ));
    dio.interceptors.add(InterceptorsWrapper(
      onRequest: (options, handler) {
        // c7.l: User-Agent 强制设置 (o.a())
        options.headers['User-Agent'] = _userAgent();
        handler.next(options);
      },
    ));
    // 开发期请求日志（release 构建 flutter 移除 assert 后不输出）
    assert(() {
      dio.interceptors.add(LogInterceptor(
          request: true, requestBody: false, responseBody: false));
      return true;
    }());
  }

  final GeneralParams gp;
  final Env env;
  final DeviceInfo? deviceInfo;
  final String appKey;
  final String appVersion;
  late final Dio dio;
  String? _cachedUa;

  /// o.a(): User-Agent 构造（缓存 —— UA 在会话期不变，避免每请求重建字符串的 GC 压力）。
  String _userAgent() {
    return _cachedUa ??= () {
      final d = deviceInfo;
      return UserAgent.build(
        appVersion: AppConstants.appVersion,
        sdkVersion: gp.sdkVersion,
        appid: gp.appId,
        brand: d?.brand ?? 'android',
        model: d?.model ?? 'android-tv',
        osRelease: d?.osRelease ?? '12',
        deviceType: d?.deviceType ?? 'phone',
        buildDisplay: d?.buildDisplay ?? '',
        langRegion: d?.langRegion ?? 'zh-CN',
      );
    }();
  }

  String baseUrl(String module) => hostFor(module, env);

  EndPoint? findEndpoint(String module, String path) {
    for (final ep in (kEndpointsByModule[module] ?? const <EndPoint>[])) {
      final p = path.replaceFirst(RegExp(r'^/+'), '');
      if (ep.path == path || ep.path == p || ep.path == '/$p') return ep;
    }
    return null;
  }

  /// Retrofit 风格请求（等价 c7.i 处理后的接口调用）。
  Future<IHResponse> call(
    String module,
    String path, {
    Map<String, String>? query,
    Map<String, String>? form,
    Map<String, String>? headers,
  }) async {
    final ep = findEndpoint(module, path);
    if (ep == null) {
      throw ArgumentError('unknown endpoint: $module $path');
    }
    var base = baseUrl(module);
    if (!base.endsWith('/')) base += '/';
    final url = base + ep.path.replaceFirst(RegExp(r'^/+'), '');

    Response<dynamic> resp;
    if (ep.isGet) {
      // h5.a GET 分支: common3 并入 query（已存在的不覆盖）
      final merged = <String, String>{...?query};
      gp.common3().forEach((k, v) => merged.putIfAbsent(k, () => v));
      // c7.i GET 分支: 签名集合 = (若 general_params_sign) 通用参数 + query(排除 unsigned)
      final signMap = <String, String>{};
      if (ep.generalParamsSign) {
        signMap.addAll(gp.generalParams());
      }
      merged.forEach((k, v) {
        if (!ep.unsignedKeys.contains(k)) signMap[k] = v;
      });
      final sign = Signer.signNormal(signMap, key: appKey);
      if (!ep.removeGeneral) {
        gp.generalParams().forEach((k, v) => merged.putIfAbsent(k, () => v));
      }
      merged['sign'] = sign;
      resp = await dio.get<dynamic>(url,
          queryParameters: merged, options: Options(headers: headers));
    } else {
      // h5.a POST(FormBody) 分支: common3 并入表单字段
      final body = <String, String>{...?form};
      gp.common3().forEach((k, v) => body.putIfAbsent(k, () => v));
      final signMap = <String, String>{};
      if (ep.generalParamsSign) {
        signMap.addAll(gp.generalParams());
      }
      body.forEach((k, v) {
        if (!ep.unsignedKeys.contains(k)) signMap[k] = v;
      });
      final sign = Signer.signNormal(signMap, key: appKey);
      if (!ep.removeGeneral) {
        gp.generalParams().forEach((k, v) => body.putIfAbsent(k, () => v));
      }
      body['sign'] = sign;
      resp = await dio.post<dynamic>(url,
          data: body,
          options: Options(
              headers: headers,
              contentType: Headers.formUrlEncodedContentType));
    }
    return _toResponse(resp);
  }

  /// 语义别名：call 本身已返回解析后的 IHResponse。
  Future<IHResponse> callJson(
    String module,
    String path, {
    Map<String, String>? query,
    Map<String, String>? form,
    Map<String, String>? headers,
  }) =>
      call(module, path, query: query, form: form, headers: headers);

  /// 裸 GET（query 已含手工签名的完整参数，等价 operation 模块的自定义 client 路径）。
  Future<IHResponse> callRawGet(String url, Map<String, String> query,
      {Map<String, String>? headers}) async {
    final resp = await dio.get<dynamic>(url,
        queryParameters: query, options: Options(headers: headers));
    return _toResponse(resp);
  }

  /// 裸 POST（表单，供手动签名模块复用共享连接池）。
  Future<IHResponse> callRawPost(String url, Map<String, String> form,
      {Map<String, String>? headers}) async {
    final resp = await dio.post<dynamic>(url,
        data: form,
        options: Options(
            headers: headers,
            contentType: Headers.formUrlEncodedContentType));
    return _toResponse(resp);
  }

  IHResponse _toResponse(Response<dynamic> resp) {
    final data = resp.data;
    final json = data is Map<String, dynamic> ? data : null;
    if (json == null && (data is String || data is List)) {
      // b0<String>/b0<List> 端点（get_mall_sku、batchupload 等返回裸内容）
      final ok = (resp.statusCode ?? 0) == 200;
      return IHResponse(ok ? 0 : -(resp.statusCode ?? 0), ok ? 'success' : 'http error', data, data);
    }
    return IHResponse.from(json, httpStatus: resp.statusCode ?? 0);
  }

  /// DSL 风格 GET（y6.d + u6.k$h.a: 普通模式签名直接编入 URL）。
  Future<IHResponse> fetchGet(String url,
      {Map<String, String>? signParams,
      Map<String, String>? unSignParams,
      Map<String, String>? headers}) async {
    // clone: buildSignedUrl 的 special 模式会 remove sessionId/sdkversion
    final safeGeneral = unSignParams != null ? Map.of(unSignParams) : <String, String>{};
    final full = Signer.buildSignedUrl(
        url, signParams, safeGeneral, special: true, key: appKey);
    final resp = await dio.get<dynamic>(full, options: Options(headers: headers));
    return _toResponse(resp);
  }

  /// DSL 风格 POST（y6.e IHTextRequest: 特殊签名 sha256(md5(params)), 无密钥, sign 在表单里）。
  Future<IHResponse> fetchPost(String url,
      {Map<String, String>? signParams,
      Map<String, String>? unSignParams,
      String? seq,
      Map<String, String>? headers}) async {
    final body = <String, String>{...(signParams ?? {})};
    if (seq != null) body['_seq'] = seq;
    body['sign'] = Signer.signSpecial(body);
    body.addAll(unSignParams ?? {});
    final resp = await dio.post<dynamic>(url,
        data: body,
        options: Options(
            headers: headers,
            contentType: Headers.formUrlEncodedContentType));
    return _toResponse(resp);
  }

  /// 通用 multipart 上传（语音/文件），等价 w3/c 与 xb/a 路径。
  /// 拦截器语义还原: c7.i/h5.a 对 Multipart 附加通用参数为 part（不参与签名）。
  Future<IHResponse> uploadMultipart(
      String module, String path, Map<String, String> fields, String fileField,
      {String? fileName, List<int>? fileBytes, String? filePath}) async {
    var base = baseUrl(module);
    if (!base.endsWith('/')) base += '/';
    final url = base + path.replaceFirst(RegExp(r'^/+'), '');
    final fd = FormData();
    // c7.i/h5.a Multipart 分支: 通用参数作为 part 附加（等价原拦截器行为）
    gp.generalParams().forEach((k, v) {
      fields.putIfAbsent(k, () => v);
    });
    fields.forEach((k, v) {
      fd.fields.add(MapEntry(k, v));
    });
    if (fileBytes != null) {
      fd.files.add(MapEntry(fileField,
          MultipartFile.fromBytes(fileBytes, filename: fileName ?? 'file.zip')));
    } else if (filePath != null) {
      fd.files.add(MapEntry(fileField, await MultipartFile.fromFile(filePath)));
    }
    final resp = await dio.post<dynamic>(url, data: fd);
    return _toResponse(resp);
  }
}
