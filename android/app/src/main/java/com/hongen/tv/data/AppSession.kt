package com.hongen.tv.data

import android.content.Context
import android.content.SharedPreferences
import androidx.compose.runtime.State
import androidx.compose.runtime.mutableIntStateOf
import com.hongen.tv.core.GeneralParams
import com.hongen.tv.core.IHClient
import com.hongen.tv.core.NativeCore
import org.json.JSONObject

/** 全局会话 —— IHSdkUtils 单例 + 登录态。 */
object AppSession {
    private const val PREFS = "hongen_tv"
    private const val K_DEVICE_ID = "device_id"
    private const val K_USER = "user_session"

    private lateinit var prefs: SharedPreferences

    lateinit var gp: GeneralParams
        private set
    lateinit var client: IHClient
        private set
    lateinit var account: AccountService
        private set
    lateinit var config: ConfigService
        private set
    lateinit var content: ContentService
        private set
    lateinit var operation: OperationService
        private set

    var user: UserSession? = null
        private set
    var regionName: String = ""
    var countryCode: String = ""
    var initialized: Boolean = false
        private set

    val isLoggedIn: Boolean get() = user != null && user!!.uid > 0

    /** 登录态版本号 —— Compose 观察它,登录/登出后触发首页重组刷新账户相关 UI。 */
    private val _authVersion = mutableIntStateOf(0)
    val authFlow: State<Int> get() = _authVersion

    /** 初始化: deviceId 持久化 / 客户端 / 服务 / 登录态恢复。 */
    fun init(context: Context) {
        if (initialized) return
        prefs = context.getSharedPreferences(PREFS, Context.MODE_PRIVATE)

        val saved = prefs.getString(K_DEVICE_ID, null)
        val valid = saved != null && saved.length == 36
        val deviceId = if (valid) saved!! else (NativeCore.generateDeviceId() ?: fallbackDeviceId())
        if (!valid) prefs.edit().putString(K_DEVICE_ID, deviceId).apply()

        gp = GeneralParams(deviceId = deviceId)
        client = IHClient(gp)
        account = AccountService(client)
        config = ConfigService(client)
        content = ContentService(client)
        operation = OperationService(client)

        prefs.getString(K_USER, null)?.takeIf { it.isNotBlank() }?.let { raw ->
            runCatching { UserSession.fromJson(JSONObject(raw)) }.getOrNull()?.let { user = it }
        }
        _authVersion.intValue++
        initialized = true
    }

    private fun fallbackDeviceId(): String {
        val chars = "0123456789abcdef"
        return (0 until 36).map { chars[(Math.random() * 16).toInt()] }.joinToString("")
    }

    fun setUser(session: UserSession?) {
        user = session
        if (session == null) {
            prefs.edit().remove(K_USER).apply()
        } else {
            prefs.edit().putString(K_USER, session.toJson().toString()).apply()
        }
        _authVersion.intValue++ // 触发观察方(首页)重组,刷新登录态相关 UI。
    }
}
