import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/layout/page_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';

/// 资料库页（阶段 5 展示收藏夹、搜索历史与下载历史）。
class LibraryPage extends ConsumerWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return const PageScaffold(
      title: '资料库',
      subtitle: '收藏、搜索与下载历史',
      body: EmptyState(
        icon: Icons.bookmarks_outlined,
        title: '资料库为空',
        description: '收藏、历史等本地数据将在阶段 5 实现',
      ),
    );
  }
}
