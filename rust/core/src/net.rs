//! IHumanNetClient —— 逐行对应 legacy_flutter/lib/core/network/net_client.dart。
//! 真实流水线: h5.a (common3 并入) -> c7.i (签名集合/unsigned 剔除/sign 追加) -> c7.l (UA)。
//! validateStatus 全放行: 非 2xx 也返回 IHResponse(code=-httpStatus) 而非抛异常。

use serde_json::{json, Map, Value};

use crate::constants::{APP_KEY_PRODUCTION, APP_NAME, APP_VERSION, PLATFORM};
use crate::crypto::java_url_encode;
use crate::device::build_user_agent;
use crate::endpoints::find_endpoint;
use crate::hosts::{host_for, Env};
use crate::signer::{build_signed_url, sign_normal, sign_special, Params};

/// 从 JSON object 提取 string->string map。
pub fn string_map(v: Option<&Value>) -> Params {
    let mut m = Params::new();
    if let Some(Value::Object(obj)) = v {
        for (k, val) in obj {
            m.insert(k.clone(), value_as_string(val));
        }
    }
    m
}

pub fn value_as_string(v: &Value) -> String {
    match v {
        Value::String(s) => s.clone(),
        Value::Number(n) => n.to_string(),
        Value::Bool(b) => b.to_string(),
        Value::Null => String::new(),
        other => other.to_string(),
    }
}

fn put_if_absent(target: &mut Params, src: &Params) {
    for (k, v) in src {
        target.entry(k.clone()).or_insert_with(|| v.clone());
    }
}

/// 端点表驱动的 Retrofit 风格请求 (等价 c7.i 处理后的接口调用)。
/// config 字段: module, path, query{}, form{}, headers{}, general{}, common3{},
///              env, appKey, deviceInfo{brand,model,osRelease,deviceType,buildDisplay,langRegion}
pub fn call(config: &Value) -> Value {
    let module = config
        .get("module")
        .map(value_as_string)
        .unwrap_or_default();
    let path = config.get("path").map(value_as_string).unwrap_or_default();
    let app_key = config
        .get("appKey")
        .map(value_as_string)
        .filter(|s| !s.is_empty())
        .unwrap_or_else(|| APP_KEY_PRODUCTION.to_string());
    let env = Env::parse(&config.get("env").map(value_as_string).unwrap_or_default());

    let ep = match find_endpoint(&module, &path) {
        Some(ep) => ep,
        None => return error_response(&format!("unknown endpoint: {} {}", module, path)),
    };

    let mut base = host_for(&module, env);
    if !base.ends_with('/') {
        base.push('/');
    }
    let url = format!("{}{}", base, ep.path.trim_start_matches('/'));

    let general = string_map(config.get("general"));
    let common3 = string_map(config.get("common3"));
    let headers = string_map(config.get("headers"));

    let ua = build_ua(config, &common3);
    let mut all_headers = headers.clone();
    all_headers.entry("User-Agent".to_string()).or_insert(ua);
    all_headers
        .entry("Connection".to_string())
        .or_insert_with(|| "keep-alive".to_string());

    let sign = |params: &Params| -> String {
        if ep.general_params_sign {
            let mut sign_map = general.clone();
            for (k, v) in params {
                if !ep.unsigned_keys.contains(&k.as_str()) {
                    sign_map.insert(k.clone(), v.clone());
                }
            }
            sign_normal(&sign_map, &app_key)
        } else {
            let mut sign_map = Params::new();
            for (k, v) in params {
                if !ep.unsigned_keys.contains(&k.as_str()) {
                    sign_map.insert(k.clone(), v.clone());
                }
            }
            sign_normal(&sign_map, &app_key)
        }
    };

    if ep.is_get() {
        let mut merged = string_map(config.get("query"));
        put_if_absent(&mut merged, &common3);
        let signature = sign(&merged);
        if !ep.remove_general {
            put_if_absent(&mut merged, &general);
        }
        merged.insert("sign".to_string(), signature);
        let full_url = append_query(&url, &merged);
        execute_get(&full_url, &all_headers)
    } else {
        let mut body = string_map(config.get("form"));
        put_if_absent(&mut body, &common3);
        let signature = sign(&body);
        if !ep.remove_general {
            put_if_absent(&mut body, &general);
        }
        body.insert("sign".to_string(), signature);
        execute_post_form(&url, &body, &all_headers)
    }
}

fn build_ua(config: &Value, _common3: &Params) -> String {
    if let Some(ua) = config.get("userAgent").and_then(Value::as_str) {
        if !ua.is_empty() {
            return ua.to_string();
        }
    }
    let di = config.get("deviceInfo");
    let get = |k: &str, default: &str| -> String {
        di.and_then(|d| d.get(k))
            .map(value_as_string)
            .filter(|s| !s.is_empty())
            .unwrap_or_else(|| default.to_string())
    };
    build_user_agent(
        APP_NAME,
        APP_VERSION,
        crate::constants::SDK_VERSION,
        crate::constants::APP_ID,
        &get("brand", "android"),
        &get("model", "android-tv"),
        &get("osRelease", "12"),
        &get("deviceType", "phone"),
        &get("buildDisplay", ""),
        &get("langRegion", "zh-CN"),
    )
}

