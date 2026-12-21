//! 摘要 / 编码 / AES / RSA —— 逐行对应 Dart 版 lib/core/crypto/*。
//! 所有输出与 Dart 协议回归测试 (legacy_flutter/test/protocol_test.dart) 一致。

use aes::cipher::{BlockDecrypt, BlockEncrypt, KeyInit};
use aes::Aes256;
use base64::engine::general_purpose::STANDARD as B64;
use base64::Engine as _;
use md5::Digest as _;
use rsa::pkcs8::DecodePublicKey;
use rsa::{Pkcs1v15Encrypt, RsaPublicKey};

/// x6.a.i: md5 -> 小写 hex
pub fn md5_hex(s: &str) -> String {
    let digest = md5::Md5::digest(s.as_bytes());
    hex_lower(&digest)
}

/// x6.a.e: sha256 -> 小写 hex
pub fn sha256_hex(s: &str) -> String {
    use sha2::Digest;
    let digest = sha2::Sha256::digest(s.as_bytes());
    hex_lower(&digest)
}

/// x6.a.d/g: sha256 -> base64
pub fn sha256_base64(s: &str) -> String {
    use sha2::Digest;
    let digest = sha2::Sha256::digest(s.as_bytes());
    B64.encode(digest.as_slice())
}

pub fn sha256_bytes(data: &[u8]) -> Vec<u8> {
    use sha2::Digest;
    sha2::Sha256::digest(data).to_vec()
}

fn hex_lower(bytes: &[u8]) -> String {
    const HEX: &[u8; 16] = b"0123456789abcdef";
    let mut out = String::with_capacity(bytes.len() * 2);
    for &b in bytes {
        out.push(HEX[(b >> 4) as usize] as char);
        out.push(HEX[(b & 0x0f) as usize] as char);
    }
    out
}

/// Java URLEncoder.encode 等价 (u0.b = encode(s).replace("*", "%2A"))。
/// 保留 [a-zA-Z0-9.-*_]，空格 -> '+'，其余按 UTF-8 百分号编码(小写 hex)，'*' 额外替换为 %2A。
pub fn java_url_encode(s: &str) -> String {
    let mut out = String::with_capacity(s.len());
    for &byte in s.as_bytes() {
        let is_safe = byte.is_ascii_alphanumeric()
            || byte == b'.'
            || byte == b'-'
            || byte == b'_'
            || byte == b'*';
        if is_safe {
            out.push(byte as char);
        } else if byte == b' ' {
            out.push('+');
        } else {
            out.push('%');
            out.push(HEX[(byte >> 4) as usize] as char);
            out.push(HEX[(byte & 0x0f) as usize] as char);
        }
    }
    out.replace('*', "%2A")
}

const HEX: &[u8; 16] = b"0123456789abcdef";

/// u0.a: Java URLDecoder.decode 等价（+ -> 空格，尽量无损）。
pub fn java_url_decode(s: &str) -> String {
    let s = s.replace('+', " ");
    let bytes = s.as_bytes();
    let mut out = Vec::with_capacity(bytes.len());
    let mut i = 0;
    while i < bytes.len() {
        if bytes[i] == b'%' && i + 2 < bytes.len() {
            if let (Some(h), Some(l)) = (hex_val(bytes[i + 1]), hex_val(bytes[i + 2])) {
                out.push((h << 4) | l);
                i += 3;
                continue;
            }
        }
        out.push(bytes[i]);
        i += 1;
    }
    String::from_utf8_lossy(&out).into_owned()
}

fn hex_val(b: u8) -> Option<u8> {
    match b {
        b'0'..=b'9' => Some(b - b'0'),
        b'a'..=b'f' => Some(b - b'a' + 10),
        b'A'..=b'F' => Some(b - b'A' + 10),
        _ => None,
    }
}

/// t.d: appid 循环填充至 32 字节（>=32 时截前 31 —— 与 Java 源一致）。
pub fn derive_key(appid: &str) -> Vec<u8> {
    if appid.is_empty() {
        return Vec::new();
    }
    let bytes = appid.as_bytes();
    if bytes.len() >= 32 {
        return bytes[..31].to_vec();
    }
    let mut key = Vec::with_capacity(32);
    while key.len() < 32 {
        for &b in bytes {
            if key.len() == 32 {
                break;
            }
            key.push(b);
        }
    }
    key
}

fn pkcs7_pad(data: &[u8], block: usize) -> Vec<u8> {
    let pad = block - (data.len() % block);
    let mut out = Vec::with_capacity(data.len() + pad);
    out.extend_from_slice(data);
    out.resize(data.len() + pad, pad as u8);
    out
}

fn pkcs7_unpad(data: &[u8]) -> Result<Vec<u8>, String> {
    let pad = *data.last().ok_or("empty plaintext")? as usize;
    if pad < 1 || pad > 16 || pad > data.len() {
        return Err("bad padding".into());
    }
    Ok(data[..data.len() - pad].to_vec())
}

