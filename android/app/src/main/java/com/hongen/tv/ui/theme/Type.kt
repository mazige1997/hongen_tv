package com.hongen.tv.ui.theme

import androidx.compose.ui.text.TextStyle
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextMotion
import androidx.compose.ui.unit.sp
import androidx.tv.material3.Typography

/** TV 排版 —— 结构对齐官方 JetStream Typography,使用系统字体(无自定义字库依赖)。 */
val Typography = Typography(
    displayLarge = TextStyle(
        fontSize = 57.sp, lineHeight = 64.sp, fontWeight = FontWeight.Normal,
        textMotion = TextMotion.Animated,
    ),
    displayMedium = TextStyle(
        fontSize = 45.sp, lineHeight = 52.sp, fontWeight = FontWeight.Normal,
        textMotion = TextMotion.Animated,
    ),
    displaySmall = TextStyle(
        fontSize = 36.sp, lineHeight = 44.sp, fontWeight = FontWeight.Normal,
        textMotion = TextMotion.Animated,
    ),
    headlineLarge = TextStyle(
        fontSize = 32.sp, lineHeight = 40.sp, fontWeight = FontWeight.Medium,
        textMotion = TextMotion.Animated,
    ),
    headlineMedium = TextStyle(
        fontSize = 28.sp, lineHeight = 36.sp, fontWeight = FontWeight.Medium,
        textMotion = TextMotion.Animated,
    ),
    headlineSmall = TextStyle(
        fontSize = 24.sp, lineHeight = 32.sp, fontWeight = FontWeight.Medium,
        textMotion = TextMotion.Animated,
    ),
    titleLarge = TextStyle(
        fontSize = 22.sp, lineHeight = 28.sp, fontWeight = FontWeight.Medium,
        textMotion = TextMotion.Animated,
    ),
    titleMedium = TextStyle(
        fontSize = 16.sp, lineHeight = 24.sp, fontWeight = FontWeight.Medium,
        textMotion = TextMotion.Animated,
    ),
    titleSmall = TextStyle(
        fontSize = 14.sp, lineHeight = 20.sp, fontWeight = FontWeight.Medium,
        textMotion = TextMotion.Animated,
    ),
    bodyLarge = TextStyle(
        fontSize = 16.sp, lineHeight = 24.sp, fontWeight = FontWeight.Normal,
        textMotion = TextMotion.Animated,
    ),
    bodyMedium = TextStyle(
        fontSize = 14.sp, lineHeight = 20.sp, fontWeight = FontWeight.Normal,
        textMotion = TextMotion.Animated,
    ),
    bodySmall = TextStyle(
        fontSize = 12.sp, lineHeight = 16.sp, fontWeight = FontWeight.Normal,
        textMotion = TextMotion.Animated,
    ),
    // 补齐官方 JetStream Typography 的 label 系列(此前缺失,导致 label 回退到默认样式)。
    labelLarge = TextStyle(
        fontSize = 14.sp, lineHeight = 20.sp, fontWeight = FontWeight.Medium,
        textMotion = TextMotion.Animated,
    ),
    labelMedium = TextStyle(
        fontSize = 12.sp, lineHeight = 16.sp, fontWeight = FontWeight.Medium,
        textMotion = TextMotion.Animated,
    ),
    labelSmall = TextStyle(
        fontSize = 11.sp, lineHeight = 16.sp, fontWeight = FontWeight.Medium,
        textMotion = TextMotion.Animated,
    ),
)
