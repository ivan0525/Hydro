import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../shared/layout/page_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';

/// 资源详情页（阶段 3 展示封面、标签、样例图与磁力链接列表）。
class DetailPage extends StatelessWidget {
  const DetailPage({required this.resourceId, super.key});

  /// 资源唯一标识，由路由参数传入。
  final String resourceId;

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: '资源详情',
      onBack: () => context.pop(),
      body: EmptyState(
        icon: Icons.description_outlined,
        title: '详情占位',
        description: '资源 #$resourceId 的详情将在阶段 3 实现',
      ),
    );
  }
}
