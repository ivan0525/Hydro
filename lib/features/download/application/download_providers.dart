import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/notifications/notification_provider.dart';
import '../data/aria2/aria2_engine.dart';
import '../data/aria2/aria2_process_manager.dart';
import '../data/download_engine.dart';
import '../data/download_history_repository.dart';
import '../domain/download_task.dart';
import 'download_recovery.dart';

/// aria2 下载引擎单例。随 Provider 释放时停止 sidecar 并清理。
final downloadEngineProvider = Provider<Aria2Engine>((ref) {
  final engine = Aria2Engine(Aria2ProcessManager());
  ref.onDispose(engine.stop);
  return engine;
});

/// 引擎启动引导：拉起 aria2c 并建立 RPC，失败时进入 error 态供 UI 提示。
/// 启动后执行一次「重启兜底重建」：用 Isar 中未完成的记录补回 aria2 会话未恢复的任务。
final engineBootstrapProvider = FutureProvider<DownloadEngine>((ref) async {
  final engine = ref.watch(downloadEngineProvider);
  await engine.start();
  await _recoverUnfinished(ref, engine);
  return engine;
});

Future<void> _recoverUnfinished(Ref ref, Aria2Engine engine) async {
  final repo = ref.read(downloadHistoryRepositoryProvider);
  try {
    await engine.refresh();
    final liveGids = {for (final t in engine.currentTasks) t.gid};
    final unfinished = await repo.unfinished();
    final toResume = DownloadRecovery.recordsToResume(unfinished, liveGids);
    for (final r in toResume) {
      final oldGid = r.gid!;
      final newGid = await engine.addMagnet(r.source, saveDir: r.saveDir);
      await repo.reassignGid(oldGid: oldGid, newGid: newGid);
    }
  } on AppException {
    // 恢复失败不应阻断引擎可用。
  }
}

/// 实时任务流：引擎就绪后订阅其 [DownloadEngine.watchTasks]。
final downloadTasksProvider = StreamProvider<List<DownloadTask>>((ref) async* {
  final engine = await ref.watch(engineBootstrapProvider.future);
  yield* engine.watchTasks();
});

/// 全局下载速度（字节/秒）：进行中任务速度之和。
final globalDownloadSpeedProvider = Provider<int>((ref) {
  final tasks =
      ref.watch(downloadTasksProvider).value ?? const <DownloadTask>[];
  var sum = 0;
  for (final t in tasks) {
    if (t.status == DownloadStatus.active) sum += t.downloadSpeed;
  }
  return sum;
});

/// 下载历史同步：监听任务流，把状态变化落库，并在任务完成时发系统通知。
///
/// 返回值无意义；在下载页 `watch` 它以建立监听（与引擎同生命周期）。
final downloadHistorySyncProvider = Provider<void>((ref) {
  final repo = ref.read(downloadHistoryRepositoryProvider);
  final notifier = ref.read(notificationServiceProvider);
  var previous = const <DownloadTask>[];

  ref.listen<AsyncValue<List<DownloadTask>>>(downloadTasksProvider,
      (_, next) {
    final tasks = next.value;
    if (tasks == null) return;

    final changed = _statusChanged(previous, tasks);
    if (changed.isNotEmpty) unawaited(repo.upsertTasks(changed));

    for (final done in DownloadRecovery.newlyCompleted(previous, tasks)) {
      unawaited(notifier.show(title: '下载完成', body: done.name));
    }
    previous = tasks;
  });
});

/// 仅返回「新出现或状态变化」的任务，避免每秒进度更新都写库。
List<DownloadTask> _statusChanged(
  List<DownloadTask> previous,
  List<DownloadTask> next,
) {
  final prevStatus = {for (final t in previous) t.gid: t.status};
  return next
      .where((t) =>
          !prevStatus.containsKey(t.gid) || prevStatus[t.gid] != t.status)
      .toList();
}
