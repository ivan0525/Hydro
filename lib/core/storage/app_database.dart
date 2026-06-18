import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:isar_community/isar.dart';

import 'models/download_record_entry.dart';
import 'models/favorite_entry.dart';
import 'models/search_history_entry.dart';

/// 全局 Isar 实例 Provider。
///
/// 在 `main()` 中打开数据库后通过 `overrideWithValue` 注入；未注入时为 `null`
/// （单元/控件测试场景），各仓库据此回退到内存实现，保证无数据库也可运行。
final isarProvider = Provider<Isar?>((ref) => null);

/// 本应用使用的全部 Isar 集合 schema。
const List<CollectionSchema<dynamic>> kHydroIsarSchemas = [
  SearchHistoryEntrySchema,
  FavoriteEntrySchema,
  DownloadRecordEntrySchema,
];
