package com.hongen.tv.ui.screen

import androidx.compose.foundation.layout.Box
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
import com.hongen.tv.data.AppSession
import com.hongen.tv.data.ContentItem
import com.hongen.tv.data.VideoSource
import com.hongen.tv.ui.component.AppBackground
import com.hongen.tv.ui.component.Loading
import com.hongen.tv.ui.component.MediaRow
import com.hongen.tv.ui.theme.BrandError
import com.hongen.tv.ui.theme.BrandTextPrimary
import com.hongen.tv.ui.theme.BrandTextSecondary
import com.hongen.tv.ui.theme.TvSpacing

/** 首页 —— 内容浏览 + 广播消息 + 运营入口。 */
@Composable
fun HomeScreen(
    onPlay: (String, VideoSource) -> Unit,
    onSettings: () -> Unit,
    onLogin: () -> Unit,
    viewModel: HomeViewModel = viewModel(),
) {
    val state by viewModel.uiState.collectAsStateWithLifecycle()
    // 观察登录态版本: 登录/登出后重组顶栏并重新加载账户相关内容(商城/权益)。
    val authVersion by AppSession.authFlow

    // authVersion 在 AppSession.init 时已 >=1,首个 effect 即首次加载;登录/登出后自增触发重新加载。
    LaunchedEffect(authVersion) { viewModel.load() }

    Column(modifier = Modifier.fillMaxSize()) {
        // 顶部栏 —— 对齐官方 DashboardTopBar 的 TabRow 思路（此处为品牌+设置/刷新入口）
        Row(
            modifier = Modifier.padding(
                horizontal = TvSpacing.overscanHorizontal,
                vertical = TvSpacing.overscanVertical,
            ),
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text("洪恩识字TV", color = BrandTextPrimary, style = MaterialTheme.typography.titleLarge)
            Spacer(Modifier.width(16.dp))
            if (AppSession.isLoggedIn) {
                Text(
                    "UID ${AppSession.user?.uid}",
                    color = BrandTextSecondary,
                    style = MaterialTheme.typography.bodyMedium,
                )
            } else {
                // 游客模式: 登录是可选的账户入口,内容无需登录即可浏览。
                Button(onClick = onLogin) { Text("登录", color = BrandTextPrimary) }
            }
            if (AppSession.regionName.isNotBlank()) {
                Spacer(Modifier.width(16.dp))
                Text(AppSession.regionName, color = BrandTextSecondary, style = MaterialTheme.typography.bodySmall)
            }
            Spacer(Modifier.weight(1f))
            Button(onClick = { viewModel.load() }) { Text("刷新", color = BrandTextPrimary) }
            Spacer(Modifier.width(16.dp))
            Button(onClick = onSettings) { Text("设置", color = BrandTextPrimary) }
        }

        Box(modifier = Modifier.fillMaxSize().verticalScroll(rememberScrollState())) {
            Column {
                MediaRow(
                    title = "动画 · 视频",
                    items = builtInMedia(),
                    onItemSelected = { item -> handleMedia(item, onPlay) },
                    autofocusFirst = true, // 首行兜底: 推荐数据未到时遥控也有焦点
                )
                if (state.messages.isNotEmpty()) {
                    Text(
                        "消息: ${state.messages.take(2).joinToString(" | ")}",
                        color = BrandTextSecondary,
                        modifier = Modifier.padding(horizontal = TvSpacing.overscanHorizontal, vertical = 8.dp),
                    )
                }
                if (state.recommend.isNotEmpty()) {
                    MediaRow(title = "推荐内容", items = state.recommend, onItemSelected = {})
                }
                if (AppSession.isLoggedIn && state.mall.isNotEmpty()) {
                    MediaRow(title = "商城", items = state.mall, onItemSelected = {})
                }
                if (AppSession.isLoggedIn) {
                    MediaRow(
                        title = "我的权益",
                        items = listOf(
                            ContentItem("权益查询", "get_user_benefit"),
                            ContentItem("兑换记录", "redeem_user_benefit"),
                        ),
                        onItemSelected = {},
                    )
                }
                if (state.status.isNotBlank()) {
                    Text(
                        state.status,
                        color = BrandError,
                        modifier = Modifier.padding(horizontal = TvSpacing.overscanHorizontal, vertical = 8.dp),
                    )
                }
                if (state.loading) Loading(Modifier.height(60.dp))
                Spacer(Modifier.height(28.dp))
            }
        }
    }
}

private fun builtInMedia(): List<ContentItem> = listOf(
    ContentItem("购买引导动画", "内置动画", "asset:media/guide_video.mp4"),
    ContentItem("商城促销视频", "内置视频", "asset:media/promotion.mp4"),
    ContentItem("设置引导动画", "内置动画", "asset:media/jgz_setting.mp4"),
)

private fun handleMedia(item: ContentItem, onPlay: (String, VideoSource) -> Unit) {
    val payload = item.payload as? String ?: return
    when {
        payload.startsWith("asset:") -> onPlay(item.title, VideoSource.Asset(payload.removePrefix("asset:")))
        payload.startsWith("http") -> onPlay(item.title, VideoSource.Network(payload))
        payload.startsWith("file:") -> onPlay(item.title, VideoSource.File(payload.removePrefix("file:")))
    }
}
