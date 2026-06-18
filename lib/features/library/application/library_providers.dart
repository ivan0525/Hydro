import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/models/download_record_entry.dart';
import '../../../core/storage/models/favorite_entry.dart';
import '../../download/data/download_history_repository.dart';
import '../data/favorites_repository.dart';

/// 收藏列表（随收藏变更自动刷新）。
final favoritesProvider = StreamProvider<List<FavoriteEntry>>((ref) async* {
  final repo = ref.watch(favoritesRepositoryProvider);
  await for (final _ in repo.watch()) {
    yield await repo.all();
  }
});

/// 某资源是否已收藏（派生自收藏列表，故收藏/取消后即时刷新）。
final isFavoriteProvider = Provider.family<bool, String>((ref, resourceId) {
  final favorites = ref.watch(favoritesProvider).value ?? const [];
  return favorites.any((f) => f.resourceId == resourceId);
});

/// 下载历史列表（随历史变更自动刷新）。
final downloadHistoryProvider =
    StreamProvider<List<DownloadRecordEntry>>((ref) async* {
  final repo = ref.watch(downloadHistoryRepositoryProvider);
  await for (final _ in repo.watch()) {
    yield await repo.all();
  }
});
