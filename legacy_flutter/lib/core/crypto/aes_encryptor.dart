import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/block/modes/ecb.dart';
import 'package:pointycastle/export.dart';

/// AES/ECB/PKCS5Padding 加密 —— 对应 com/ihuman/sdk/lib/utils/a.java (c/b) 与 t.java。
///
/// 登录字段 safe/safemobile = t.a(手机号) = AES-ECB 加密 -> base64。
/// 密钥 = t.d(appid): appid("1") 不足 32 字节时循环填充至 32 字节（AES-256）。
///   t.d("1") => "1" * 32
class AesEncryptor {
  AesEncryptor._();

  /// t.d: appid 循环填充至 32 字节（≥32 时截取前 31 —— 与 Java 源一致）。
  static Uint8List deriveKey(String appid) {
    if (appid.isEmpty) return Uint8List(0);
    if (appid.length >= 32) {
      return Uint8List.fromList(utf8.encode(appid.substring(0, 31)));
    }
    final times = (32 - appid.length) ~/ appid.length;
    final rest = (32 - appid.length) % appid.length;
    final sb = StringBuffer(appid);
    for (var i = 0; i < times; i++) {
      sb.write(appid);
    }
    if (rest > 0) sb.write(appid.substring(0, rest));
    return Uint8List.fromList(utf8.encode(sb.toString()));
  }

  /// t.a / a.c: AES-ECB-PKCS7 加密 -> base64。
  static String encryptBase64(String plaintext, {String appid = '1'}) {
    final key = deriveKey(appid);
    final data = _pkcs7Pad(Uint8List.fromList(utf8.encode(plaintext)), 16);
    final cipher = ECBBlockCipher(AESEngine())
      ..init(true, KeyParameter(key));
    final out = Uint8List(data.length);
    var off = 0;
    for (var i = 0; i < data.length; i += 16) {
      off += cipher.processBlock(data, i, out, off);
    }
    return base64.encode(out);
  }

  /// a.b: base64 -> AES-ECB 解密。
  static String decryptBase64(String b64, {String appid = '1'}) {
    final key = deriveKey(appid);
    final data = base64.decode(b64);
    final cipher = ECBBlockCipher(AESEngine())
      ..init(false, KeyParameter(key));
    final out = Uint8List(data.length);
    var off = 0;
    for (var i = 0; i < data.length; i += 16) {
      off += cipher.processBlock(data, i, out, off);
    }
    return utf8.decode(_pkcs7Unpad(out));
  }

  static Uint8List _pkcs7Pad(Uint8List data, int blockSize) {
    final padLen = blockSize - (data.length % blockSize);
    final out = Uint8List(data.length + padLen);
    out.setAll(0, data);
    for (var i = data.length; i < out.length; i++) {
      out[i] = padLen;
    }
    return out;
  }

  static Uint8List _pkcs7Unpad(Uint8List data) {
    final pad = data[data.length - 1];
    if (pad < 1 || pad > 16) throw const FormatException('bad padding');
    return Uint8List.sublistView(data, 0, data.length - pad);
  }
}

/// 大写 HEX 输出变体 (a.d/e) —— 部分旧接口使用。
String aesEcbEncryptHex(String plaintext, {String appid = '1'}) {
  final key = AesEncryptor.deriveKey(appid);
  final text = utf8.encode(plaintext);
  final padLen = 16 - (text.length % 16);
  final data = Uint8List(text.length + padLen);
  data.setAll(0, text);
  for (var i = text.length; i < data.length; i++) {
    data[i] = padLen;
  }
  final cipher = ECBBlockCipher(AESEngine())..init(true, KeyParameter(key));
  final out = Uint8List(data.length);
  var off = 0;
  for (var i = 0; i < data.length; i += 16) {
    off += cipher.processBlock(data, i, out, off);
  }
  return out.map((b) => b.toRadixString(16).padLeft(2, '0').toUpperCase()).join();
}
