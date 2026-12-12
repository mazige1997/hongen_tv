import 'dart:convert' show base64Encode, Utf8Codec;

import 'package:crypto/crypto.dart';
import 'digest_utils.dart';

/// 参数签名算法还原 —— 逐行对应 x6.a / c7.i / u6.k$h。
///
/// 两种模式 (x6.a.h(special, params, key)):
///  1. 普通模式 (special=false): sign = base64( sha256( key片段 + sorted_params ) )
///     key片段 = key[2:6] + key[8:15] + key[10:13] + key[25:27]  (区间重叠, 总长16)
///     key     = appKey "XEiZxtAXZVvL8yAiPVGe1jPYcazuhxx7" (生产)
///  2. 特殊模式 (special=true):  sign = sha256hex( md5hex( sorted_params ) )  无密钥
///
/// sorted_params: 按 key 字典序(Java TreeMap) 拼 "k1=v1&k2=v2", 空值输出 "k=",
/// 拼接使用原始值(不编码)。dart `sort()` 与 Java TreeMap 均为字典序(UTF-16 code unit)。
class Signer {
  Signer._();

  static const String appKeyProduction = 'XEiZxtAXZVvL8yAiPVGe1jPYcazuhxx7';
  static const String appKeyStaging = 'qwertyusdfghjklzxcvbnm1234567890';

  /// 普通模式签名 (x6.a.c) —— Retrofit 接口 GET/POST (c7.i 拦截器)。
  static String signNormal(Map<String, String> params,
      {String key = appKeyProduction}) {
    if (params.isEmpty) return '';
    final body = _keyFragment(key) + sortedParamString(params);
    final digest = sha256.convert(_utf8(body));
    return base64Encode(digest.bytes);
  }

  /// 特殊模式签名 (x6.a.b) —— IHTextRequest(y6.e) DSL POST 请求体。
  static String signSpecial(Map<String, String> params) {
    if (params.isEmpty) return '';
    final s = sortedParamString(params);
    final md5hex = md5.convert(_utf8(s)).toString();
    return sha256.convert(_utf8(md5hex)).toString();
  }

  /// x6.a.h 总入口。
  static String getSign(Map<String, String> params,
      {bool special = false, String key = appKeyProduction}) {
    if (params.isEmpty) return '';
    return special ? signSpecial(params) : signNormal(params, key: key);
  }

  /// u6.k$h.a: DSL GET 请求 URL 构造（IHTextRequest y6.e/y6.d GET 路径）。
  ///
  /// 第 4 参数 p9（jadx 渲染为 null 比较，实为布尔）语义——已对照反编译确证:
  ///   special=true（y6.e/y6.d 实际传参）:
  ///     * sign = sha256hex(md5hex(排序参数)) —— 特殊模式（无密钥, x6.a.b）
  ///     * ext(general) 参数移除 sessionId / sdkversion
  ///   special=false:
  ///     * sign = 普通模式（appKey 切片）
  ///     * ext 补充 sessionId/app_channel/platform/brand/sdkversion
  /// 顺序: url? -> query(排序+编码值) -> "&sign="+编码(签名) -> "&"+ext(编码值) -> 去尾'?'。
  static String buildSignedUrl(String url, Map<String, String>? query,
      Map<String, String>? generalParams,
      {bool special = true, String key = appKeyProduction}) {
    if (!url.endsWith('?')) url += '?';
    if (query != null && query.isNotEmpty) {
      url += sortedParamString(query, urlEncodeValues: true);
      url +=
          '&sign=${DigestUtils.javaUrlEncode(getSign(query, special: special, key: key))}';
    }
    if (generalParams != null) {
      if (special) {
        generalParams..remove('sessionId')..remove('sdkversion');
      }
      final ext = sortedParamString(generalParams, urlEncodeValues: true);
      if (ext.isNotEmpty) url += '&$ext';
    }
    if (url.endsWith('?')) url = url.substring(0, url.length - 1);
    return url;
  }

  /// x6.a.j / k7.b.m: 排序参数串。
  static String sortedParamString(Map<String, String> params,
      {bool urlEncodeValues = false}) {
    final keys = params.keys.toList()..sort();
    final parts = <String>[];
    for (final k in keys) {
      var v = params[k] ?? '';
      if (v.isNotEmpty) {
        if (urlEncodeValues) v = DigestUtils.javaUrlEncode(v);
        parts.add('$k=$v');
      } else {
        parts.add('$k=');
      }
    }
    return parts.join('&');
  }

  /// u0.b: URL 编码单个值 (sign 值写入 URL 前编码)。
  static String urlEncodeValue(String s) => DigestUtils.javaUrlEncode(s);

  /// x6.a.c 的密钥切片: key[2:6]+key[8:15]+key[10:13]+key[25:27] (总长16, 区间重叠)。
  static String _keyFragment(String key) =>
      key.substring(2, 6) +
      key.substring(8, 15) +
      key.substring(10, 13) +
      key.substring(25, 27);

  static List<int> _utf8(String s) => _utf8enc.convert(s);
}

const _utf8enc = Utf8Codec();
