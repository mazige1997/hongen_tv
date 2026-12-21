package com.hongen.tv.ui.component

import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.runtime.Composable
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.layout.ContentScale
import androidx.tv.material3.Icon
import androidx.tv.material3.MaterialTheme
import coil.compose.AsyncImage
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.PlayCircle
import com.hongen.tv.data.ContentItem

/**
 * 海报图 —— 照搬官方 JetStreamCompose/presentation/common/PosterImage.kt (coil AsyncImage)。
 * 无远程封面时回退为品牌色占位 + 播放图标。
 */
@Composable
fun PosterImage(item: ContentItem, modifier: Modifier = Modifier) {
    val url = item.payload as? String
    if (url != null && (url.startsWith("http://") || url.startsWith("https://"))) {
        AsyncImage(
            model = url,
            contentDescription = item.title,
            contentScale = ContentScale.Crop,
            modifier = modifier,
        )
    } else {
        Box(
            modifier = modifier.background(MaterialTheme.colorScheme.surfaceVariant),
            contentAlignment = Alignment.Center,
        ) {
            Icon(
                Icons.Default.PlayCircle,
                contentDescription = item.title,
                modifier = Modifier.fillMaxSize(0.4f),
            )
        }
    }
}
