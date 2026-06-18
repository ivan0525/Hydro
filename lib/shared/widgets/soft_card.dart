import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';

/// 柔和卡片：大圆角 + 轻阴影，是「糖果色」风格的基础容器。
///
/// 传入 [onTap] 时自带水波纹反馈；[color] 默认使用主题 surface，
/// 也可传入 cream/sky/mint 等强调色做高亮卡片。
class SoftCard extends StatelessWidget {
  const SoftCard({
    required this.child,
    this.color,
    this.padding = const EdgeInsets.all(HydroSpacing.lg),
    this.radius = HydroRadius.card,
    this.onTap,
    this.width,
    this.height,
    super.key,
  });

  final Widget child;
  final Color? color;
  final EdgeInsetsGeometry padding;
  final double radius;
  final VoidCallback? onTap;
  final double? width;
  final double? height;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    final borderRadius = BorderRadius.circular(radius);
    final decorated = Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: color ?? c.surface,
        borderRadius: borderRadius,
        boxShadow: [
          BoxShadow(
            color: c.shadow,
            blurRadius: 24,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Padding(padding: padding, child: child),
    );

    if (onTap == null) return decorated;
    // 用 Material+InkWell 提供点击反馈，并裁剪到圆角内。
    return Stack(
      children: [
        decorated,
        Positioned.fill(
          child: Material(
            color: Colors.transparent,
            borderRadius: borderRadius,
            clipBehavior: Clip.antiAlias,
            child: InkWell(onTap: onTap),
          ),
        ),
      ],
    );
  }
}
