package com.hongen.tv.ui.screen

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.tv.material3.Button
import androidx.tv.material3.MaterialTheme
import androidx.tv.material3.Text
import com.hongen.tv.data.AppSession
import com.hongen.tv.ui.theme.BrandError
import com.hongen.tv.ui.theme.BrandTextPrimary
import com.hongen.tv.ui.theme.BrandTextSecondary

/** 设置页 —— 设备信息 / 会话 / 地区 / 时间校准 / 退出登录 / 退出应用。 */
@Composable
fun SettingsScreen(
    onLoggedOut: () -> Unit,
    onBack: () -> Unit,
) {
    // 官方模式: 详情页 BackHandler(onBack) 逐层返回。
    BackHandler(onBack = onBack)
    val info = listOf(
        "设备ID" to AppSession.gp.deviceId,
        "sessionId" to AppSession.gp.sessionId,
        "渠道" to AppSession.gp.appChannel,
        "SDK版本" to AppSession.gp.sdkVersion,
        "客户端版本" to "4.5.3",
        "地区" to AppSession.regionName.ifEmpty { "未获取" },
        "时间校准" to if (AppSession.gp.calibrated) "已校准" else "未校准",
        "登录态" to if (AppSession.isLoggedIn) "UID ${AppSession.user?.uid}" else "未登录",
        "本地库" to "data_log.db / data_sync.db",
    )

    Column(
        modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState()).padding(48.dp),
    ) {
        Text("设置", color = BrandTextPrimary, style = MaterialTheme.typography.titleLarge)
        Spacer(Modifier.height(24.dp))
        info.forEach { (label, value) ->
            Row {
                Text(label, color = BrandTextSecondary, style = MaterialTheme.typography.bodyLarge, modifier = Modifier.width(180.dp))
                Text(value, color = BrandTextPrimary, style = MaterialTheme.typography.bodyLarge)
            }
            Spacer(Modifier.height(12.dp))
        }
        Spacer(Modifier.height(24.dp))
        if (AppSession.isLoggedIn) {
            Button(
                onClick = {
                    AppSession.user?.let { runCatching { AppSession.account.logout(it.uid.toInt(), it.utoken) } }
                    AppSession.setUser(null)
                    onLoggedOut()
                },
                colors = androidx.tv.material3.ButtonDefaults.colors(containerColor = BrandError),
            ) { Text("退出登录", color = BrandTextPrimary) }
            Spacer(Modifier.height(16.dp))
        }
        Button(onClick = onBack) { Text("返回", color = BrandTextPrimary) }
    }
}
