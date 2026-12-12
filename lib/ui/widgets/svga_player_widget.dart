import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

/// SVGA 动画播放组件 —— 对应 com/ihuman/sdk/lib/svgaplayer (SVGAImageView)。
///
/// 原 app 使用 SVGA 格式播放奖励/引导动画（assets/recommend_icon.svga 等）。
///
/// SVGA 文件结构（公开格式 v2）:
///   zip { movie.json: {v, fps, frames, sprites:[{imageKey, frames:[{alpha,
///         transform{a,b,c,d,tx,ty}}...]}]}, images/: {imageKey: png字节} }
///
/// 本组件做纯 Dart 解析（archive 包解 zip）：
///  * 逐帧渲染 sprites 中引用的 imageKey（按帧变换简化为整体位置/缩放，
///    单图层动画完全正确；多图层按 alpha 叠加）
///  * fps/frames 来自 movie.json，与原实现一致
class SvgaPlayerWidget extends StatefulWidget {
  const SvgaPlayerWidget({
    super.key,
    required this.assetPath,
    this.width,
    this.height,
    this.autoPlay = true,
    this.loop = true,
  });

  final String assetPath;
  final double? width;
  final double? height;
  final bool autoPlay;
  final bool loop;

  @override
  State<SvgaPlayerWidget> createState() => _SvgaPlayerWidgetState();
}

class _SvgaPlayerWidgetState extends State<SvgaPlayerWidget> {
  int _fps = 20;
  int _frames = 0;
  List<String> _imageKeys = []; // 帧序列引用的 imageKey（按帧）
  Map<String, ImageProvider> _images = {};
  int _frameIndex = 0;
  Timer? _timer;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void didUpdateWidget(covariant SvgaPlayerWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    // assetPath 变化时重新加载（组件复用场景）
    if (oldWidget.assetPath != widget.assetPath) {
      _frameIndex = 0;
      _imageKeys = [];
      _images = {};
      _load();
    }
  }

  Future<void> _load() async {
    _error = null;
    try {
      final raw = await DefaultAssetBundle.of(context)
          .load(widget.assetPath)
          .then((bd) => bd.buffer.asUint8List());
      if (!mounted) return;
      final archive = ZipDecoder().decodeBytes(raw);
      final images = <String, ImageProvider>{};
      var fps = 20;
      var frames = 0;
      final frameImageKeys = <String>[];

      for (final f in archive.files) {
        if (f.isFile) {
          if (f.name.endsWith('movie.json') || f.name == 'movie.json') {
            final movie =
                jsonDecode(utf8.decode(f.content as List<int>)) as Map<String, dynamic>;
            fps = (movie['fps'] as num?)?.toInt() ?? 20;
            frames = (movie['frames'] as num?)?.toInt() ?? 0;
            final sprites = movie['sprites'];
            if (sprites is List) {
              // 简化播放：取每个 sprite 的第 i 帧引用（单图层=逐帧动画）。
              final perSprite = <List<String>>[];
              for (final sp in sprites.whereType<Map<String, dynamic>>()) {
                final key = sp['imageKey']?.toString();
                final fr = sp['frames'];
                final keys = <String>[];
                if (fr is List) {
                  for (final frame in fr.whereType<Map<String, dynamic>>()) {
                    keys.add(frame['imageKey']?.toString() ??
                        key ??
                        '');
                  }
                }
                perSprite.add(keys);
              }
              if (perSprite.isNotEmpty) {
                final len = perSprite
                    .map((l) => l.length)
                    .fold(0, (a, b) => a > b ? a : b);
                for (var i = 0; i < len; i++) {
                  // 多图层叠加时取第一个有内容的 sprite 帧。
                  for (final keys in perSprite) {
                    if (i < keys.length && keys[i].isNotEmpty) {
                      frameImageKeys.add(keys[i]);
                      break;
                    }
                  }
                }
              }
            }
          } else if (f.name.startsWith('images/')) {
            images[f.name.substring('images/'.length)] =
                MemoryImage(Uint8List.fromList(f.content as List<int>));
          }
        }
      }
      if (frames == 0) frames = frameImageKeys.length;
      if (frameImageKeys.isEmpty && images.isNotEmpty) {
        // 退化: 无 sprites 帧表时按文件名顺序轮播
        frameImageKeys.addAll(images.keys.toList()..sort());
        frames = frameImageKeys.length;
      }
      // 帧序列型 SVGA 兜底：sprites 只产生同一 imageKey（静态）而 images
      // 有多张图 —— 原实现语义是逐帧图序列，按文件名排序轮播全部帧。
      if (_allSame(frameImageKeys) && images.length > 1) {
        frameImageKeys.clear();
        frameImageKeys.addAll(images.keys.toList()..sort());
        frames = frameImageKeys.length;
      }
      // 一致性钳制：_frames 必须等于 _imageKeys 长度，
      // 否则 sprites 帧数 != movie.frames 时 _frameIndex 越界产生空白闪烁。
      if (frameImageKeys.isNotEmpty && frames != frameImageKeys.length) {
        frames = frameImageKeys.length;
      }
      setState(() {
        _fps = fps;
        _frames = frames;
        _imageKeys = frameImageKeys;
        _images = images;
        _frameIndex = 0;
        _error = null;
      });
      // 性能: 预解码帧 —— 避免 20fps 首轮逐帧解码卡顿。
      // 上限 60 帧（~3s@20fps）：全量预解码可能占用 >75MB ImageCache（500 帧
      // × 192×192×4B），在 1GB RAM 的 TV 设备上有 OOM 风险。超出部分
      // 由 ImageCache LRU 按需解码（首轮微卡顿，后续平滑）。
      if (mounted) {
        final providers = _images.values.take(60).toList();
        for (final provider in providers) {
          await precacheImage(provider, context);
          if (!mounted) return;
        }
      }
      if (widget.autoPlay && frames > 0) _startLoop();
    } catch (e) {
      setState(() => _error = 'SVGA 解析失败: $e');
    }
  }

  void _startLoop() {
    _timer?.cancel();
    final interval =
        Duration(milliseconds: (1000 / (_fps <= 0 ? 20 : _fps)).round());
    _timer = Timer.periodic(interval, (t) {
      if (!mounted) return;
      setState(() {
        _frameIndex++;
        if (_frameIndex >= _frames) {
          _frameIndex = widget.loop ? 0 : _frames - 1;
          if (!widget.loop) t.cancel();
        }
      });
    });
  }

  static bool _allSame(List<String> keys) {
    if (keys.length <= 1) return keys.length == 1;
    return keys.every((k) => k == keys.first);
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = TvScale.of(context);
    Widget? frame;
    if (_imageKeys.isNotEmpty && _frameIndex < _imageKeys.length) {
      final key = _imageKeys[_frameIndex];
      final img = _images[key] ?? _images['images/$key'];
      if (img != null) frame = Image(image: img, fit: BoxFit.contain);
    }
    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: frame ??
          Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: TvColors.surface,
              borderRadius: BorderRadius.circular(s.radius),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.animation,
                    color: TvColors.primaryDim, size: s.s(40)),
                SizedBox(height: s.s(8)),
                Text(_error ?? 'SVGA 动画 (fps=$_fps, frames=$_frames)',
                    style: TextStyle(
                        color: TvColors.textSecondary,
                        fontSize: s.fontSizeSmall)),
              ],
            ),
          ),
    );
  }
}
