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
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.unit.dp
import androidx.lifecycle.compose.collectAsStateWithLifecycle
import androidx.lifecycle.viewmodel.compose.viewModel
import androidx.tv.material3.Button
import androidx.tv.material3.MaterialTheme
import androidx.tv.material3.Text
import com.hongen.tv.ui.theme.BrandPrimary
import com.hongen.tv.ui.theme.BrandTextPrimary
import com.hongen.tv.ui.theme.BrandTextSecondary

/** 启动页 —— 初始化序列 + 错误重试（重试按钮可聚焦,对应 Flutter TvFocusable）。 */
@Composable
fun SplashScreen(
    onReady: (loggedIn: Boolean) -> Unit,
    viewModel: SplashViewModel = viewModel(),
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()

    LaunchedEffect(Unit) { viewModel.boot() }
    LaunchedEffect(state.done) {
        if (state.done) onReady(state.loggedIn)
    }

    Column(
        modifier = Modifier.fillMaxSize().padding(48.dp),
        verticalArrangement = Arrangement.Center,
        horizontalAlignment = Alignment.CenterHorizontally,
    ) {
        Box(
            modifier = Modifier
                .size(120.dp)
                .background(BrandPrimary, androidx.compose.foundation.shape.CircleShape),
            contentAlignment = Alignment.Center,
        ) {
            Text(text = "洪", color = BrandTextPrimary, style = MaterialTheme.typography.displayLarge)
        }
        Spacer(Modifier.height(28.dp))
        Text(text = state.status, color = BrandTextSecondary, style = MaterialTheme.typography.bodyLarge)
        if (state.error != null) {
            Spacer(Modifier.height(16.dp))
            Text(text = state.error!!, color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodyMedium)
            Spacer(Modifier.height(16.dp))
            Button(onClick = { viewModel.boot() }) {
                Text("重试", color = BrandTextPrimary)
            }
        }
    }
}
