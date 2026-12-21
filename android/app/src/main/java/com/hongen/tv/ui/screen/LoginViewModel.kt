package com.hongen.tv.ui.screen

import androidx.lifecycle.ViewModel
import androidx.lifecycle.viewModelScope
import com.hongen.tv.data.AppSession
import com.hongen.tv.data.UserSession
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.StateFlow
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext

/** 登录页状态 —— 遥控数字键盘路由: 手机号(11) -> 密码/验证码。 */
class LoginViewModel : ViewModel() {
    data class UiState(
        val smsMode: Boolean = false,
        val mobile: String = "",
        val password: String = "",
        val smsCode: String = "",
        val activeField: String = "mobile",
        val status: String = "",
        val busy: Boolean = false,
        val loggedIn: Boolean = false,
    )

    private val _uiState = MutableStateFlow(UiState())
    val uiState: StateFlow<UiState> = _uiState

    fun switchMode(sms: Boolean) {
        _uiState.value = _uiState.value.copy(smsMode = sms, status = "")
    }

    fun digit(d: Char) {
        val s = _uiState.value
        _uiState.value = when {
            s.mobile.length < 11 -> s.copy(mobile = s.mobile + d, activeField = "mobile")
            !s.smsMode -> if (s.password.length < 20) s.copy(password = s.password + d, activeField = "password") else s
            else -> if (s.smsCode.length < 6) s.copy(smsCode = s.smsCode + d, activeField = "code") else s
        }
    }

    fun delete() {
        val s = _uiState.value
        _uiState.value = when {
            s.password.isNotEmpty() && s.mobile.length >= 11 && !s.smsMode ->
                s.copy(password = s.password.dropLast(1), activeField = "password")
            s.smsCode.isNotEmpty() && s.mobile.length >= 11 && s.smsMode ->
                s.copy(smsCode = s.smsCode.dropLast(1), activeField = "code")
            s.mobile.isNotEmpty() -> s.copy(mobile = s.mobile.dropLast(1), activeField = "mobile")
            else -> s
        }
    }

    fun sendSms() {
        val s = _uiState.value
        if (s.mobile.length != 11) {
            _uiState.value = s.copy(status = "手机号需为 11 位")
            return
        }
        _uiState.value = s.copy(busy = true, status = "")
        viewModelScope.launch {
            val r = withContext(Dispatchers.IO) { AppSession.account.smsRequest(s.mobile) }
            _uiState.value = _uiState.value.copy(
                busy = false,
                status = if (r.isSuccess) "验证码已发送" else "发送失败: ${r.message}",
            )
        }
    }

    fun submit() {
        val s = _uiState.value
        if (s.mobile.length != 11) {
            _uiState.value = s.copy(status = "请输入 11 位手机号")
            return
        }
        if (s.smsMode && s.smsCode.length < 4) {
            _uiState.value = s.copy(status = "请输入验证码")
            return
        }
        if (!s.smsMode && s.password.isEmpty()) {
            _uiState.value = s.copy(status = "请输入密码")
            return
        }
        _uiState.value = s.copy(busy = true, status = "")
        viewModelScope.launch {
            try {
                val r = withContext(Dispatchers.IO) {
                    if (_uiState.value.smsMode) {
                        AppSession.account.smsLogin(_uiState.value.mobile, _uiState.value.smsCode)
                    } else {
                        AppSession.account.passwordLogin(_uiState.value.mobile, _uiState.value.password)
                    }
                }
                if (r.isSuccess) {
                    val user = UserSession.parse(r.result)
                    if (user != null) {
                        withContext(Dispatchers.IO) { AppSession.setUser(user) }
                        _uiState.value = _uiState.value.copy(busy = false, loggedIn = true)
                        return@launch
                    }
                    _uiState.value = _uiState.value.copy(busy = false, status = "登录返回异常: 数据解析失败")
                } else {
                    _uiState.value = _uiState.value.copy(
                        busy = false, status = "登录失败: ${r.message} (code=${r.code})",
                    )
                }
            } catch (e: Exception) {
                _uiState.value = _uiState.value.copy(busy = false, status = "网络错误: ${e.message}")
            }
        }
    }
}
