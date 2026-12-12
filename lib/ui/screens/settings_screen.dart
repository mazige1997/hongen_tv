import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../state/app_session.dart';
import '../navigation/dpad.dart';
import '../theme.dart';
import '../widgets/tv_widgets.dart';
import 'login_screen.dart';

/// 设置页 —— 设备信息（deviceId/sessionId/UA/地区/渠道）、退出登录、
/// 本地库状态（SQLCipher 密钥已还原的 data_log/data_sync 对应实现）。
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = TvScale.of(context);
    final session = AppSession.I;
    final info = <(String, String)>[
      ('设备ID', session.gp.deviceId),
      ('sessionId', session.gp.sessionId),
      ('渠道', session.gp.appChannel),
      ('SDK版本', session.gp.sdkVersion),
      ('客户端版本', '4.5.3'),
      ('地区', session.regionName.isEmpty ? '未获取' : session.regionName),
      ('时间校准', session.gp.clock.calibrated ? '已校准' : '未校准'),
      ('登录态', session.isLoggedIn ? 'UID ${session.user!.uid}' : '未登录'),
      ('本地库', 'data_log.db / data_sync.db (SQLCipher)'),
    ];

    return Scaffold(
      backgroundColor: TvColors.background,
      appBar: AppBar(
        backgroundColor: TvColors.background,
        title: Text('设置',
            style: TextStyle(
                color: TvColors.textPrimary, fontSize: s.fontSizeTitle)),
      ),
      body: ListView(
        padding: EdgeInsets.all(s.pagePadding),
        children: [
          for (final e in info)
            Padding(
              padding: EdgeInsets.only(bottom: s.s(12)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: s.s(180),
                    child: Text(e.$1,
                        style: TextStyle(
                            color: TvColors.textSecondary,
                            fontSize: s.fontSizeBody)),
                  ),
                  Expanded(
                    child: SelectableText(e.$2,
                        style: TextStyle(
                            color: TvColors.textPrimary,
                            fontSize: s.fontSizeBody)),
                  ),
                ],
              ),
            ),
          SizedBox(height: s.s(24)),
          if (session.isLoggedIn)
            TvFocusable(
              autofocus: true,
              onSelect: () async {
                final user = session.user;
                try {
                  if (user != null) {
                    await session.account.logout(user.uid, user.utoken);
                  }
                } catch (_) {
                  // 登出接口失败不阻断本地登出（令牌置空即不可用）
                }
                await session.setUser(null);
                if (context.mounted) {
                  Navigator.of(context).pushAndRemoveUntil(
                      MaterialPageRoute(builder: (_) => const LoginScreen()),
                      (_) => false);
                }
              },
              builder: (_, focused) => Container(
                padding:
                    EdgeInsets.symmetric(horizontal: s.s(28), vertical: s.s(12)),
                decoration: BoxDecoration(
                  color: focused ? TvColors.error : TvColors.surface,
                  borderRadius: BorderRadius.circular(s.radius),
                ),
                child: Text('退出登录',
                    style: TextStyle(
                        color: Colors.white, fontSize: s.fontSizeBody)),
              ),
            ),
          SizedBox(height: s.s(16)),
          TvFocusable(
            onSelect: () => SystemNavigator.pop(),
            builder: (_, focused) => Container(
              padding:
                  EdgeInsets.symmetric(horizontal: s.s(28), vertical: s.s(12)),
              decoration: BoxDecoration(
                color: focused ? TvColors.primaryDim : TvColors.surface,
                borderRadius: BorderRadius.circular(s.radius),
              ),
              child: Text('退出应用',
                  style: TextStyle(
                      color: TvColors.textPrimary, fontSize: s.fontSizeBody)),
            ),
          ),
        ],
      ),
    );
  }
}
