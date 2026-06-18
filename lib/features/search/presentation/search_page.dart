import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../shared/layout/page_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';

/// 搜索页（阶段 3 接入多站抓取与无限滚动）。
///
/// 当前为骨架：软风格搜索框 + 空态占位，验证导航与布局。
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
    return PageScaffold(
      title: '资源搜索',
      subtitle: '聚合多站点资源（阶段 3 接入）',
      belowHeader: _SearchField(controller: _controller),
      body: const EmptyState(
        icon: Icons.travel_explore,
        title: '开始搜索',
        description: '输入关键词后，将聚合展示多站点资源（阶段 3 实现）',
      ),
    );
  }
}

/// 软风格搜索输入框：圆角胶囊 + 次级面底色，无边框。
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller});

  final TextEditingController controller;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    return Container(
      decoration: BoxDecoration(
        color: c.surfaceMuted,
        borderRadius: BorderRadius.circular(HydroRadius.pill),
      ),
      padding: const EdgeInsets.symmetric(horizontal: HydroSpacing.lg),
      child: Row(
        children: [
          Icon(Icons.search_rounded, color: c.inkMuted),
          const SizedBox(width: HydroSpacing.md),
          Expanded(
            child: TextField(
              controller: controller,
              decoration: InputDecoration(
                hintText: '输入关键词搜索资源…',
                border: InputBorder.none,
                hintStyle: TextStyle(color: c.inkMuted),
              ),
              // TODO(阶段3): 触发聚合搜索。
              onSubmitted: (_) {},
            ),
          ),
        ],
      ),
    );
  }
}