/// t.a / a.c: AES-ECB-PKCS7 加密 -> base64。
pub fn aes_ecb_encrypt_base64(plaintext: &str, appid: &str) -> Result<String, String> {
    let key = derive_key(appid);
    let cipher = Aes256::new_from_slice(&key).map_err(|e| e.to_string())?;
    let padded = pkcs7_pad(plaintext.as_bytes(), 16);
    let mut out = vec![0u8; padded.len()];
    for (chunk_in, chunk_out) in padded.chunks_exact(16).zip(out.chunks_exact_mut(16)) {
        let mut block = [0u8; 16];
        block.copy_from_slice(chunk_in);
        cipher.encrypt_block((&mut block).into());
        chunk_out.copy_from_slice(&block);
    }
    Ok(B64.encode(out))
}

/// a.b: base64 -> AES-ECB 解密。
pub fn aes_ecb_decrypt_base64(b64: &str, appid: &str) -> Result<String, String> {
    let key = derive_key(appid);
    let cipher = Aes256::new_from_slice(&key).map_err(|e| e.to_string())?;
    let data = B64.decode(b64).map_err(|e| e.to_string())?;
    if data.len() % 16 != 0 {
        return Err("invalid cipher length".into());
    }
    let mut out = vec![0u8; data.len()];
    for (chunk_in, chunk_out) in data.chunks_exact(16).zip(out.chunks_exact_mut(16)) {
        let mut block = [0u8; 16];
        block.copy_from_slice(chunk_in);
        cipher.decrypt_block((&mut block).into());
        chunk_out.copy_from_slice(&block);
    }
    let plain = pkcs7_unpad(&out)?;
    String::from_utf8(plain).map_err(|e| e.to_string())
}

/// a.d/e: 大写 HEX 输出变体。
pub fn aes_ecb_encrypt_hex(plaintext: &str, appid: &str) -> Result<String, String> {
    let key = derive_key(appid);
    let cipher = Aes256::new_from_slice(&key).map_err(|e| e.to_string())?;
    let padded = pkcs7_pad(plaintext.as_bytes(), 16);
    let mut out = Vec::with_capacity(padded.len() * 2);
    for chunk in padded.chunks_exact(16) {
        let mut block = [0u8; 16];
        block.copy_from_slice(chunk);
        cipher.encrypt_block((&mut block).into());
        for b in block {
            out.push(HEX_UPPER[(b >> 4) as usize] as char);
            out.push(HEX_UPPER[(b & 0x0f) as usize] as char);
        }
    }
    Ok(String::from_utf8(out).unwrap())
}

const HEX_UPPER: &[u8; 16] = b"0123456789ABCDEF";

/// 解析 '-----BEGIN PUBLIC KEY-----BASE64-----END PUBLIC KEY-----' (SPKI, 支持无换行紧凑格式)。
pub fn parse_public_key_pem(pem: &str) -> Result<RsaPublicKey, String> {
    let body = pem
        .replace("-----BEGIN PUBLIC KEY-----", "")
        .replace("-----END PUBLIC KEY-----", "")
        .split_whitespace()
        .collect::<String>();
    let der = B64.decode(body.as_bytes()).map_err(|e| e.to_string())?;
    RsaPublicKey::from_public_key_der(&der).map_err(|e| e.to_string())
}

/// t.b: base64( RSA/ECB/PKCS1(utf8(plaintext)) )。
pub fn rsa_encrypt_base64(plaintext: &str, public_key_pem: &str) -> Result<String, String> {
    let key = parse_public_key_pem(public_key_pem)?;
    let mut rng = rand::rngs::OsRng;
    let enc = key
        .encrypt(&mut rng, Pkcs1v15Encrypt, plaintext.as_bytes())
        .map_err(|e| e.to_string())?;
    Ok(B64.encode(enc))
}

#[cfg(test)]
mod tests {
    use super::*;
    use rsa::traits::PublicKeyParts;

    #[test]
    fn digest_primitives() {
        assert_eq!(md5_hex("abc"), "900150983cd24fb0d6963f7d28e17f72");
        assert_eq!(
            sha256_hex("abc"),
            "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"
        );
        assert_eq!(
            sha256_base64("abc"),
            "ungWv48Bz+pBQUDeXa4iI7ADYaOWF3qctBD/YfIAFa0="
        );
    }

    #[test]
    fn java_url_encode_rules() {
        assert_eq!(java_url_encode("a b"), "a+b");
        assert_eq!(java_url_encode("a*b"), "a%2Ab");
        assert_eq!(java_url_encode("a=b"), "a%3db");
        assert_eq!(java_url_encode("a/b"), "a%2fb");
        assert_eq!(java_url_encode("ok"), "ok");
        assert_eq!(java_url_decode("a+b%3d"), "a b=");
    }

    #[test]
    fn aes_roundtrip() {
        let key = derive_key("1");
        assert_eq!(key.len(), 32);
        assert!(key.iter().all(|&b| b == b'1'));
        let enc = aes_ecb_encrypt_base64("13800138000", "1").unwrap();
        assert_eq!(aes_ecb_decrypt_base64(&enc, "1").unwrap(), "13800138000");
    }

    #[test]
    fn rsa_public_key_1024bit() {
        let pem = crate::constants::PUBLIC_KEY_PRODUCTION;
        let key = parse_public_key_pem(pem).unwrap();
        assert_eq!(key.n().bits(), 1024);
        let enc = rsa_encrypt_base64("test1234", pem).unwrap();
        assert_eq!(B64.decode(enc).unwrap().len(), 128);
    }
}
