import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';

/// 通用空态占位组件（无搜索结果 / 无下载任务 / 收藏为空等场景复用）。
///
/// 软风格：图标置于柔和圆形底盘中，文案居中。
class EmptyState extends StatelessWidget {
  const EmptyState({
    required this.icon,
    required this.title,
    this.description,
    this.action,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? description;

  /// 可选的行动按钮（如「添加磁力」）。
  final Widget? action;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final c = context.hydro;
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 96,
            height: 96,
            decoration: BoxDecoration(
              color: c.surfaceMuted,
              shape: BoxShape.circle,
            ),
            child: Icon(icon, size: 44, color: c.inkMuted),
          ),
          const SizedBox(height: HydroSpacing.lg),
          Text(
            title,
            style: theme.textTheme.titleMedium
                ?.copyWith(fontWeight: FontWeight.w600),
          ),
          if (description != null) ...[
            const SizedBox(height: HydroSpacing.sm),
            Text(
              description!,
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: c.inkMuted),
            ),
          ],
          if (action != null) ...[
            const SizedBox(height: HydroSpacing.xl),
            action!,
          ],
        ],
      ),
    );
  }
}
