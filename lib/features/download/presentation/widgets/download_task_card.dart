import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/progress_ring.dart';
import '../../../../shared/widgets/soft_card.dart';
import '../../domain/download_task.dart';

/// 下载任务卡片：类型图标 + 名称 + 速度/大小 + 暂停/继续 + 进度环。
///
/// 纯展示组件，数据来自 [DownloadTask] 领域模型；交互通过 [onTogglePause]
/// 回调上抛，便于阶段 4 接入 aria2 引擎后复用。
class DownloadTaskCard extends StatelessWidget {
  const DownloadTaskCard({
    required this.task,
    this.accent,
    this.onTogglePause,
    this.onDelete,
    super.key,
  });

  final DownloadTask task;

  /// 该卡片的强调色（进度环 / 图标徽标）。默认按状态推断。
  final Color? accent;
  final VoidCallback? onTogglePause;
  final VoidCallback? onDelete;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    final theme = Theme.of(context);
    final accentColor = accent ?? _accentFor(c, task.status);
    final isActive = task.status == DownloadStatus.active;
    final isDone = task.status == DownloadStatus.completed;

    return SoftCard(
      child: Row(
        children: [
          // 类型徽标
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: accentColor.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(HydroRadius.medium),
            ),
            child: Icon(_iconFor(task), color: c.onAccent),
          ),
          const SizedBox(width: HydroSpacing.lg),
          // 名称 + 副信息
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  task.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Text(
                  _subtitle(task),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(color: c.inkMuted),
                ),
              ],
            ),
          ),
          const SizedBox(width: HydroSpacing.md),
          // 暂停 / 继续（完成态隐藏）
          if (!isDone)
            IconButton(
              onPressed: onTogglePause,
              style: IconButton.styleFrom(
                backgroundColor: c.surfaceMuted,
                foregroundColor: c.ink,
              ),
              icon: Icon(isActive ? Icons.pause_rounded : Icons.play_arrow_rounded),
              tooltip: isActive ? '暂停' : '继续',
            ),
          const SizedBox(width: HydroSpacing.sm),
          // 删除任务
          if (onDelete != null)
            IconButton(
              onPressed: onDelete,
              style: IconButton.styleFrom(
                backgroundColor: c.surfaceMuted,
                foregroundColor: c.ink,
              ),
              icon: const Icon(Icons.delete_outline_rounded),
              tooltip: '删除',
            ),
          const SizedBox(width: HydroSpacing.md),
          // 进度环
          ProgressRing(
            progress: task.progress,
            size: 56,
            color: accentColor,
            center: Text(
              '${(task.progress * 100).round()}%',
              style: theme.textTheme.labelLarge
                  ?.copyWith(fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }

  /// 副标题：下载中显示「速度 · 总大小」，否则显示状态 · 总大小。
  String _subtitle(DownloadTask task) {
    final size = Formatters.bytes(task.totalBytes);
    switch (task.status) {
      case DownloadStatus.active:
        final done = Formatters.bytes(task.completedBytes);
        final eta = task.etaSeconds >= 0
            ? ' · 剩 ${Formatters.duration(task.etaSeconds)}'
            : '';
        return '${Formatters.speed(task.downloadSpeed)} · $done / $size$eta';
      case DownloadStatus.paused:
        return '已暂停 · $size';
      case DownloadStatus.completed:
        return '已完成 · $size';
      case DownloadStatus.waiting:
        return '等待中 · $size';
      case DownloadStatus.error:
        return '出错 · $size';
      case DownloadStatus.removed:
        return '已移除';
    }
  }

  Color _accentFor(HydroColors c, DownloadStatus status) {
    switch (status) {
      case DownloadStatus.active:
        return c.sky;
      case DownloadStatus.paused:
      case DownloadStatus.waiting:
        return c.mint;
      case DownloadStatus.completed:
        return c.coral;
      case DownloadStatus.error:
      case DownloadStatus.removed:
        return c.coral;
    }
  }

  IconData _iconFor(DownloadTask task) {
    final name = task.name.toLowerCase();
    if (name.endsWith('.iso') || name.endsWith('.img')) return Icons.album_rounded;
    if (name.contains('.mp4') || name.contains('4k') || name.contains('mkv')) {
      return Icons.movie_rounded;
    }
    if (task.status == DownloadStatus.completed) return Icons.check_rounded;
    return Icons.insert_drive_file_rounded;
  }
}
