package com.hongen.tv.ui.screen

import androidx.compose.animation.animateColorAsState
import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.background
import androidx.compose.foundation.interaction.MutableInteractionSource
import androidx.compose.foundation.interaction.collectIsFocusedAsState
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.text.BasicTextField
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.tv.material3.Border
import androidx.tv.material3.Button
import androidx.tv.material3.ButtonDefaults
import androidx.tv.material3.ClickableSurfaceDefaults
import androidx.tv.material3.LocalContentColor
import androidx.tv.material3.MaterialTheme
import androidx.tv.material3.Surface
import androidx.tv.material3.Text
import com.hongen.tv.ui.theme.BrandBackground
import com.hongen.tv.ui.theme.BrandError
import com.hongen.tv.ui.theme.BrandPrimary
import com.hongen.tv.ui.theme.BrandSurfaceFocused
import com.hongen.tv.ui.theme.BrandTextPrimary
import com.hongen.tv.ui.theme.BrandTextSecondary
import com.hongen.tv.ui.theme.CardShape

/**
 * 登录页 —— 严格对照官方示例的 TV UI 范式:
 * - 背景/居中容器: Jetcaster tv `BackgroundContainer` 渐变 scrim + 居中对齐
 * - 输入框: JetStreamCompose `SearchScreen` 的 Surface + BasicTextField + decorationBox + 焦点边框动画
 * - 按钮: 官方 `ButtonDefaults.colors/shape/border/scale` (AccountsSectionDialogButton / WatchNowButton)
 * - 模式切换: 官方 selected/focused 配色 (ProfileScreen ListItem selected 思路)
 * - 数字键盘: 官方 Button 统一材质网格
 */
