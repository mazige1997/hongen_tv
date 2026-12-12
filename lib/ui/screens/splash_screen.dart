import 'package:flutter/material.dart';

import '../../state/app_session.dart';
import '../navigation/dpad.dart';
import '../theme.dart';
import 'home_screen.dart';
import 'login_screen.dart';

/// 启动页 —— 初始化序列（等价原 app Application 初始化）:
///  1. deviceId 已生成持久化 (a0.g)
///  2. /currenttime 服务器时间校准 (m1)
///  3. v3/get_region 地区判定
/// 之后进入 首页 或 登录页。
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  String _status = '初始化...';
  String? _error;
  bool _booting = false;

  Future<void> _boot() async {
    if (_booting) return; // 防重入（确认键快速连按）
    _booting = true;
    try {
      _safeSet(() => _status = '初始化会话...');
      final session = AppSession.I;
      await session.init();

      _safeSet(() => _status = '校准服务器时间...');
      final time = await session.config.serverTime();
      if (time.isSuccess && time.data is Map<String, dynamic>) {
        final ct = (time.data as Map<String, dynamic>)['currenttime'];
        if (ct is num) session.gp.calibrateTime(ct.toInt());
      }

      _safeSet(() => _status = '获取地区...');
      final region = await session.config.getRegion();
      if (region.isSuccess && region.data is Map<String, dynamic>) {
        final m = region.data as Map<String, dynamic>;
        session.regionName = m['region']?.toString() ?? '';
        session.countryCode = m['areacode']?.toString() ?? '';
      }

      if (!mounted) return;
      // 未登录 -> 登录页；已登录 -> 首页
      if (session.isLoggedIn) {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const HomeScreen()));
      } else {
        Navigator.of(context).pushReplacement(
            MaterialPageRoute(builder: (_) => const LoginScreen()));
      }
    } catch (e) {
      _safeSet(() {
        _error = '初始化失败: $e';
        _status = '请按确认键重试';
      });
    } finally {
      _booting = false;
    }
  }

  void _safeSet(VoidCallback fn) {
    if (mounted) setState(fn);
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _boot());
  }

  @override
  Widget build(BuildContext context) {
    final s = TvScale.of(context);
    return Scaffold(
      backgroundColor: TvColors.background,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: s.s(120),
              height: s.s(120),
              decoration: const BoxDecoration(
                  color: TvColors.primary, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: Text('洪',
                  style: TextStyle(
                      fontSize: s.s(64),
                      color: Colors.white,
                      fontWeight: FontWeight.w700)),
            ),
            SizedBox(height: s.s(28)),
            Text(_status,
                style: TextStyle(
                    color: TvColors.textSecondary, fontSize: s.fontSizeBody)),
            if (_error != null) ...[
              SizedBox(height: s.s(16)),
              Text(_error!,
                  style:
                      TextStyle(color: TvColors.error, fontSize: s.fontSizeSmall)),
              SizedBox(height: s.s(16)),
              TvFocusable(
                autofocus: true,
                onSelect: _boot,
                builder: (_, focused) => Container(
                  padding:
                      EdgeInsets.symmetric(horizontal: s.s(28), vertical: s.s(12)),
                  decoration: BoxDecoration(
                    color: focused ? TvColors.primary : TvColors.surface,
                    borderRadius: BorderRadius.circular(s.radius),
                  ),
                  child: Text('重试',
                      style: TextStyle(
                          color: TvColors.textPrimary, fontSize: s.fontSizeBody)),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
