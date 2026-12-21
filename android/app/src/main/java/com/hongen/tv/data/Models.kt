package com.hongen.tv.data

import org.json.JSONObject

/** 已登录会话 —— 兼容 TicketInfo 多种响应结构。 */
data class UserSession(
    val uid: Long = 0,
    val ticket: String = "",
    val utoken: String = "",
    val accessToken: String = "",
    val refreshToken: String = "",
    val nickname: String = "",
    val avatar: String = "",
    val isGuest: Boolean = false,
) {
    fun toJson(): JSONObject = JSONObject().apply {
        put("uid", uid)
        put("ticket", ticket)
        put("utoken", utoken)
        put("access_token", accessToken)
        put("refresh_token", refreshToken)
        put("nickname", nickname)
        put("avatar", avatar)
        put("isGuest", isGuest)
    }

    companion object {
        fun fromJson(o: JSONObject): UserSession = UserSession(
            uid = o.optLong("uid", 0),
            ticket = o.optString("ticket", ""),
            utoken = o.optString("utoken", ""),
            accessToken = o.optString("access_token", ""),
            refreshToken = o.optString("refresh_token", ""),
            nickname = o.optString("nickname", ""),
            avatar = o.optString("avatar", ""),
            isGuest = o.optBoolean("isGuest", false),
        )

        /** 兼容 ticket_info / ticketInfo / data / user 多层解包。 */
        fun parse(result: Any?): UserSession? {
            var o = (result as? JSONObject) ?: return null
            for (key in listOf("ticket_info", "ticketInfo", "data", "user")) {
                val inner = o.optJSONObject(key) ?: continue
                o = inner
            }
            val uid = o.opt("uid") ?: o.opt("userid") ?: return null
            val uidLong = when (uid) {
                is Number -> uid.toLong()
                is String -> uid.toLongOrNull() ?: return null
                else -> return null
            }
            return UserSession(
                uid = uidLong,
                ticket = o.optString("ticket", ""),
                utoken = o.optString("utoken", o.optString("token", "")),
                accessToken = o.optString("access_token", ""),
                refreshToken = o.optString("refresh_token", ""),
                nickname = o.optString("nickname", o.optString("name", "")),
                avatar = o.optString("icon", o.optString("avatar", "")),
                isGuest = o.optBoolean("is_guest", o.optBoolean("guest", false)),
            )
        }
    }
}

/** 首页内容条目 —— 对应 Flutter ContentItem。 */
data class ContentItem(
    val title: String,
    val subtitle: String = "",
    val payload: Any? = null,
)

/** 视频来源 —— 对应 Flutter VideoSource 三态。 */
sealed class VideoSource {
    data class Asset(val path: String) : VideoSource()
    data class Network(val url: String) : VideoSource()
    data class File(val path: String) : VideoSource()
}
