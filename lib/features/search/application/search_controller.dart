import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/errors/app_exception.dart';
import '../data/search_history_repository.dart';
import 'search_providers.dart';
import 'search_state.dart';

/// 搜索控制器：发起搜索与无限滚动加载下一页。
class SearchController extends Notifier<SearchState> {
  @override
  SearchState build() => const SearchState();

  /// 发起新搜索（重置分页）。空关键词不触发。
  Future<void> search(String keyword) async {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;

    state = SearchState(status: SearchStatus.loading, keyword: trimmed);
    try {
      final result =
          await ref.read(searchRepositoryProvider).search(trimmed, page: 1);
      state = SearchState(
        status: SearchStatus.success,
        keyword: trimmed,
        items: result.items,
        page: 1,
        hasMore: result.hasMore,
      );
      // 记录搜索历史（去重；失败不影响搜索结果展示）。
      unawaited(ref
          .read(searchHistoryRepositoryProvider)
          .record(trimmed, result.items.length));
    } on AppException catch (e) {
      state = SearchState(
        status: SearchStatus.error,
        keyword: trimmed,
        error: e.message,
      );
    } catch (e) {
      state = SearchState(
        status: SearchStatus.error,
        keyword: trimmed,
        error: '搜索失败：$e',
      );
    }
  }

  /// 加载下一页（无限滚动触底调用）。
  ///
  /// 仅在「已有结果且还有更多且当前不在加载中」时执行，天然防抖。
  Future<void> loadMore() async {
    final current = state;
    if (current.status != SearchStatus.success ||
        !current.hasMore ||
        current.keyword.isEmpty) {
      return;
    }

    state = current.copyWith(status: SearchStatus.loadingMore);
    try {
      final next = current.page + 1;
      final result = await ref
          .read(searchRepositoryProvider)
          .search(current.keyword, page: next);
      state = current.copyWith(
        status: SearchStatus.success,
        items: [...current.items, ...result.items],
        page: next,
        hasMore: result.hasMore,
      );
    } on AppException catch (e) {
      // 加载更多失败：保留已有结果，回到 success 态并记录错误信息。
      state = current.copyWith(status: SearchStatus.success, error: e.message);
    } catch (e) {
      state =
          current.copyWith(status: SearchStatus.success, error: '加载更多失败：$e');
    }
  }

  /// 重试当前关键词。
  Future<void> retry() => search(state.keyword);
}

final searchControllerProvider =
    NotifierProvider<SearchController, SearchState>(SearchController.new);
