package com.hongen.tv.ui.theme

import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.ui.unit.Dp
import androidx.compose.ui.unit.dp

/**
 * TV 统一间距体系 —— 结构对标官方示例:
 * - JetStreamCompose `DashboardScreen.ParentPadding = PaddingValues(vertical=16, horizontal=58)`
 * - Jetcaster tv `JetcasterAppDefaults.OverScanMargin(start/end=48, top/bottom=24)`
 *
 * 电视 10-foot UI 必须留出 overscan 安全区,且全 app 用同一套常量,避免各屏硬编码漂移。
 */
object TvSpacing {
    /** 页面级 overscan 边距(横向 58dp 对齐 JetStream ParentPadding,纵向 24dp 对齐 Jetcaster)。 */
    val overscanHorizontal: Dp = 58.dp
    val overscanVertical: Dp = 24.dp

    val pagePadding = PaddingValues(
        horizontal = overscanHorizontal,
        vertical = overscanVertical,
    )

    /** 内容行之间的间距(对齐 Jetcaster GapSettings.section=large)。 */
    val sectionGap: Dp = 28.dp
    val itemGap: Dp = 16.dp
    val childPaddingHorizontal: Dp = 8.dp // JetStream: ParentPadding + 8dp
}
