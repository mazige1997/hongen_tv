import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';

import '../theme.dart';

/// 动画/视频播放页 —— TV 遥控操作（全键由页面级 Focus 处理，控制条为显示层）:
///   确认键 : 播放/暂停
///   左/右  : 快退/快进 10 秒
///   上/下  : 显示/隐藏控制条
///   BACK   : 退出播放
///
/// 设计要点（消除焦点冲突）:
///   控制条为纯显示层，不含可聚焦按钮 —— 方向键始终做 seek 而非移动焦点，
///   全页唯一 autofocus 在页面级 Focus 上，BACK 键不与子组件抢占。
/// 沉浸模式: 播放期间隐藏系统 UI，降低合成开销。
///
/// 支持三种来源:
///   asset  : APK 内置媒体（原 APK assets/res 的引导/促销视频）
///   network: 服务端下发 URL（LaunchBean.Resource_url / 课程包解出）
///   file   : 下载完成的资源包内媒体（DownloadService 产出）
class PlayerScreen extends StatefulWidget {
  const PlayerScreen({
    super.key,
    required this.title,
    required this.source,
    this.autoPlay = true,
  });

  final String title;
  final VideoSource source;
  final bool autoPlay;

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

enum VideoSourceKind { asset, network, file }

class VideoSource {
  const VideoSource.asset(this.assetPath)
      : kind = VideoSourceKind.asset,
        url = null,
        filePath = null;

  const VideoSource.network(this.url)
      : kind = VideoSourceKind.network,
        assetPath = null,
        filePath = null;

  const VideoSource.file(this.filePath)
      : kind = VideoSourceKind.file,
        assetPath = null,
        url = null;

  final VideoSourceKind kind;
  final String? assetPath;
  final String? url;
  final String? filePath;
}

class _PlayerScreenState extends State<PlayerScreen> {
  late final VideoPlayerController _controller;
  bool _controlsVisible = true;
  bool _initialized = false;
  String? _error;
  Timer? _hideTimer;
  final FocusNode _focusNode = FocusNode(debugLabel: 'PlayerScreen');

  @override
  void initState() {
    super.initState();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.immersiveSticky);
    switch (widget.source.kind) {
      case VideoSourceKind.asset:
        _controller = VideoPlayerController.asset(widget.source.assetPath!);
        break;
      case VideoSourceKind.network:
        _controller =
            VideoPlayerController.networkUrl(Uri.parse(widget.source.url!));
        break;
      case VideoSourceKind.file:
        _controller = VideoPlayerController.file(File(widget.source.filePath!));
        break;
    }
    _controller.initialize().then((_) {
      if (!mounted) return;
      setState(() => _initialized = true);
      if (widget.autoPlay) _controller.play();
      _scheduleHide();
    }).catchError((Object e) {
      if (!mounted) return;
      setState(() {
        _error = '播放失败: $e';
        _controlsVisible = true;
      });
    });
  }

  void _scheduleHide() {
    _hideTimer?.cancel();
    _hideTimer = Timer(const Duration(seconds: 4), () {
      if (mounted && _controller.value.isPlaying) {
        setState(() => _controlsVisible = false);
      }
    });
  }

  void _toggleControls() {
    setState(() {
      _controlsVisible = !_controlsVisible;
      if (_controlsVisible) _scheduleHide();
    });
  }

  void _togglePlay() {
    if (!_initialized) return;
    setState(() {
      _controller.value.isPlaying ? _controller.pause() : _controller.play();
      _controlsVisible = true;
    });
    _scheduleHide();
  }

  void _seek(int seconds) {
    if (!_initialized) return;
    final pos = _controller.value.position;
    final max = _controller.value.duration;
    final target = pos + Duration(seconds: seconds);
    _controller.seekTo(
        target < Duration.zero ? Duration.zero : (target > max ? max : target));
    setState(() => _controlsVisible = true);
    _scheduleHide();
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    final key = event.logicalKey;
    if (key == LogicalKeyboardKey.select ||
        key == LogicalKeyboardKey.enter ||
        key == LogicalKeyboardKey.gameButtonA) {
      _togglePlay();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowRight) {
      _seek(10);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowLeft) {
      _seek(-10);
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.arrowUp ||
        key == LogicalKeyboardKey.arrowDown) {
      _toggleControls();
      return KeyEventResult.handled;
    }
    if (key == LogicalKeyboardKey.goBack ||
        key == LogicalKeyboardKey.escape) {
      Navigator.of(context).maybePop();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  void dispose() {
    _hideTimer?.cancel();
    _controller.dispose();
    _focusNode.dispose();
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = TvScale.of(context);
    return Focus(
      focusNode: _focusNode,
      autofocus: true, // 全页唯一 autofocus
      onKeyEvent: _onKey,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: Stack(
          alignment: Alignment.center,
          children: [
            if (_initialized)
              Center(
                child: AspectRatio(
                  aspectRatio: _controller.value.aspectRatio,
                  child: VideoPlayer(_controller),
                ),
              )
            else if (_error != null)
              Padding(
                padding: EdgeInsets.all(s.pagePadding),
                child: Text(_error!,
                    style: TextStyle(
                        color: TvColors.error, fontSize: s.fontSizeBody)),
              )
            else
              const CircularProgressIndicator(color: TvColors.primary),
            if (_initialized && _controlsVisible) _buildControls(s),
            Positioned(
              top: s.s(20),
              left: s.s(24),
              child: Text(widget.title,
                  style: TextStyle(
                      color: Colors.white70, fontSize: s.fontSizeBody)),
            ),
          ],
        ),
      ),
    );
  }

  /// 控制条为纯显示层（无焦点冲突：所有操作走页面级按键）。
  Widget _buildControls(TvScale s) {
    final value = _controller.value;
    final position = value.position;
    final duration = value.duration;
    final progress = duration.inMilliseconds > 0
        ? position.inMilliseconds / duration.inMilliseconds
        : 0.0;
    String fmt(Duration d) =>
        '${d.inMinutes}:${(d.inSeconds % 60).toString().padLeft(2, '0')}';

    return Container(
      color: Colors.black45,
      padding: EdgeInsets.all(s.s(24)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(value.isPlaying ? Icons.pause : Icons.play_arrow,
                  color: Colors.white, size: s.s(34)),
              SizedBox(width: s.s(20)),
              Icon(Icons.replay_10, color: Colors.white70, size: s.s(26)),
              SizedBox(width: s.s(12)),
              Icon(Icons.forward_10, color: Colors.white70, size: s.s(26)),
              SizedBox(width: s.s(20)),
              Text('确认=播放/暂停 · 左右=±10s · 上下=隐藏',
                  style: TextStyle(
                      color: Colors.white60, fontSize: s.fontSizeSmall)),
            ],
          ),
          SizedBox(height: s.s(20)),
          Row(
            children: [
              Text(fmt(position),
                  style: TextStyle(
                      color: Colors.white, fontSize: s.fontSizeSmall)),
              Expanded(
                child: Slider(
                  value: progress.clamp(0.0, 1.0).toDouble(),
                  onChanged: (v) {
                    final target = Duration(
                        milliseconds: (v * duration.inMilliseconds).toInt());
                    _controller.seekTo(target);
                  },
                  activeColor: TvColors.primary,
                ),
              ),
              Text(fmt(duration),
                  style: TextStyle(
                      color: Colors.white, fontSize: s.fontSizeSmall)),
            ],
          ),
        ],
      ),
    );
  }
}
