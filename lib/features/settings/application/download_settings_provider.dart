import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../../../core/storage/preferences.dart';

/// 下载目录配置：用户可自定义，留空则回退系统「下载/Hydro」。
class DownloadSettingsNotifier extends Notifier<String> {
  static const String dirKey = 'hydro.download_dir';

  @override
  String build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs?.getString(dirKey) ?? '';
  }

  /// 设置并持久化自定义下载目录（传空串表示恢复默认）。
  void setDir(String dir) {
    state = dir.trim();
    ref.read(sharedPreferencesProvider)?.setString(dirKey, state);
  }
}

final downloadDirOverrideProvider =
    NotifierProvider<DownloadSettingsNotifier, String>(
  DownloadSettingsNotifier.new,
);

/// 实际生效的下载目录：自定义优先，否则系统「下载」目录下的 `Hydro` 子目录，
/// 取不到系统下载目录时回退应用支持目录。目录会被确保存在。
final effectiveDownloadDirProvider = FutureProvider<String>((ref) async {
  final override = ref.watch(downloadDirOverrideProvider).trim();
  if (override.isNotEmpty) {
    await _ensureDir(override);
    return override;
  }

  Directory base;
  try {
    base = await getDownloadsDirectory() ??
        await getApplicationSupportDirectory();
  } on Object {
    base = await getApplicationSupportDirectory();
  }
  final dir = '${base.path}${Platform.pathSeparator}Hydro';
  await _ensureDir(dir);
  return dir;
});

Future<void> _ensureDir(String path) async {
  try {
    final dir = Directory(path);
    if (!await dir.exists()) await dir.create(recursive: true);
  } on FileSystemException {
    // 创建失败交由后续写入时报错，这里不阻断。
  }
}
