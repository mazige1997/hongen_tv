import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme.dart';

/// TV 遥控（D-pad）导航支持。
///
/// Flutter 把 DPAD 方向键映射为箭头键事件走默认焦点遍历；
/// DPAD_CENTER / ENTER 映射为激活事件触发按钮 onTap。
/// 本组件补充:
///  * 焦点变化时自动 Scrollable.ensureVisible（横向长列表遥控浏览不丢焦点）
///  * BACK 键回调（TV 返回逻辑）
///  * 显式确认键回调
///
/// 焦点节点所有权: 传入 requestFocus 时使用外部节点（不负责释放），
/// 否则内部创建并在 dispose 释放 —— 避免释放外部节点导致的崩溃。
class TvFocusable extends StatefulWidget {
  const TvFocusable({
    super.key,
    required this.builder,
    this.onSelect,
    this.onBack,
    this.autofocus = false,
    this.borderRadius = 12,
    this.focusedElevation = true,
    this.requestFocus,
  });

  final Widget Function(BuildContext context, bool focused) builder;
  final VoidCallback? onSelect;
  final VoidCallback? onBack;
  final bool autofocus;
  final double borderRadius;
  final bool focusedElevation;
  final FocusNode? requestFocus;

  @override
  State<TvFocusable> createState() => _TvFocusableState();
}

class _TvFocusableState extends State<TvFocusable> {
  FocusNode? _internal;
  bool _listening = false;

  FocusNode get _node => widget.requestFocus ?? _internal!;

  @override
  void initState() {
    super.initState();
    if (widget.requestFocus == null) {
      _internal = FocusNode(debugLabel: 'TvFocusable');
    }
    _attach();
  }

  @override
  void didUpdateWidget(covariant TvFocusable oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.requestFocus != widget.requestFocus) {
      _detach();
      if (widget.requestFocus == null && _internal == null) {
        _internal = FocusNode(debugLabel: 'TvFocusable');
      }
      _attach();
    }
  }

  void _attach() {
    if (!_listening) {
      _node.addListener(_onFocus);
      _listening = true;
    }
  }

  void _detach() {
    if (_listening) {
      _node.removeListener(_onFocus);
      _listening = false;
    }
  }

  @override
  void dispose() {
    _detach();
    _internal?.dispose();
    _internal = null;
    super.dispose();
  }

  void _onFocus() {
    // 失焦也需要 rebuild（清除焦点装饰）—— 依赖 Focus.of 的重建 + 此处双保险
    setState(() {});
    if (_node.hasFocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        final ctx = context;
        Scrollable.ensureVisible(ctx,
            duration: const Duration(milliseconds: 180),
            alignment: 0.35,
            alignmentPolicy: ScrollPositionAlignmentPolicy.explicit);
      });
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) {
      return KeyEventResult.ignored;
    }
    final key = event.logicalKey;
    if (widget.onSelect != null &&
        (key == LogicalKeyboardKey.select ||
            key == LogicalKeyboardKey.enter ||
            key == LogicalKeyboardKey.gameButtonA)) {
      widget.onSelect!();
      return KeyEventResult.handled;
    }
    if (widget.onBack != null && key == LogicalKeyboardKey.goBack) {
      widget.onBack!();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    return Focus(
      focusNode: _node,
      autofocus: widget.autofocus,
      onKeyEvent: _onKey,
      child: Builder(builder: (ctx) {
        // Focus.of 建立依赖 —— 焦点变化时该子树必然重建（双保险之一）
        final focused = Focus.of(ctx).hasFocus;
        Widget child = widget.builder(ctx, focused);
        if (focused && widget.focusedElevation) {
          child = AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(widget.borderRadius),
              border: Border.all(color: TvColors.primary, width: 3),
              boxShadow: const [
                BoxShadow(color: TvColors.focusGlow, blurRadius: 18, spreadRadius: 2)
              ],
            ),
            child: child,
          );
        }
        return child;
      }),
    );
  }
}