@Composable
fun LoginScreen(
    onLoggedIn: () -> Unit,
    viewModel: LoginViewModel = viewModel(),
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()

    // 官方模式: 首个可聚焦元素 LaunchedEffect(Unit) + requestFocus。
    val firstFocus = remember { FocusRequester() }
    LaunchedEffect(Unit) { firstFocus.requestFocus() }

    if (state.loggedIn) {
        LaunchedEffect(Unit) { onLoggedIn() }
    }

    // 背景: Jetcaster tv BackgroundContainer 的渐变 scrim 思路(不依赖远程封面图)。
    Box(
        modifier = Modifier
            .fillMaxSize()
            .background(
                Brush.linearGradient(
                    colors = listOf(BrandBackground, BrandSurfaceFocused, BrandBackground),
                ),
            ),
        contentAlignment = Alignment.Center,
    ) {
        Row(
            modifier = Modifier
                .fillMaxSize()
                // TV 1080p 安全区(overscan): 官方 OverScanMargin 左右 48dp / 上下 24dp。
                .padding(horizontal = 64.dp, vertical = 32.dp),
            horizontalArrangement = Arrangement.Center,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            // ---- 左栏: 品牌 + 表单 ----
            Column(
                modifier = Modifier.width(560.dp),
                verticalArrangement = Arrangement.Center,
            ) {
                // 品牌标识: 官方 Logo + 标题组合思路。
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Box(
                        modifier = Modifier
                            .size(72.dp)
                            .background(BrandPrimary, CircleShape),
                        contentAlignment = Alignment.Center,
                    ) {
                        Text(
                            text = "洪",
                            color = BrandBackground,
                            style = MaterialTheme.typography.displaySmall,
                            fontWeight = FontWeight.Bold,
                        )
                    }
                    Spacer(Modifier.width(20.dp))
                    Column {
                        Text(
                            text = "洪恩识字 TV",
                            color = BrandTextPrimary,
                            style = MaterialTheme.typography.headlineMedium,
                        )
                        Text(
                            text = "登录以继续观看",
                            color = BrandTextSecondary,
                            style = MaterialTheme.typography.bodyMedium,
                        )
                    }
                }

                Spacer(Modifier.height(36.dp))

                // 模式切换: 官方 selected/focused 配色。
                Row(horizontalArrangement = Arrangement.spacedBy(16.dp)) {
                    ModeButton(
                        text = "密码登录",
                        selected = !state.smsMode,
                        onClick = { viewModel.switchMode(false) },
                        modifier = Modifier.focusRequester(firstFocus),
                    )
                    ModeButton(
                        text = "短信登录",
                        selected = state.smsMode,
                        onClick = { viewModel.switchMode(true) },
                    )
                }

                Spacer(Modifier.height(28.dp))

                // 输入框: 照搬 JetStream SearchScreen 的 Surface + BasicTextField。
                val mobileFieldFocus = remember { FocusRequester() }
                val secretFieldFocus = remember { FocusRequester() }
                LoginTextField(
                    label = "手机号",
                    value = maskMobile(state.mobile),
                    placeholder = "请输入 11 位手机号",
                    active = state.activeField == "mobile",
                    focusRequester = mobileFieldFocus,
                )
                Spacer(Modifier.height(16.dp))
                if (state.smsMode) {
                    LoginTextField(
                        label = "验证码",
                        value = state.smsCode,
                        placeholder = "请输入验证码",
                        active = state.activeField == "code",
                        focusRequester = secretFieldFocus,
                    )
                } else {
                    LoginTextField(
                        label = "密码",
                        value = "*".repeat(state.password.length),
                        placeholder = "请输入密码",
                        active = state.activeField == "password",
                        focusRequester = secretFieldFocus,
                    )
                }

                // 状态提示: 官方 error color 语义。
                if (state.status.isNotBlank()) {
                    Spacer(Modifier.height(16.dp))
                    Text(
                        text = state.status,
                        color = if (state.status.startsWith("登录失败") || state.status.startsWith("发送失败")) {
                            BrandError
                        } else {
                            BrandTextSecondary
                        },
                        style = MaterialTheme.typography.bodyMedium,
                    )
                }

                Spacer(Modifier.height(28.dp))

                // 提交按钮: 官方 ButtonDefaults 配色。
                Row(horizontalArrangement = Arrangement.spacedBy(16.dp)) {
                    if (state.smsMode) {
                        PrimaryButton(text = "发送验证码", onClick = { if (!state.busy) viewModel.sendSms() })
                    }
                    PrimaryButton(text = "登录", onClick = { if (!state.busy) viewModel.submit() })
                }
            }

            Spacer(Modifier.width(72.dp))

            // ---- 右栏: 遥控数字键盘(官方 Button 统一材质网格) ----
            Column(
                modifier = Modifier.width(360.dp),
                verticalArrangement = Arrangement.Center,
                horizontalAlignment = Alignment.CenterHorizontally,
            ) {
                Text(
                    text = "遥控器数字键盘",
                    color = BrandTextSecondary,
                    style = MaterialTheme.typography.titleSmall,
                )
                Spacer(Modifier.height(20.dp))
                val keys = listOf("1", "2", "3", "4", "5", "6", "7", "8", "9")
                keys.chunked(3).forEach { row ->
                    Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                        row.forEach { key ->
                            KeyButton(text = key, onClick = { viewModel.digit(key[0]) })
                        }
                    }
                    Spacer(Modifier.height(12.dp))
                }
                Row(horizontalArrangement = Arrangement.spacedBy(12.dp)) {
                    KeyButton(text = "0", onClick = { viewModel.digit('0') })
                    KeyButton(text = "删除", onClick = { viewModel.delete() })
                }
            }
        }
    }
}

/** 模式切换按钮 —— 官方 selected/focused 配色(ProfileScreen ListItem selected 思路)。 */
@Composable
private fun ModeButton(
    text: String,
    selected: Boolean,
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
) {
    Button(
        onClick = onClick,
        modifier = modifier,
        shape = ButtonDefaults.shape(shape = CardShape),
        colors = ButtonDefaults.colors(
            containerColor = if (selected) BrandPrimary else BrandSurfaceFocused,
            contentColor = if (selected) BrandBackground else BrandTextPrimary,
            focusedContainerColor = BrandPrimary,
            focusedContentColor = BrandBackground,
        ),
        scale = ButtonDefaults.scale(focusedScale = 1f),
    ) {
        Text(text = text, style = MaterialTheme.typography.titleSmall)
    }
}

