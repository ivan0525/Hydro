import 'package:isar_community/isar.dart';

part 'download_record_entry.g.dart';

/// 下载任务历史记录（Isar 集合）。
///
/// 在添加任务时落库（记下来源 magnet/URL 与保存目录），轮询时按 [gid] 同步
/// 进度与状态。用途有二：
/// 1. 资料库页展示下载历史，支持「再次下载」；
/// 2. 应用重启后，若 aria2 会话文件丢失，可凭 [source]+[saveDir] 兜底重建未
///    完成任务（详见 download_recovery.dart）。
@collection
class DownloadRecordEntry {
  Id id = Isar.autoIncrement;

  /// aria2 任务 GID（重启后由会话文件保持稳定；兜底重建后会被改写为新 GID）。
  @Index()
  String? gid;

  late String name;

  /// 来源：magnet: 链接 / http(s) 直链 / 种子文件路径。
  late String source;

  /// 保存目录（重建时回填到 aria2 的 `dir` 选项）。
  String? saveDir;

  /// BT infohash（磁力任务可填，便于去重/识别）。
  String? infoHash;

  int totalBytes = 0;

  int completedBytes = 0;

  /// 状态字符串（取 `DownloadStatus.name`）。
  @Index()
  late String status;

  @Index()
  late DateTime createdAt;

  DateTime? completedAt;
}
