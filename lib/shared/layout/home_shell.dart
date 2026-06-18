import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/theme_provider.dart';

/// 桌面端主框架：左侧导航栏 + 右侧内容区。
///
/// 通过 [StatefulNavigationShell] 在多个分支间切换，保持各分支独立状态。
/// 窄窗口下仅显示图标，宽窗口下展开文字标签（响应式）。
class HomeShell extends ConsumerWidget {
  const HomeShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  static const _destinations = <_NavItem>[
    _NavItem(icon: Icons.search, label: '搜索'),
    _NavItem(icon: Icons.download_rounded, label: '下载'),
    _NavItem(icon: Icons.bookmark_rounded, label: '资料库'),
    _NavItem(icon: Icons.settings_rounded, label: '设置'),
  ];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final extended = width >= 1100;

    return Scaffold(
      body: Row(
        children: [
          NavigationRail(
            extended: extended,
            selectedIndex: navigationShell.currentIndex,
            onDestinationSelected: _onDestinationSelected,
            leading: _buildHeader(context, ref, extended),
            destinations: [
              for (final item in _destinations)
                NavigationRailDestination(
                  icon: Icon(item.icon),
                  label: Text(item.label),
                ),
            ],
          ),
          const VerticalDivider(width: 1),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }

  /// 点击导航项：切换到对应分支。`initialLocation: true` 让重复点击回到分支根。
  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }

  Widget _buildHeader(BuildContext context, WidgetRef ref, bool extended) {
    final themeMode = ref.watch(themeModeProvider);
    final isDark = themeMode == ThemeMode.dark;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Column(
        children: [
          Icon(
            Icons.water_drop_rounded,
            color: Theme.of(context).colorScheme.primary,
            size: 28,
          ),
          if (extended) ...[
            const SizedBox(height: 4),
            Text('Hydro', style: Theme.of(context).textTheme.titleMedium),
          ],
          const SizedBox(height: 8),
          IconButton(
            tooltip: isDark ? '切换到亮色' : '切换到暗色',
            icon: Icon(isDark ? Icons.light_mode : Icons.dark_mode),
            onPressed: () => ref.read(themeModeProvider.notifier).toggle(),
          ),
        ],
      ),
    );
  }
}

class _NavItem {
  const _NavItem({required this.icon, required this.label});

  final IconData icon;
  final String label;
}
