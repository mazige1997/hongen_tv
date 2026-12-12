package com.hongen.tv

import io.flutter.embedding.android.FlutterActivity

/// Android TV 入口 Activity。
/// 遥控器按键(DPAD/BACK/ENTER)由 Flutter 引擎映射为键盘事件，
/// 焦点导航在 Dart 层 (lib/ui/navigation/dpad.dart) 统一处理。
class MainActivity : FlutterActivity()
