import 'package:xml/xml.dart';

import '../../../../core/errors/app_exception.dart';
import '../../../../core/utils/magnet_builder.dart';
import '../../domain/resource_detail.dart';
import '../../domain/search_result.dart';
import '../site_scraper.dart';

/// 从外部获取 Academic Torrents 数据库 XML 文本的函数签名。
///
/// 抽出该依赖便于注入：生产环境用「网络 + 磁盘缓存」实现，测试用固定样本。
typedef DatabaseFetcher = Future<String> Function();

/// Academic Torrents 站点抓取器（合法学术数据集磁力站）。
///
/// 该站**明确禁止抓取 browse 页**并官方引导改用其 `database.xml` 全量目录
/// （每日更新、可缓存）。本实现遵循该约定：一次性拉取并解析目录，本地按
/// 关键词过滤 + 分页，详情由 infohash 构造标准磁力链接。
class AcademicTorrentsScraper implements SiteScraper {
  AcademicTorrentsScraper({
    required this.fetchDatabase,
    this.pageSize = 20,
  });

  /// 数据库文本加载器（注入以便测试）。
  final DatabaseFetcher fetchDatabase;

  /// 每页结果数。
  final int pageSize;

  /// 官方全量数据库地址（每日更新一次）。
  static const String databaseUrl = 'https://academictorrents.com/database.xml';

  @override
  String get siteId => 'academic_torrents';

  @override
  String get displayName => 'Academic Torrents';

  /// 解析后的全部记录缓存（进程内）。
  List<AtRecord>? _records;

  /// 并发去重：多个搜索同时触发时只加载一次。
  Future<List<AtRecord>>? _loading;

  @override
  Future<SearchPage> search(String keyword, {int page = 1}) async {
    final records = await _ensureLoaded();
    final query = keyword.trim().toLowerCase();

    final matched = query.isEmpty
        ? records
        : records
            .where((r) =>
                r.title.toLowerCase().contains(query) ||
                r.description.toLowerCase().contains(query))
            .toList(growable: false);

    final safePage = page < 1 ? 1 : page;
    final start = (safePage - 1) * pageSize;
    if (start >= matched.length) {
      return SearchPage(items: const [], page: safePage, hasMore: false);
    }
    final end = (start + pageSize).clamp(0, matched.length);
    final items = matched
        .sublist(start, end)
        .map((r) => r.toResultItem(siteId))
        .toList(growable: false);

    return SearchPage(
      items: items,
      page: safePage,
      hasMore: end < matched.length,
    );
  }

  @override
  Future<ResourceDetail> detail(String id) async {
    final records = await _ensureLoaded();
    for (final record in records) {
      if (record.infoHash == id) return record.toDetail(siteId);
    }
    throw ParseException('未找到资源：$id');
  }

  /// 确保数据库已加载并解析（带进程内缓存与并发去重）。
  Future<List<AtRecord>> _ensureLoaded() {
    final cached = _records;
    if (cached != null) return Future.value(cached);
    return _loading ??= _load();
  }

  Future<List<AtRecord>> _load() async {
    try {
      final xml = await fetchDatabase();
      final records = parseDatabase(xml);
      _records = records;
      return records;
    } finally {
      _loading = null;
    }
  }

  /// 解析 `database.xml`，提取所有合法记录。
  ///
  /// 单条记录字段缺失（如无 infohash）时跳过该条而非整体失败，保证站点
  /// 局部改版时仍能降级展示其余结果。整体 XML 非法才抛 [ParseException]。
  static List<AtRecord> parseDatabase(String xml) {
    final XmlDocument doc;
    try {
      doc = XmlDocument.parse(xml);
    } on XmlException catch (e) {
      throw ParseException('数据库 XML 解析失败', cause: e);
    }

    final records = <AtRecord>[];
    for (final item in doc.findAllElements('item')) {
      String text(String tag) =>
          item.getElement(tag)?.innerText.trim() ?? '';

      final infoHash = text('infohash');
      final title = text('title');
      if (infoHash.isEmpty || title.isEmpty) continue;

      records.add(
        AtRecord(
          infoHash: infoHash,
          title: title,
          category: text('category'),
          description: text('description'),
          detailUrl: text('link'),
          sizeBytes: int.tryParse(text('size')),
        ),
      );
    }
    return records;
  }
}

/// Academic Torrents 单条记录的解析中间模型。
class AtRecord {
  const AtRecord({
    required this.infoHash,
    required this.title,
    required this.category,
    required this.description,
    required this.detailUrl,
    required this.sizeBytes,
  });

  final String infoHash;
  final String title;
  final String category;
  final String description;
  final String detailUrl;
  final int? sizeBytes;

  SearchResultItem toResultItem(String source) {
    return SearchResultItem(
      id: infoHash,
      title: title,
      coverUrl: '',
      source: source,
      category: category.isEmpty ? null : category,
      sizeBytes: sizeBytes,
    );
  }

  ResourceDetail toDetail(String source) {
    final magnets = <MagnetLink>[];
    // infohash 偶有异常格式，构造失败则跳过磁力但仍展示详情。
    try {
      magnets.add(
        MagnetLink(
          magnet: MagnetBuilder.fromInfoHash(infoHash, name: title),
          name: title,
          size: sizeBytes == null ? null : _humanSize(sizeBytes!),
        ),
      );
    } on ArgumentError {
      // 忽略：无合法磁力。
    }

    return ResourceDetail(
      id: infoHash,
      title: title,
      coverUrl: '',
      description: description.isEmpty ? null : description,
      sizeBytes: sizeBytes,
      source: source,
      tags: category.isEmpty ? const [] : [category],
      magnets: magnets,
    );
  }

  static String _humanSize(int bytes) {
    const units = ['B', 'KB', 'MB', 'GB', 'TB', 'PB'];
    var value = bytes.toDouble();
    var unit = 0;
    while (value >= 1024 && unit < units.length - 1) {
      value /= 1024;
      unit++;
    }
    return '${value.toStringAsFixed(unit == 0 ? 0 : 2)} ${units[unit]}';
  }
}
