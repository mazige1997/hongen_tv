import 'package:flutter/material.dart';

import '../../state/app_session.dart';
import '../navigation/dpad.dart';
import '../theme.dart';
import '../widgets/tv_widgets.dart';
import 'home_screen.dart';

/// 登录页 —— 密码登录 / 短信登录 双模式，遥控可完整操作。
/// 加密字段在 AccountService 内完成（safe=AES、password=RSA）。
///
/// 遥控输入路径: 数字键盘 -> 手机号(11位) -> 密码(密码模式) / 验证码(短信模式)。
/// 注意: 全页仅「模式切换」标签 autofocus —— Flutter 同一 FocusScope 内
/// 多个 autofocus 会触发断言。
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  bool _smsMode = false;
  String _mobile = '';
  String _password = '';
  String _smsCode = '';
  String _status = '';
  bool _busy = false;
  bool _smsSent = false;
  /// 当前键盘输入的目标字段（TV UX: 高亮指示活跃行）
  String _activeField = 'mobile';

  /// 键盘输入路由: 手机号未满 11 位 -> 手机号；
  /// 满 11 位后 -> 密码(密码模式) / 验证码(短信模式)。
  void _digit(String d) {
    setState(() {
      if (_mobile.length < 11) {
        _activeField = 'mobile';
        _mobile += d;
      } else if (!_smsMode) {
        _activeField = 'password';
        if (_password.length < 20) _password += d;
      } else {
        _activeField = 'code';
        if (_smsCode.length < 6) _smsCode += d;
      }
    });
  }

  void _del() {
    setState(() {
      if (_password.isNotEmpty && _mobile.length >= 11 && !_smsMode) {
        _activeField = 'password';
        _password = _password.substring(0, _password.length - 1);
      } else if (_smsCode.isNotEmpty && _mobile.length >= 11 && _smsMode) {
        _activeField = 'code';
        _smsCode = _smsCode.substring(0, _smsCode.length - 1);
      } else if (_mobile.isNotEmpty) {
        _activeField = 'mobile';
        _mobile = _mobile.substring(0, _mobile.length - 1);
      }
    });
  }

  Future<void> _sendSms() async {
    if (_mobile.length != 11) {
      setState(() => _status = '手机号需为 11 位');
      return;
    }
    setState(() => _busy = true);
    final r = await AppSession.I.account.smsRequest(_mobile);
    if (!mounted) return;
    setState(() {
      _busy = false;
      _smsSent = r.isSuccess;
      _status = r.isSuccess ? '验证码已发送' : '发送失败: ${r.message}';
    });
  }

  Future<void> _submit() async {
    final session = AppSession.I;
    setState(() {
      _busy = true;
      _status = '';
    });
    try {
      dynamic r;
      if (_smsMode) {
        if (_mobile.length != 11 || _smsCode.length < 4) {
          setState(() {
            _status = '请输入手机号与验证码';
            _busy = false;
          });
          return;
        }
        r = await session.account.smsLogin(_mobile, _smsCode);
      } else {
        if (_mobile.length != 11 || _password.isEmpty) {
          setState(() {
            _status = '请输入手机号与密码';
            _busy = false;
          });
          return;
        }
        r = await session.account.passwordLogin(_mobile, _password);
      }
      if (r.isSuccess) {
        final user = UserSession.parse(r.data);
        if (user != null) {
          await session.setUser(user);
          if (!mounted) return;
          Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => const HomeScreen()));
          return;
        }
        setState(() => _status = '登录返回异常: 数据解析失败');
      } else {
        setState(() => _status = '登录失败: ${r.message} (code=${r.code})');
      }
    } catch (e) {
      setState(() => _status = '网络错误: $e');
    }
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final s = TvScale.of(context);
    if (_busy) {
      return const Scaffold(
        backgroundColor: TvColors.background,
        body: Center(child: CircularProgressIndicator(color: TvColors.primary)),
      );
    }
    return Scaffold(
      backgroundColor: TvColors.background,
      body: Row(
        children: [
          // 左侧：模式切换 + 表单
          Expanded(
            flex: 5,
            child: Padding(
              padding: EdgeInsets.all(s.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('洪恩识字TV · 登录',
                      style: TextStyle(
                          color: TvColors.textPrimary,
                          fontSize: s.fontSizeTitle * 1.2,
                          fontWeight: FontWeight.w700)),
                  SizedBox(height: s.s(16)),
                  _modeSwitch(s),
                  SizedBox(height: s.s(20)),
                  _fieldRow(s, '手机号', _mask(_mobile),
                      _activeField == 'mobile'),
                  SizedBox(height: s.s(8)),
                  if (_smsMode)
                    _fieldRow(s, '验证码', _smsCode, _activeField == 'code')
                  else
                    _fieldRow(s, '密码', '*' * _password.length,
                        _activeField == 'password'),
                  SizedBox(height: s.s(8)),
                  if (_status.isNotEmpty)
                    Text(_status,
                        style: TextStyle(
                            color: TvColors.error, fontSize: s.fontSizeSmall)),
                  SizedBox(height: s.s(16)),
                  Row(
                    children: [
                      if (_smsMode)
                        TvFocusable(
                          onSelect: _sendSms,
                          builder: (_, f) => _btn(s, '发送验证码', f),
                        ),
                      SizedBox(width: s.s(16)),
                      TvFocusable(
                        onSelect: _submit,
                        builder: (_, f) => _btn(s, '登录', f, filled: true),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          // 右侧：遥控数字键盘
          Expanded(
            flex: 4,
            child: Container(
              color: TvColors.surface,
              padding: EdgeInsets.all(s.pagePadding),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('数字键盘（遥控操作）',
                      style: TextStyle(
                          color: TvColors.textSecondary,
                          fontSize: s.fontSizeSmall)),
                  SizedBox(height: s.s(12)),
                  TvKeypad(
                    onDigit: _digit,
                    onDelete: _del,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _modeSwitch(TvScale s) {
    return Row(
      children: [
        TvFocusable(
          autofocus: true, // 全页唯一 autofocus
          onSelect: () => setState(() => _smsMode = false),
          builder: (_, f) => _tab(s, '密码登录', f, !_smsMode),
        ),
        SizedBox(width: s.s(16)),
        TvFocusable(
          onSelect: () => setState(() {
            _smsMode = true;
            _smsSent = false;
          }),
          builder: (_, f) => _tab(s, '短信登录', f, _smsMode),
        ),
      ],
    );
  }

  Widget _tab(TvScale s, String text, bool focused, bool selected) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: s.s(20), vertical: s.s(10)),
      decoration: BoxDecoration(
        color: selected ? TvColors.primaryDim : TvColors.surface,
        borderRadius: BorderRadius.circular(s.radius),
        border: Border.all(
            color: focused ? TvColors.primary : Colors.transparent, width: 2),
      ),
      child: Text(text,
          style:
              TextStyle(color: TvColors.textPrimary, fontSize: s.fontSizeBody)),
    );
  }

  Widget _btn(TvScale s, String text, bool focused, {bool filled = false}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: s.s(28), vertical: s.s(12)),
      decoration: BoxDecoration(
        color: filled || focused ? TvColors.primary : TvColors.surface,
        borderRadius: BorderRadius.circular(s.radius),
        border: Border.all(
            color: focused ? Colors.white : Colors.transparent, width: 2),
      ),
      child: Text(text,
          style: TextStyle(color: Colors.white, fontSize: s.fontSizeBody)),
    );
  }

  /// 活跃字段行（高亮左侧指示条 —— TV UX: 键盘目标可见性）。
  Widget _fieldRow(TvScale s, String label, String value, bool active) {
    return Row(
      children: [
        Container(
          width: s.s(4),
          height: s.s(28),
          color: active ? TvColors.primary : Colors.transparent,
        ),
        SizedBox(width: s.s(8)),
        Text('$label: $value',
            style: TextStyle(
                color: active ? TvColors.textPrimary : TvColors.textSecondary,
                fontSize: s.fontSizeBody,
                fontWeight: active ? FontWeight.w600 : FontWeight.w400)),
      ],
    );
  }

  String _mask(String mobile) {
    if (mobile.length < 7) return mobile;
    return '${mobile.substring(0, 3)}****${mobile.substring(mobile.length - 4)}';
  }
}
