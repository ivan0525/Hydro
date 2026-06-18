/// 单条磁力链接信息。
class MagnetLink {
  const MagnetLink({
    required this.magnet,
    required this.name,
    this.size,
    this.isHd = false,
  });

  /// magnet: 链接。
  final String magnet;

  /// 链接展示名（通常含清晰度 / 体积）。
  final String name;

  /// 体积文本（站点提供的原始字符串，如 `4.2GB`）。
  final String? size;

  /// 是否高清版本。
  final bool isHd;
}

/// 资源详情（详情页展示用）。
class ResourceDetail {
  const ResourceDetail({
    required this.id,
    required this.title,
    required this.coverUrl,
    this.releaseDate,
    this.tags = const [],
    this.sampleImages = const [],
    this.magnets = const [],
  });

  final String id;
  final String title;
  final String coverUrl;
  final DateTime? releaseDate;

  /// 标签 / 分类。
  final List<String> tags;

  /// 样例图 URL 列表。
  final List<String> sampleImages;

  /// 可下载的磁力链接列表。
  final List<MagnetLink> magnets;
}
