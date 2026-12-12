import 'dart:convert';
import 'dart:typed_data';

import 'package:crypto/crypto.dart';

/// 摘要/编码工具 —— 对应 x6.a 的 i/e/d/g 与 u0 的 a/b。
class DigestUtils {
  DigestUtils._();

  /// x6.a.i: md5 -> 小写 hex
  static String md5Hex(String s) => md5.convert(utf8.encode(s)).toString();

  /// x6.a.e: sha256 -> 小写 hex
  static String sha256Hex(String s) =>
      sha256.convert(utf8.encode(s)).toString();

  /// x6.a.d/g: sha256 -> base64 字符串
  static String sha256Base64(String s) =>
      base64.encode(sha256.convert(utf8.encode(s)).bytes);

  static Uint8List sha256Bytes(List<int> data) =>
      Uint8List.fromList(sha256.convert(data).bytes);
}

/// Java URLEncoder.encode 的 Dart 等价实现（u0.b = encode(s).replace("*", "%2A")）。
///
/// Java 规则: [a-zA-Z0-9.-*_] 保留, 空格 -> '+', 其余按 UTF-8 百分号编码(小写hex), '*' 额外替换为 %2A。
String javaUrlEncode(String s) {
  const safe = 'abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789.-_*';
  final safeSet = safe.split('').toSet();
  final sb = StringBuffer();
  for (final byte in utf8.encode(s)) {
    final ch = String.fromCharCode(byte);
    if (safeSet.contains(ch)) {
      sb.write(ch);
    } else if (byte == 0x20) {
      sb.write('+');
    } else {
      sb.write('%${byte.toRadixString(16).padLeft(2, '0')}');
    }
  }
  return sb.toString().replaceAll('*', '%2A');
}

/// u0.a: Java URLDecoder.decode 等价（+ -> 空格）。
String javaUrlDecode(String s) =>
    Uri.decodeComponent(s.replaceAll('+', ' '));
