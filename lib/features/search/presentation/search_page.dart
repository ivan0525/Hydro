import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/empty_state.dart';

/// 搜索页（阶段 3 接入多站抓取与无限滚动）。
///
/// 当前为骨架：顶部搜索框 + 空态占位，验证导航与布局。
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('资源搜索'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(64),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
            child: SearchBar(
              controller: _controller,
              hintText: '输入关键词搜索资源…',
              leading: const Icon(Icons.search),
              // TODO(阶段3): 触发聚合搜索。
              onSubmitted: (_) {},
            ),
          ),
        ),
      ),
      body: const EmptyState(
        icon: Icons.travel_explore,
        title: '开始搜索',
        description: '搜索与解析功能将在阶段 3 实现',
      ),
    );
  }
}
