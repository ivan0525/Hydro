import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import '../../../core/storage/app_database.dart';
import '../../../core/storage/models/download_record_entry.dart';
import '../domain/download_task.dart';

/// 下载历史仓库：添加任务时落库、轮询时按 GID 同步、重启恢复读取与重写 GID。
abstract interface class DownloadHistoryRepository {
  /// 添加任务时记录来源与保存目录。
  Future<void> recordAdded({
    required String gid,
    required String name,
    required String source,
    String? saveDir,
    String? infoHash,
  });

  /// 按 GID 同步任务快照（更新名称/大小/状态/完成时间）。不存在则插入。
  Future<void> upsertTasks(List<DownloadTask> tasks);

  /// 未完成的记录（active/waiting/paused），用于重启兜底重建。
  Future<List<DownloadRecordEntry>> unfinished();

  /// 重建后把旧 GID 的记录改写为新 GID。
  Future<void> reassignGid({required String oldGid, required String newGid});

  /// 全部历史（按创建时间倒序）。
  Future<List<DownloadRecordEntry>> all();

  Future<void> removeById(int id);

  Future<void> clear();

  Stream<void> watch();
}

const _unfinishedStatuses = {'active', 'waiting', 'paused'};

/// Isar 实现。
class IsarDownloadHistoryRepository implements DownloadHistoryRepository {
  IsarDownloadHistoryRepository(this._isar);

  final Isar _isar;

  IsarCollection<DownloadRecordEntry> get _col => _isar.downloadRecordEntrys;

  Future<DownloadRecordEntry?> _byGid(String gid) =>
      _col.filter().gidEqualTo(gid).findFirst();

  @override
  Future<void> recordAdded({
    required String gid,
    required String name,
    required String source,
    String? saveDir,
    String? infoHash,
  }) async {
    await _isar.writeTxn(() async {
      final existing = await _byGid(gid);
      final entry = existing ?? DownloadRecordEntry()
        ..gid = gid
        ..name = name
        ..source = source
        ..saveDir = saveDir
        ..infoHash = infoHash
        ..status = DownloadStatus.waiting.name
        ..createdAt = existing?.createdAt ?? DateTime.now();
      await _col.put(entry);
    });
  }

  @override
  Future<void> upsertTasks(List<DownloadTask> tasks) async {
    if (tasks.isEmpty) return;
    await _isar.writeTxn(() async {
      for (final task in tasks) {
        final existing = await _byGid(task.gid);
        final entry = existing ?? DownloadRecordEntry()
          ..gid = task.gid
          ..source = existing?.source ?? ''
          ..saveDir = existing?.saveDir ?? task.savePath
          ..createdAt = existing?.createdAt ?? DateTime.now();
        entry
          ..name = task.name
          ..totalBytes = task.totalBytes
          ..completedBytes = task.completedBytes
          ..status = task.status.name;
        if (task.status == DownloadStatus.completed &&
            entry.completedAt == null) {
          entry.completedAt = DateTime.now();
        }
        await _col.put(entry);
      }
    });
  }

  @override
  Future<List<DownloadRecordEntry>> unfinished() async {
    final all = await _col.where().findAll();
    return all
        .where((e) => _unfinishedStatuses.contains(e.status))
        .toList();
  }

  @override
  Future<void> reassignGid({
    required String oldGid,
    required String newGid,
  }) async {
    await _isar.writeTxn(() async {
      final entry = await _byGid(oldGid);
      if (entry == null) return;
      entry.gid = newGid;
      await _col.put(entry);
    });
  }

  @override
  Future<List<DownloadRecordEntry>> all() {
    return _col.where().sortByCreatedAtDesc().findAll();
  }

  @override
  Future<void> removeById(int id) async {
    await _isar.writeTxn(() => _col.delete(id));
  }

  @override
  Future<void> clear() async {
    await _isar.writeTxn(() => _col.clear());
  }

  @override
  Stream<void> watch() => _col.watchLazy(fireImmediately: true);
}

/// 内存实现（无数据库时回退，便于测试）。
class InMemoryDownloadHistoryRepository implements DownloadHistoryRepository {
  final List<DownloadRecordEntry> _items = [];
  final StreamController<void> _changes = StreamController<void>.broadcast();
  int _autoId = 1;

  DownloadRecordEntry? _byGid(String gid) {
    for (final e in _items) {
      if (e.gid == gid) return e;
    }
    return null;
  }

  @override
  Future<void> recordAdded({
    required String gid,
    required String name,
    required String source,
    String? saveDir,
    String? infoHash,
  }) async {
    final existing = _byGid(gid);
    if (existing != null) {
      existing
        ..name = name
        ..source = source
        ..saveDir = saveDir
        ..infoHash = infoHash;
    } else {
      _items.add(DownloadRecordEntry()
        ..id = _autoId++
        ..gid = gid
        ..name = name
        ..source = source
        ..saveDir = saveDir
        ..infoHash = infoHash
        ..status = DownloadStatus.waiting.name
        ..createdAt = DateTime.now());
    }
    _changes.add(null);
  }

  @override
  Future<void> upsertTasks(List<DownloadTask> tasks) async {
    for (final task in tasks) {
      final existing = _byGid(task.gid);
      final entry = existing ??
          (DownloadRecordEntry()
            ..id = _autoId++
            ..gid = task.gid
            ..source = ''
            ..saveDir = task.savePath
            ..createdAt = DateTime.now());
      entry
        ..name = task.name
        ..totalBytes = task.totalBytes
        ..completedBytes = task.completedBytes
        ..status = task.status.name;
      if (task.status == DownloadStatus.completed && entry.completedAt == null) {
        entry.completedAt = DateTime.now();
      }
      if (existing == null) _items.add(entry);
    }
    if (tasks.isNotEmpty) _changes.add(null);
  }

  @override
  Future<List<DownloadRecordEntry>> unfinished() async {
    return _items
        .where((e) => _unfinishedStatuses.contains(e.status))
        .toList();
  }

  @override
  Future<void> reassignGid({
    required String oldGid,
    required String newGid,
  }) async {
    _byGid(oldGid)?.gid = newGid;
    _changes.add(null);
  }

  @override
  Future<List<DownloadRecordEntry>> all() async {
    final sorted = [..._items]
      ..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  @override
  Future<void> removeById(int id) async {
    _items.removeWhere((e) => e.id == id);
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

final downloadHistoryRepositoryProvider =
    Provider<DownloadHistoryRepository>((ref) {
  final isar = ref.watch(isarProvider);
  return isar != null
      ? IsarDownloadHistoryRepository(isar)
      : InMemoryDownloadHistoryRepository();
});
