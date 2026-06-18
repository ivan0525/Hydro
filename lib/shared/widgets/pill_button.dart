import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';

/// 胶囊主行动按钮（默认奶黄底 + 深墨字），对应设计稿「Add Magnet」按钮。
///
/// [expand] 为 true 时横向撑满父容器；可通过 [color] 改用其他强调色。
class PillButton extends StatelessWidget {
  const PillButton({
    required this.label,
    this.onPressed,
    this.icon,
    this.trailingIcon,
    this.color,
    this.expand = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;
  final Color? color;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    final fg = c.onAccent;
    final row = Row(
      mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (icon != null) ...[
          Icon(icon, size: 20, color: fg),
          const SizedBox(width: HydroSpacing.sm),
        ],
        Text(
          label,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                color: fg,
                fontWeight: FontWeight.w700,
              ),
        ),
        if (trailingIcon != null) ...[
          const SizedBox(width: HydroSpacing.sm),
          Icon(trailingIcon, size: 20, color: fg),
        ],
      ],
    );

    return Material(
      color: color ?? c.cream,
      borderRadius: BorderRadius.circular(HydroRadius.pill),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: HydroSpacing.xl,
            vertical: 14,
          ),
          child: row,
        ),
      ),
    );
  }
}
