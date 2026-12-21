package com.hongen.tv.core

import org.json.JSONObject

/**
 * Rust 协议核心 JNI 桥接 —— 对应 rust/jni/src/lib.rs 的导出符号。
 * Kotlin 侧只负责组装参数与解析 JSON；全部协议语义在 Rust。
 * 每个入口返回 null 表示 Rust panic 已降级（调用方回退到安全默认值）。
 */
object NativeCore {
    init {
        System.loadLibrary("hongen_core")
    }

    external fun libVersion(): String?
    external fun md5Hex(input: String): String?
    external fun sha256Hex(input: String): String?
    external fun sha256Base64(input: String): String?
    external fun javaUrlEncode(input: String): String?
    external fun javaUrlDecode(input: String): String?

    external fun signNormal(paramsJson: String, key: String): String?
    external fun signSpecial(paramsJson: String): String?
    external fun buildSignedUrl(
        url: String,
        queryJson: String,
        generalJson: String,
        special: Boolean,
        key: String,
    ): String?

    external fun aesEncryptBase64(plaintext: String, appid: String): String?
    external fun aesDecryptBase64(b64: String, appid: String): String?
    external fun rsaEncryptBase64(plaintext: String, pem: String): String?

    external fun generateDeviceId(): String?
    external fun buildUserAgent(
        appVersion: String,
        sdkVersion: String,
        appid: String,
        brand: String,
        model: String,
        osRelease: String,
        deviceType: String,
        buildDisplay: String,
        langRegion: String,
    ): String?

    external fun hostFor(module: String, env: String): String?
    external fun appKeyProduction(): String?

    /** 返回 IHResponse 的 JSON 字符串: {code, message, result, raw} */
    external fun callJson(configJson: String): String?
    external fun rawGet(url: String, queryJson: String, headersJson: String): String?
    external fun rawPost(url: String, formJson: String, headersJson: String): String?
    external fun fetchGet(
        url: String,
        signJson: String,
        unSignJson: String,
        headersJson: String,
        appKey: String,
    ): String?

    external fun fetchPost(
        url: String,
        signJson: String,
        unSignJson: String,
        seq: String,
        headersJson: String,
    ): String?

    /** 安全解析：Rust 返回 null 或非法 JSON 时给出 code=-1 的 IHResponse。 */
    fun parseResponse(raw: String?): IHResponse = try {
        if (raw.isNullOrBlank()) {
            IHResponse(-1, "native unavailable", null)
        } else {
            val o = JSONObject(raw)
            IHResponse(
                code = o.optInt("code", -1),
                message = o.optString("message", ""),
                result = o.opt("result"),
            )
        }
    } catch (e: Exception) {
        IHResponse(-1, "invalid native response: ${e.message}", null)
    }
}

/** 与 Flutter 版 IHResponse 等价的会话响应模型。 */
data class IHResponse(
    val code: Int,
    val message: String,
    val result: Any?,
) {
    val isSuccess: Boolean get() = code == 0
}
