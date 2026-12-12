import 'package:flutter/material.dart';

/// TV 自适应缩放 —— 以 1920x1080 为设计基准，按高度比例缩放，
/// 兼容 720p / 1080p / 4K 电视（4K 下 UI 等比放大而非拉长）。
/// clamp 使用 .toDouble()（num.clamp 返回 num）。
class TvScale {
  TvScale._(this.factor);

  final double factor;

  static TvScale of(BuildContext context) {
    final h = MediaQuery.of(context).size.height;
    final factor = (h / 1080).clamp(0.55, 3.0).toDouble();
    return TvScale._(factor);
  }

  double s(double v) => v * factor;
  double get fontSizeTitle => s(28);
  double get fontSizeBody => s(20);
  double get fontSizeSmall => s(16);
  double get cardWidth => s(280);
  double get cardHeight => s(180);
  double get rowHeight => s(210);
  double get radius => s(12);
  double get pagePadding => s(48);
}

/// 品牌色（原 app 洪恩橙色调）。
class TvColors {
  TvColors._();

  static const background = Color(0xFF171210);
  static const surface = Color(0xFF241C18);
  static const surfaceFocused = Color(0xFF3A2C24);
  static const primary = Color(0xFFFF8A3D);
  static const primaryDim = Color(0xFFB3611F);
  static const textPrimary = Color(0xFFF2EAE3);
  static const textSecondary = Color(0xFFA89A8E);
  static const focusGlow = Color(0x66FF8A3D);
  static const success = Color(0xFF7BC96F);
  static const error = Color(0xFFE05C4B);
}

ThemeData buildTvTheme() {
  return ThemeData(
    useMaterial3: true,
    brightness: Brightness.dark,
    scaffoldBackgroundColor: TvColors.background,
    colorScheme: const ColorScheme.dark(
      primary: TvColors.primary,
      secondary: TvColors.primaryDim,
      surface: TvColors.surface,
    ),
    textTheme: const TextTheme(
      headlineLarge: TextStyle(
          color: TvColors.textPrimary, fontWeight: FontWeight.w700),
      bodyLarge: TextStyle(color: TvColors.textPrimary),
      bodyMedium: TextStyle(color: TvColors.textSecondary),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: TvColors.surface,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: TvColors.primary, width: 2),
      ),
      labelStyle: TextStyle(color: TvColors.textSecondary),
    ),
  );
}