/** 主操作按钮 —— 照搬官方 WatchNowButton / AccountsSectionDialogButton。 */
@Composable
private fun PrimaryButton(text: String, onClick: () -> Unit, modifier: Modifier = Modifier) {
    Button(
        onClick = onClick,
        modifier = modifier,
        shape = ButtonDefaults.shape(shape = CardShape),
        colors = ButtonDefaults.colors(
            containerColor = BrandPrimary,
            contentColor = BrandBackground,
            focusedContainerColor = BrandPrimary,
            focusedContentColor = BrandBackground,
        ),
        scale = ButtonDefaults.scale(focusedScale = 1f),
    ) {
        Text(text = text, style = MaterialTheme.typography.titleSmall)
    }
}

/** 数字键盘按钮 —— 官方 Button 统一材质,弱化容器色避免喧宾夺主。 */
@Composable
private fun KeyButton(text: String, onClick: () -> Unit, modifier: Modifier = Modifier) {
    Button(
        onClick = onClick,
        modifier = modifier.size(width = 96.dp, height = 56.dp),
        shape = ButtonDefaults.shape(shape = CardShape),
        colors = ButtonDefaults.colors(
            containerColor = BrandSurfaceFocused,
            contentColor = BrandTextPrimary,
            focusedContainerColor = BrandPrimary,
            focusedContentColor = BrandBackground,
        ),
        scale = ButtonDefaults.scale(focusedScale = 1f),
    ) {
        Text(text = text, style = MaterialTheme.typography.titleMedium)
    }
}

/**
 * 输入框 —— 严格照搬官方 JetStreamCompose/SearchScreen.kt 的
 * Surface + BasicTextField + decorationBox + 焦点边框动画。
 */
@Composable
private fun LoginTextField(
    label: String,
    value: String,
    placeholder: String,
    active: Boolean,
    focusRequester: FocusRequester,
    modifier: Modifier = Modifier,
) {
    val interactionSource = remember { MutableInteractionSource() }
    val isFocused by interactionSource.collectIsFocusedAsState()

    Surface(
        shape = ClickableSurfaceDefaults.shape(shape = CardShape),
        scale = ClickableSurfaceDefaults.scale(focusedScale = 1f),
        colors = ClickableSurfaceDefaults.colors(
            containerColor = BrandSurfaceFocused,
            focusedContainerColor = BrandSurfaceFocused,
            pressedContainerColor = BrandSurfaceFocused,
            focusedContentColor = BrandTextPrimary,
            pressedContentColor = BrandTextPrimary,
        ),
        border = ClickableSurfaceDefaults.border(
            focusedBorder = Border(
                border = BorderStroke(
                    width = if (isFocused || active) 2.dp else 1.dp,
                    color = animateColorAsState(
                        targetValue = if (isFocused || active) BrandPrimary else MaterialTheme.colorScheme.border,
                        label = "fieldBorder",
                    ).value,
                ),
                shape = CardShape,
            ),
        ),
        tonalElevation = 2.dp,
        modifier = modifier.fillMaxWidth(),
        onClick = { focusRequester.requestFocus() },
    ) {
        BasicTextField(
            value = value,
            onValueChange = { /* 输入完全由遥控数字键盘驱动,不走软键盘 */ },
            readOnly = true,
            singleLine = true,
            decorationBox = { inner ->
                Row(
                    modifier = Modifier.padding(vertical = 18.dp, horizontal = 20.dp),
                    verticalAlignment = Alignment.CenterVertically,
                ) {
                    Text(
                        text = label,
                        color = BrandTextSecondary,
                        style = MaterialTheme.typography.bodyMedium,
                        modifier = Modifier.width(72.dp),
                    )
                    Box(modifier = Modifier.weight(1f)) {
                        inner()
                        if (value.isEmpty()) {
                            Text(
                                text = placeholder,
                                style = MaterialTheme.typography.titleSmall,
                                color = BrandTextSecondary,
                                modifier = Modifier.alpha(0.6f),
                            )
                        }
                    }
                }
            },
            modifier = Modifier
                .fillMaxWidth()
                .padding(vertical = 4.dp, horizontal = 8.dp)
                .focusRequester(focusRequester),
            cursorBrush = Brush.verticalGradient(
                colors = listOf(LocalContentColor.current, LocalContentColor.current),
            ),
            textStyle = MaterialTheme.typography.titleSmall.copy(color = BrandTextPrimary),
            interactionSource = interactionSource,
        )
    }
}

private fun maskMobile(mobile: String): String =
    if (mobile.length < 7) mobile else "${mobile.take(3)}****${mobile.takeLast(4)}"
