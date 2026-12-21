package com.hongen.tv.ui.screen

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxHeight
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.tv.material3.Button
import androidx.tv.material3.ButtonDefaults
import androidx.tv.material3.MaterialTheme
import androidx.tv.material3.Text
import com.hongen.tv.ui.theme.BrandError
import com.hongen.tv.ui.theme.BrandPrimaryDim
import com.hongen.tv.ui.theme.BrandTextPrimary
import com.hongen.tv.ui.theme.BrandTextSecondary

/** 登录页 —— 密码/短信双模式 + 遥控数字键盘（照搬 Flutter 交互路径）。 */
@Composable
fun LoginScreen(
    onLoggedIn: () -> Unit,
    viewModel: LoginViewModel = viewModel(),
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    // 官方模式: 首个焦点按钮 LaunchedEffect(Unit) + requestFocus。
    val firstFocus = remember { FocusRequester() }
    LaunchedEffect(Unit) { firstFocus.requestFocus() }

    if (state.loggedIn) {
        LaunchedEffect(Unit) { onLoggedIn() }
    }

    Row(modifier = Modifier.fillMaxSize()) {
        // 左侧：模式切换 + 表单
        Column(
            modifier = Modifier.fillMaxHeight().weight(5f).padding(48.dp),
            horizontalAlignment = Alignment.Start,
        ) {
            Text(
                text = "洪恩识字TV · 登录",
                color = BrandTextPrimary,
                style = MaterialTheme.typography.titleLarge.copy(fontWeight = FontWeight.Bold),
            )
            Spacer(Modifier.height(16.dp))
            Row {
                Button(
                    modifier = Modifier.focusRequester(firstFocus),
                    onClick = { viewModel.switchMode(false) },
                    colors = ButtonDefaults.colors(
                        containerColor = if (!state.smsMode) BrandPrimaryDim else MaterialTheme.colorScheme.surface,
                    ),
                ) { Text("密码登录", color = BrandTextPrimary) }
                Spacer(Modifier.width(16.dp))
                Button(
                    onClick = { viewModel.switchMode(true) },
                    colors = ButtonDefaults.colors(
                        containerColor = if (state.smsMode) BrandPrimaryDim else MaterialTheme.colorScheme.surface,
                    ),
                ) { Text("短信登录", color = BrandTextPrimary) }
            }
            Spacer(Modifier.height(20.dp))
            FieldRow("手机号", maskMobile(state.mobile), state.activeField == "mobile")
            Spacer(Modifier.height(8.dp))
            if (state.smsMode) {
                FieldRow("验证码", state.smsCode, state.activeField == "code")
            } else {
                FieldRow("密码", "*".repeat(state.password.length), state.activeField == "password")
            }
            Spacer(Modifier.height(8.dp))
            if (state.status.isNotBlank()) {
                Text(
                    text = state.status,
                    color = if (state.status.startsWith("登录失败") || state.status.startsWith("发送失败")) BrandError else BrandTextSecondary,
                    style = MaterialTheme.typography.bodyMedium,
                )
            }
            Spacer(Modifier.height(16.dp))
            Row {
                if (state.smsMode) {
                    Button(onClick = { if (!state.busy) viewModel.sendSms() }) {
                        Text("发送验证码", color = BrandTextPrimary)
                    }
                    Spacer(Modifier.width(16.dp))
                }
                Button(onClick = { if (!state.busy) viewModel.submit() }) {
                    Text("登录", color = BrandTextPrimary)
                }
            }
        }

        // 右侧：遥控数字键盘
        Column(
            modifier = Modifier.fillMaxHeight().weight(4f).padding(24.dp),
        ) {
            Text("数字键盘（遥控操作）", color = BrandTextSecondary, style = MaterialTheme.typography.bodySmall)
            Spacer(Modifier.height(12.dp))
            val keys = listOf("1", "2", "3", "4", "5", "6", "7", "8", "9")
            keys.chunked(3).forEach { row ->
                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    row.forEach { key ->
                        Button(onClick = { viewModel.digit(key[0]) }, modifier = Modifier.width(72.dp)) {
                            Text(key, color = BrandTextPrimary)
                        }
                    }
                }
                Spacer(Modifier.height(12.dp))
            }
            Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                Button(onClick = { viewModel.digit('0') }, modifier = Modifier.width(72.dp)) {
                    Text("0", color = BrandTextPrimary)
                }
                Button(onClick = { viewModel.delete() }, modifier = Modifier.width(72.dp)) {
                    Text("删除", color = BrandTextPrimary)
                }
            }
        }
    }
}

@Composable
private fun FieldRow(label: String, value: String, active: Boolean) {
    Row(verticalAlignment = Alignment.CenterVertically) {
        Spacer(
            Modifier
                .width(4.dp)
                .height(if (active) 28.dp else 0.dp)
                .background(if (active) BrandPrimaryDim else androidx.compose.ui.graphics.Color.Transparent),
        )
        Spacer(Modifier.width(8.dp))
        Text(
            text = "$label: $value",
            color = if (active) BrandTextPrimary else BrandTextSecondary,
            style = MaterialTheme.typography.bodyLarge.copy(
                fontWeight = if (active) FontWeight.SemiBold else FontWeight.Normal,
            ),
        )
    }
}

private fun maskMobile(mobile: String): String =
    if (mobile.length < 7) mobile else "${mobile.take(3)}****${mobile.takeLast(4)}"
