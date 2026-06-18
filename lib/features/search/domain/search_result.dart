/// 搜索结果条目（列表展示用，JAVBUS 风格的卡片字段）。
class SearchResultItem {
  const SearchResultItem({
    required this.id,
    required this.title,
    required this.coverUrl,
    this.releaseDate,
    this.source,
  });

  /// 资源唯一标识（用于跳转详情页）。
  final String id;

  /// 标题。
  final String title;

  /// 封面图 URL。
  final String coverUrl;

  /// 发布日期（可能缺失）。
  final DateTime? releaseDate;

  /// 来源站点标识（多站聚合时区分）。
  final String? source;
}

/// 分页搜索结果。
class SearchPage {
  const SearchPage({
    required this.items,
    required this.page,
    required this.hasMore,
  });

  final List<SearchResultItem> items;

  /// 当前页码（1-based）。
  final int page;

  /// 是否还有下一页（无限滚动判断）。
  final bool hasMore;
}
