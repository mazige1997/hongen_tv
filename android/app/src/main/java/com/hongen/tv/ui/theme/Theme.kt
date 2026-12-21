package com.hongen.tv.ui.theme

import androidx.compose.runtime.Composable
import androidx.tv.material3.MaterialTheme
import androidx.tv.material3.ShapeDefaults
import androidx.tv.material3.darkColorScheme
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.unit.dp

// 形状/焦点边框 —— 照搬官方 JetStreamFocusTheme.kt。
val CardShape = ShapeDefaults.ExtraSmall
val FocusBorderWidth = 3.dp

// 品牌色 —— 与 Flutter 版 TvColors 逐值一致。
val BrandBackground = Color(0xFF171210)
val BrandSurface = Color(0xFF241C18)
val BrandSurfaceFocused = Color(0xFF3A2C24)
val BrandPrimary = Color(0xFFFF8A3D)
val BrandPrimaryDim = Color(0xFFB3611F)
val BrandTextPrimary = Color(0xFFF2EAE3)
val BrandTextSecondary = Color(0xFFA89A8E)
val BrandError = Color(0xFFE05C4B)

private val darkColorScheme @Composable get() = darkColorScheme(
    primary = BrandPrimary,
    onPrimary = BrandBackground,
    primaryContainer = BrandPrimaryDim,
    onPrimaryContainer = BrandTextPrimary,
    secondary = BrandTextSecondary,
    onSecondary = BrandBackground,
    secondaryContainer = BrandSurfaceFocused,
    onSecondaryContainer = BrandTextPrimary,
    tertiary = BrandPrimaryDim,
    onTertiary = BrandTextPrimary,
    tertiaryContainer = BrandSurfaceFocused,
    onTertiaryContainer = BrandTextPrimary,
    background = BrandBackground,
    onBackground = BrandTextPrimary,
    surface = BrandSurface,
    onSurface = BrandTextPrimary,
    surfaceVariant = BrandSurfaceFocused,
    onSurfaceVariant = BrandTextSecondary,
    error = BrandError,
    onError = BrandTextPrimary,
    errorContainer = BrandError,
    onErrorContainer = BrandTextPrimary,
    border = BrandTextSecondary,
)

/** 主题入口 —— 照搬官方 JetStreamTheme (tv-material darkColorScheme)。 */
@Composable
fun HongenTvTheme(content: @Composable () -> Unit) {
    MaterialTheme(
        colorScheme = darkColorScheme,
        typography = Typography,
        content = content,
    )
}
