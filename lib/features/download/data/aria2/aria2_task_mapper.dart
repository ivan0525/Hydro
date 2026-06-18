import '../../domain/download_task.dart';

/// aria2 状态原始数据 → 领域模型 [DownloadTask] 的纯映射逻辑。
///
/// 抽成独立的纯函数，便于单元测试且与传输层（RPC/进程）解耦。
class Aria2TaskMapper {
  const Aria2TaskMapper._();

  /// 把 `tellActive/tellWaiting/tellStopped` 返回的列表映射为任务列表。
  static List<DownloadTask> mapList(dynamic raw) {
    if (raw is! List) return const <DownloadTask>[];
    final result = <DownloadTask>[];
    for (final item in raw) {
      if (item is Map) {
        final task = mapTask(item);
        if (task != null) result.add(task);
      }
    }
    return result;
  }

  /// 把单条 aria2 status Map 映射为 [DownloadTask]；缺少 gid 时返回 null。
  static DownloadTask? mapTask(Map<dynamic, dynamic> s) {
    final gid = s['gid'];
    if (gid is! String || gid.isEmpty) return null;
    return DownloadTask(
      gid: gid,
      name: taskName(s, gid),
      status: mapStatus('${s['status']}'),
      totalBytes: _parseInt(s['totalLength']),
      completedBytes: _parseInt(s['completedLength']),
      downloadSpeed: _parseInt(s['downloadSpeed']),
      savePath: s['dir'] as String?,
    );
  }

  /// 任务显示名：优先 BT info.name，其次首文件名，最后回退 GID。
  static String taskName(Map<dynamic, dynamic> s, String gid) {
    final bt = s['bittorrent'];
    if (bt is Map) {
      final info = bt['info'];
      if (info is Map &&
          info['name'] is String &&
          (info['name'] as String).isNotEmpty) {
        return info['name'] as String;
      }
    }
    final files = s['files'];
    if (files is List && files.isNotEmpty) {
      final first = files.first;
      if (first is Map &&
          first['path'] is String &&
          (first['path'] as String).isNotEmpty) {
        return _basename(first['path'] as String);
      }
    }
    return gid;
  }

  static DownloadStatus mapStatus(String status) {
    switch (status) {
      case 'active':
        return DownloadStatus.active;
      case 'waiting':
        return DownloadStatus.waiting;
      case 'paused':
        return DownloadStatus.paused;
      case 'complete':
        return DownloadStatus.completed;
      case 'removed':
        return DownloadStatus.removed;
      case 'error':
      default:
        return DownloadStatus.error;
    }
  }

  static String _basename(String path) {
    final parts = path.split(RegExp(r'[\\/]'));
    return parts.isEmpty ? path : parts.last;
  }

  static int _parseInt(dynamic v) => v is String ? (int.tryParse(v) ?? 0) : 0;
}
