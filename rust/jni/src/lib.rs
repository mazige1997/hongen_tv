//! JNI 桥接: Kotlin 侧类 `com.hongen.tv.core.NativeCore`。
//!
//! 每个导出函数"原子化": 单一职责、无状态、异常返回 null/空串。
//! 工程级约束: 所有 JNI 入口统一 catch_unwind —— Rust panic 跨越 FFI 边界是未定义行为,
//! panic 一律降级为 null,由 Kotlin 侧决定回退策略。

use jni::objects::{JClass, JString};
use jni::sys::jstring;
use jni::JNIEnv;
use serde_json::Value;

use hongen_core::constants;
use hongen_core::{crypto, device, hosts, net, signer};

fn to_rust(env: &mut JNIEnv, s: &JString) -> String {
    env.get_string(s)
        .map(|v| v.to_string_lossy().into_owned())
        .unwrap_or_default()
}

fn to_java(env: &mut JNIEnv, s: String) -> jstring {
    match env.new_string(s) {
        Ok(j) => j.into_raw(),
        Err(_) => std::ptr::null_mut(),
    }
}

fn null() -> jstring {
    std::ptr::null_mut()
}

/// 统一 panic 防线。
fn guarded<T, F: FnOnce() -> T>(f: F) -> Option<T> {
    std::panic::catch_unwind(std::panic::AssertUnwindSafe(f)).ok()
}

fn parse_params(s: &str) -> signer::Params {
    match serde_json::from_str::<Value>(s) {
        Ok(Value::Object(obj)) => obj
            .into_iter()
            .map(|(k, v)| (k, net::value_as_string(&v)))
            .collect(),
        _ => signer::Params::new(),
    }
}

fn parse_value(s: &str) -> Value {
    serde_json::from_str::<Value>(s).unwrap_or(Value::Null)
}

/// libVersion(): String —— 探针,验证 so 加载成功。
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_libVersion(
    mut env: JNIEnv,
    _class: JClass,
) -> jstring {
    to_java(
        &mut env,
        format!("hongen-core-rust/{}", env!("CARGO_PKG_VERSION")),
    )
}

