package com.hongen.tv.ui.screen

import androidx.activity.compose.BackHandler
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.unit.dp
import androidx.tv.material3.Button
import androidx.tv.material3.ButtonDefaults
import androidx.tv.material3.MaterialTheme
import androidx.tv.material3.Text
import com.hongen.tv.data.AppSession
import com.hongen.tv.ui.component.AppBackground
import com.hongen.tv.ui.theme.BrandBackground
import com.hongen.tv.ui.theme.BrandError
import com.hongen.tv.ui.theme.BrandPrimary
import com.hongen.tv.ui.theme.BrandTextPrimary
import com.hongen.tv.ui.theme.CardShape
import com.hongen.tv.ui.theme.TvSpacing

/**
 * 设置页 —— 设备信息 / 会话 / 地区 / 时间校准 / 退出登录。
 *
 * 信息行采用官方 JetStreamCompose `AboutSection.kt` 的只读信息范式:
 * label(onSurfaceVariant + alpha) + value + border 分隔线;
 * 可交互项才用 ListItem,只读信息保持纯展示避免干扰焦点流。
 */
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

    AppBackground(contentAlignment = Alignment.TopStart) {
        Column(
            modifier = Modifier
                .fillMaxSize()
                .verticalScroll(rememberScrollState())
                .padding(TvSpacing.pagePadding),
        ) {
            Text(
                text = "设置",
                color = BrandTextPrimary,
                style = MaterialTheme.typography.headlineLarge,
            )
            Spacer(Modifier.height(24.dp))

            info.forEach { (label, value) ->
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Text(
                        text = label,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                        style = MaterialTheme.typography.labelLarge,
                        modifier = Modifier.width(200.dp).alpha(0.8f),
                    )
                    Text(
                        text = value,
                        color = BrandTextPrimary,
                        style = MaterialTheme.typography.bodyLarge,
                    )
                }
                Spacer(Modifier.height(8.dp))
                Box(
                    Modifier
                        .fillMaxWidth()
                        .height(1.dp)
                        .background(MaterialTheme.colorScheme.border.copy(alpha = 0.4f)),
                )
                Spacer(Modifier.height(8.dp))
            }

            Spacer(Modifier.height(TvSpacing.sectionGap))
            Row(horizontalArrangement = androidx.compose.foundation.layout.Arrangement.spacedBy(16.dp)) {
                if (AppSession.isLoggedIn) {
                    Button(
                        onClick = {
                            AppSession.user?.let { runCatching { AppSession.account.logout(it.uid.toInt(), it.utoken) } }
                            AppSession.setUser(null)
                            onLoggedOut()
                        },
                        shape = ButtonDefaults.shape(shape = CardShape),
                        colors = ButtonDefaults.colors(
                            containerColor = BrandError,
                            contentColor = BrandBackground,
                            focusedContainerColor = BrandError,
                            focusedContentColor = BrandBackground,
                        ),
                        scale = ButtonDefaults.scale(focusedScale = 1f),
                    ) { Text("退出登录", style = MaterialTheme.typography.titleSmall) }
                }
                Button(
                    onClick = onBack,
                    shape = ButtonDefaults.shape(shape = CardShape),
                    colors = ButtonDefaults.colors(
                        containerColor = BrandPrimary,
                        contentColor = BrandBackground,
                        focusedContainerColor = BrandPrimary,
                        focusedContentColor = BrandBackground,
                    ),
                    scale = ButtonDefaults.scale(focusedScale = 1f),
                ) { Text("返回", style = MaterialTheme.typography.titleSmall) }
            }
        }
    }
}
