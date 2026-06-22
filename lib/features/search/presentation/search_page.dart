import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_router.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../shared/layout/page_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/pill_button.dart';
import '../../../shared/widgets/skeleton_box.dart';
import '../../../shared/widgets/soft_card.dart';
import '../application/search_controller.dart';
import '../application/search_providers.dart';
import '../application/search_state.dart';
import 'widgets/result_card.dart';

/// 资源搜索页：软风格搜索框 + 多站聚合结果 + 无限滚动分页。
class SearchPage extends ConsumerStatefulWidget {
  const SearchPage({super.key});

  @override
  ConsumerState<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends ConsumerState<SearchPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _scrollController
      ..removeListener(_onScroll)
      ..dispose();
    _controller.dispose();
    super.dispose();
  }

  /// 触底 300px 内预加载下一页。
  void _onScroll() {
    if (!_scrollController.hasClients) return;
    final position = _scrollController.position;
    if (position.pixels >= position.maxScrollExtent - 300) {
      ref.read(searchControllerProvider.notifier).loadMore();
    }
  }

  void _submit(String value) {
    FocusScope.of(context).unfocus();
    ref.read(searchControllerProvider.notifier).search(value);
  }

  void _searchKeyword(String keyword) {
    _controller.text = keyword;
    _submit(keyword);
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(searchControllerProvider);

    return PageScaffold(
      title: '资源搜索',
      belowHeader: _SearchField(controller: _controller, onSubmitted: _submit),
      body: _buildBody(state),
    );
  }

  Widget _buildBody(SearchState state) {
    switch (state.status) {
      case SearchStatus.idle:
        return _IdleView(onSearch: _searchKeyword);
      case SearchStatus.loading:
        return const _ResultSkeletonList();
      case SearchStatus.error:
        return EmptyState(
          icon: Icons.cloud_off_rounded,
          title: '搜索失败',
          description: state.error ?? '请稍后重试',
          action: PillButton(
            label: '重试',
            icon: Icons.refresh_rounded,
            onPressed: () =>
                ref.read(searchControllerProvider.notifier).retry(),
          ),
        );
      case SearchStatus.success:
      case SearchStatus.loadingMore:
        if (state.isEmptyResult) {
          return EmptyState(
            icon: Icons.search_off_rounded,
            title: '未找到结果',
            description: '没有匹配「${state.keyword}」的资源，换个关键词试试',
          );
        }
        return _ResultList(
          state: state,
          scrollController: _scrollController,
          onTapItem: (id) => context.pushNamed(
            AppRoutes.detailName,
            pathParameters: {'id': id},
          ),
          onRetryMore: () =>
              ref.read(searchControllerProvider.notifier).loadMore(),
        );
    }
  }
}

/// 空闲态：无搜索历史时显示引导空态，有历史时在上方展示「最近搜索」胶囊。
class _IdleView extends ConsumerWidget {
  const _IdleView({required this.onSearch});

  final ValueChanged<String> onSearch;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final recent = ref.watch(recentSearchesProvider).value ?? const [];
    const empty = EmptyState(
      icon: Icons.travel_explore,
      title: '开始搜索',
      description: '输入关键词（如 mnist、wikipedia）检索学术数据集磁力资源',
    );
    if (recent.isEmpty) return empty;

    final c = context.hydro;
    final theme = Theme.of(context);
    return ListView(
      children: [
        Row(
          children: [
            Icon(Icons.history_rounded, size: 18, color: c.inkMuted),
            const SizedBox(width: HydroSpacing.sm),
            Text(
              '最近搜索',
              style: theme.textTheme.titleSmall?.copyWith(
                color: c.inkMuted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: HydroSpacing.md),
        Wrap(
          spacing: HydroSpacing.sm,
          runSpacing: HydroSpacing.sm,
          children: [
            for (final entry in recent)
              ActionChip(
                label: Text(entry.keyword),
                avatar: Icon(Icons.north_east_rounded, size: 16, color: c.sky),
                backgroundColor: c.surfaceMuted,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(HydroRadius.pill),
                ),
                onPressed: () => onSearch(entry.keyword),
              ),
          ],
        ),
        const SizedBox(height: HydroSpacing.xxl),
        const Center(child: empty),
      ],
    );
  }
}

/// 软风格搜索输入框：圆角胶囊 + 次级面底色。
class _SearchField extends StatelessWidget {
  const _SearchField({required this.controller, required this.onSubmitted});

  final TextEditingController controller;
  final ValueChanged<String> onSubmitted;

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
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: '输入关键词搜索资源…',
                border: InputBorder.none,
                hintStyle: TextStyle(color: c.inkMuted),
              ),
              onSubmitted: onSubmitted,
            ),
          ),
        ],
      ),
    );
  }
}

/// 结果列表 + 底部「加载更多 / 到底」提示。
class _ResultList extends StatelessWidget {
  const _ResultList({
    required this.state,
    required this.scrollController,
    required this.onTapItem,
    required this.onRetryMore,
  });

  final SearchState state;
  final ScrollController scrollController;
  final ValueChanged<String> onTapItem;
  final VoidCallback onRetryMore;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    final items = state.items;

    return ListView.separated(
      controller: scrollController,
      itemCount: items.length + 1,
      separatorBuilder: (_, _) => const SizedBox(height: HydroSpacing.md),
      itemBuilder: (context, index) {
        if (index < items.length) {
          final item = items[index];
          return ResultCard(item: item, onTap: () => onTapItem(item.id));
        }
        // 末尾：加载更多失败 > 加载中 > 已到底。
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: HydroSpacing.lg),
          child: Center(child: _buildFooter(context, c, items.length)),
        );
      },
    );
  }

  /// 底部状态：加载更多出错（可重试）> 加载中 > 已到底。
  Widget _buildFooter(BuildContext context, HydroColors c, int count) {
    final theme = Theme.of(context);
    if (state.status != SearchStatus.loadingMore && state.error != null) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            state.error!,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: c.coral),
          ),
          const SizedBox(height: HydroSpacing.sm),
          PillButton(
            label: '重试',
            icon: Icons.refresh_rounded,
            color: c.surfaceMuted,
            onPressed: onRetryMore,
          ),
        ],
      );
    }
    if (state.status == SearchStatus.loadingMore) {
      return const SizedBox(
        width: 22,
        height: 22,
        child: CircularProgressIndicator(strokeWidth: 2.5),
      );
    }
    if (state.hasMore) return const SizedBox.shrink();
    return Text(
      '已显示全部 $count 条结果',
      style: theme.textTheme.bodySmall?.copyWith(color: c.inkMuted),
    );
  }
}

/// 首屏加载骨架列表。
class _ResultSkeletonList extends StatelessWidget {
  const _ResultSkeletonList();

  @override
  Widget build(BuildContext context) {
    return ListView.separated(
      itemCount: 6,
      separatorBuilder: (_, _) => const SizedBox(height: HydroSpacing.md),
      itemBuilder: (_, _) => SoftCard(
        padding: const EdgeInsets.all(HydroSpacing.md),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            SkeletonBox(
              width: 64,
              height: 64,
              borderRadius: HydroRadius.medium,
            ),
            SizedBox(width: HydroSpacing.lg),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SkeletonBox(height: 16),
                  SizedBox(height: HydroSpacing.sm),
                  SkeletonBox(width: 160, height: 12),
                  SizedBox(height: HydroSpacing.sm),
                  SkeletonBox(width: 100, height: 12),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
