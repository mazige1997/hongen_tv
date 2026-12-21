package com.hongen.tv.ui.component

import androidx.compose.foundation.BorderStroke
import androidx.compose.foundation.layout.BoxScope
import androidx.compose.runtime.Composable
import androidx.compose.ui.Modifier
import androidx.tv.material3.Border
import androidx.tv.material3.ClickableSurfaceDefaults
import androidx.tv.material3.MaterialTheme
import androidx.tv.material3.StandardCardContainer
import androidx.tv.material3.Surface
import com.hongen.tv.ui.theme.CardShape
import com.hongen.tv.ui.theme.FocusBorderWidth

/**
 * 内容卡片 —— 照搬官方 JetStreamCompose/presentation/common/MovieCard.kt:
 * StandardCardContainer + Surface(ClickableSurfaceDefaults.shape/border/scale)。
 */
@Composable
fun MediaCard(
    onClick: () -> Unit,
    modifier: Modifier = Modifier,
    title: @Composable () -> Unit = {},
    image: @Composable BoxScope.() -> Unit,
) {
    StandardCardContainer(
        modifier = modifier,
        title = title,
        imageCard = {
            Surface(
                onClick = onClick,
                shape = ClickableSurfaceDefaults.shape(CardShape),
                border = ClickableSurfaceDefaults.border(
                    focusedBorder = Border(
                        border = BorderStroke(FocusBorderWidth, MaterialTheme.colorScheme.onSurface),
                        shape = CardShape,
                    ),
                ),
                scale = ClickableSurfaceDefaults.scale(focusedScale = 1f),
                content = image,
            )
        },
    )
}
