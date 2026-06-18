import 'package:isar_community/isar.dart';

part 'favorite_entry.g.dart';

/// 收藏夹条目（Isar 集合）。
///
/// 以 [resourceId]（通常为 infohash）唯一索引去重，重复收藏会替换。
@collection
class FavoriteEntry {
  Id id = Isar.autoIncrement;

  /// 资源唯一标识（去重键）。
  @Index(unique: true, replace: true)
  late String resourceId;

  late String title;

  String? coverUrl;

  /// 来源站点标识。
  String? source;

  /// 收藏时记下的磁力链接（便于直接「发送到下载」）。
  late String magnet;

  /// 体积（字节，缺失为 null）。
  int? sizeBytes;

  /// 收藏时间。
  @Index()
  late DateTime savedAt;
}
