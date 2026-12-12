import 'package:flutter/material.dart';

import '../../state/app_session.dart';
import '../navigation/dpad.dart';
import '../theme.dart';
import '../widgets/tv_widgets.dart';
import 'settings_screen.dart';
import 'player_screen.dart';

/// 首页 —— 内容浏览（推荐位/商城/权益）+ 广播消息 + 运营弹窗。
/// 遥控: 左右切换卡片、上下切换行、确认进入、BACK 返回/退出。
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _status = '';
  List<ContentItem> _recommend = [];
  List<ContentItem> _mall = [];
  String _lastMsgId = '';
  List<String> _messages = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _load());
  }

  bool _loading = false;

  Future<void> _load() async {
    if (_loading) return; // 防止刷新按钮连按导致并发请求
    _loading = true;
    final session = AppSession.I;
    final s = session.user;
    if (mounted) {
      setState(() {
        _messages.clear();
        _status = '';
      });
    }

    // 三个独立请求并行发起（缩短首屏等待）；各自吞异常不影响其他行
    final recF = session.recommend
        .getRecommendApp(uid: s?.uid.toString())
        .then((rec) {
      if (rec.isSuccess && rec.data is List) {
        _recommend = (rec.data as List)
            .whereType<Map<String, dynamic>>()
            .map((m) => ContentItem(
                m['name']?.toString() ?? m['title']?.toString() ?? '内容',
                m['description']?.toString() ?? '', m))
            .toList();
      }
    });

    final msgF = session.broadcast
        .getMessages(
            lastMsgId: _lastMsgId.isEmpty ? null : _lastMsgId,
            uid: s?.uid.toString())
        .then((msg) {
      if (msg.isSuccess && msg.data is Map<String, dynamic>) {
        final data = (msg.data as Map<String, dynamic>)['data'];
        if (data is List) {
          for (final m in data.whereType<Map<String, dynamic>>()) {
            _messages.add(
                m['title']?.toString() ?? m['content']?.toString() ?? '');
          }
        }
      }
    });

    final mallF = session.isLoggedIn
        ? session.mall
            .getMall(uid: session.user!.uid, accessToken: session.user!.accessToken)
            .then((mall) {
      if (mall.isSuccess && mall.data is Map<String, dynamic>) {
        final banners = (mall.data as Map<String, dynamic>)['banner'];
        if (banners is List) {
          _mall = banners
              .whereType<Map<String, dynamic>>()
              .map((m) => ContentItem(
                  m['name']?.toString() ?? m['title']?.toString() ?? '商品',
                  m['price']?.toString() ?? '', m))
              .toList();
        }
      }
    })
        : Future.value();

    await Future.wait<void>([recF, msgF, mallF]).catchError((_) => <void>[]);
    _loading = false;

    if (mounted) {
      setState(() {
        if (_recommend.isEmpty && _mall.isEmpty) {
          _status = '暂无内容（网络异常或服务端无数据）';
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = TvScale.of(context);
    final session = AppSession.I;
    return Scaffold(
      backgroundColor: TvColors.background,
      appBar: PreferredSize(
        preferredSize: Size.fromHeight(s.s(64)),
        child: AppBar(
          backgroundColor: TvColors.background,
          automaticallyImplyLeading: false,
          title: Row(
            children: [
              Text('洪恩识字TV',
                  style: TextStyle(
                      color: TvColors.textPrimary,
                      fontSize: s.fontSizeTitle,
                      fontWeight: FontWeight.w700)),
              SizedBox(width: s.s(16)),
              sessionBadge(context),
              if (session.regionName.isNotEmpty)
                Text(' ${session.regionName}',
                    style: TextStyle(
                        color: TvColors.textSecondary,
                        fontSize: s.fontSizeSmall)),
            ],
          ),
          actions: [
            Padding(
              padding: EdgeInsets.only(right: s.s(16)),
              child: TvFocusable(
                onSelect: () => _load(),
                builder: (_, focused) => Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: s.s(16), vertical: s.s(8)),
                  decoration: BoxDecoration(
                    color: focused ? TvColors.primary : TvColors.surface,
                    borderRadius: BorderRadius.circular(s.radius),
                  ),
                  child: Text('刷新',
                      style: TextStyle(
                          color: TvColors.textPrimary,
                          fontSize: s.fontSizeBody)),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.only(right: s.pagePadding),
              child: TvFocusable(
                onSelect: () => Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => const SettingsScreen())),
                builder: (_, focused) => Container(
                  padding: EdgeInsets.symmetric(
                      horizontal: s.s(16), vertical: s.s(8)),
                  decoration: BoxDecoration(
                    color: focused ? TvColors.primary : TvColors.surface,
                    borderRadius: BorderRadius.circular(s.radius),
                  ),
                  child: Text('设置',
                      style: TextStyle(
                          color: TvColors.textPrimary,
                          fontSize: s.fontSizeBody)),
                ),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        children: [
          ContentRow(
            title: '动画 · 视频',
            autofocusFirst: true, // 首行兜底：推荐数据未到时遥控也有焦点
            items: const [
              ContentItem('购买引导动画', '内置动画', 'asset:assets/media/guide_video.mp4'),
              ContentItem('商城促销视频', '内置视频', 'asset:assets/media/promotion.mp4'),
              ContentItem('设置引导动画', '内置动画', 'asset:assets/media/jgz_setting.mp4'),
            ],
            onItemSelect: _onMediaSelect,
          ),
          if (_messages.isNotEmpty)
            StatusBanner(text: '消息: ${_messages.take(2).join(' | ')}'),
          if (_status.isNotEmpty) StatusBanner(text: _status, color: TvColors.error),
          if (_recommend.isNotEmpty)
            ContentRow(
              title: '推荐内容',
              items: _recommend,
              onItemSelect: _onContentSelect,
            ),
          if (session.isLoggedIn && _mall.isNotEmpty)
            ContentRow(
              title: '商城',
              items: _mall,
              onItemSelect: _onMallSelect,
            ),
          if (session.isLoggedIn)
            ContentRow(
              title: '我的权益',
              items: const [
                ContentItem('权益查询', 'benefit get_user_benefit'),
                ContentItem('兑换记录', 'redeem_user_benefit'),
              ],
              onItemSelect: _onBenefit,
            ),
        ],
      ),
    );
  }

  void _onMediaSelect(ContentItem item) {
    // 本地播放日志（等价原 app net_log_data 表; 网络上报由 report 模块异步执行）
    AppSession.I.logDatabase.then((db) {
      // 返回内层 future —— insertLog 失败同样被 catchError 捕获
      return db.insertLog('video_play', item.title, network: true);
    }).catchError((_) {});
    final payload = item.payload?.toString() ?? '';
    if (payload.startsWith('asset:')) {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => PlayerScreen(
                title: item.title,
                source: VideoSource.asset(payload.substring(6)),
              )));
    } else if (payload.startsWith('http')) {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => PlayerScreen(
                title: item.title,
                source: VideoSource.network(payload),
              )));
    } else if (payload.startsWith('file:')) {
      Navigator.of(context).push(MaterialPageRoute(
          builder: (_) => PlayerScreen(
                title: item.title,
                source: VideoSource.file(payload.substring(5)),
              )));
    }
  }

  void _onContentSelect(ContentItem item) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
        content: Text('打开: ${item.title} (TV 端游戏内容需 Cocos 资源包)')));
  }

  Future<void> _onMallSelect(ContentItem item) async {
    final session = AppSession.I;
    if (!session.isLoggedIn || session.user == null) return;
    try {
      final r = await session.pay.payPrepareSafe(
          productName: item.title, productDesc: item.subtitle);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
          content: Text(r.isSuccess
              ? '下单预览成功: ${r.data}'
              : '下单预览失败: ${r.message} (code=${r.code})')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('网络错误: $e')));
    }
  }

  Future<void> _onBenefit(ContentItem item) async {
    final session = AppSession.I;
    if (!session.isLoggedIn || session.user == null) return;
    try {
      final r = await session.benefit.getUserBenefit(uid: session.user!.uid);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        behavior: SnackBarBehavior.floating,
          content: Text(r.isSuccess
              ? '权益: ${r.data}'
              : '查询失败: ${r.message} (code=${r.code})')));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('网络错误: $e')));
    }
  }
}
