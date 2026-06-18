import '../../../core/errors/app_exception.dart';
import '../domain/resource_detail.dart';
import '../domain/search_result.dart';
import 'site_scraper.dart';

/// 多站聚合搜索仓库。
///
/// 持有一组 [SiteScraper]，并行调用各站 [SiteScraper.search] 后合并、去重。
/// 单站失败不影响其余站点（容错聚合）；仅当所有站点都失败时才抛出异常。
class SearchRepository {
  SearchRepository(this._scrapers);

  final List<SiteScraper> _scrapers;

  /// 按关键词聚合搜索第 [page] 页（1-based）。
  Future<SearchPage> search(String keyword, {int page = 1}) async {
    if (_scrapers.isEmpty) {
      return SearchPage(items: const [], page: page, hasMore: false);
    }

    final results = await Future.wait(
      _scrapers.map(
        (s) => s.search(keyword, page: page).then<SearchPage?>(
          (p) => p,
          onError: (_) => null, // 单站失败：记为 null，后续过滤掉。
        ),
      ),
    );

    final successful = results.whereType<SearchPage>().toList(growable: false);
    if (successful.isEmpty) {
      throw const NetworkException('所有资源站均搜索失败，请检查网络或代理设置');
    }

    // 合并并按 id 去重（多站可能命中同一资源）。
    final seen = <String>{};
    final merged = <SearchResultItem>[];
    for (final pageResult in successful) {
      for (final item in pageResult.items) {
        if (seen.add(item.id)) merged.add(item);
      }
    }

    return SearchPage(
      items: merged,
      page: page,
      hasMore: successful.any((p) => p.hasMore),
    );
  }

  /// 获取资源详情。[source] 指定来源站点 id；缺省时遍历所有站点直到命中。
  Future<ResourceDetail> detail(String id, {String? source}) async {
    final candidates = source == null
        ? _scrapers
        : _scrapers.where((s) => s.siteId == source);

    Object? lastError;
    for (final scraper in candidates) {
      try {
        return await scraper.detail(id);
      } catch (e) {
        lastError = e;
      }
    }
    throw ParseException('无法获取资源详情：$id', cause: lastError);
  }
}
