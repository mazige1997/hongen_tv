package com.hongen.tv.ui.component

import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.core.animateFloatAsState
import androidx.compose.foundation.focusGroup
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.itemsIndexed
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.ExperimentalComposeUiApi
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.alpha
import androidx.compose.ui.focus.FocusRequester
import androidx.compose.ui.focus.focusProperties
import androidx.compose.ui.focus.focusRequester
import androidx.compose.ui.focus.focusRestorer
import androidx.compose.ui.focus.onFocusChanged
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import androidx.tv.material3.MaterialTheme
import androidx.tv.material3.Text
import com.hongen.tv.data.ContentItem
import com.hongen.tv.ui.navigation.focusOnInitialVisibility

/**
 * 内容行 —— 照搬官方 JetStreamCompose/presentation/common/MoviesRow.kt:
 * LazyRow + FocusRequester.createRefs() + focusRestorer + focusGroup + AnimatedContent。
 */
@OptIn(ExperimentalComposeUiApi::class)
@Composable
fun MediaRow(
    items: List<ContentItem>,
    modifier: Modifier = Modifier,
    title: String? = null,
    startPadding: androidx.compose.ui.unit.Dp = 58.dp,
    endPadding: androidx.compose.ui.unit.Dp = 58.dp,
    /** 卡片固定宽度 —— 对标 Jetcaster CardWidth.large=268dp;LazyRow item 无父宽约束,
     *  必须用固定 width 而非 fillMaxWidth,否则坍缩成内容最小宽度(图标大小)。 */
    cardWidth: androidx.compose.ui.unit.Dp = 240.dp,
    cardAspectRatio: Float = 16f / 9f,
    onItemSelected: (ContentItem) -> Unit = {},
    /** TV 首屏焦点兜底: 数据未到时遥控也有焦点。 */
    autofocusFirst: Boolean = false,
) {
    val (lazyRow, firstItem) = remember { FocusRequester.createRefs() }
    val firstFocusDone = remember { mutableStateOf(false) }

    Column(modifier = modifier.focusGroup()) {
        if (title != null) {
            Text(
                text = title,
                style = MaterialTheme.typography.headlineLarge,
                modifier = Modifier.alpha(1f).padding(start = startPadding, top = 16.dp, bottom = 16.dp),
            )
        }
        AnimatedContent(targetState = items, label = "") { state ->
            LazyRow(
                contentPadding = PaddingValues(start = startPadding, end = endPadding),
                horizontalArrangement = Arrangement.spacedBy(20.dp),
                modifier = Modifier.focusRequester(lazyRow).focusRestorer { firstItem },
            ) {
                itemsIndexed(state, key = { _, item -> item.title + "#" + itHash(item) }) { index, item ->
                    var isFocused by remember { mutableStateOf(false) }
                    // 官方模式: 首个 item 挂 firstItem 供 focusRestorer 复用;
                    // autofocusFirst 时用 onPlaced 焦点(与 firstItem 同一 requester,避免重复注册)。
                    val itemModifier = if (index == 0) {
                        if (autofocusFirst) {
                            Modifier.focusOnInitialVisibility(firstFocusDone, firstItem)
                        } else {
                            Modifier.focusRequester(firstItem)
                        }
                    } else Modifier
                    MediaCard(
                        onClick = { lazyRow.saveFocusedChild(); onItemSelected(item) },
                        title = {
                            val titleAlpha by animateFloatAsState(targetValue = if (isFocused) 1f else 0f, label = "")
                            Text(
                                text = item.title,
                                style = MaterialTheme.typography.bodyMedium,
                                textAlign = TextAlign.Center,
                                maxLines = 1,
                                overflow = TextOverflow.Ellipsis,
                                modifier = Modifier.alpha(titleAlpha).fillMaxWidth().padding(top = 4.dp),
                            )
                        },
                        modifier = itemModifier
                            .width(cardWidth)
                            .onFocusChanged { isFocused = it.isFocused }
                            .focusProperties { left = if (index == 0) FocusRequester.Cancel else FocusRequester.Default },
                    ) {
                        PosterImage(item, Modifier.aspectRatio(cardAspectRatio).fillMaxWidth())
                    }
                }
            }
        }
    }
}

private fun itHash(item: ContentItem): Int = item.title.hashCode() * 31 + item.subtitle.hashCode()