/// md5Hex(input): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_md5Hex(
    mut env: JNIEnv,
    _class: JClass,
    input: JString,
) -> jstring {
    let s = to_rust(&mut env, &input);
    match guarded(|| crypto::md5_hex(&s)) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// sha256Hex(input): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_sha256Hex(
    mut env: JNIEnv,
    _class: JClass,
    input: JString,
) -> jstring {
    let s = to_rust(&mut env, &input);
    match guarded(|| crypto::sha256_hex(&s)) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// sha256Base64(input): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_sha256Base64(
    mut env: JNIEnv,
    _class: JClass,
    input: JString,
) -> jstring {
    let s = to_rust(&mut env, &input);
    match guarded(|| crypto::sha256_base64(&s)) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// javaUrlEncode(input): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_javaUrlEncode(
    mut env: JNIEnv,
    _class: JClass,
    input: JString,
) -> jstring {
    let s = to_rust(&mut env, &input);
    match guarded(|| crypto::java_url_encode(&s)) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// javaUrlDecode(input): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_javaUrlDecode(
    mut env: JNIEnv,
    _class: JClass,
    input: JString,
) -> jstring {
    let s = to_rust(&mut env, &input);
    match guarded(|| crypto::java_url_decode(&s)) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// signNormal(paramsJson, key): String —— paramsJson 为 string->string JSON 对象。
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_signNormal(
    mut env: JNIEnv,
    _class: JClass,
    params_json: JString,
    key: JString,
) -> jstring {
    let p = to_rust(&mut env, &params_json);
    let k = to_rust(&mut env, &key);
    let k = if k.is_empty() {
        constants::APP_KEY_PRODUCTION.to_string()
    } else {
        k
    };
    match guarded(|| signer::sign_normal(&parse_params(&p), &k)) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// signSpecial(paramsJson): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_signSpecial(
    mut env: JNIEnv,
    _class: JClass,
    params_json: JString,
) -> jstring {
    let p = to_rust(&mut env, &params_json);
    match guarded(|| signer::sign_special(&parse_params(&p))) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// buildSignedUrl(url, queryJson, generalJson, special, key): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_buildSignedUrl(
    mut env: JNIEnv,
    _class: JClass,
    url: JString,
    query_json: JString,
    general_json: JString,
    special: jni::sys::jboolean,
    key: JString,
) -> jstring {
    let url = to_rust(&mut env, &url);
    let q = to_rust(&mut env, &query_json);
    let g = to_rust(&mut env, &general_json);
    let k = to_rust(&mut env, &key);
    let k = if k.is_empty() {
        constants::APP_KEY_PRODUCTION.to_string()
    } else {
        k
    };
    let q = parse_params(&q);
    let g = parse_params(&g);
    match guarded(|| {
        signer::build_signed_url(
            &url,
            if q.is_empty() { None } else { Some(&q) },
            if g.is_empty() { None } else { Some(&g) },
            special != 0,
            &k,
        )
    }) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// aesEncryptBase64(plaintext, appid): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_aesEncryptBase64(
    mut env: JNIEnv,
    _class: JClass,
    plaintext: JString,
    appid: JString,
) -> jstring {
    let p = to_rust(&mut env, &plaintext);
    let a = to_rust(&mut env, &appid);
    let a = if a.is_empty() { "1".to_string() } else { a };
    match guarded(|| crypto::aes_ecb_encrypt_base64(&p, &a)) {
        Some(Ok(out)) => to_java(&mut env, out),
        _ => null(),
    }
}

/// aesDecryptBase64(b64, appid): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_aesDecryptBase64(
    mut env: JNIEnv,
    _class: JClass,
    b64: JString,
    appid: JString,
) -> jstring {
    let b = to_rust(&mut env, &b64);
    let a = to_rust(&mut env, &appid);
    let a = if a.is_empty() { "1".to_string() } else { a };
    match guarded(|| crypto::aes_ecb_decrypt_base64(&b, &a)) {
        Some(Ok(out)) => to_java(&mut env, out),
        _ => null(),
    }
}

/// rsaEncryptBase64(plaintext, pem): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_rsaEncryptBase64(
    mut env: JNIEnv,
    _class: JClass,
    plaintext: JString,
    pem: JString,
) -> jstring {
    let p = to_rust(&mut env, &plaintext);
    let k = to_rust(&mut env, &pem);
    let k = if k.is_empty() {
        constants::PUBLIC_KEY_PRODUCTION.to_string()
    } else {
        k
    };
    match guarded(|| crypto::rsa_encrypt_base64(&p, &k)) {
        Some(Ok(out)) => to_java(&mut env, out),
        _ => null(),
    }
}

