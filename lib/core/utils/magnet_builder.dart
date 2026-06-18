/// 磁力链接构造工具。
///
/// 站点通常只暴露 BitTorrent 的 infohash（种子唯一指纹），由它即可拼出
/// 标准 `magnet:` 链接。附带若干公共 tracker 以提高在 DHT 之外找到 peer 的概率。
class MagnetBuilder {
  const MagnetBuilder._();

  /// 常用公共 tracker（含 Academic Torrents 官方 announce）。
  static const List<String> defaultTrackers = [
    'udp://tracker.opentrackr.org:1337/announce',
    'udp://tracker.openbittorrent.com:6969/announce',
    'udp://open.demonii.com:1337/announce',
    'http://academictorrents.com/announce.php',
  ];

  /// 校验 infohash 是否为合法的 40 位十六进制（SHA-1）。
  static bool isValidInfoHash(String infoHash) {
    return RegExp(r'^[0-9a-fA-F]{40}$').hasMatch(infoHash.trim());
  }

  /// 由 infohash 构造磁力链接。
  ///
  /// [name] 为可选展示名（`dn` 参数）。[trackers] 默认使用 [defaultTrackers]。
  /// infohash 非法时抛出 [ArgumentError]，由调用方决定降级策略。
  static String fromInfoHash(
    String infoHash, {
    String? name,
    List<String> trackers = defaultTrackers,
  }) {
    final hash = infoHash.trim().toLowerCase();
    if (!isValidInfoHash(hash)) {
      throw ArgumentError('非法的 infohash：$infoHash');
    }
    final buffer = StringBuffer('magnet:?xt=urn:btih:$hash');
    if (name != null && name.trim().isNotEmpty) {
      buffer.write('&dn=${Uri.encodeQueryComponent(name.trim())}');
    }
    for (final tracker in trackers) {
      buffer.write('&tr=${Uri.encodeQueryComponent(tracker)}');
    }
    return buffer.toString();
  }
}
