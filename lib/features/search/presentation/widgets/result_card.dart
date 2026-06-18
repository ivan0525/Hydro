import 'package:flutter/material.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_dimens.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../shared/widgets/soft_card.dart';
import '../../domain/search_result.dart';

/// 搜索结果卡片（JAVBUS 风格的封面 + 标题 + 元信息）。
///
/// 站点无封面图时，用按分类着色的渐变占位 + 图标兜底，保证视觉一致。
class ResultCard extends StatelessWidget {
  const ResultCard({required this.item, this.onTap, super.key});

  final SearchResultItem item;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    final theme = Theme.of(context);
    final accent = _accentColor(c, item.category);

    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.all(HydroSpacing.md),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _Cover(accent: accent, icon: _iconFor(item.category)),
          const SizedBox(width: HydroSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  item.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: HydroSpacing.sm),
                Wrap(
                  spacing: HydroSpacing.sm,
                  runSpacing: HydroSpacing.xs,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    if (item.category != null && item.category!.isNotEmpty)
                      _Chip(label: item.category!, color: accent),
                    if (item.sizeBytes != null)
                      _MetaText(
                        icon: Icons.sd_storage_outlined,
                        text: Formatters.bytes(item.sizeBytes!),
                      ),
                    if (item.source != null)
                      _MetaText(
                        icon: Icons.public,
                        text: item.source!,
                      ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: HydroSpacing.sm),
          Icon(Icons.chevron_right_rounded, color: c.inkMuted),
        ],
      ),
    );
  }

  Color _accentColor(HydroColors c, String? category) {
    final key = (category ?? '').toLowerCase();
    if (key.contains('dataset')) return c.sky;
    if (key.contains('paper') || key.contains('collection')) return c.mint;
    if (key.contains('video') || key.contains('course')) return c.coral;
    return c.cream;
  }

  IconData _iconFor(String? category) {
    final key = (category ?? '').toLowerCase();
    if (key.contains('dataset')) return Icons.dataset_outlined;
    if (key.contains('paper')) return Icons.article_outlined;
    if (key.contains('video') || key.contains('course')) {
      return Icons.ondemand_video_outlined;
    }
    return Icons.folder_zip_outlined;
  }
}

/// 封面占位：渐变方块 + 分类图标。
class _Cover extends StatelessWidget {
  const _Cover({required this.accent, required this.icon});

  final Color accent;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    return Container(
      width: 64,
      height: 64,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [accent.withValues(alpha: 0.7), accent.withValues(alpha: 0.35)],
        ),
        borderRadius: BorderRadius.circular(HydroRadius.medium),
      ),
      child: Icon(icon, color: c.onAccent, size: 28),
    );
  }
}

class _Chip extends StatelessWidget {
  const _Chip({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: HydroSpacing.md, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(HydroRadius.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelMedium
            ?.copyWith(color: c.onAccent, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _MetaText extends StatelessWidget {
  const _MetaText({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 14, color: c.inkMuted),
        const SizedBox(width: 4),
        Text(
          text,
          style: Theme.of(context)
              .textTheme
              .bodySmall
              ?.copyWith(color: c.inkMuted),
        ),
      ],
    );
  }
}
