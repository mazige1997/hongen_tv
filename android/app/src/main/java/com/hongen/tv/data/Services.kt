package com.hongen.tv.data

import com.hongen.tv.core.IHClient
import com.hongen.tv.core.IHResponse
import com.hongen.tv.core.NativeCore
import org.json.JSONObject

object AppConstants {
    const val APP_ID = "1"
    const val APP_VERSION = "4.5.3"
    const val SDK_VERSION = "6.7.87"
    const val APP_CHANNEL = "default"
    val PUBLIC_KEY_PRODUCTION = "-----BEGIN PUBLIC KEY-----MIGfMA0GCSqGSIb3DQEBAQUAA4GNADCBiQKBgQCc8LE29SmBELWQjrwICXl/nS/" +
        "KBhN/Bm9H+uLI4txnbLReCdDm5YLk9kJz2RcTjG0KgB2yJV+0e95tVwJfWRTcGbj3ispCex0XmgFry0MND/Go+qrKJINz5MK" +
        "HgiwfLI/tHQXCPUaOYQx7Uo+VPnjASgTCcL0tHJswBWF6UOip5wIDAQAB-----END PUBLIC KEY-----"
}

/** 账户业务流 —— 字段加密在 Rust 完成 (safe=AES, password=RSA)。 */
class AccountService(private val client: IHClient) {
    /**
     * JNI 返回 null 表示 Rust panic 已降级 —— 绝不静默发空字段(服务端会返回 sign error,
     * 用户只看到"登录失败"而不知道是本地加密失败)。抛出明确异常由 ViewModel 捕获展示。
     */
    private fun encMobile(mobile: String): String =
        NativeCore.aesEncryptBase64(mobile, "1")
            ?: throw IllegalStateException("AES 加密失败(Rust 核心不可用)")
    private fun encPassword(password: String): String =
        NativeCore.rsaEncryptBase64(password, AppConstants.PUBLIC_KEY_PRODUCTION)
            ?: throw IllegalStateException("RSA 加密失败(Rust 核心不可用)")

    fun passwordLogin(mobile: String, password: String, agreePvc: Int = 1): IHResponse =
        client.callJson("account", "/passlogin", query = mapOf(
            "safe" to encMobile(mobile),
            "safemobile" to encMobile(mobile),
            "password" to encPassword(password),
            "agreepvc" to "$agreePvc",
        ))

    fun smsLogin(mobile: String, smsCode: String): IHResponse =
        client.callJson("account", "/smslogin", form = mapOf(
            "safe" to encMobile(mobile),
            "safemobile" to encMobile(mobile),
            "sms" to smsCode,
        ))

    fun smsRequest(mobile: String, type: Int = 1): IHResponse =
        client.callJson("account", "/smsrequest", query = mapOf(
            "safe" to encMobile(mobile),
            "type" to "$type",
        ))

    fun logout(uid: Int, utoken: String): IHResponse =
        client.callJson("account", "/logout", form = mapOf("uid" to "$uid", "utoken" to utoken))
}

/** 配置/基础信息服务。 */
class ConfigService(private val client: IHClient) {
    fun serverTime(): IHResponse = client.callJson("config", "/currenttime")
    fun getRegion(): IHResponse = client.callJson("region", "v3/get_region")
    fun checkDeviceId(androidId: String): IHResponse = client.callJson(
        "check_deviceid", "/sign/device/deviceid/check", query = mapOf("androidid" to androidId)
    )
}

/** 内容服务: 推荐 / 商城 / 广播 / 权益 / 支付。 */
class ContentService(private val client: IHClient) {
    fun getRecommendApp(uid: String? = null): IHResponse {
        val q = mutableMapOf("platform" to "android-Phone")
        if (!uid.isNullOrEmpty()) q["uid"] = uid
        return client.callJson("recommend", "/v8/get_recommend_app", query = q)
    }

    fun getMessages(lastMsgId: String? = null, uid: String? = null): IHResponse {
        val q = mutableMapOf(
            "appid" to "1",
            "deviceid" to client.gp.deviceId,
            "timestamp" to "${client.gp.timestamp}",
            "platform" to "android",
            "appversion" to AppConstants.APP_VERSION,
        )
        if (!lastMsgId.isNullOrEmpty()) q["lastmsgid"] = lastMsgId
        if (!uid.isNullOrEmpty()) q["uid"] = uid
        return client.callJson("broadcast", "/v3/get_msg", query = q)
    }

    fun getMall(uid: Int, accessToken: String): IHResponse =
        client.callJson("mall", "v1/get_mall", query = mapOf(
            "platform" to "android", "app_channel" to AppConstants.APP_CHANNEL,
            "appversion" to AppConstants.APP_VERSION, "uid" to "$uid", "access_token" to accessToken,
        ))

    fun getUserBenefit(uid: Int): IHResponse =
        client.callJson("benefit", "get_user_benefit", query = mapOf(
            "appversion" to AppConstants.APP_VERSION, "uid" to "$uid", "debug" to "",
        ))

    fun payPrepareSafe(productName: String, productDesc: String): IHResponse =
        client.callJson("pay", "v1/pay_prepare_safe", query = mapOf(
            "product_name" to productName, "product_desc" to productDesc,
            "deviceModel" to "", "deviceVersion" to "", "userId" to "", "carrierId" to "",
            "extra" to "{}", "need_url" to "", "app_version" to AppConstants.APP_VERSION,
        ))
}

/** 运营弹窗 —— 手工签名路径 (sign_type=SDK, is_pad 签名后追加)。 */
class OperationService(private val client: IHClient) {
    private fun signedCommon(gp: com.hongen.tv.core.GeneralParams, uid: String?): MutableMap<String, String> {
        val tree = mutableMapOf(
            "appid" to gp.appId,
            "deviceid" to gp.deviceId,
            "timestamp" to "${gp.timestamp}",
            "platform" to "android",
            "sign_type" to "SDK",
        )
        if (!uid.isNullOrEmpty()) tree["uid"] = uid
        val params = JSONObject(tree).toString()
        tree["sign"] = NativeCore.signNormal(params, gp.appKey) ?: ""
        tree["app_channel"] = gp.appChannel
        tree["appversion"] = AppConstants.APP_VERSION
        return tree
    }

    fun getPopupData(uid: String? = null, isPad: String = "0"): IHResponse {
        val tree = signedCommon(client.gp, uid)
        tree["is_pad"] = isPad
        return client.callRawPost(client.hostFor("operation") + "v1/get_popup_data", tree)
    }
}
