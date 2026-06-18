import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';

/// 圆形「软」图标按钮（顶栏搜索 / 通知 / 主题切换等）。
///
/// 默认填充次级面色；可通过 [background] / [foreground] 覆盖。
/// [showBadge] 为 true 时在右上角显示珊瑚色小红点（如未读通知）。
class SoftIconButton extends StatelessWidget {
  const SoftIconButton({
    required this.icon,
    this.onPressed,
    this.tooltip,
    this.size = 44,
    this.showBadge = false,
    this.background,
    this.foreground,
    super.key,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? tooltip;
  final double size;
  final bool showBadge;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    Widget button = Material(
      color: background ?? c.surfaceMuted,
      shape: const CircleBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onPressed,
        child: SizedBox(
          width: size,
          height: size,
          child: Icon(icon, size: size * 0.46, color: foreground ?? c.ink),
        ),
      ),
    );

    if (showBadge) {
      button = Stack(
        clipBehavior: Clip.none,
        children: [
          button,
          Positioned(
            right: 2,
            top: 2,
            child: Container(
              width: 10,
              height: 10,
              decoration: BoxDecoration(
                color: c.coral,
                shape: BoxShape.circle,
                border: Border.all(color: c.background, width: 2),
              ),
            ),
          ),
        ],
      );
    }

    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
