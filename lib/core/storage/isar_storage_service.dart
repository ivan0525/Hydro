import 'package:isar_community/isar.dart';
import 'package:path_provider/path_provider.dart';

import 'app_database.dart';
import 'storage_service.dart';

/// 基于 Isar 的本地存储实现。
///
/// 负责在应用支持目录下打开单一 Isar 实例（注册全部集合 schema），并在应用
/// 退出时关闭。具体的读写由各功能模块的仓库通过该实例完成。
class IsarStorageService implements StorageService {
  Isar? _isar;

  /// 已打开的 Isar 实例；未初始化时抛出。
  Isar get isar {
    final isar = _isar;
    if (isar == null) {
      throw StateError('IsarStorageService 尚未初始化，请先调用 init()');
    }
    return isar;
  }

  @override
  Future<void> init() async {
    if (_isar != null) return;
    final dir = await getApplicationSupportDirectory();
    _isar = await Isar.open(kHydroIsarSchemas, directory: dir.path, name: 'hydro');
  }

  @override
  Future<void> dispose() async {
    await _isar?.close();
    _isar = null;
  }
}
