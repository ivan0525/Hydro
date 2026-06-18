import '../domain/search_result.dart';

/// 搜索流程状态机。
enum SearchStatus {
  /// 未发起搜索（首屏引导）。
  idle,

  /// 首页加载中（展示骨架屏）。
  loading,

  /// 加载下一页中（列表底部小转圈）。
  loadingMore,

  /// 已有结果。
  success,

  /// 出错。
  error,
}

/// 搜索页不可变状态。
class SearchState {
  const SearchState({
    this.status = SearchStatus.idle,
    this.keyword = '',
    this.items = const [],
    this.page = 0,
    this.hasMore = false,
    this.error,
  });

  final SearchStatus status;
  final String keyword;
  final List<SearchResultItem> items;

  /// 已加载到的页码（1-based，0 表示尚未加载）。
  final int page;
  final bool hasMore;
  final String? error;

  bool get isEmptyResult => status == SearchStatus.success && items.isEmpty;

  SearchState copyWith({
    SearchStatus? status,
    String? keyword,
    List<SearchResultItem>? items,
    int? page,
    bool? hasMore,
    String? error,
  }) {
    return SearchState(
      status: status ?? this.status,
      keyword: keyword ?? this.keyword,
      items: items ?? this.items,
      page: page ?? this.page,
      hasMore: hasMore ?? this.hasMore,
      error: error,
    );
  }
}
