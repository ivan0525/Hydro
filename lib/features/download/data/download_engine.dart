import '../domain/download_task.dart';

/// 下载引擎抽象接口（阶段 1.1 选型确定为 aria2，实现见 [aria2] 目录）。
///
/// 上层 UI / Notifier 只依赖该接口，未来若切换到 Rust FFI / libtorrent，
/// 仅需提供新的实现而无需改动业务层。
abstract interface class DownloadEngine {
  /// 启动引擎（拉起 aria2 sidecar、建立 RPC 连接）。
  Future<void> start();

  /// 关闭引擎并清理资源。
  Future<void> stop();

  /// 添加磁力链接任务，返回任务 GID。
  Future<String> addMagnet(String magnet, {String? saveDir});

  /// 添加种子文件任务，返回任务 GID。
  Future<String> addTorrentFile(String filePath, {String? saveDir});

  /// 暂停指定任务。
  Future<void> pause(String gid);

  /// 恢复指定任务。
  Future<void> resume(String gid);

  /// 移除任务，[deleteFiles] 为真时同时删除已下载文件。
  Future<void> remove(String gid, {bool deleteFiles = false});

  /// 选择多文件种子中要下载的文件索引（1-based，aria2 约定）。
  Future<void> selectFiles(String gid, List<int> fileIndexes);

  /// 任务状态变更流（供 UI 实时刷新进度 / 速度）。
  Stream<List<DownloadTask>> watchTasks();
}
