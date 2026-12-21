package com.hongen.tv.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import com.hongen.tv.ui.theme.BrandBackground
import com.hongen.tv.ui.theme.BrandSurfaceFocused

/**
 * 全屏品牌渐变背景 —— 对标 Jetcaster tv `BackgroundContainer` 的渐变 scrim 思路,
 * 不依赖远程封面图。所有主屏(启动/登录/首页/设置)共用,保证视觉一致。
 */
@Composable
fun AppBackground(
    modifier: Modifier = Modifier,
    contentAlignment: Alignment = Alignment.Center,
    content: @Composable BoxScope.() -> Unit,
) {
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(
                Brush.linearGradient(
                    colors = listOf(BrandBackground, BrandSurfaceFocused, BrandBackground),
                ),
            ),
        contentAlignment = contentAlignment,
        content = content,
    )
}

/**
 * 电影感底部渐变遮罩 —— 逐行照搬官方 JetStreamCompose
 * `videoPlayer/components/VideoPlayerOverlay.CinematicBackground`,
 * 保证播放器标题/控制提示在亮色视频上仍可读。
 */
@Composable
fun CinematicScrim(modifier: Modifier = Modifier) {
    Box(
        modifier = modifier
            .fillMaxSize()
            .background(
                Brush.verticalGradient(
                    listOf(
                        androidx.compose.ui.graphics.Color.Black.copy(alpha = 0.1f),
                        androidx.compose.ui.graphics.Color.Black.copy(alpha = 0.8f),
                    ),
                ),
            ),
    )
}
