// SearchRepository 单元测试。
//
// 用伪造的 SiteScraper 验证：多站合并去重、单站失败容错、全失败抛异常。

import 'package:flutter_test/flutter_test.dart';
import 'package:hydro/core/errors/app_exception.dart';
import 'package:hydro/features/search/data/search_repository.dart';
import 'package:hydro/features/search/data/site_scraper.dart';
import 'package:hydro/features/search/domain/resource_detail.dart';
import 'package:hydro/features/search/domain/search_result.dart';

/// 伪造站点：可配置返回的条目、是否还有更多、是否抛错。
class _FakeScraper implements SiteScraper {
  _FakeScraper(
    this.siteId, {
    this.items = const [],
    this.hasMore = false,
    this.fail = false,
  });

  @override
  final String siteId;
  final List<SearchResultItem> items;
  final bool hasMore;
  final bool fail;

  @override
  String get displayName => siteId;

  @override
  Future<SearchPage> search(String keyword, {int page = 1}) async {
    if (fail) throw const NetworkException('boom');
    return SearchPage(items: items, page: page, hasMore: hasMore);
  }

  @override
  Future<ResourceDetail> detail(String id) async {
    if (fail) throw const ParseException('boom');
    return ResourceDetail(id: id, title: 'detail-$siteId', coverUrl: '');
  }
}

SearchResultItem _item(String id) =>
    SearchResultItem(id: id, title: id, coverUrl: '');

void main() {
  group('search', () {
    test('合并多站结果并按 id 去重', () async {
      final repo = SearchRepository([
        _FakeScraper('a', items: [_item('1'), _item('2')], hasMore: true),
        _FakeScraper('b', items: [_item('2'), _item('3')]),
      ]);
      final page = await repo.search('x');
      expect(page.items.map((e) => e.id), ['1', '2', '3']);
      expect(page.hasMore, isTrue); // 任一站还有更多即为 true
    });

    test('单站失败不影响其余站点', () async {
      final repo = SearchRepository([
        _FakeScraper('a', items: [_item('1')]),
        _FakeScraper('b', fail: true),
      ]);
      final page = await repo.search('x');
      expect(page.items.map((e) => e.id), ['1']);
    });

    test('所有站点失败抛 NetworkException', () async {
      final repo = SearchRepository([
        _FakeScraper('a', fail: true),
        _FakeScraper('b', fail: true),
      ]);
      expect(() => repo.search('x'), throwsA(isA<NetworkException>()));
    });

    test('无站点时返回空页', () async {
      final repo = SearchRepository([]);
      final page = await repo.search('x');
      expect(page.items, isEmpty);
      expect(page.hasMore, isFalse);
    });
  });

  group('detail', () {
    test('指定 source 命中对应站点', () async {
      final repo = SearchRepository([
        _FakeScraper('a'),
        _FakeScraper('b'),
      ]);
      final detail = await repo.detail('1', source: 'b');
      expect(detail.title, 'detail-b');
    });

    test('全部失败抛 ParseException', () async {
      final repo = SearchRepository([_FakeScraper('a', fail: true)]);
      expect(() => repo.detail('1'), throwsA(isA<ParseException>()));
    });
  });
}
