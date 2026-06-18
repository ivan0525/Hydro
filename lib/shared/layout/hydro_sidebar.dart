import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_dimens.dart';

/// 左侧导航栏（软风格）：顶部 Logo + 导航项（选中态为奶黄圆角胶囊）。
///
/// 响应式：宽窗口（[extended]）展开图标+文字，窄窗口仅图标+小字。
class HydroSidebar extends StatelessWidget {
  const HydroSidebar({
    required this.currentIndex,
    required this.onSelect,
    required this.extended,
    super.key,
  });

  final int currentIndex;
  final ValueChanged<int> onSelect;
  final bool extended;

  static const List<_NavItem> _items = [
    _NavItem(icon: Icons.search_rounded, label: '搜索'),
    _NavItem(icon: Icons.download_rounded, label: '下载'),
    _NavItem(icon: Icons.bookmark_rounded, label: '资料库'),
    _NavItem(icon: Icons.settings_rounded, label: '设置'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    final theme = Theme.of(context);
    return Container(
      width: extended ? 224 : 92,
      color: c.surface,
      padding: const EdgeInsets.symmetric(vertical: HydroSpacing.xl),
      child: Column(
        children: [
          // Logo
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: HydroSpacing.lg),
            child: Row(
              mainAxisAlignment:
                  extended ? MainAxisAlignment.start : MainAxisAlignment.center,
              children: [
                Icon(Icons.water_drop_rounded, color: c.sky, size: 30),
                if (extended) ...[
                  const SizedBox(width: HydroSpacing.sm),
                  Text(
                    'Hydro',
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(height: HydroSpacing.xl),
          for (var i = 0; i < _items.length; i++)
            _NavTile(
              item: _items[i],
              selected: i == currentIndex,
              extended: extended,
              onTap: () => onSelect(i),
            ),
          const Spacer(),
        ],
      ),
    );
  }
}

class _NavTile extends StatelessWidget {
  const _NavTile({
    required this.item,
    required this.selected,
    required this.extended,
    required this.onTap,
  });

  final _NavItem item;
  final bool selected;
  final bool extended;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    final theme = Theme.of(context);
    final fg = selected ? c.onAccent : c.inkMuted;
    final bg = selected ? c.cream : Colors.transparent;

    final content = extended
        ? Row(
            children: [
              Icon(item.icon, color: fg, size: 22),
              const SizedBox(width: HydroSpacing.md),
              Text(
                item.label,
                style: theme.textTheme.titleSmall?.copyWith(
                  color: fg,
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ],
          )
        : Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(item.icon, color: fg, size: 22),
              const SizedBox(height: 4),
              Text(
                item.label,
                style: theme.textTheme.labelSmall?.copyWith(color: fg),
              ),
            ],
          );

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: HydroSpacing.md,
        vertical: 6,
      ),
      child: Material(
        color: bg,
        borderRadius: BorderRadius.circular(HydroRadius.medium),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: extended ? HydroSpacing.lg : HydroSpacing.sm,
              vertical: HydroSpacing.md,
            ),
            child: Center(child: content),
          ),
        ),
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}
