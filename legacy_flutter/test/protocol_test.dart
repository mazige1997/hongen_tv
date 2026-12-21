import 'dart:convert';

import 'package:crypto/crypto.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:hongen_tv/core/crypto/aes_encryptor.dart';
import 'package:hongen_tv/core/crypto/digest_utils.dart';
import 'package:hongen_tv/core/crypto/rsa_encryptor.dart';
import 'package:hongen_tv/core/crypto/signer.dart';
import 'package:hongen_tv/core/device/device_identity.dart';
import 'package:hongen_tv/core/constants/app_constants.dart';

/// 协议正确性回归 —— 与 python 参考实现 (E:/hongen/hongen_py) 对齐。
/// python 侧基准: ihuman/sign.py + account.py 已被真实服务器验证
/// (adapi.ihuman.com deviceid/check 错签名拒108 / 对签名 code=0)。
void main() {
  test('md5/sha256 原语', () {
    expect(DigestUtils.md5Hex('abc'), '900150983cd24fb0d6963f7d28e17f72');
    expect(DigestUtils.sha256Hex('abc'),
        'ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad');
    expect(DigestUtils.sha256Base64('abc'),
        'ungWv48Bz+pBQUDeXa4iI7ADYaOWF3qctBD/YfIAFa0=');
  });

  test('Java URLEncoder 等价 (u0.b)', () {
    expect(javaUrlEncode('a b'), 'a+b');
    expect(javaUrlEncode('a*b'), 'a%2Ab');
    expect(javaUrlEncode('a=b'), 'a%3db');
    expect(javaUrlEncode('a/b'), 'a%2fb');
    expect(javaUrlEncode('ok'), 'ok');
  });

  test('appKey 切片 (x6.a.c): 区间重叠, 总长16', () {
    final k = AppConstants.appKeyProduction;
    final frag = k.substring(2, 6) +
        k.substring(8, 15) +
        k.substring(10, 13) +
        k.substring(25, 27);
    expect(frag.length, 16);
    expect(frag, 'iZxtZVvL8yAvL8az');
  });

  test('签名: 普通模式 == base64(sha256(keyfrag+sorted))', () {
    final sign = Signer.signNormal({'uid': '123', 'appid': '1'});
    final frag = 'iZxtZVvL8yAvL8az';
    final expected =
        base64.encode(sha256.convert(utf8.encode('${frag}appid=1&uid=123')).bytes);
    expect(sign, expected);
  });

  test('签名: 特殊模式 = sha256hex(md5hex(params))', () {
    final s = Signer.signSpecial({'a': '1'});
    final md5hex = DigestUtils.md5Hex('a=1');
    expect(s, DigestUtils.sha256Hex(md5hex));
  });

  test('签名: 空参数返回空 (x6.a.h 语义)', () {
    expect(Signer.signNormal({}), '');
    expect(Signer.signSpecial({}), '');
  });

  test('buildSignedUrl: DSL GET 特殊签名 + ext 移除 sessionId/sdkversion (u6.k\$h.a)', () {
    // y6.e/y6.d 实际传参 p9=true -> special 模式 + ext 移除 sessionId/sdkversion
    final url = Signer.buildSignedUrl('https://api.ihuman.com/v1/x', {'b': '2'},
        {'sessionId': '1', 'sdkversion': '6.7.87', 'c': '3'});
    final expectedSign = DigestUtils.sha256Hex(DigestUtils.md5Hex('b=2'));
    // 顺序: ?b=2&sign=<sha256hex(md5hex)> & c=3；sessionId/sdkversion 被移除
    expect(url.startsWith('https://api.ihuman.com/v1/x?b=2&sign=$expectedSign'), isTrue,
        reason: url);
    expect(url.contains('&c=3'), isTrue, reason: url);
    expect(url.contains('sessionId'), isFalse, reason: url);
    expect(url.contains('sdkversion'), isFalse, reason: url);
    expect(url.endsWith('?'), isFalse);
  });

  test('buildSignedUrl: special=false 走普通模式并保留 ext', () {
    final url = Signer.buildSignedUrl('https://api.ihuman.com/v1/x', {'b': '2'},
        {'c': '3'}, special: false);
    // u0.b: sign 写入 URL 前同样按 Java URLEncoder 编码（+ / = 会转义）。
    final expected = javaUrlEncode(base64.encode(
        sha256.convert(utf8.encode('iZxtZVvL8yAvL8azb=2')).bytes));
    expect(url.contains('sign=$expected'), isTrue, reason: url);
    expect(url.contains('c=3'), isTrue, reason: url);
  });

  test('AES-ECB: t.d("1") => "1"*32 且往返一致', () {
    final key = AesEncryptor.deriveKey('1');
    expect(key.length, 32);
    expect(key.every((b) => b == 0x31), isTrue);
    final enc = AesEncryptor.encryptBase64('13800138000');
    expect(AesEncryptor.decryptBase64(enc), '13800138000');
  });

  test('RSA: 生产公钥解析(1024bit) + 加密输出128字节', () {
    final key = RsaEncryptor.parsePublicKeyPem(AppConstants.publicKeyProduction);
    expect(key.modulus!.bitLength, 1024);
    final enc =
        RsaEncryptor.encryptBase64('test1234', AppConstants.publicKeyProduction);
    final raw = base64.decode(enc);
    expect(raw.length, 128);
  });

  test('deviceid: 36位 + 校验位 (a0.g: sum%256 XOR 0xFF)', () {
    final id = DeviceIdentity.generate();
    expect(id.length, 36);
    final core = id.substring(0, 34).codeUnits;
    var sum = 0;
    for (final c in core) {
      sum += c;
    }
    final check = ((sum % 256) ^ 0xFF).toRadixString(16).padLeft(2, '0');
    expect(id.substring(34), check);
  });
}
