package com.hongen.tv.core

import org.json.JSONObject

/** 通用参数运行期状态 —— 等价 GeneralParams (x.java + m1)。 */
class GeneralParams(
    val appId: String = "1",
    val appChannel: String = "default",
    val brand: String = "android",
    val sdkVersion: String = "6.7.87",
    val deviceId: String,
    val appKey: String = NativeCore.appKeyProduction() ?: "XEiZxtAXZVvL8yAiPVGe1jPYcazuhxx7",
) {
    private var sessionStart: String? = null
    private var clockOffset = 0L
    var calibrated: Boolean = false
        private set

    val sessionId: String
        get() = sessionStart ?: (System.currentTimeMillis() / 1000).toString().also { sessionStart = it }

    val timestamp: Long
        get() = System.currentTimeMillis() / 1000 - clockOffset

    fun generalParams(): Map<String, String> = mapOf(
        "sessionId" to sessionId,
        "app_channel" to appChannel,
        "platform" to "android",
        "brand" to brand,
        "sdkversion" to sdkVersion,
    )

    fun common3(): Map<String, String> = mapOf(
        "appid" to appId,
        "deviceid" to deviceId,
        "timestamp" to timestamp.toString(),
    )

    /** /currenttime 校准（非法值防御）。 */
    fun calibrateTime(serverSeconds: Long) {
        if (serverSeconds <= 0) return
        clockOffset = System.currentTimeMillis() / 1000 - serverSeconds
        calibrated = true
    }

    fun userAgent(): String = NativeCore.buildUserAgent(
        appVersion = "4.5.3",
        sdkVersion = sdkVersion,
        appid = appId,
        brand = brand,
        model = "android-tv",
        osRelease = "12",
        deviceType = "phone",
        buildDisplay = "",
        langRegion = "zh-CN",
    ) ?: ""
}

/** IHNetClient 的 Kotlin 门面 —— 全部协议计算在 Rust (callJson)。 */
class IHClient(val gp: GeneralParams) {
    companion object {
        private const val ENV = "production"
    }

    /** Retrofit 风格请求 (等价 c7.i 处理后的接口调用)。 */
    fun callJson(
        module: String,
        path: String,
        query: Map<String, String> = emptyMap(),
        form: Map<String, String> = emptyMap(),
        headers: Map<String, String> = emptyMap(),
    ): IHResponse {
        val cfg = JSONObject().apply {
            put("module", module)
            put("path", path)
            put("query", JSONObject(query))
            put("form", JSONObject(form))
            put("headers", JSONObject(headers))
            put("general", JSONObject(gp.generalParams()))
            put("common3", JSONObject(gp.common3()))
            put("env", ENV)
            put("appKey", gp.appKey)
            put("userAgent", gp.userAgent())
        }
        return NativeCore.parseResponse(NativeCore.callJson(cfg.toString()))
    }

    /** 裸 GET（query 已含手工签名，等价 operation 模块自定义 client 路径）。 */
    fun callRawGet(url: String, query: Map<String, String>): IHResponse =
        NativeCore.parseResponse(
            NativeCore.rawGet(url, JSONObject(query).toString(), JSONObject().toString())
        )

    /** 裸 POST（表单，供手动签名模块复用共享语义）。 */
    fun callRawPost(url: String, form: Map<String, String>): IHResponse =
        NativeCore.parseResponse(
            NativeCore.rawPost(url, JSONObject(form).toString(), JSONObject().toString())
        )

    /** DSL 风格 GET (u6.k$h.a: 特殊签名编入 URL)。 */
    fun fetchGet(
        url: String,
        signParams: Map<String, String>,
        unSignParams: Map<String, String>,
    ): IHResponse = NativeCore.parseResponse(
        NativeCore.fetchGet(
            url,
            JSONObject(signParams).toString(),
            JSONObject(unSignParams).toString(),
            JSONObject().toString(),
            gp.appKey,
        )
    )

    /** DSL 风格 POST (y6.e: 特殊签名在表单里)。 */
    fun fetchPost(
        url: String,
        signParams: Map<String, String>,
        unSignParams: Map<String, String>,
        seq: String? = null,
    ): IHResponse = NativeCore.parseResponse(
        NativeCore.fetchPost(
            url,
            JSONObject(signParams).toString(),
            JSONObject(unSignParams).toString(),
            seq ?: "",
            JSONObject().toString(),
        )
    )

    fun hostFor(module: String): String = NativeCore.hostFor(module, ENV) ?: "https://api.ihuman.com/"
}