fn append_query(url: &str, params: &Params) -> String {
    if params.is_empty() {
        return url.to_string();
    }
    let sep = if url.contains('?') { '&' } else { '?' };
    let mut out = format!("{}{}", url, sep);
    let parts: Vec<String> = params
        .iter()
        .map(|(k, v)| format!("{}={}", java_url_encode(k), java_url_encode(v)))
        .collect();
    out.push_str(&parts.join("&"));
    out
}

fn form_pairs(params: &Params) -> Vec<(String, String)> {
    params.iter().map(|(k, v)| (k.clone(), v.clone())).collect()
}

fn execute_get(url: &str, headers: &Params) -> Value {
    let mut req = ureq::get(url);
    for (k, v) in headers {
        req = req.set(k, v);
    }
    match req.call() {
        Ok(resp) => {
            let status = resp.status() as i32;
            let body = resp.into_string().unwrap_or_default();
            to_response(&body, status)
        }
        Err(ureq::Error::Status(code, resp)) => {
            let body = resp.into_string().unwrap_or_default();
            to_response(&body, code as i32)
        }
        Err(e) => error_response(&format!("network error: {}", e)),
    }
}

fn execute_post_form(url: &str, form: &Params, headers: &Params) -> Value {
    let mut req = ureq::post(url);
    for (k, v) in headers {
        req = req.set(k, v);
    }
    let pairs = form_pairs(form);
    let refs: Vec<(&str, &str)> = pairs
        .iter()
        .map(|(k, v)| (k.as_str(), v.as_str()))
        .collect();
    match req.send_form(&refs) {
        Ok(resp) => {
            let status = resp.status() as i32;
            let body = resp.into_string().unwrap_or_default();
            to_response(&body, status)
        }
        Err(ureq::Error::Status(code, resp)) => {
            let body = resp.into_string().unwrap_or_default();
            to_response(&body, code as i32)
        }
        Err(e) => error_response(&format!("network error: {}", e)),
    }
}

/// 裸 GET（query 已含手工签名的完整参数,等价 operation 模块自定义 client 路径）。
pub fn raw_get(url: &str, query: &Value, headers: &Value) -> Value {
    let merged = string_map(Some(query));
    let full = append_query(url, &merged);
    let mut h = string_map(Some(headers));
    h.entry("User-Agent".to_string()).or_insert_with(|| {
        build_user_agent(
            APP_NAME,
            APP_VERSION,
            crate::constants::SDK_VERSION,
            crate::constants::APP_ID,
            "android",
            "android-tv",
            "12",
            "phone",
            "",
            "zh-CN",
        )
    });
    execute_get(&full, &h)
}

/// 裸 POST（表单，供手动签名模块复用共享语义）。
pub fn raw_post(url: &str, form: &Value, headers: &Value) -> Value {
    let body = string_map(Some(form));
    let mut h = string_map(Some(headers));
    h.entry("User-Agent".to_string()).or_insert_with(|| {
        build_user_agent(
            APP_NAME,
            APP_VERSION,
            crate::constants::SDK_VERSION,
            crate::constants::APP_ID,
            "android",
            "android-tv",
            "12",
            "phone",
            "",
            "zh-CN",
        )
    });
    execute_post_form(url, &body, &h)
}

/// DSL 风格 GET (y6.d + u6.k$h.a: 特殊签名直接编入 URL)。
pub fn fetch_get(
    url: &str,
    sign_params: &Value,
    un_sign_params: &Value,
    headers: &Value,
    app_key: &str,
) -> Value {
    let q = string_map(Some(sign_params));
    let g = string_map(Some(un_sign_params));
    let full = build_signed_url(url, Some(&q), Some(&g), true, app_key);
    let mut h = string_map(Some(headers));
    h.entry("User-Agent".to_string()).or_insert_with(|| {
        build_user_agent(
            APP_NAME,
            APP_VERSION,
            crate::constants::SDK_VERSION,
            crate::constants::APP_ID,
            "android",
            "android-tv",
            "12",
            "phone",
            "",
            "zh-CN",
        )
    });
    execute_get(&full, &h)
}

/// DSL 风格 POST (y6.e: 特殊签名 sha256(md5(params)), sign 在表单里)。
pub fn fetch_post(
    url: &str,
    sign_params: &Value,
    un_sign_params: &Value,
    seq: Option<&str>,
    headers: &Value,
) -> Value {
    let mut body = string_map(Some(sign_params));
    if let Some(s) = seq {
        body.insert("_seq".to_string(), s.to_string());
    }
    let signature = sign_special(&body);
    body.insert("sign".to_string(), signature);
    put_if_absent(&mut body, &string_map(Some(un_sign_params)));
    let mut h = string_map(Some(headers));
    h.entry("User-Agent".to_string()).or_insert_with(|| {
        build_user_agent(
            APP_NAME,
            APP_VERSION,
            crate::constants::SDK_VERSION,
            crate::constants::APP_ID,
            "android",
            "android-tv",
            "12",
            "phone",
            "",
            "zh-CN",
        )
    });
    execute_post_form(url, &body, &h)
}

