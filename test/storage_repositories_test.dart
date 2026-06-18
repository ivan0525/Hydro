import 'package:flutter_test/flutter_test.dart';
import 'package:hydro/core/storage/models/favorite_entry.dart';
import 'package:hydro/features/download/data/download_history_repository.dart';
import 'package:hydro/features/download/domain/download_task.dart';
import 'package:hydro/features/library/data/favorites_repository.dart';
import 'package:hydro/features/search/data/search_history_repository.dart';

DownloadTask _task(
  String gid,
  DownloadStatus status, {
  int total = 100,
  int done = 0,
}) =>
    DownloadTask(
      gid: gid,
      name: 'name-$gid',
      status: status,
      totalBytes: total,
      completedBytes: done,
      downloadSpeed: 0,
    );

void main() {
  group('InMemorySearchHistoryRepository', () {
    test('去重并按时间倒序，空关键词忽略', () async {
      final repo = InMemorySearchHistoryRepository();
      await repo.record('mnist', 5);
      await repo.record('wiki', 3);
      await repo.record('mnist', 7); // 去重，刷新到最前
      await repo.record('   ', 0); // 忽略

      final recent = await repo.recent();
      expect(recent.map((e) => e.keyword), ['mnist', 'wiki']);
      expect(recent.first.resultCount, 7);
    });

    test('remove 与 clear', () async {
      final repo = InMemorySearchHistoryRepository();
      await repo.record('a', 1);
      await repo.record('b', 1);
      await repo.remove('a');
      expect((await repo.recent()).map((e) => e.keyword), ['b']);
      await repo.clear();
      expect(await repo.recent(), isEmpty);
    });
  });

  group('InMemoryFavoritesRepository', () {
    test('收藏去重、查询与删除', () async {
      final repo = InMemoryFavoritesRepository();
      FavoriteEntry fav(String id, String title) => FavoriteEntry()
        ..resourceId = id
        ..title = title
        ..magnet = 'magnet:?xt=urn:btih:$id'
        ..savedAt = DateTime(2024);

      await repo.add(fav('a', 'A'));
      await repo.add(fav('a', 'A2')); // 同 id 替换
      await repo.add(fav('b', 'B'));

      expect(await repo.isFavorite('a'), isTrue);
      expect(await repo.isFavorite('z'), isFalse);
      final all = await repo.all();
      expect(all.length, 2);
      expect(all.firstWhere((e) => e.resourceId == 'a').title, 'A2');

      await repo.removeByResourceId('a');
      expect(await repo.isFavorite('a'), isFalse);
    });
  });

  group('InMemoryDownloadHistoryRepository', () {
    test('recordAdded + upsertTasks 同步状态与完成时间', () async {
      final repo = InMemoryDownloadHistoryRepository();
      await repo.recordAdded(
        gid: 'g1',
        name: 'file',
        source: 'https://x/f.iso',
        saveDir: '/tmp',
      );

      // 进行中
      await repo.upsertTasks([_task('g1', DownloadStatus.active, done: 50)]);
      var all = await repo.all();
      expect(all.single.status, 'active');
      expect(all.single.completedAt, isNull);
      expect(all.single.source, 'https://x/f.iso'); // 来源保留

      // 完成
      await repo.upsertTasks([_task('g1', DownloadStatus.completed, done: 100)]);
      all = await repo.all();
      expect(all.single.status, 'completed');
      expect(all.single.completedAt, isNotNull);
    });

    test('unfinished 仅含 active/waiting/paused', () async {
      final repo = InMemoryDownloadHistoryRepository();
      await repo.recordAdded(gid: 'g1', name: 'a', source: 'magnet:a');
      await repo.recordAdded(gid: 'g2', name: 'b', source: 'magnet:b');
      await repo.upsertTasks([
        _task('g1', DownloadStatus.paused),
        _task('g2', DownloadStatus.completed),
      ]);
      final unfinished = await repo.unfinished();
      expect(unfinished.map((e) => e.gid), ['g1']);
    });

    test('reassignGid 改写 GID', () async {
      final repo = InMemoryDownloadHistoryRepository();
      await repo.recordAdded(gid: 'old', name: 'a', source: 'magnet:a');
      await repo.reassignGid(oldGid: 'old', newGid: 'new');
      final all = await repo.all();
      expect(all.single.gid, 'new');
    });
  });
}