/// generateDeviceId(): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_generateDeviceId(
    mut env: JNIEnv,
    _class: JClass,
) -> jstring {
    match guarded(device::generate_device_id) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// buildUserAgent(appVersion, sdkVersion, appid, brand, model, osRelease, deviceType,
///                buildDisplay, langRegion): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_buildUserAgent(
    mut env: JNIEnv,
    _class: JClass,
    app_version: JString,
    sdk_version: JString,
    appid: JString,
    brand: JString,
    model: JString,
    os_release: JString,
    device_type: JString,
    build_display: JString,
    lang_region: JString,
) -> jstring {
    let v = to_rust(&mut env, &app_version);
    let sv = to_rust(&mut env, &sdk_version);
    let a = to_rust(&mut env, &appid);
    let b = to_rust(&mut env, &brand);
    let m = to_rust(&mut env, &model);
    let o = to_rust(&mut env, &os_release);
    let dt = to_rust(&mut env, &device_type);
    let bd = to_rust(&mut env, &build_display);
    let lr = to_rust(&mut env, &lang_region);
    match guarded(|| {
        device::build_user_agent(
            constants::APP_NAME,
            if v.is_empty() {
                constants::APP_VERSION
            } else {
                &v
            },
            if sv.is_empty() {
                constants::SDK_VERSION
            } else {
                &sv
            },
            if a.is_empty() { constants::APP_ID } else { &a },
            &b,
            &m,
            &o,
            &dt,
            &bd,
            &lr,
        )
    }) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// hostFor(module, env): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_hostFor(
    mut env: JNIEnv,
    _class: JClass,
    module: JString,
    env_name: JString,
) -> jstring {
    let m = to_rust(&mut env, &module);
    let e = to_rust(&mut env, &env_name);
    match guarded(|| hosts::host_for(&m, hosts::Env::parse(&e))) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// callJson(configJson): String —— 返回 IHResponse 的 JSON 字符串。
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_callJson(
    mut env: JNIEnv,
    _class: JClass,
    config_json: JString,
) -> jstring {
    let c = to_rust(&mut env, &config_json);
    match guarded(|| {
        let cfg = parse_value(&c);
        net::to_json_string(&net::call(&cfg))
    }) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// rawGet(url, queryJson, headersJson): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_rawGet(
    mut env: JNIEnv,
    _class: JClass,
    url: JString,
    query_json: JString,
    headers_json: JString,
) -> jstring {
    let u = to_rust(&mut env, &url);
    let q = to_rust(&mut env, &query_json);
    let h = to_rust(&mut env, &headers_json);
    match guarded(|| {
        let resp = net::raw_get(&u, &parse_value(&q), &parse_value(&h));
        net::to_json_string(&resp)
    }) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// rawPost(url, formJson, headersJson): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_rawPost(
    mut env: JNIEnv,
    _class: JClass,
    url: JString,
    form_json: JString,
    headers_json: JString,
) -> jstring {
    let u = to_rust(&mut env, &url);
    let f = to_rust(&mut env, &form_json);
    let h = to_rust(&mut env, &headers_json);
    match guarded(|| {
        let resp = net::raw_post(&u, &parse_value(&f), &parse_value(&h));
        net::to_json_string(&resp)
    }) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// fetchGet(url, signJson, unSignJson, headersJson, appKey): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_fetchGet(
    mut env: JNIEnv,
    _class: JClass,
    url: JString,
    sign_json: JString,
    un_sign_json: JString,
    headers_json: JString,
    app_key: JString,
) -> jstring {
    let u = to_rust(&mut env, &url);
    let s = to_rust(&mut env, &sign_json);
    let us = to_rust(&mut env, &un_sign_json);
    let h = to_rust(&mut env, &headers_json);
    let k = to_rust(&mut env, &app_key);
    let k = if k.is_empty() {
        constants::APP_KEY_PRODUCTION.to_string()
    } else {
        k
    };
    match guarded(|| {
        let resp = net::fetch_get(
            &u,
            &parse_value(&s),
            &parse_value(&us),
            &parse_value(&h),
            &k,
        );
        net::to_json_string(&resp)
    }) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// fetchPost(url, signJson, unSignJson, seq, headersJson): String
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_fetchPost(
    mut env: JNIEnv,
    _class: JClass,
    url: JString,
    sign_json: JString,
    un_sign_json: JString,
    seq: JString,
    headers_json: JString,
) -> jstring {
    let u = to_rust(&mut env, &url);
    let s = to_rust(&mut env, &sign_json);
    let us = to_rust(&mut env, &un_sign_json);
    let seq = to_rust(&mut env, &seq);
    let h = to_rust(&mut env, &headers_json);
    match guarded(|| {
        let resp = net::fetch_post(
            &u,
            &parse_value(&s),
            &parse_value(&us),
            if seq.is_empty() { None } else { Some(&seq) },
            &parse_value(&h),
        );
        net::to_json_string(&resp)
    }) {
        Some(out) => to_java(&mut env, out),
        None => null(),
    }
}

/// envName(): String —— 暴露环境常量给 Kotlin。
#[no_mangle]
pub extern "system" fn Java_com_hongen_tv_core_NativeCore_appKeyProduction(
    mut env: JNIEnv,
    _class: JClass,
) -> jstring {
    to_java(&mut env, constants::APP_KEY_PRODUCTION.to_string())
}
