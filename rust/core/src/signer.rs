//! 参数签名 —— 逐行对应 legacy_flutter/lib/core/crypto/signer.dart (x6.a / c7.i / u6.k$h)。
//!
//! 两种模式:
//!  1. 普通 (special=false): sign = base64( sha256( key片段 + sorted_params ) )
//!     key片段 = key[2:6] + key[8:15] + key[10:13] + key[25:27]  (区间重叠, 总长16)
//!  2. 特殊 (special=true):  sign = sha256hex( md5hex( sorted_params ) )  无密钥
//!
//! sorted_params: 按 key 字典序(Java TreeMap) 拼 "k1=v1&k2=v2", 空值输出 "k=",
//! 拼接使用原始值(不编码)。BTreeMap 的字节序与 Java TreeMap 的 UTF-16 序对 ASCII key 一致。

use std::collections::BTreeMap;

use crate::crypto::{java_url_encode, md5_hex, sha256_base64, sha256_hex};

pub type Params = BTreeMap<String, String>;

/// x6.a.c 的密钥切片: key[2:6]+key[8:15]+key[10:13]+key[25:27] (总长16, 区间重叠)。
pub fn key_fragment(key: &str) -> String {
    let b = key.as_bytes();
    let mut out = Vec::with_capacity(16);
    out.extend_from_slice(&b[2..6]);
    out.extend_from_slice(&b[8..15]);
    out.extend_from_slice(&b[10..13]);
    out.extend_from_slice(&b[25..27]);
    String::from_utf8_lossy(&out).into_owned()
}

/// x6.a.j / k7.b.m: 排序参数串。
pub fn sorted_param_string(params: &Params, url_encode_values: bool) -> String {
    let mut parts = Vec::with_capacity(params.len());
    for (k, v) in params.iter() {
        if v.is_empty() {
            parts.push(format!("{}=", k));
        } else if url_encode_values {
            parts.push(format!("{}={}", k, java_url_encode(v)));
        } else {
            parts.push(format!("{}={}", k, v));
        }
    }
    parts.join("&")
}

/// 普通模式签名 (x6.a.c) —— Retrofit 接口 GET/POST (c7.i 拦截器)。
pub fn sign_normal(params: &Params, key: &str) -> String {
    if params.is_empty() {
        return String::new();
    }
    let body = format!(
        "{}{}",
        key_fragment(key),
        sorted_param_string(params, false)
    );
    sha256_base64(&body)
}

/// 特殊模式签名 (x6.a.b) —— DSL POST 请求体。
pub fn sign_special(params: &Params) -> String {
    if params.is_empty() {
        return String::new();
    }
    let s = sorted_param_string(params, false);
    sha256_hex(&md5_hex(&s))
}

/// x6.a.h 总入口。
pub fn get_sign(params: &Params, special: bool, key: &str) -> String {
    if params.is_empty() {
        return String::new();
    }
    if special {
        sign_special(params)
    } else {
        sign_normal(params, key)
    }
}

/// u6.k$h.a: DSL GET 请求 URL 构造。
/// special=true: sign=sha256hex(md5hex(sorted)), ext 移除 sessionId/sdkversion;
/// special=false: sign=普通模式, ext 补充 sessionId/app_channel/platform/brand/sdkversion。
/// 顺序: url? -> query(排序+编码值) -> "&sign="+编码(签名) -> "&"+ext(编码值) -> 去尾'?'。
pub fn build_signed_url(
    url: &str,
    query: Option<&Params>,
    general: Option<&Params>,
    special: bool,
    key: &str,
) -> String {
    let mut out = url.to_string();
    if !out.ends_with('?') {
        out.push('?');
    }
    if let Some(q) = query {
        if !q.is_empty() {
            out.push_str(&sorted_param_string(q, true));
            let sign = get_sign(q, special, key);
            out.push_str("&sign=");
            out.push_str(&java_url_encode(&sign));
        }
    }
    if let Some(g) = general {
        let mut ext = g.clone();
        if special {
            ext.remove("sessionId");
            ext.remove("sdkversion");
        }
        let ext_str = sorted_param_string(&ext, true);
        if !ext_str.is_empty() {
            out.push('&');
            out.push_str(&ext_str);
        }
    }
    if out.ends_with('?') {
        out.pop();
    }
    out
}

#[cfg(test)]
mod tests {
    use super::*;
    use crate::constants::APP_KEY_PRODUCTION;
    use crate::crypto::{java_url_encode, sha256_bytes};

    fn frag() -> String {
        key_fragment(APP_KEY_PRODUCTION)
    }

    #[test]
    fn key_fragment_overlap() {
        assert_eq!(frag().len(), 16);
        assert_eq!(frag(), "iZxtZVvL8yAvL8az");
    }

    #[test]
    fn sign_normal_matches_base64_sha256() {
        let mut p = Params::new();
        p.insert("uid".into(), "123".into());
        p.insert("appid".into(), "1".into());
        let sign = sign_normal(&p, APP_KEY_PRODUCTION);
        let bytes = sha256_bytes(format!("{}appid=1&uid=123", frag()).as_bytes());
        use base64::Engine as _;
        let expected = base64::engine::general_purpose::STANDARD.encode(bytes);
        assert_eq!(sign, expected);
    }

    #[test]
    fn sign_special_matches_sha256_md5() {
        let mut p = Params::new();
        p.insert("a".into(), "1".into());
        assert_eq!(sign_special(&p), sha256_hex(&md5_hex("a=1")));
    }

    #[test]
    fn empty_params_return_empty() {
        assert_eq!(sign_normal(&Params::new(), APP_KEY_PRODUCTION), "");
        assert_eq!(sign_special(&Params::new()), "");
    }

    #[test]
    fn build_signed_url_special_removes_ext() {
        let mut q = Params::new();
        q.insert("b".into(), "2".into());
        let mut g = Params::new();
        g.insert("sessionId".into(), "1".into());
        g.insert("sdkversion".into(), "6.7.87".into());
        g.insert("c".into(), "3".into());
        let url = build_signed_url(
            "https://api.ihuman.com/v1/x",
            Some(&q),
            Some(&g),
            true,
            APP_KEY_PRODUCTION,
        );
        let expected_sign = sha256_hex(&md5_hex("b=2"));
        assert!(
            url.starts_with(&format!(
                "https://api.ihuman.com/v1/x?b=2&sign={}",
                expected_sign
            )),
            "{}",
            url
        );
        assert!(url.contains("&c=3"));
        assert!(!url.contains("sessionId"));
        assert!(!url.contains("sdkversion"));
        assert!(!url.ends_with('?'));
    }

    #[test]
    fn build_signed_url_normal_keeps_ext() {
        let mut q = Params::new();
        q.insert("b".into(), "2".into());
        let mut g = Params::new();
        g.insert("c".into(), "3".into());
        let url = build_signed_url(
            "https://api.ihuman.com/v1/x",
            Some(&q),
            Some(&g),
            false,
            APP_KEY_PRODUCTION,
        );
        let bytes = sha256_bytes(format!("{}b=2", frag()).as_bytes());
        use base64::Engine as _;
        let expected = java_url_encode(&base64::engine::general_purpose::STANDARD.encode(bytes));
        assert!(url.contains(&format!("sign={}", expected)), "{}", url);
        assert!(url.contains("c=3"));
    }
}
