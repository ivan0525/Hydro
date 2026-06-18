import 'dart:async';
import 'dart:convert';
import 'dart:io';

import '../../../../core/errors/app_exception.dart';
import '../../domain/download_task.dart';
import '../download_engine.dart';
import 'aria2_process_manager.dart';
import 'aria2_rpc_client.dart';
import 'aria2_task_mapper.dart';

/// 基于 aria2 JSON-RPC 的下载引擎实现。
///
/// 通过 [Aria2ProcessManager] 拉起 sidecar，经 WebSocket JSON-RPC 调用
/// `aria2.addUri` / `aria2.pause` / `aria2.tellActive` 等方法；任务状态用
/// 周期轮询（默认 1s）合并 active/waiting/stopped 后映射为 [DownloadTask]。
class Aria2Engine implements DownloadEngine {
  Aria2Engine(
    this._processManager, {
    this.pollInterval = const Duration(seconds: 1),
  });

  final Aria2ProcessManager _processManager;

  /// 任务状态轮询间隔。
  final Duration pollInterval;

  Aria2RpcClient? _rpc;
  Timer? _pollTimer;
  bool _started = false;
  bool _polling = false;

  final StreamController<List<DownloadTask>> _tasksController =
      StreamController<List<DownloadTask>>.broadcast();
  List<DownloadTask> _latest = const <DownloadTask>[];

  @override
  Future<void> start() async {
    if (_started) return;
    await _processManager.start();
    await _connectWithRetry();
    _started = true;
    _startPolling();
    unawaited(_poll());
  }

  /// aria2c 启动后需短暂时间才打开 RPC 端口，这里带重试地探活。
  Future<void> _connectWithRetry({int maxAttempts = 25}) async {
    Object? lastError;
    for (var attempt = 0; attempt < maxAttempts; attempt++) {
      final client = Aria2RpcClient(
        url: _processManager.rpcUrl,
        secret: _processManager.rpcSecret,
      );
      try {
        await client.connect();
        await client.call('aria2.getVersion');
        _rpc = client;
        return;
      } on AppException catch (e) {
        lastError = e;
        await client.close();
        await Future<void>.delayed(const Duration(milliseconds: 200));
      }
    }
    throw DownloadException('aria2 RPC 启动后无法连接', cause: lastError);
  }

  /// 最近一次轮询得到的任务快照。
  List<DownloadTask> get currentTasks => _latest;

  /// 立即拉取一次任务快照（供启动后的恢复流程使用）。
  Future<void> refresh() => _poll();

  void _startPolling() {
    _pollTimer?.cancel();
    _pollTimer = Timer.periodic(pollInterval, (_) => _poll());
  }

  Future<void> _poll() async {
    final rpc = _rpc;
    if (rpc == null || _polling) return;
    _polling = true;
    try {
      final active = await rpc.call('aria2.tellActive');
      final waiting = await rpc.call('aria2.tellWaiting', <dynamic>[0, 1000]);
      final stopped = await rpc.call('aria2.tellStopped', <dynamic>[0, 1000]);

      final tasks = <DownloadTask>[
        ...Aria2TaskMapper.mapList(active),
        ...Aria2TaskMapper.mapList(waiting),
        ...Aria2TaskMapper.mapList(stopped),
      ];
      _latest = tasks;
      if (!_tasksController.isClosed) _tasksController.add(tasks);
    } on AppException {
      // 单次轮询失败（连接抖动等）忽略，下个周期重试。
    } finally {
      _polling = false;
    }
  }

  Aria2RpcClient _requireRpc() {
    final rpc = _rpc;
    if (rpc == null) throw const DownloadException('下载引擎尚未启动');
    return rpc;
  }

  @override
  Future<String> addMagnet(String magnet, {String? saveDir}) async {
    final result = await _requireRpc()
        .call('aria2.addUri', <dynamic>[<String>[magnet], _options(saveDir)]);
    await _poll();
    return '$result';
  }

  @override
  Future<String> addTorrentFile(String filePath, {String? saveDir}) async {
    final bytes = await File(filePath).readAsBytes();
    final torrent = base64Encode(bytes);
    final result = await _requireRpc().call(
      'aria2.addTorrent',
      <dynamic>[torrent, <dynamic>[], _options(saveDir)],
    );
    await _poll();
    return '$result';
  }

  Map<String, dynamic> _options(String? saveDir) {
    final options = <String, dynamic>{};
    if (saveDir != null) options['dir'] = saveDir;
    return options;
  }

  @override
  Future<void> pause(String gid) async {
    await _requireRpc().call('aria2.pause', <dynamic>[gid]);
    await _poll();
  }

  @override
  Future<void> resume(String gid) async {
    await _requireRpc().call('aria2.unpause', <dynamic>[gid]);
    await _poll();
  }

  @override
  Future<void> remove(String gid, {bool deleteFiles = false}) async {
    final rpc = _requireRpc();

    List<String> filePaths = const <String>[];
    if (deleteFiles) filePaths = await _filePathsOf(rpc, gid);

    // 进行中的任务用 remove 停止；已停止的任务用 removeDownloadResult 清理。
    try {
      await rpc.call('aria2.remove', <dynamic>[gid]);
    } on AppException {
      // 已是停止态，忽略。
    }
    try {
      await rpc.call('aria2.removeDownloadResult', <dynamic>[gid]);
    } on AppException {
      // 结果可能尚未生成或已清理，忽略。
    }

    if (deleteFiles) {
      for (final path in filePaths) {
        // 同时清理 aria2 为每个文件生成的 `.aria2` 断点续传控制文件。
        for (final target in <String>[path, '$path.aria2']) {
          try {
            final file = File(target);
            if (await file.exists()) await file.delete();
          } on FileSystemException {
            // 文件可能已被占用或删除，尽力而为。
          }
        }
      }
    }
    await _poll();
  }

  Future<List<String>> _filePathsOf(Aria2RpcClient rpc, String gid) async {
    try {
      final status = await rpc.call('aria2.tellStatus', <dynamic>[
        gid,
        <String>['files'],
      ]);
      if (status is Map && status['files'] is List) {
        return <String>[
          for (final f in status['files'] as List)
            if (f is Map && f['path'] is String &&
                (f['path'] as String).isNotEmpty)
              f['path'] as String,
        ];
      }
    } on AppException {
      // 取不到文件列表则不删文件。
    }
    return const <String>[];
  }

  @override
  Future<void> selectFiles(String gid, List<int> fileIndexes) async {
    // aria2 的 select-file 为 1-based，逗号分隔。
    final value = fileIndexes.map((i) => i + 1).join(',');
    await _requireRpc().call('aria2.changeOption', <dynamic>[
      gid,
      <String, dynamic>{'select-file': value},
    ]);
    await _poll();
  }

  @override
  Stream<List<DownloadTask>> watchTasks() async* {
    yield _latest;
    yield* _tasksController.stream;
  }

  @override
  Future<void> stop() async {
    _started = false;
    _pollTimer?.cancel();
    _pollTimer = null;
    final rpc = _rpc;
    if (rpc != null) {
      try {
        await rpc.call('aria2.shutdown');
      } on AppException {
        // 进程可能已退出，忽略，交由进程管理器兜底。
      }
      await rpc.close();
      _rpc = null;
    }
    await _processManager.stop();
    if (!_tasksController.isClosed) await _tasksController.close();
  }
}
