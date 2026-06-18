import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/detail/presentation/detail_page.dart';
import '../../features/download/presentation/download_page.dart';
import '../../features/library/presentation/library_page.dart';
import '../../features/search/presentation/search_page.dart';
import '../../features/settings/presentation/settings_page.dart';
import '../../shared/layout/home_shell.dart';

/// 路由路径常量，集中管理避免硬编码字符串散落。
class AppRoutes {
  const AppRoutes._();

  static const String search = '/search';
  static const String download = '/download';
  static const String library = '/library';
  static const String settings = '/settings';

  /// 资源详情页，`:id` 为资源唯一标识。
  static const String detailName = 'detail';
}

/// 全局路由配置。
///
/// 使用 [StatefulShellRoute.indexedStack] 实现「左侧导航 + 右侧内容」骨架，
/// 各分支保持独立的导航栈与状态（切换 Tab 不丢失滚动位置）。
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.search,
  routes: [
    StatefulShellRoute.indexedStack(
      builder: (context, state, navigationShell) =>
          HomeShell(navigationShell: navigationShell),
      branches: [
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.search,
              builder: (context, state) => const SearchPage(),
              routes: [
                GoRoute(
                  path: 'detail/:id',
                  name: AppRoutes.detailName,
                  pageBuilder: (context, state) => _fadeThroughPage(
                    key: state.pageKey,
                    child:
                        DetailPage(resourceId: state.pathParameters['id'] ?? ''),
                  ),
                ),
              ],
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.download,
              builder: (context, state) => const DownloadPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.library,
              builder: (context, state) => const LibraryPage(),
            ),
          ],
        ),
        StatefulShellBranch(
          routes: [
            GoRoute(
              path: AppRoutes.settings,
              builder: (context, state) => const SettingsPage(),
            ),
          ],
        ),
      ],
    ),
  ],
  errorBuilder: (context, state) => Scaffold(
    body: Center(child: Text('页面未找到: ${state.uri}')),
  ),
);

/// 轻量「淡入 + 轻微上移」转场：替代桌面端默认 zoom/slide 转场，
/// 进出更快更顺，避免点击资源进详情时的拖影感。
CustomTransitionPage<void> _fadeThroughPage({
  required LocalKey key,
  required Widget child,
}) {
  return CustomTransitionPage<void>(
    key: key,
    child: child,
    transitionDuration: const Duration(milliseconds: 200),
    reverseTransitionDuration: const Duration(milliseconds: 160),
    transitionsBuilder: (context, animation, secondaryAnimation, child) {
      final curved = CurvedAnimation(
        parent: animation,
        curve: Curves.easeOutCubic,
        reverseCurve: Curves.easeInCubic,
      );
      return FadeTransition(
        opacity: curved,
        child: SlideTransition(
          position: Tween<Offset>(
            begin: const Offset(0, 0.02),
            end: Offset.zero,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
