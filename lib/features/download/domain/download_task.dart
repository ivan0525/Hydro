/// 下载任务状态。
enum DownloadStatus {
  /// 等待中（队列里尚未开始）。
  waiting,

  /// 下载中。
  active,

  /// 已暂停。
  paused,

  /// 已完成。
  completed,

  /// 出错。
  error,

  /// 已移除。
  removed,
}

/// 下载任务领域模型（与具体引擎解耦）。
///
/// aria2 返回的原始状态会被映射为该模型，供 UI 直接消费。
class DownloadTask {
  const DownloadTask({
    required this.gid,
    required this.name,
    required this.status,
    required this.totalBytes,
    required this.completedBytes,
    required this.downloadSpeed,
    this.savePath,
  });

  /// aria2 任务全局 ID。
  final String gid;

  /// 任务显示名（种子名 / 文件名）。
  final String name;

  final DownloadStatus status;

  /// 总大小（字节）。0 表示尚未获取到元数据。
  final int totalBytes;

  /// 已完成大小（字节）。
  final int completedBytes;

  /// 当前下载速度（字节/秒）。
  final int downloadSpeed;

  /// 保存路径。
  final String? savePath;

  /// 进度比例 [0,1]。
  double get progress =>
      totalBytes <= 0 ? 0 : (completedBytes / totalBytes).clamp(0, 1);

  /// 预计剩余秒数；速度为 0 或已完成时返回 -1（UI 显示占位）。
  int get etaSeconds {
    final remaining = totalBytes - completedBytes;
    if (remaining <= 0 || downloadSpeed <= 0) return -1;
    return (remaining / downloadSpeed).ceil();
  }
}
