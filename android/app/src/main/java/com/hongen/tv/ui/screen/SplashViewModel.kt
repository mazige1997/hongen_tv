package com.hongen.tv.ui.screen

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.hongen.tv.data.AppSession
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONObject

/** 启动初始化 —— 等价 Flutter SplashScreen._boot()。 */
class SplashViewModel : ViewModel() {
    data class UiState(
        val status: String = "初始化...",
        val error: String? = null,
        val done: Boolean = false,
        val loggedIn: Boolean = false,
    )

    private val _uiState = MutableStateFlow(UiState())
    val uiState: StateFlow<UiState> = _uiState

    private var booting = false

    fun boot() {
        if (booting) return
        booting = true
        viewModelScope.launch {
            try {
                _uiState.value = UiState(status = "初始化会话...")
                withContext(Dispatchers.IO) { AppSession.gp.sessionId }

                _uiState.value = UiState(status = "校准服务器时间...")
                val time = withContext(Dispatchers.IO) { AppSession.config.serverTime() }
                if (time.isSuccess && time.result is JSONObject) {
                    val ct = (time.result as JSONObject).optLong("currenttime", 0)
                    AppSession.gp.calibrateTime(ct)
                }

                _uiState.value = UiState(status = "获取地区...")
                val region = withContext(Dispatchers.IO) { AppSession.config.getRegion() }
                if (region.isSuccess && region.result is JSONObject) {
                    val o = region.result as JSONObject
                    AppSession.regionName = o.optString("region", "")
                    AppSession.countryCode = o.optString("areacode", "")
                }

                _uiState.value = UiState(
                    status = "完成",
                    done = true,
                    loggedIn = AppSession.isLoggedIn,
                )
            } catch (e: Exception) {
                _uiState.value = UiState(
                    status = "请按确认键重试",
                    error = "初始化失败: ${e.message}",
                )
            } finally {
                booting = false
            }
        }
    }
}
