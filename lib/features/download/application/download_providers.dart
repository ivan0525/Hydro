import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/aria2/aria2_engine.dart';
import '../data/aria2/aria2_process_manager.dart';
import '../data/download_engine.dart';
import '../domain/download_task.dart';

/// aria2 下载引擎单例。随 Provider 释放时停止 sidecar 并清理。
final downloadEngineProvider = Provider<Aria2Engine>((ref) {
  final engine = Aria2Engine(Aria2ProcessManager());
  ref.onDispose(engine.stop);
  return engine;
});

/// 引擎启动引导：拉起 aria2c 并建立 RPC，失败时进入 error 态供 UI 提示。
final engineBootstrapProvider = FutureProvider<DownloadEngine>((ref) async {
  final engine = ref.watch(downloadEngineProvider);
  await engine.start();
  return engine;
});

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