fn error_response(message: &str) -> Value {
    json!({ "code": -1, "message": message, "result": Value::Null, "raw": Value::Null })
}

/// h7.c$a 拦截器的解析: code 兼容 int/double/数字字符串; result 字段 result 优先, data 兜底。
pub fn to_response(body: &str, http_status: i32) -> Value {
    if http_status != 200 {
        return json!({
            "code": -http_status,
            "message": format!("http {}", http_status),
            "result": Value::Null,
            "raw": body,
        });
    }
    match serde_json::from_str::<Value>(body) {
        Ok(Value::Object(obj)) => {
            let code = parse_code(obj.get("code"));
            // 等价 Dart `json['result'] ?? json['data']`: result 为 null 时也要回退到 data。
            // 原实现用 cloned().or_else(): key 存在但值为 null 时不会回退,导致 data 丢失。
            let result = match obj.get("result") {
                Some(v) if !v.is_null() => v.clone(),
                _ => obj.get("data").cloned().unwrap_or(Value::Null),
            };
            let message = obj.get("message").map(value_as_string).unwrap_or_default();
            json!({ "code": code, "message": message, "result": result, "raw": Value::Object(obj) })
        }
        Ok(other @ Value::String(_)) | Ok(other @ Value::Array(_)) => {
            // b0<String>/b0<List> 端点 (get_mall_sku / batchupload 等返回裸内容)
            json!({ "code": 0, "message": "success", "result": other, "raw": Value::Null })
        }
        // 非 JSON 裸文本 (Dio ResponseType.json 解析失败时保留 data is String):
        // 等价 Dart _toResponse 的 data is String 分支 —— code=0 / result=原文。
        Err(_) => {
            json!({ "code": 0, "message": "success", "result": body, "raw": Value::Null })
        }
        // 合法 JSON 但不是对象/字符串/数组 (裸数字/bool): Dart 走 IHResponse.from(null) => -1。
        Ok(_) => {
            json!({ "code": -1, "message": "invalid json", "result": Value::Null, "raw": body })
        }
    }
}

fn parse_code(v: Option<&Value>) -> i32 {
    match v {
        Some(Value::Number(n)) => n.as_i64().unwrap_or(n.as_f64().unwrap_or(-1.0) as i64) as i32,
        Some(Value::String(s)) => s.trim().parse::<i32>().unwrap_or(-1),
        _ => -1,
    }
}

/// 把 Value 序列化为紧凑 JSON 字符串(JNI 返回用)。
pub fn to_json_string(v: &Value) -> String {
    let mut s = serde_json::to_string(v).unwrap_or_else(|_| "{}".to_string());
    if s.is_empty() {
        s = "{}".to_string();
    }
    s
}

/// 空对象 convenience（JNI 无参入口）。
pub fn empty_object() -> Value {
    Value::Object(Map::new())
}

#[cfg(test)]
mod tests {
    use super::*;

    #[test]
    fn response_code_parsing() {
        let r = to_response(r#"{"code":0,"result":{"uid":123},"message":"ok"}"#, 200);
        assert_eq!(r["code"], 0);
        assert_eq!(r["result"]["uid"], 123);
        assert_eq!(r["message"], "ok");

        let r2 = to_response(r#"{"code":"0","data":[1,2]}"#, 200);
        assert_eq!(r2["code"], 0);
        assert_eq!(r2["result"][1], 2);

        // result 显式为 null 时必须回退到 data (Dart ?? 语义)。
        let r2b = to_response(r#"{"code":0,"result":null,"data":{"uid":42}}"#, 200);
        assert_eq!(r2b["result"]["uid"], 42);

        let r3 = to_response("anything", 500);
        assert_eq!(r3["code"], -500);

        let r4 = to_response("bare text", 200);
        assert_eq!(r4["code"], 0);
        assert_eq!(r4["result"], "bare text");
    }

    #[test]
    fn endpoint_lookup() {
        assert!(find_endpoint("account", "/passlogin").is_some());
        assert!(find_endpoint("region", "v3/get_region").is_some());
        assert!(find_endpoint("config", "/currenttime").unwrap().is_get());
        assert!(find_endpoint("account", "/smslogin").unwrap().is_post());
        assert!(find_endpoint("no_such", "x").is_none());
    }

    #[test]
    fn host_fallback() {
        assert_eq!(
            host_for("account", Env::Production),
            "https://api.ihuman.com/"
        );
        assert_eq!(
            host_for("pay", Env::Production),
            "https://payapi.ihuman.com/"
        );
        assert_eq!(
            host_for("unknown_module", Env::Production),
            "https://api.ihuman.com/"
        );
    }
}
