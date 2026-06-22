import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/layout/page_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/pill_button.dart';
import '../../../shared/widgets/progress_ring.dart';
import '../../../shared/widgets/soft_card.dart';
import '../../settings/application/download_settings_provider.dart';
import '../application/download_providers.dart';
import '../data/download_history_repository.dart';
import '../domain/download_task.dart';
import 'widgets/download_task_card.dart';

/// 下载管理页：接入 aria2 引擎，展示真实任务（进度、速度、ETA）并支持
/// 暂停/恢复/删除与添加磁力。
class DownloadPage extends ConsumerWidget {
  const DownloadPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final tasksAsync = ref.watch(downloadTasksProvider);
    // 建立下载历史同步与完成通知监听（与下载页同生命周期）。
    ref.watch(downloadHistorySyncProvider);

    return PageScaffold(
      title: '下载管理',
      body: tasksAsync.when(
        loading: () => const _EngineStarting(),
        error: (e, _) => _EngineError(error: e),
        data: (tasks) => _TaskList(tasks: tasks),
      ),
    );
  }
}

class _TaskList extends ConsumerWidget {
  const _TaskList({required this.tasks});

  final List<DownloadTask> tasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final speed = ref.watch(globalDownloadSpeedProvider);
    final visible = tasks
        .where((t) => t.status != DownloadStatus.removed)
        .toList();

    return ListView(
      children: [
        _GlobalSpeedCard(speed: speed, taskCount: visible.length),
        const SizedBox(height: HydroSpacing.lg),
        if (visible.isEmpty)
          const _NoTasks()
        else
          for (final task in visible) ...[
            DownloadTaskCard(
              task: task,
              onTogglePause: () => _togglePause(ref, task),
              onDelete: () => _confirmDelete(context, ref, task),
            ),
            const SizedBox(height: HydroSpacing.md),
          ],
        const SizedBox(height: HydroSpacing.sm),
        Align(
          alignment: Alignment.centerLeft,
          child: PillButton(
            label: '添加磁力',
            icon: Icons.link_rounded,
            onPressed: () => _showAddMagnet(context, ref),
          ),
        ),
      ],
    );
  }

  Future<void> _togglePause(WidgetRef ref, DownloadTask task) async {
    final engine = ref.read(downloadEngineProvider);
    try {
      if (task.status == DownloadStatus.active ||
          task.status == DownloadStatus.waiting) {
        await engine.pause(task.gid);
      } else if (task.status == DownloadStatus.paused) {
        await engine.resume(task.gid);
      }
    } on AppException {
      // 状态会在下个轮询刷新，这里静默。
    }
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    DownloadTask task,
  ) async {
    final result = await showDialog<_DeleteChoice>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('删除任务'),
        content: Text('确定删除「${task.name}」？'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(_DeleteChoice.keepFiles),
            child: const Text('仅移除任务'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(_DeleteChoice.withFiles),
            child: const Text('删除任务和文件'),
          ),
        ],
      ),
    );
    if (result == null) return;
    final engine = ref.read(downloadEngineProvider);
    try {
      await engine.remove(
        task.gid,
        deleteFiles: result == _DeleteChoice.withFiles,
      );
    } on AppException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  Future<void> _showAddMagnet(BuildContext context, WidgetRef ref) async {
    final controller = TextEditingController();
    final magnet = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('添加磁力链接'),
        content: TextField(
          controller: controller,
          autofocus: true,
          maxLines: 3,
          minLines: 1,
          decoration: const InputDecoration(
            hintText: 'magnet:?xt=urn:btih:...',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('取消'),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: const Text('添加'),
          ),
        ],
      ),
    );
    if (magnet == null || magnet.isEmpty) return;
    if (!magnet.startsWith('magnet:')) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('请输入有效的 magnet: 链接')));
      return;
    }
    if (!context.mounted) return;
    await _addMagnet(context, ref, magnet);
  }

  Future<void> _addMagnet(
    BuildContext context,
    WidgetRef ref,
    String magnet,
  ) async {
    try {
      final dir = await ref.read(effectiveDownloadDirProvider.future);
      final engine = ref.read(downloadEngineProvider);
      final gid = await engine.addMagnet(magnet, saveDir: dir);
      await ref
          .read(downloadHistoryRepositoryProvider)
          .recordAdded(gid: gid, name: magnet, source: magnet, saveDir: dir);
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('已添加到下载队列')));
    } on AppException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

enum _DeleteChoice { keepFiles, withFiles }

/// 全局速度统计卡：进行中任务速度之和 + 任务数。
class _GlobalSpeedCard extends StatelessWidget {
  const _GlobalSpeedCard({required this.speed, required this.taskCount});

  final int speed;
  final int taskCount;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    final theme = Theme.of(context);
    final formatted = Formatters.speed(speed);
    final spaceIndex = formatted.lastIndexOf(' ');
    final value = spaceIndex > 0
        ? formatted.substring(0, spaceIndex)
        : formatted;
    final unit = spaceIndex > 0 ? formatted.substring(spaceIndex + 1) : '';

    return SoftCard(
      child: Row(
        children: [
          ProgressRing(progress: speed > 0 ? 1 : 0, size: 56, color: c.sky),
          const SizedBox(width: HydroSpacing.lg),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '全局速度 · $taskCount 个任务',
                style: theme.textTheme.bodyMedium?.copyWith(color: c.inkMuted),
              ),
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '$value ',
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    TextSpan(
                      text: unit,
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: c.inkMuted,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _NoTasks extends StatelessWidget {
  const _NoTasks();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(top: HydroSpacing.xxl),
      child: EmptyState(
        icon: Icons.download_done_rounded,
        title: '暂无下载任务',
        description: '在资源详情页点击「发送到下载」，或用下方「添加磁力」开始下载',
      ),
    );
  }
}

class _EngineStarting extends StatelessWidget {
  const _EngineStarting();

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const CircularProgressIndicator(),
          const SizedBox(height: HydroSpacing.lg),
          Text('正在启动下载引擎（aria2）…', style: TextStyle(color: c.inkMuted)),
        ],
      ),
    );
  }
}

class _EngineError extends ConsumerWidget {
  const _EngineError({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final message = error is AppException
        ? (error as AppException).message
        : error.toString();
    return EmptyState(
      icon: Icons.error_outline_rounded,
      title: '下载引擎启动失败',
      description: message,
      action: PillButton(
        label: '重试',
        icon: Icons.refresh_rounded,
        onPressed: () {
          ref.invalidate(downloadEngineProvider);
          ref.invalidate(engineBootstrapProvider);
        },
      ),
    );
  }
}
