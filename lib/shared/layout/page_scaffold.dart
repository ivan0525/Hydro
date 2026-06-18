import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';
import '../../core/theme/theme_provider.dart';
import '../widgets/soft_icon_button.dart';

/// 统一页面骨架：自定义顶栏（标题 + 圆形图标动作）+ 内容区。
///
/// 替代 Material `AppBar`，以贴合「糖果色」设计稿：左侧大标题，右侧搜索 /
/// 主题切换 / 头像。各页只需传 [title] 与 [body]；详情页可传 [onBack] 显示返回。
class PageScaffold extends ConsumerWidget {
  const PageScaffold({
    required this.title,
    required this.body,
    this.subtitle,
    this.onBack,
    this.belowHeader,
    this.trailing,
    super.key,
  });

  final String title;
  final String? subtitle;
  final Widget body;
  final VoidCallback? onBack;

  /// 标题栏下方的附加内容（如搜索框）。
  final Widget? belowHeader;

  /// 顶栏右侧额外动作（置于默认动作之前）。
  final List<Widget>? trailing;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hydro;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        HydroSpacing.xl,
        HydroSpacing.xl,
        HydroSpacing.xl,
        HydroSpacing.lg,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              if (onBack != null) ...[
                SoftIconButton(icon: Icons.arrow_back_rounded, onPressed: onBack),
                const SizedBox(width: HydroSpacing.md),
              ],
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: theme.textTheme.headlineMedium
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (subtitle != null) ...[
                      const SizedBox(height: 2),
                      Text(
                        subtitle!,
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: c.inkMuted),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: HydroSpacing.md),
              ...?trailing,
              if (trailing != null) const SizedBox(width: HydroSpacing.sm),
              const SoftIconButton(icon: Icons.search_rounded),
              const SizedBox(width: HydroSpacing.sm),
              const _ThemeToggleButton(),
              const SizedBox(width: HydroSpacing.sm),
              const SoftIconButton(
                icon: Icons.notifications_none_rounded,
                showBadge: true,
              ),
            ],
          ),
          if (belowHeader != null) ...[
            const SizedBox(height: HydroSpacing.lg),
            belowHeader!,
          ],
          const SizedBox(height: HydroSpacing.xl),
          Expanded(child: body),
        ],
      ),
    );
  }
}

/// 顶栏主题切换按钮：根据当前「有效」亮暗显示太阳 / 月亮，点击显式切换。
class _ThemeToggleButton extends ConsumerWidget {
  const _ThemeToggleButton();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final mode = ref.watch(themeModeProvider);
    final platformDark =
        MediaQuery.platformBrightnessOf(context) == Brightness.dark;
    final isDark =
        mode == ThemeMode.dark || (mode == ThemeMode.system && platformDark);
    return SoftIconButton(
      icon: isDark ? Icons.light_mode_rounded : Icons.dark_mode_rounded,
      tooltip: isDark ? '切换到亮色' : '切换到暗色',
      onPressed: () => ref
          .read(themeModeProvider.notifier)
          .set(isDark ? ThemeMode.light : ThemeMode.dark),
    );
  }
}
