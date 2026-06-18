import 'package:isar_community/isar.dart';

part 'search_history_entry.g.dart';

/// 搜索历史记录（Isar 集合）。
///
/// 以 [keyword] 唯一索引去重：再次搜索同一关键词会替换旧记录并刷新时间，
/// 因此历史里每个关键词只保留最近一次。
@collection
class SearchHistoryEntry {
  Id id = Isar.autoIncrement;

  /// 搜索关键词（去重键，大小写不敏感）。
  @Index(unique: true, replace: true, caseSensitive: false)
  late String keyword;

  /// 该次搜索返回的结果数（首页）。
  late int resultCount;

  /// 最近一次搜索时间。
  @Index()
  late DateTime searchedAt;
}
