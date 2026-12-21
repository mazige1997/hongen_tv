package com.hongen.tv.ui.screen

import android.content.Context
import android.net.Uri
import androidx.activity.compose.BackHandler
import androidx.compose.foundation.focusable
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.unit.dp
import androidx.media3.common.C
import androidx.media3.common.MediaItem
import androidx.media3.common.Player
import androidx.media3.common.util.UnstableApi
import androidx.media3.datasource.DefaultDataSource
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.exoplayer.source.ProgressiveMediaSource
import androidx.media3.ui.compose.PlayerSurface
import androidx.media3.ui.compose.SURFACE_TYPE_TEXTURE_VIEW
import androidx.media3.ui.compose.modifiers.resizeWithContentScale
import androidx.tv.material3.MaterialTheme
import androidx.tv.material3.Text
import com.hongen.tv.data.VideoSource
import com.hongen.tv.ui.component.CinematicScrim
import com.hongen.tv.ui.navigation.handleDPadKeyEvents

/** 播放器实例 —— 照搬官方 JetStreamCompose/rememberPlayer.kt:
 * remember 持有单一 ExoPlayer,seek 步进(官方 10ms),裁剪缩放。
 */
@androidx.annotation.OptIn(UnstableApi::class)
@Composable
fun rememberPlayer(context: Context) = remember {
    ExoPlayer.Builder(context)
        .setSeekForwardIncrementMs(10)
        .setSeekBackIncrementMs(10)
        .setMediaSourceFactory(
            ProgressiveMediaSource.Factory(DefaultDataSource.Factory(context)),
        )
        .setVideoScalingMode(C.VIDEO_SCALING_MODE_SCALE_TO_FIT_WITH_CROPPING)
        .build()
        .apply {
            playWhenReady = true
            repeatMode = Player.REPEAT_MODE_OFF
        }
}

/** 播放页 —— 官方 PlayerSurface + D-pad 控制 (确认=播放/暂停,左右=快进/快退,BACK=退出)。 */
@androidx.annotation.OptIn(UnstableApi::class)
@Composable
fun PlayerScreen(
    title: String,
    source: VideoSource,
    onBack: () -> Unit,
) {
    val context = LocalContext.current
    val exoPlayer = rememberPlayer(context)
    var controlsVisible by remember { mutableStateOf(true) }

    val uri = when (source) {
        is VideoSource.Asset -> "asset:///${source.path.trimStart('/')}"
        is VideoSource.Network -> source.url
        is VideoSource.File -> Uri.fromFile(java.io.File(source.path)).toString()
    }

    LaunchedEffect(exoPlayer, uri) {
        exoPlayer.setMediaItem(MediaItem.fromUri(uri))
        exoPlayer.prepare()
        exoPlayer.playWhenReady = true
    }
    DisposableEffect(exoPlayer) {
        onDispose { exoPlayer.release() }
    }
    BackHandler(onBack = onBack)

    Box(
        Modifier
            .fillMaxSize()
            .handleDPadKeyEvents(
                onLeft = { exoPlayer.seekBack() },
                onRight = { exoPlayer.seekForward() },
                onUp = { controlsVisible = true },
                onDown = { controlsVisible = true },
                onEnter = {
                    if (exoPlayer.isPlaying) exoPlayer.pause() else exoPlayer.play()
                    controlsVisible = true
                },
            )
            .focusable(),
    ) {
        PlayerSurface(
            player = exoPlayer,
            surfaceType = SURFACE_TYPE_TEXTURE_VIEW,
            modifier = Modifier
                .fillMaxSize()
                .resizeWithContentScale(
                    contentScale = ContentScale.Fit,
                    sourceSizeDp = null,
                ),
        )

        // 官方 CinematicBackground scrim: 保证标题/提示在亮色视频上可读。
        CinematicScrim()
        Text(
            text = title,
            color = androidx.compose.ui.graphics.Color.White,
            style = MaterialTheme.typography.titleLarge,
            modifier = Modifier.align(Alignment.TopStart).padding(48.dp),
        )
        if (controlsVisible) {
            Text(
                text = "确认=播放/暂停 · 左右=快进/快退 · BACK=退出",
                color = androidx.compose.ui.graphics.Color.White,
                style = MaterialTheme.typography.bodyMedium,
                modifier = Modifier.align(Alignment.BottomCenter).padding(48.dp),
            )
        }
    }
}
