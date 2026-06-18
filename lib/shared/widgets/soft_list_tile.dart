import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import 'soft_card.dart';

/// 通用列表项（软风格）：左侧彩色图标徽标 + 标题/副标题 + 右侧尾部。
///
/// 用于设置项、资料库条目等场景；点击区域整卡可点。
class SoftListTile extends StatelessWidget {
  const SoftListTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.iconColor,
    this.trailing,
    this.onTap,
    super.key,
  });

  final IconData icon;
  final String title;
  final String? subtitle;

  /// 图标徽标底色（默认天蓝）。
  final Color? iconColor;
  final Widget? trailing;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    final theme = Theme.of(context);
    final badge = iconColor ?? c.sky;
    return SoftCard(
      onTap: onTap,
      padding: const EdgeInsets.symmetric(
        horizontal: HydroSpacing.lg,
        vertical: HydroSpacing.md,
      ),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: badge.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(HydroRadius.medium),
            ),
            child: Icon(icon, size: 22, color: c.onAccent),
          ),
          const SizedBox(width: HydroSpacing.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                if (subtitle != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    subtitle!,
                    style: theme.textTheme.bodySmall
                        ?.copyWith(color: c.inkMuted),
                  ),
                ],
              ],
            ),
          ),
          if (trailing != null) ...[
            const SizedBox(width: HydroSpacing.md),
            trailing!,
          ],
        ],
      ),
    );
  }
}
