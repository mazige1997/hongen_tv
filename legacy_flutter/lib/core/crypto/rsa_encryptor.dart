import 'dart:convert';
import 'dart:typed_data';

import 'package:pointycastle/export.dart';

/// RSA/ECB/PKCS1Padding 加密 —— 对应 com/ihuman/sdk/lib/utils/f1.java (b) + t.java (b)。
///
/// password/newpass/oldpass 字段 = t.b(明文) = base64( RSA-PKCS1( utf8(明文), 配置公钥 ) )。
/// 公钥来自 MyApplication 常量（X.509 SubjectPublicKeyInfo, 生产 1024bit）。
///
/// SPKI 解析为手写 DER 遍历（结构固定，无第三方 ASN.1 依赖）：
///   SEQUENCE { SEQUENCE{OID,NULL}  BITSTRING{ SEQUENCE { INTEGER n, INTEGER e } } }
class RsaEncryptor {
  RsaEncryptor._();

  /// 解析 '-----BEGIN PUBLIC KEY-----BASE64-----END PUBLIC KEY-----'。
  static RSAPublicKey parsePublicKeyPem(String pem) {
    final body = pem
        .replaceAll('-----BEGIN PUBLIC KEY-----', '')
        .replaceAll('-----END PUBLIC KEY-----', '')
        .replaceAll(RegExp(r'\s+'), '');
    final der = base64.decode(body);
    return _parseSpki(Uint8List.fromList(der));
  }

  static RSAPublicKey _parseSpki(Uint8List der) {
    var i = 0;

    int len() {
      final b = der[i++];
      if (b & 0x80 == 0) return b;
      final n = b & 0x7F;
      var v = 0;
      for (var k = 0; k < n; k++) {
        v = (v << 8) | der[i++];
      }
      return v;
    }

    // 外层 SEQUENCE
    if (der[i] != 0x30) throw const FormatException('SPKI: expect SEQUENCE');
    i++;
    len();
    // AlgorithmIdentifier SEQUENCE（整段跳过）
    if (der[i] != 0x30) throw const FormatException('SPKI: expect ALGID');
    i++;
    final algLen = len();
    i += algLen;
    // BIT STRING
    if (der[i] != 0x03) throw const FormatException('SPKI: expect BITSTRING');
    i++;
    len();
    i++; // unused-bits 字节
    // RSAPublicKey SEQUENCE
    if (der[i] != 0x30) throw const FormatException('SPKI: expect RSA SEQ');
    i++;
    len();
    // INTEGER n（可能带前导 0x00 符号字节）
    if (der[i] != 0x02) throw const FormatException('SPKI: expect INTEGER n');
    i++;
    final nLen = len();
    final n = _bytesToBigInt(der.sublist(i, i + nLen));
    i += nLen;
    // INTEGER e
    if (der[i] != 0x02) throw const FormatException('SPKI: expect INTEGER e');
    i++;
    final eLen = len();
    final e = _bytesToBigInt(der.sublist(i, i + eLen));
    return RSAPublicKey(n, e);
  }

  /// t.b: base64( RSA-PKCS1( utf8(plaintext) ) )。
  static String encryptBase64(String plaintext, String publicKeyPem) {
    final key = parsePublicKeyPem(publicKeyPem);
    final cipher = PKCS1Encoding(RSAEngine());
    cipher.init(true, PublicKeyParameter<RSAPublicKey>(key));
    final out = cipher.process(Uint8List.fromList(utf8.encode(plaintext)));
    return base64.encode(out);
  }
}

/// 大端字节 -> BigInt（保留前导字节；DER 正整数可能带 0x00 符号字节，直接解析等价）。
BigInt _bytesToBigInt(List<int> bytes) {
  var hexStr = '';
  for (final b in bytes) {
    hexStr += b.toRadixString(16).padLeft(2, '0');
  }
  return BigInt.parse(hexStr, radix: 16);
}

/// i1.g: SHA256withRSA 验签（服务器下发数据校验）。
bool rsaVerifySha256(
    Uint8List data, Uint8List signature, RSAPublicKey publicKey) {
  final signer = RSASigner(SHA256Digest(), '0609608648016503040201');
  signer.init(false, PublicKeyParameter<RSAPublicKey>(publicKey));
  return signer.verifySignature(data, RSASignature(signature));
}
