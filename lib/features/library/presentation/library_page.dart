import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/router/app_router.dart';
import '../../../core/storage/models/download_record_entry.dart';
import '../../../core/storage/models/favorite_entry.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/layout/page_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/soft_list_tile.dart';
import '../../download/application/download_providers.dart';
import '../../download/data/download_history_repository.dart';
import '../../search/application/search_controller.dart';
import '../../search/application/search_providers.dart';
import '../../search/data/search_history_repository.dart';
import '../../settings/application/download_settings_provider.dart';
import '../application/library_providers.dart';
import '../data/favorites_repository.dart';

/// 资料库页：收藏夹 / 搜索历史 / 下载历史 三个分页。
class LibraryPage extends ConsumerWidget {
  const LibraryPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hydro;
    return DefaultTabController(
      length: 3,
      child: PageScaffold(
        title: '资料库',
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TabBar(
              labelColor: c.ink,
              unselectedLabelColor: c.inkMuted,
              indicatorColor: c.coral,
              tabs: const [
                Tab(text: '收藏夹'),
                Tab(text: '搜索历史'),
                Tab(text: '下载历史'),
              ],
            ),
            const SizedBox(height: HydroSpacing.lg),
            const Expanded(
              child: TabBarView(
                children: [
                  _FavoritesTab(),
                  _SearchHistoryTab(),
                  _DownloadHistoryTab(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 收藏夹分页。
class _FavoritesTab extends ConsumerWidget {
  const _FavoritesTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final favorites = ref.watch(favoritesProvider);
    return favorites.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _ErrorView(error: e),
      data: (items) {
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.favorite_border_rounded,
            title: '还没有收藏',
            description: '在资源详情页点击心形图标即可收藏',
          );
        }
        return ListView.separated(
          itemCount: items.length,
          separatorBuilder: (_, _) => const SizedBox(height: HydroSpacing.md),
          itemBuilder: (context, index) => _FavoriteTile(item: items[index]),
        );
      },
    );
  }
}

class _FavoriteTile extends ConsumerWidget {
  const _FavoriteTile({required this.item});

  final FavoriteEntry item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hydro;
    final parts = <String>[];
    if (item.source != null) parts.add(item.source!);
    if (item.sizeBytes != null) parts.add(Formatters.bytes(item.sizeBytes!));
    final subtitle = parts.join(' · ');

    return SoftListTile(
      icon: Icons.favorite_rounded,
      iconColor: c.coral,
      title: item.title,
      subtitle: subtitle.isEmpty ? null : subtitle,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (item.magnet.isNotEmpty)
            IconButton(
              tooltip: '发送到下载',
              icon: Icon(Icons.download_rounded, color: c.sky),
              onPressed: () => _download(context, ref),
            ),
          IconButton(
            tooltip: '取消收藏',
            icon: Icon(Icons.delete_outline_rounded, color: c.inkMuted),
            onPressed: () => ref
                .read(favoritesRepositoryProvider)
                .removeByResourceId(item.resourceId),
          ),
        ],
      ),
    );
  }

