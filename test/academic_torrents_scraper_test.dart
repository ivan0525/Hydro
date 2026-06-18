// AcademicTorrentsScraper 单元测试。
//
// 通过注入固定 XML 文本验证：解析、关键词过滤、分页（hasMore）、详情构造
// 以及单条字段缺失时的容错（跳过该条而非整体失败）。

import 'package:flutter_test/flutter_test.dart';
import 'package:hydro/core/errors/app_exception.dart';
import 'package:hydro/features/search/data/scrapers/academic_torrents_scraper.dart';

/// 构造含 [count] 条 dataset 记录的样本 XML，标题统一含关键词 `mnist`。
String _sampleXml(int count) {
  final items = StringBuffer();
  for (var i = 0; i < count; i++) {
    final hash = i.toString().padLeft(40, '0');
    items.write('''
<item>
<title>MNIST sample $i</title>
<category>Dataset</category>
<infohash>$hash</infohash>
<link>https://academictorrents.com/details/$hash</link>
<description>handwritten digits dataset number $i</description>
<size>${(i + 1) * 1024}</size>
</item>''');
  }
  return '<?xml version="1.0" encoding="UTF-8"?>'
      '<rss><channel>$items</channel></rss>';
}

AcademicTorrentsScraper _scraper(String xml, {int pageSize = 20}) {
  return AcademicTorrentsScraper(
    fetchDatabase: () async => xml,
    pageSize: pageSize,
  );
}

void main() {
  group('parseDatabase', () {
    test('提取标题/分类/infohash/体积', () {
      final records = AcademicTorrentsScraper.parseDatabase(_sampleXml(2));
      expect(records, hasLength(2));
      expect(records.first.title, 'MNIST sample 0');
      expect(records.first.category, 'Dataset');
      expect(records.first.sizeBytes, 1024);
    });

    test('缺少 infohash 或 title 的记录被跳过', () {
      final xml = '<rss><channel>'
          '<item><title>无哈希</title><category>Dataset</category></item>'
          '<item><infohash>${'a' * 40}</infohash></item>' // 无标题
          '</channel></rss>';
      expect(AcademicTorrentsScraper.parseDatabase(xml), isEmpty);
    });

    test('整体 XML 非法抛 ParseException', () {
      expect(
        () => AcademicTorrentsScraper.parseDatabase('<rss><not closed'),
        throwsA(isA<ParseException>()),
      );
    });
  });

  group('search', () {
    test('关键词过滤命中标题与描述', () async {
      final scraper = _scraper(_sampleXml(3));
      final page = await scraper.search('digits');
      expect(page.items, hasLength(3)); // 描述均含 digits
      final none = await scraper.search('不存在的词');
      expect(none.items, isEmpty);
    });

    test('分页与 hasMore', () async {
      final scraper = _scraper(_sampleXml(25), pageSize: 10);
      final first = await scraper.search('mnist');
      expect(first.items, hasLength(10));
      expect(first.hasMore, isTrue);

      final third = await scraper.search('mnist', page: 3);
      expect(third.items, hasLength(5));
      expect(third.hasMore, isFalse);
    });

    test('越界页码返回空且 hasMore=false', () async {
      final scraper = _scraper(_sampleXml(5), pageSize: 10);
      final page = await scraper.search('mnist', page: 99);
      expect(page.items, isEmpty);
      expect(page.hasMore, isFalse);
    });
  });

  group('detail', () {
    test('按 infohash 命中并构造磁力链接', () async {
      final scraper = _scraper(_sampleXml(2));
      final detail = await scraper.detail('0' * 40);
      expect(detail.title, 'MNIST sample 0');
      expect(detail.tags, contains('Dataset'));
      expect(detail.magnets, hasLength(1));
      expect(detail.magnets.first.magnet, contains('btih:${'0' * 40}'));
    });

    test('未找到资源抛 ParseException', () async {
      final scraper = _scraper(_sampleXml(1));
      expect(
        () => scraper.detail('f' * 40),
        throwsA(isA<ParseException>()),
      );
    });
  });
}
