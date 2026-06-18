import 'package:flutter_test/flutter_test.dart';
import 'package:hydro/features/download/data/aria2/aria2_task_mapper.dart';
import 'package:hydro/features/download/domain/download_task.dart';

void main() {
  group('Aria2TaskMapper.mapStatus', () {
    test('映射 aria2 状态字符串到领域枚举', () {
      expect(Aria2TaskMapper.mapStatus('active'), DownloadStatus.active);
      expect(Aria2TaskMapper.mapStatus('waiting'), DownloadStatus.waiting);
      expect(Aria2TaskMapper.mapStatus('paused'), DownloadStatus.paused);
      expect(Aria2TaskMapper.mapStatus('complete'), DownloadStatus.completed);
      expect(Aria2TaskMapper.mapStatus('removed'), DownloadStatus.removed);
      expect(Aria2TaskMapper.mapStatus('error'), DownloadStatus.error);
      // 未知状态回退为 error。
      expect(Aria2TaskMapper.mapStatus('???'), DownloadStatus.error);
    });
  });

  group('Aria2TaskMapper.mapTask', () {
    test('解析数值字段并计算进度/ETA', () {
      final task = Aria2TaskMapper.mapTask(<String, dynamic>{
        'gid': 'abc123',
        'status': 'active',
        'totalLength': '1000',
        'completedLength': '250',
        'downloadSpeed': '50',
        'dir': '/downloads/Hydro',
        'files': <dynamic>[
          <String, dynamic>{'path': '/downloads/Hydro/ubuntu.iso'},
        ],
      });

      expect(task, isNotNull);
      expect(task!.gid, 'abc123');
      expect(task.name, 'ubuntu.iso');
      expect(task.status, DownloadStatus.active);
      expect(task.totalBytes, 1000);
      expect(task.completedBytes, 250);
      expect(task.downloadSpeed, 50);
      expect(task.savePath, '/downloads/Hydro');
      expect(task.progress, closeTo(0.25, 1e-9));
      // 剩余 750 字节 / 50 = 15 秒。
      expect(task.etaSeconds, 15);
    });

    test('优先使用 BT info.name 作为任务名', () {
      final task = Aria2TaskMapper.mapTask(<String, dynamic>{
        'gid': 'g1',
        'status': 'active',
        'bittorrent': <String, dynamic>{
          'info': <String, dynamic>{'name': 'Big Dataset'},
        },
        'files': <dynamic>[
          <String, dynamic>{'path': '/x/should-not-use.bin'},
        ],
      });
      expect(task!.name, 'Big Dataset');
    });

    test('无 info/文件时回退为 GID，缺字段安全默认 0', () {
      final task = Aria2TaskMapper.mapTask(<String, dynamic>{
        'gid': 'g2',
        'status': 'waiting',
      });
      expect(task!.name, 'g2');
      expect(task.totalBytes, 0);
      expect(task.completedBytes, 0);
      expect(task.downloadSpeed, 0);
      expect(task.progress, 0);
      expect(task.etaSeconds, -1);
    });

    test('缺少 gid 返回 null', () {
      expect(
        Aria2TaskMapper.mapTask(<String, dynamic>{'status': 'active'}),
        isNull,
      );
    });
  });

  group('Aria2TaskMapper.mapList', () {
    test('过滤非 Map 项并合并', () {
      final list = Aria2TaskMapper.mapList(<dynamic>[
        <String, dynamic>{'gid': 'a', 'status': 'active'},
        'garbage',
        <String, dynamic>{'gid': 'b', 'status': 'complete'},
      ]);
      expect(list.map((t) => t.gid), <String>['a', 'b']);
    });

    test('非列表输入返回空', () {
      expect(Aria2TaskMapper.mapList(null), isEmpty);
      expect(Aria2TaskMapper.mapList(42), isEmpty);
    });
  });
}
