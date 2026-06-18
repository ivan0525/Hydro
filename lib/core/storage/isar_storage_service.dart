import 'dart:ffi';
import 'dart:io';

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
    try {
      _isar = await _open(dir.path);
    } catch (_) {
      // Linux 桌面打包时 libisar.so 被放入可执行文件同级的 `lib/` 子目录，但运行时
      // dlopen 不会经由可执行文件的 DT_RUNPATH 查找，且 Isar 的兜底路径仅在可执行
      // 文件所在目录寻找，导致原生库定位失败。此处用 bundled 库的绝对路径显式初始化
      // Isar Core 后重试。Windows/macOS 由默认机制即可定位，无需此兜底。
      final bundledLib = _bundledLibraryPath();
      if (bundledLib == null) rethrow;
      await Isar.initializeIsarCore(libraries: {Abi.current(): bundledLib});
      _isar = await _open(dir.path);
    }
  }

  Future<Isar> _open(String directory) {
    return Isar.open(kHydroIsarSchemas, directory: directory, name: 'hydro');
  }

  /// 返回与可执行文件一同打包的原生库绝对路径；不需要兜底的平台返回 `null`。
  String? _bundledLibraryPath() {
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final sep = Platform.pathSeparator;
    if (Platform.isLinux) {
      return '$exeDir${sep}lib${sep}libisar.so';
    }
    if (Platform.isWindows) {
      return '$exeDir${sep}libisar.dll';
    }
    return null;
  }

  @override
  Future<void> dispose() async {
    await _isar?.close();
    _isar = null;
  }
}
