import 'package:flutter_test/flutter_test.dart';
import 'package:hydro/core/storage/models/download_record_entry.dart';
import 'package:hydro/features/download/application/download_recovery.dart';
import 'package:hydro/features/download/domain/download_task.dart';

DownloadRecordEntry _record({
  required String gid,
  required String source,
  String status = 'active',
}) {
  return DownloadRecordEntry()
    ..gid = gid
    ..name = 'x'
    ..source = source
    ..status = status
    ..createdAt = DateTime(2024);
}

DownloadTask _task(String gid, DownloadStatus status) => DownloadTask(
      gid: gid,
      name: gid,
      status: status,
      totalBytes: 100,
      completedBytes: 0,
      downloadSpeed: 0,
    );

void main() {
  group('DownloadRecovery.isResumable', () {
    test('magnet 与 http(s) 可重建，其他不可', () {
      expect(DownloadRecovery.isResumable('magnet:?xt=urn:btih:abc'), isTrue);
      expect(DownloadRecovery.isResumable('http://x/y.iso'), isTrue);
      expect(DownloadRecovery.isResumable('https://x/y.iso'), isTrue);
      expect(DownloadRecovery.isResumable('/tmp/a.torrent'), isFalse);
      expect(DownloadRecovery.isResumable(''), isFalse);
    });
  });

  group('DownloadRecovery.recordsToResume', () {
    test('仅返回 GID 不在存活集合中且来源可重建的记录', () {
      final unfinished = [
        _record(gid: 'g1', source: 'magnet:?xt=urn:btih:a'),
        _record(gid: 'g2', source: 'https://x/b.iso'),
        _record(gid: 'g3', source: '/tmp/c.torrent'),
      ];
      // g1 已被 aria2 会话恢复（在存活集合中）→ 不重建。
      final result = DownloadRecovery.recordsToResume(unfinished, {'g1'});
      expect(result.map((r) => r.gid), ['g2']);
    });

    test('存活集合为空时，重建所有可重建记录', () {
      final unfinished = [
        _record(gid: 'g1', source: 'magnet:?xt=urn:btih:a'),
        _record(gid: 'g2', source: 'https://x/b.iso'),
      ];
      final result = DownloadRecovery.recordsToResume(unfinished, <String>{});
      expect(result.length, 2);
    });
  });

  group('DownloadRecovery.newlyCompleted', () {
    test('只返回上次非完成、本次完成的任务', () {
      final prev = [
        _task('g1', DownloadStatus.active),
        _task('g2', DownloadStatus.completed),
      ];
      final next = [
        _task('g1', DownloadStatus.completed),
        _task('g2', DownloadStatus.completed),
      ];
      final done = DownloadRecovery.newlyCompleted(prev, next);
      expect(done.map((t) => t.gid), ['g1']);
    });
  });
}
