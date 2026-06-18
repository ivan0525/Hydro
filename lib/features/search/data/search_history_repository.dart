import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import '../../../core/storage/app_database.dart';
import '../../../core/storage/models/search_history_entry.dart';

/// 搜索历史仓库：记录关键词（去重）、读取最近列表、清除。
abstract interface class SearchHistoryRepository {
  /// 记录一次搜索（同关键词去重并刷新时间）。
  Future<void> record(String keyword, int resultCount);

  /// 最近搜索列表（按时间倒序）。
  Future<List<SearchHistoryEntry>> recent({int limit = 12});

  /// 删除单条关键词。
  Future<void> remove(String keyword);

  /// 清空全部历史。
  Future<void> clear();

  /// 数据变更信号（用于 UI 自动刷新）。
  Stream<void> watch();
}

/// Isar 实现。
class IsarSearchHistoryRepository implements SearchHistoryRepository {
  IsarSearchHistoryRepository(this._isar);

  final Isar _isar;

  IsarCollection<SearchHistoryEntry> get _col => _isar.searchHistoryEntrys;

  @override
  Future<void> record(String keyword, int resultCount) async {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;
    final entry = SearchHistoryEntry()
      ..keyword = trimmed
      ..resultCount = resultCount
      ..searchedAt = DateTime.now();
    await _isar.writeTxn(() => _col.putByKeyword(entry));
  }

  @override
  Future<List<SearchHistoryEntry>> recent({int limit = 12}) {
    return _col.where().sortBySearchedAtDesc().limit(limit).findAll();
  }

  @override
  Future<void> remove(String keyword) async {
    await _isar.writeTxn(() => _col.deleteByKeyword(keyword.trim()));
  }

  @override
  Future<void> clear() async {
    await _isar.writeTxn(() => _col.clear());
  }

  @override
  Stream<void> watch() => _col.watchLazy(fireImmediately: true);
}

/// 内存实现（无数据库时回退，便于测试）。
class InMemorySearchHistoryRepository implements SearchHistoryRepository {
  final List<SearchHistoryEntry> _items = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Future<void> record(String keyword, int resultCount) async {
    final trimmed = keyword.trim();
    if (trimmed.isEmpty) return;
    _items.removeWhere((e) => e.keyword.toLowerCase() == trimmed.toLowerCase());
    _items.add(SearchHistoryEntry()
      ..keyword = trimmed
      ..resultCount = resultCount
      ..searchedAt = DateTime.now());
    _changes.add(null);
  }

  @override
  Future<List<SearchHistoryEntry>> recent({int limit = 12}) async {
    final sorted = [..._items]
      ..sort((a, b) => b.searchedAt.compareTo(a.searchedAt));
    return sorted.take(limit).toList();
  }

  @override
  Future<void> remove(String keyword) async {
    _items.removeWhere((e) => e.keyword == keyword.trim());
    _changes.add(null);
  }

  @override
  Future<void> clear() async {
    _items.clear();
    _changes.add(null);
  }

  @override
  Stream<void> watch() async* {
    yield null;
    yield* _changes.stream;
  }
}

final searchHistoryRepositoryProvider =
    Provider<SearchHistoryRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return isar != null
      ? IsarSearchHistoryRepository(isar)
      : InMemorySearchHistoryRepository();
});
