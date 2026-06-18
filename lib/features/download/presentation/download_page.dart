import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../shared/layout/page_scaffold.dart';
import '../../../shared/widgets/pill_button.dart';
import '../../../shared/widgets/progress_ring.dart';
import '../../../shared/widgets/soft_card.dart';
import '../domain/download_task.dart';
import 'widgets/download_task_card.dart';

/// 下载管理页。
///
/// 阶段 4 将接入 aria2 引擎展示真实任务（进度、速度、ETA、暂停/恢复/删除）。
/// 当前为**界面样式预览**：用示例数据演示任务卡与进度环，验证组件与布局。
class DownloadPage extends ConsumerStatefulWidget {
  const DownloadPage({super.key});

  @override
  ConsumerState<DownloadPage> createState() => _DownloadPageState();
}

class _DownloadPageState extends ConsumerState<DownloadPage> {
  // 示例任务（仅用于样式预览；阶段 4 由引擎提供真实数据）。
  late List<DownloadTask> _tasks = const [
    DownloadTask(
      gid: 'demo-1',
      name: 'Ubuntu 24.04 Desktop.iso',
      status: DownloadStatus.active,
      totalBytes: 5100273664,
      completedBytes: 3417183237,
      downloadSpeed: 2621440,
    ),
    DownloadTask(
      gid: 'demo-2',
      name: 'Big Buck Bunny 4K.mp4',
      status: DownloadStatus.active,
      totalBytes: 2791728742,
      completedBytes: 949187772,
      downloadSpeed: 1468006,
    ),
    DownloadTask(
      gid: 'demo-3',
      name: 'Documentary Pack',
      status: DownloadStatus.completed,
      totalBytes: 4617089843,
      completedBytes: 4617089843,
      downloadSpeed: 0,
    ),
  ];

  void _togglePause(int index) {
    final task = _tasks[index];
    final next = task.status == DownloadStatus.active
        ? DownloadStatus.paused
        : DownloadStatus.active;
    setState(() {
      _tasks = [
        for (var i = 0; i < _tasks.length; i++)
          if (i == index)
            DownloadTask(
              gid: task.gid,
              name: task.name,
              status: next,
              totalBytes: task.totalBytes,
              completedBytes: task.completedBytes,
              downloadSpeed: next == DownloadStatus.active
                  ? task.downloadSpeed
                  : 0,
              savePath: task.savePath,
            )
          else
            _tasks[i],
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: '下载管理',
      subtitle: '实时进度、速度与任务控制',
      body: ListView(
        children: [
          const _GlobalSpeedCard(),
          const SizedBox(height: HydroSpacing.lg),
          const _PreviewNotice(),
          const SizedBox(height: HydroSpacing.lg),
          for (var i = 0; i < _tasks.length; i++) ...[
            DownloadTaskCard(
              task: _tasks[i],
              onTogglePause: () => _togglePause(i),
            ),
            const SizedBox(height: HydroSpacing.md),
          ],
          const SizedBox(height: HydroSpacing.sm),
          Align(
            alignment: Alignment.centerLeft,
            child: PillButton(
              label: '添加磁力',
              icon: Icons.link_rounded,
              trailingIcon: Icons.chevron_right_rounded,
              onPressed: () {},
            ),
          ),
        ],
      ),
    );
  }
}

/// 全局速度统计卡（示例值；阶段 4 接入 aria2 全局统计）。
class _GlobalSpeedCard extends StatelessWidget {
  const _GlobalSpeedCard();

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    final theme = Theme.of(context);
    return SoftCard(
      child: Row(
        children: [
          ProgressRing(progress: 0.62, size: 56, color: c.sky),
          const SizedBox(width: HydroSpacing.lg),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('全局速度', style: theme.textTheme.bodyMedium
                  ?.copyWith(color: c.inkMuted)),
              const SizedBox(height: 2),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: '5.8 ',
                      style: theme.textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(
                      text: 'MB/s',
                      style: theme.textTheme.titleMedium
                          ?.copyWith(color: c.inkMuted),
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

/// 预览说明条：明确当前为样式预览、非真实数据。
class _PreviewNotice extends StatelessWidget {
  const _PreviewNotice();

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    final theme = Theme.of(context);
    return SoftCard(
      color: c.mint.withValues(alpha: 0.4),
      padding: const EdgeInsets.symmetric(
        horizontal: HydroSpacing.lg,
        vertical: HydroSpacing.md,
      ),
      child: Row(
        children: [
          Icon(Icons.info_outline_rounded, size: 20, color: c.onAccent),
          const SizedBox(width: HydroSpacing.md),
          Expanded(
            child: Text(
              '界面样式预览：下载引擎（aria2）将在阶段 4 接入后显示真实任务。',
              style: theme.textTheme.bodyMedium?.copyWith(color: c.onAccent),
            ),
          ),
        ],
      ),
    );
  }
}