  Future<void> _download(BuildContext context, WidgetRef ref) async {
    try {
      final dir = await ref.read(effectiveDownloadDirProvider.future);
      final engine = ref.read(downloadEngineProvider);
      await engine.start();
      final gid = await engine.addMagnet(item.magnet, saveDir: dir);
      await ref
          .read(downloadHistoryRepositoryProvider)
          .recordAdded(
            gid: gid,
            name: item.title,
            source: item.magnet,
            saveDir: dir,
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('已发送到下载队列')));
    } on AppException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

/// 搜索历史分页。
class _SearchHistoryTab extends ConsumerWidget {
  const _SearchHistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hydro;
    final history = ref.watch(recentSearchesProvider);
    return history.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _ErrorView(error: e),
      data: (items) {
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.history_rounded,
            title: '暂无搜索历史',
            description: '搜索过的关键词会显示在这里，方便再次检索',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                label: const Text('清空'),
                style: TextButton.styleFrom(foregroundColor: c.inkMuted),
                onPressed: () =>
                    ref.read(searchHistoryRepositoryProvider).clear(),
              ),
            ),
            const SizedBox(height: HydroSpacing.sm),
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: HydroSpacing.md),
                itemBuilder: (context, index) {
                  final entry = items[index];
                  return SoftListTile(
                    icon: Icons.search_rounded,
                    iconColor: c.sky,
                    title: entry.keyword,
                    subtitle: '${entry.resultCount} 条结果',
                    onTap: () {
                      ref
                          .read(searchControllerProvider.notifier)
                          .search(entry.keyword);
                      context.go(AppRoutes.search);
                    },
                    trailing: IconButton(
                      tooltip: '删除',
                      icon: Icon(Icons.close_rounded, color: c.inkMuted),
                      onPressed: () => ref
                          .read(searchHistoryRepositoryProvider)
                          .remove(entry.keyword),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

/// 下载历史分页。
class _DownloadHistoryTab extends ConsumerWidget {
  const _DownloadHistoryTab();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hydro;
    final history = ref.watch(downloadHistoryProvider);
    return history.when(
      loading: () => const Center(child: CircularProgressIndicator()),
      error: (e, _) => _ErrorView(error: e),
      data: (items) {
        if (items.isEmpty) {
          return const EmptyState(
            icon: Icons.download_done_rounded,
            title: '暂无下载历史',
            description: '添加过的下载任务会记录在这里',
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                icon: const Icon(Icons.delete_sweep_rounded, size: 18),
                label: const Text('清空'),
                style: TextButton.styleFrom(foregroundColor: c.inkMuted),
                onPressed: () =>
                    ref.read(downloadHistoryRepositoryProvider).clear(),
              ),
            ),
            const SizedBox(height: HydroSpacing.sm),
            Expanded(
              child: ListView.separated(
                itemCount: items.length,
                separatorBuilder: (_, _) =>
                    const SizedBox(height: HydroSpacing.md),
                itemBuilder: (context, index) =>
                    _DownloadRecordTile(record: items[index]),
              ),
            ),
          ],
        );
      },
    );
  }
}

class _DownloadRecordTile extends ConsumerWidget {
  const _DownloadRecordTile({required this.record});

  final DownloadRecordEntry record;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hydro;
    final parts = <String>[_statusLabel(record.status)];
    if (record.totalBytes > 0) parts.add(Formatters.bytes(record.totalBytes));
    final subtitle = parts.join(' · ');
    final canRedownload =
        record.source.startsWith('magnet:') ||
        record.source.startsWith('http://') ||
        record.source.startsWith('https://');

    return SoftListTile(
      icon: _statusIcon(record.status),
      iconColor: _statusColor(c, record.status),
      title: record.name,
      subtitle: subtitle,
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (canRedownload)
            IconButton(
              tooltip: '再次下载',
              icon: Icon(Icons.refresh_rounded, color: c.sky),
              onPressed: () => _redownload(context, ref),
            ),
          IconButton(
            tooltip: '删除记录',
            icon: Icon(Icons.delete_outline_rounded, color: c.inkMuted),
            onPressed: () => ref
                .read(downloadHistoryRepositoryProvider)
                .removeById(record.id),
          ),
        ],
      ),
    );
  }

  Future<void> _redownload(BuildContext context, WidgetRef ref) async {
    try {
      final dir =
          record.saveDir ?? await ref.read(effectiveDownloadDirProvider.future);
      final engine = ref.read(downloadEngineProvider);
      await engine.start();
      final gid = await engine.addMagnet(record.source, saveDir: dir);
      await ref
          .read(downloadHistoryRepositoryProvider)
          .recordAdded(
            gid: gid,
            name: record.name,
            source: record.source,
            saveDir: dir,
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('已重新加入下载队列')));
    } on AppException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(e.message)));
    }
  }

  String _statusLabel(String status) {
    switch (status) {
      case 'completed':
        return '已完成';
      case 'active':
        return '下载中';
      case 'paused':
        return '已暂停';
      case 'waiting':
        return '等待中';
      case 'error':
        return '出错';
      default:
        return status;
    }
  }

  IconData _statusIcon(String status) {
    switch (status) {
      case 'completed':
        return Icons.check_circle_rounded;
      case 'error':
        return Icons.error_outline_rounded;
      case 'paused':
        return Icons.pause_circle_outline_rounded;
      default:
        return Icons.downloading_rounded;
    }
  }

  Color _statusColor(HydroColors c, String status) {
    switch (status) {
      case 'completed':
        return c.mint;
      case 'error':
        return c.coral;
      default:
        return c.sky;
    }
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.error});

  final Object error;

  @override
  Widget build(BuildContext context) {
    final message = error is AppException
        ? (error as AppException).message
        : '$error';
    return EmptyState(
      icon: Icons.error_outline_rounded,
      title: '加载失败',
      description: message,
    );
  }
}
