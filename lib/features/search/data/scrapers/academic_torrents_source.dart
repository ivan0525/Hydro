import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../../../core/network/network_client.dart';
import 'academic_torrents_scraper.dart';

/// Academic Torrents 数据库的「网络 + 磁盘缓存」数据源。
///
/// 站点的 `database.xml` 每日更新且体积可观（数 MB），因此：
/// - 命中本地缓存且未过期 → 直接读盘，零网络；
/// - 否则联网拉取并写盘，失败时优雅降级（读盘失败转联网；写盘失败忽略）。
class AcademicTorrentsSource {
  AcademicTorrentsSource(
    this._client, {
    this.ttl = const Duration(hours: 24),
  });

  final NetworkClient _client;

  /// 缓存有效期（默认 24 小时，对齐站点「每日更新」）。
  final Duration ttl;

  static const String _cacheFileName = 'academic_torrents_db.xml';

  /// 作为 [DatabaseFetcher] 使用的加载入口。
  Future<String> load() async {
    final file = await _cacheFile();

    if (file != null && await _isFresh(file)) {
      try {
        final cached = await file.readAsString();
        if (cached.isNotEmpty) return cached;
      } on FileSystemException {
        // 读盘失败（权限 / 损坏）→ 退回联网。
      }
    }

    final xml = await _client.getString(AcademicTorrentsScraper.databaseUrl);

    if (file != null) {
      try {
        await file.writeAsString(xml, flush: true);
      } on FileSystemException {
        // 写盘失败不影响本次结果，仅丧失缓存。
      }
    }
    return xml;
  }

  /// 缓存文件句柄；无法获取应用目录（如测试环境）时返回 null。
  Future<File?> _cacheFile() async {
    try {
      final dir = await getApplicationSupportDirectory();
      return File('${dir.path}${Platform.pathSeparator}$_cacheFileName');
    } catch (_) {
      return null;
    }
  }

  /// 文件存在且修改时间在 TTL 内视为新鲜。
  Future<bool> _isFresh(File file) async {
    try {
      if (!await file.exists()) return false;
      final age = DateTime.now().difference(await file.lastModified());
      return age < ttl;
    } on FileSystemException {
      return false;
    }
  }
}
