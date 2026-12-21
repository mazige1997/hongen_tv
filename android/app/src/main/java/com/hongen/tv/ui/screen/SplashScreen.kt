package com.hongen.tv.ui.screen

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.remember
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.tv.material3.Button
import androidx.tv.material3.MaterialTheme
import androidx.tv.material3.Text
import com.hongen.tv.ui.component.AppBackground
import com.hongen.tv.ui.theme.BrandBackground
import com.hongen.tv.ui.theme.BrandPrimary
import com.hongen.tv.ui.theme.BrandTextPrimary
import com.hongen.tv.ui.theme.BrandTextSecondary
import com.hongen.tv.ui.theme.TvSpacing

/** 启动页 —— 初始化序列 + 错误重试（重试按钮可聚焦）。 */
@Composable
fun SplashScreen(
    onReady: (loggedIn: Boolean) -> Unit,
    viewModel: SplashViewModel = viewModel(),
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    val retryFocus = remember { FocusRequester() }
    LaunchedEffect(state.error) { if (state.error != null) retryFocus.requestFocus() }

    LaunchedEffect(Unit) { viewModel.boot() }
    LaunchedEffect(state.done) {
        if (state.done) onReady(state.loggedIn)
    }

    AppBackground {
        Column(
            modifier = Modifier.fillMaxSize().padding(TvSpacing.pagePadding),
            verticalArrangement = Arrangement.Center,
            horizontalAlignment = Alignment.CenterHorizontally,
        ) {
            Box(
                modifier = Modifier
                    .size(120.dp)
                    .background(BrandPrimary, CircleShape),
                contentAlignment = Alignment.Center,
            ) {
                // 深色字在橙色圆上,对比度优于浅色字(BRAND 背景色 = onPrimary 语义)。
                Text(text = "洪", color = BrandBackground, style = MaterialTheme.typography.displayLarge)
            }
            Spacer(Modifier.height(28.dp))
            Text(text = state.status, color = BrandTextSecondary, style = MaterialTheme.typography.bodyLarge)
            if (state.error != null) {
                Spacer(Modifier.height(16.dp))
                Text(text = state.error!!, color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodyMedium)
                Spacer(Modifier.height(16.dp))
                Button(onClick = { viewModel.boot() }, modifier = Modifier.focusRequester(retryFocus)) {
                    Text("重试", color = BrandTextPrimary)
                }
            }
        }
    }
}
