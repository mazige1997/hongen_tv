import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';

/// 资源包下载管理 —— 对应 com/ihuman/sdk/lib/download/core (IHDownloadTask/Model/Status)
/// + filedownloader (BaseDownloadTask/DownloadSpeedMonitor)。
///
/// 协议还原:
///  * 资源清单 pack_asset_summary: {platform, timestamp, revision, summaries:
///      [{id, version, size, md5, type:"zip"}]} —— 课程包(book_S1E01等)/功能包(ai_chat/ar)
///  * 单文件清单 lazy_asset_summary: {id: 路径, res: {路径: md5文件名}} —— 懒加载单文件
///  * 下载任务 IHDownloadTask: {id, url, fileName, downloadPath, totalBytes, downloadBytes, level}
///  * 下载模式 IHDownloadModel: Together(并发)/Sequentially(顺序)
///  * URL 由服务端下发 (LaunchBean.Resource_url landscape/portrait)；本地清单做版本比对与 md5 校验
class DownloadTask {
  DownloadTask({
    required this.id,
    required this.url,
    required this.fileName,
    required this.downloadPath,
    this.level = 0,
  });

  final int id;
  final String url;
  final String fileName;
  final String downloadPath;
  final int level;

  int totalBytes = 0;
  int downloadBytes = 0;
  String status = 'idle'; // idle/downloading/paused/done/failed
  String? expectedMd5;
  CancelToken? _cancelToken;
}

enum DownloadModel { together, sequentially }

class DownloadService {
  DownloadService(this.downloadDir);

  final String downloadDir;
  final Map<int, DownloadTask> _tasks = {};
  late final Dio _dio = Dio(BaseOptions(
    connectTimeout: const Duration(seconds: 20),
    sendTimeout: const Duration(seconds: 30),
    // 课程包可达数十 MB —— receiveTimeout 需宽松（dio 5 中该值为两段数据间隔）
    receiveTimeout: const Duration(minutes: 10),
  ));
  int _nextId = 1;

  /// 资源包清单解析（pack_asset_summary.json 结构）。
  static List<ResourcePack> parsePackSummary(String jsonStr) {
    final root = jsonDecode(jsonStr) as Map<String, dynamic>;
    final revision = root['revision']?.toString() ?? '';
    final list = root['summaries'];
    final out = <ResourcePack>[];
    if (list is List) {
      for (final item in list.whereType<Map<String, dynamic>>()) {
        out.add(ResourcePack.fromJson({...item, 'revision': revision}));
      }
    }
    return out;
  }

  /// 懒加载单文件清单解析（lazy_asset_summary.json 结构）。
  static List<LazyAsset> parseLazySummary(String jsonStr) {
    final root = jsonDecode(jsonStr) as Map<String, dynamic>;
    final list = root['summaries'];
    final out = <LazyAsset>[];
    if (list is List) {
      for (final item in list.whereType<Map<String, dynamic>>()) {
        final id = item['id']?.toString() ?? '';
        final res = item['res'];
        if (res is Map<String, dynamic>) {
          final md5Name = res[id]?.toString();
          if (md5Name != null) out.add(LazyAsset(id: id, md5Name: md5Name));
        }
      }
    }
    return out;
  }

  /// 新建任务（等价 IHDownloadTask）。
  DownloadTask enqueue(String url, String fileName,
      {String? expectedMd5, int level = 0}) {
    // 去重：同 URL 已有任务则返回已有任务
    for (final t in _tasks.values) {
      if (t.url == url && t.status != 'failed') return t;
    }
    final task = DownloadTask(
      id: _nextId++,
      url: url,
      fileName: fileName,
      downloadPath: '$downloadDir/$fileName',
      level: level,
    )..expectedMd5 = expectedMd5;
    _tasks[task.id] = task;
    return task;
  }

  /// 执行下载；完成后按 expectedMd5 校验（协议: pack 清单 md5 字段）。
  /// onProgress: 0..100。
  Future<DownloadTask> run(
    DownloadTask task, {
    void Function(DownloadTask task, int received, int total, int percent)?
        onProgress,
  }) async {
    // 目录可能不存在（首包下载）
    await Directory(downloadDir).create(recursive: true);
    task.status = 'downloading';
    task._cancelToken = CancelToken();
    try {
      await _dio.download(
        task.url,
        task.downloadPath,
        cancelToken: task._cancelToken,
        onReceiveProgress: (received, total) {
          task.downloadBytes = received;
          task.totalBytes = total;
          onProgress?.call(
              task, received, total, total > 0 ? received * 100 ~/ total : 0);
        },
      );
      if (task.expectedMd5 != null && task.expectedMd5!.isNotEmpty) {
        final digest = await md5File(File(task.downloadPath));
        if (digest != task.expectedMd5) {
          // md5 校验失败：删除损坏文件（防止被当作有效资源使用）
          final f = File(task.downloadPath);
          if (await f.exists()) await f.delete();
          task.status = 'failed';
          return task;
        }
      }
      task.status = 'done';
    } catch (e) {
      task.status = task._cancelToken?.isCancelled == true ? 'paused' : 'failed';
    }
    return task;
  }

  void pause(DownloadTask task) => task._cancelToken?.cancel('paused');

  Future<void> remove(DownloadTask task) async {
    task._cancelToken?.cancel('removed');
    _tasks.remove(task.id);
    final f = File(task.downloadPath);
    if (await f.exists()) await f.delete();
  }

  /// 流式文件 MD5（课程包可达数十 MB，避免整包读内存）。
  /// crypto 的 startChunkedConversion 需要 Sink<Digest> —— hex 在 close 后写入。
  static Future<String> md5File(File f) async {
    final out = _DigestHexSink();
    final input = md5.startChunkedConversion(out);
    await for (final chunk in f.openRead()) {
      input.add(chunk);
    }
    input.close();
    return out.hex;
  }
}

/// Sink<Digest> 实现：crypto chunked conversion 的终点，保存 hex。
class _DigestHexSink implements Sink<Digest> {
  String hex = '';

  @override
  void add(Digest digest) => hex = digest.toString();

  @override
  void close() {}
}

class ResourcePack {
  const ResourcePack({
    required this.id,
    required this.version,
    required this.size,
    required this.md5,
    required this.type,
    required this.revision,
  });

  final String id;
  final String version;
  final int size;
  final String md5;
  final String type;
  final String revision;

  /// 服务端命名约定: {id}_{md5}.{type}（bundleVer/revision 控制版本）。
  String get fileName => '${id}_$md5.$type';

  factory ResourcePack.fromJson(Map<String, dynamic> j) => ResourcePack(
        id: j['id']?.toString() ?? '',
        version: j['version']?.toString() ?? '',
        size: (j['size'] as num?)?.toInt() ?? 0,
        md5: j['md5']?.toString() ?? '',
        type: j['type']?.toString() ?? 'zip',
        revision: j['revision']?.toString() ?? '',
      );
}

class LazyAsset {
  const LazyAsset({required this.id, required this.md5Name});

  final String id;
  final String md5Name;
}

