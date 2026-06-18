// Hydro 应用骨架冒烟测试。
//
// 验证 ProviderScope + go_router 能正常构建，且默认进入搜索页，
// 左侧自定义导航栏存在。

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydro/app.dart';
import 'package:hydro/shared/layout/hydro_sidebar.dart';

void main() {
  testWidgets('应用启动后默认进入搜索页', (WidgetTester tester) async {
    await tester.pumpWidget(const ProviderScope(child: HydroApp()));
    await tester.pumpAndSettle();

    // 左侧导航与搜索页标题应同时存在。
    expect(find.text('资源搜索'), findsOneWidget);
    expect(find.byType(HydroSidebar), findsOneWidget);
  });
}
