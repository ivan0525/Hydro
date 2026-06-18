import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import '../../../core/storage/app_database.dart';
import '../../../core/storage/models/favorite_entry.dart';

/// 收藏夹仓库：增删、查询是否已收藏、列出全部。
abstract interface class FavoritesRepository {
  Future<void> add(FavoriteEntry entry);
  Future<void> removeByResourceId(String resourceId);
  Future<bool> isFavorite(String resourceId);
  Future<List<FavoriteEntry>> all();
  Stream<void> watch();
}

/// Isar 实现。
class IsarFavoritesRepository implements FavoritesRepository {
  IsarFavoritesRepository(this._isar);

  final Isar _isar;

  IsarCollection<FavoriteEntry> get _col => _isar.favoriteEntrys;

  @override
  Future<void> add(FavoriteEntry entry) async {
    entry.savedAt = DateTime.now();
    await _isar.writeTxn(() => _col.putByResourceId(entry));
  }

  @override
  Future<void> removeByResourceId(String resourceId) async {
    await _isar.writeTxn(() => _col.deleteByResourceId(resourceId));
  }

  @override
  Future<bool> isFavorite(String resourceId) async {
    final found = await _col.getByResourceId(resourceId);
    return found != null;
  }

  @override
  Future<List<FavoriteEntry>> all() {
    return _col.where().sortBySavedAtDesc().findAll();
  }

  @override
  Stream<void> watch() => _col.watchLazy(fireImmediately: true);
}

/// 内存实现（无数据库时回退，便于测试）。
class InMemoryFavoritesRepository implements FavoritesRepository {
  final List<FavoriteEntry> _items = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();

  @override
  Future<void> add(FavoriteEntry entry) async {
    _items.removeWhere((e) => e.resourceId == entry.resourceId);
    entry.savedAt = DateTime.now();
    _items.add(entry);
    _changes.add(null);
  }

  @override
  Future<void> removeByResourceId(String resourceId) async {
    _items.removeWhere((e) => e.resourceId == resourceId);
    _changes.add(null);
  }

  @override
  Future<bool> isFavorite(String resourceId) async {
    return _items.any((e) => e.resourceId == resourceId);
  }

  @override
  Future<List<FavoriteEntry>> all() async {
    final sorted = [..._items]..sort((a, b) => b.savedAt.compareTo(a.savedAt));
    return sorted;
  }

  @override
  Stream<void> watch() async* {
    yield null;
    yield* _changes.stream;
  }
}

final favoritesRepositoryProvider = Provider<FavoritesRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return isar != null
      ? IsarFavoritesRepository(isar)
      : InMemoryFavoritesRepository();
});
