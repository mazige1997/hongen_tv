import 'package:flutter/material.dart';

import '../navigation/dpad.dart';
import '../theme.dart';
import '../../state/app_session.dart';

/// 遥控焦点卡片（内容浏览单元）。
class FocusableCard extends StatelessWidget {
  const FocusableCard({
    super.key,
    required this.title,
    this.subtitle,
    this.leading,
    this.autofocus = false,
    this.onSelect,
    this.width,
    this.height,
  });

  final String title;
  final String? subtitle;
  final Widget? leading;
  final bool autofocus;
  final VoidCallback? onSelect;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final s = TvScale.of(context);
    return TvFocusable(
      autofocus: autofocus,
      onSelect: onSelect,
      borderRadius: s.radius,
      builder: (ctx, focused) => AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        transform: Matrix4.diagonal3Values(
            focused ? 1.06 : 1.0, focused ? 1.06 : 1.0, 1),
        transformAlignment: Alignment.center,
        width: width ?? s.cardWidth,
        height: height ?? s.cardHeight,
        decoration: BoxDecoration(
          color: focused ? TvColors.surfaceFocused : TvColors.surface,
          borderRadius: BorderRadius.circular(s.radius),
        ),
        padding: EdgeInsets.all(s.s(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (leading != null) ...[leading!, SizedBox(height: s.s(10))],
            Text(title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                    color: TvColors.textPrimary,
                    fontSize: focused ? s.fontSizeTitle : s.fontSizeBody,
                    fontWeight: FontWeight.w600)),
            if (subtitle != null) ...[
              SizedBox(height: s.s(6)),
              Expanded(
                child: Text(subtitle!,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: TvColors.textSecondary,
                        fontSize: s.fontSizeSmall)),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 横向内容行（TV 内容浏览标准形态）。
class ContentRow extends StatelessWidget {
  const ContentRow({
    super.key,
    required this.title,
    required this.items,
    this.autofocusFirst = false,
    this.onItemSelect,
  });

  final String title;
  final List<ContentItem> items;
  final bool autofocusFirst;
  final void Function(ContentItem)? onItemSelect;

  @override
  Widget build(BuildContext context) {
    final s = TvScale.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: EdgeInsets.only(
              left: s.pagePadding, bottom: s.s(12), top: s.s(8)),
          child: Text(title,
              style: TextStyle(
                  color: TvColors.textPrimary,
                  fontSize: s.fontSizeTitle,
                  fontWeight: FontWeight.w700)),
        ),
        SizedBox(
          height: s.rowHeight,
          child: ListView.separated(
            padding: EdgeInsets.symmetric(horizontal: s.pagePadding),
            scrollDirection: Axis.horizontal,
            itemCount: items.length,
            separatorBuilder: (_, __) => SizedBox(width: s.s(20)),
            itemBuilder: (ctx, i) {
              final it = items[i];
              return FocusableCard(
                autofocus: autofocusFirst && i == 0,
                title: it.title,
                subtitle: it.subtitle,
                onSelect: () => onItemSelect?.call(it),
              );
            },
          ),
        ),
      ],
    );
  }
}

class ContentItem {
  const ContentItem(this.title, [this.subtitle = '', this.payload]);

  final String title;
  final String subtitle;
  final Object? payload;
}

/// 状态提示条（加载/错误/成功）。
class StatusBanner extends StatelessWidget {
  const StatusBanner({super.key, required this.text, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final s = TvScale.of(context);
    return Container(
      margin: EdgeInsets.symmetric(horizontal: s.pagePadding, vertical: s.s(8)),
      padding: EdgeInsets.all(s.s(12)),
      decoration: BoxDecoration(
        color: (color ?? TvColors.primaryDim).withOpacity(0.25),
        borderRadius: BorderRadius.circular(s.radius),
      ),
      child: Text(text,
          style:
              TextStyle(color: TvColors.textPrimary, fontSize: s.fontSizeSmall)),
    );
  }
}

/// 需要登录的遮罩提示。
class LoginGate extends StatelessWidget {
  const LoginGate({super.key, required this.onLogin, required this.child, required this.loggedIn});

  final bool loggedIn;
  final VoidCallback onLogin;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (loggedIn) return child;
    final s = TvScale.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text('该功能需要登录',
              style: TextStyle(
                  color: TvColors.textPrimary, fontSize: s.fontSizeTitle)),
          SizedBox(height: s.s(20)),
          TvFocusable(
            autofocus: true,
            onSelect: onLogin,
            builder: (_, focused) => Container(
              padding: EdgeInsets.symmetric(
                  horizontal: s.s(32), vertical: s.s(14)),
              decoration: BoxDecoration(
                color: focused ? TvColors.primary : TvColors.surface,
                borderRadius: BorderRadius.circular(s.radius),
              ),
              child: Text('前往登录',
                  style: TextStyle(
                      color: TvColors.textPrimary, fontSize: s.fontSizeBody)),
            ),
          ),
        ],
      ),
    );
  }
}

/// 遥控数字键盘（TV 无键盘输入手机号/验证码）。
class TvKeypad extends StatelessWidget {
  const TvKeypad({
    super.key,
    required this.onDigit,
    required this.onDelete,
    this.autofocus = false,
  });

  final ValueChanged<String> onDigit;
  final VoidCallback onDelete;
  final bool autofocus;

  @override
  Widget build(BuildContext context) {
    final s = TvScale.of(context);
    final keys = <String>[
      '1', '2', '3', '4', '5', '6', '7', '8', '9', '0',
    ];
    return Wrap(
      spacing: s.s(12),
      runSpacing: s.s(12),
      children: [
        for (var i = 0; i < keys.length; i++)
          TvFocusable(
            autofocus: autofocus && i == 0,
            onSelect: () => onDigit(keys[i]),
            borderRadius: s.radius,
            builder: (_, focused) => _keyCap(s, keys[i], focused),
          ),
        TvFocusable(
          onSelect: onDelete,
          borderRadius: s.radius,
          builder: (_, focused) => _keyCap(s, '⌫', focused),
        ),
      ],
    );
  }

  Widget _keyCap(TvScale s, String ch, bool focused) {
    return Container(
      width: s.s(72),
      height: s.s(60),
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: focused ? TvColors.primary : TvColors.surface,
        borderRadius: BorderRadius.circular(s.radius),
      ),
      child: Text(ch,
          style: TextStyle(
              color: TvColors.textPrimary, fontSize: s.fontSizeBody)),
    );
  }
}

/// 登录态摘要（首页顶部）。
Widget sessionBadge(BuildContext context) {
  final s = TvScale.of(context);
  final session = AppSession.I;
  final text = session.isLoggedIn
      ? 'UID ${session.user!.uid}${session.user!.isGuest ? " (游客)" : ""}'
      : '未登录';
  return Container(
    padding: EdgeInsets.symmetric(horizontal: s.s(14), vertical: s.s(6)),
    decoration: BoxDecoration(
      color: TvColors.surface,
      borderRadius: BorderRadius.circular(s.radius),
    ),
    child: Text(text,
        style: TextStyle(color: TvColors.textSecondary, fontSize: s.fontSizeSmall)),
  );
}
