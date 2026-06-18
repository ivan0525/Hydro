import '../../../core/storage/models/download_record_entry.dart';
import '../domain/download_task.dart';

/// 下载恢复与完成检测的纯函数（无副作用，便于单测）。
class DownloadRecovery {
  const DownloadRecovery._();

  /// 判断来源是否可被 aria2 直接重新添加（magnet 或 http(s) 直链）。
  static bool isResumable(String source) {
    return source.startsWith('magnet:') ||
        source.startsWith('http://') ||
        source.startsWith('https://');
  }

  /// 计算需要兜底重建的记录：
  /// 未完成、来源可重建、且其 GID 不在 aria2 当前已加载任务集合中
  /// （说明 aria2 会话文件未能恢复它）。
  static List<DownloadRecordEntry> recordsToResume(
    List<DownloadRecordEntry> unfinished,
    Set<String> liveGids,
  ) {
    return unfinished
        .where((r) =>
            r.gid != null &&
            !liveGids.contains(r.gid) &&
            isResumable(r.source))
        .toList();
  }

  /// 找出「本次轮询新变为已完成」的任务（上次非完成、本次完成）。
  static List<DownloadTask> newlyCompleted(
    List<DownloadTask> previous,
    List<DownloadTask> next,
  ) {
    final completedBefore = <String>{
      for (final t in previous)
        if (t.status == DownloadStatus.completed) t.gid,
    };
    return next
        .where((t) =>
            t.status == DownloadStatus.completed &&
            !completedBefore.contains(t.gid))
        .toList();
  }
}
