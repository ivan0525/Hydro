import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import 'hydro_sidebar.dart';

/// 桌面端主框架：左侧导航栏 + 右侧内容区。
///
/// 通过 [StatefulNavigationShell] 在多个分支间切换，保持各分支独立状态。
/// 宽窗口展开导航文字标签，窄窗口仅显示图标（响应式）。
class HomeShell extends ConsumerWidget {
  const HomeShell({required this.navigationShell, super.key});

  final StatefulNavigationShell navigationShell;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final width = MediaQuery.sizeOf(context).width;
    final extended = width >= 1100;
    final c = context.hydro;

    return Scaffold(
      backgroundColor: c.background,
      body: Row(
        children: [
          HydroSidebar(
            currentIndex: navigationShell.currentIndex,
            onSelect: _onDestinationSelected,
            extended: extended,
          ),
          Expanded(child: navigationShell),
        ],
      ),
    );
  }

  /// 点击导航项：切换到对应分支。重复点击当前分支回到其根路由。
  void _onDestinationSelected(int index) {
    navigationShell.goBranch(
      index,
      initialLocation: index == navigationShell.currentIndex,
    );
  }
}
