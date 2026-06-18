import '../../domain/download_task.dart';
import '../download_engine.dart';
import 'aria2_process_manager.dart';

/// 基于 aria2 JSON-RPC 的下载引擎实现（阶段 4 填充具体 RPC 调用）。
///
/// 通过 [Aria2ProcessManager] 拉起 sidecar，再经 WebSocket JSON-RPC
/// 调用 `aria2.addUri` / `aria2.pause` / `aria2.tellActive` 等方法。
/// 当前为骨架：方法签名与生命周期已就位，业务逻辑标记 TODO。
class Aria2Engine implements DownloadEngine {
  Aria2Engine(this._processManager);

  final Aria2ProcessManager _processManager;

  @override
  Future<void> start() async {
    await _processManager.start();
    // TODO(阶段4): 建立 WebSocket JSON-RPC 连接并开始轮询/订阅任务状态。
  }

  @override
  Future<void> stop() async {
    // TODO(阶段4): 关闭 RPC 连接。
    await _processManager.stop();
  }

  @override
  Future<String> addMagnet(String magnet, {String? saveDir}) {
    throw UnimplementedError('aria2.addUri 将在阶段 4 实现');
  }

  @override
  Future<String> addTorrentFile(String filePath, {String? saveDir}) {
    throw UnimplementedError('aria2.addTorrent 将在阶段 4 实现');
  }

  @override
  Future<void> pause(String gid) {
    throw UnimplementedError('aria2.pause 将在阶段 4 实现');
  }

  @override
  Future<void> resume(String gid) {
    throw UnimplementedError('aria2.unpause 将在阶段 4 实现');
  }

  @override
  Future<void> remove(String gid, {bool deleteFiles = false}) {
    throw UnimplementedError('aria2.remove 将在阶段 4 实现');
  }

  @override
  Future<void> selectFiles(String gid, List<int> fileIndexes) {
    throw UnimplementedError('aria2.changeOption(select-file) 将在阶段 4 实现');
  }

  @override
  Stream<List<DownloadTask>> watchTasks() {
    // TODO(阶段4): 周期性调用 tellActive/tellWaiting/tellStopped 并映射为模型。
    return const Stream<List<DownloadTask>>.empty();
  }
}
