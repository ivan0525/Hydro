import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/errors/app_exception.dart';
import '../../../core/storage/models/favorite_entry.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/utils/formatters.dart';
import '../../../shared/layout/page_scaffold.dart';
import '../../../shared/widgets/empty_state.dart';
import '../../../shared/widgets/pill_button.dart';
import '../../../shared/widgets/skeleton_box.dart';
import '../../../shared/widgets/soft_card.dart';
import '../../download/application/download_providers.dart';
import '../../download/data/download_history_repository.dart';
import '../../library/application/library_providers.dart';
import '../../library/data/favorites_repository.dart';
import '../../search/application/search_providers.dart';
import '../../search/domain/resource_detail.dart';
import '../../settings/application/download_settings_provider.dart';

/// 资源详情页：封面、分类标签、体积、简介与磁力链接列表。
class DetailPage extends ConsumerWidget {
  const DetailPage({required this.resourceId, super.key});

  /// 资源唯一标识（infohash），由路由参数传入。
  final String resourceId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final detail = ref.watch(resourceDetailProvider(resourceId));

    return PageScaffold(
      title: '资源详情',
      onBack: () => context.pop(),
      body: detail.when(
        loading: () => const _DetailSkeleton(),
        error: (e, _) => EmptyState(
          icon: Icons.error_outline_rounded,
          title: '加载失败',
          description: e.toString(),
          action: PillButton(
            label: '重试',
            icon: Icons.refresh_rounded,
            onPressed: () => ref.invalidate(resourceDetailProvider(resourceId)),
          ),
        ),
        data: (data) => _DetailContent(detail: data),
      ),
    );
  }
}

class _DetailContent extends ConsumerWidget {
  const _DetailContent({required this.detail});

  final ResourceDetail detail;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hydro;
    final theme = Theme.of(context);

    return ListView(
      children: [
        // 头部：渐变封面占位 + 标题 + 元信息。
        SoftCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 96,
                height: 96,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      c.sky.withValues(alpha: 0.7),
                      c.mint.withValues(alpha: 0.5),
                    ],
                  ),
                  borderRadius: BorderRadius.circular(HydroRadius.medium),
                ),
                child: Icon(Icons.dataset_outlined, size: 40, color: c.onAccent),
              ),
              const SizedBox(width: HydroSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      detail.title,
                      style: theme.textTheme.titleLarge
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: HydroSpacing.sm),
                    Wrap(
                      spacing: HydroSpacing.sm,
                      runSpacing: HydroSpacing.xs,
                      children: [
                        for (final tag in detail.tags)
                          _Tag(label: tag, color: c.sky),
                        if (detail.sizeBytes != null)
                          _Tag(
                            label: Formatters.bytes(detail.sizeBytes!),
                            color: c.cream,
                          ),
                        if (detail.source != null)
                          _Tag(label: detail.source!, color: c.mint),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: HydroSpacing.sm),
              _FavoriteButton(detail: detail),
            ],
          ),
        ),
        if (detail.description != null &&
            detail.description!.trim().isNotEmpty) ...[
          const SizedBox(height: HydroSpacing.lg),
          _SectionTitle('简介'),
          SoftCard(
            child: _MarkdownDescription(data: detail.description!),
          ),
        ],
        const SizedBox(height: HydroSpacing.lg),
        _SectionTitle('磁力链接'),
        if (detail.magnets.isEmpty)
          SoftCard(
            child: Text(
              '该资源暂无可用磁力链接',
              style: theme.textTheme.bodyMedium?.copyWith(color: c.inkMuted),
            ),
          )
        else
          for (final magnet in detail.magnets) ...[
            _MagnetTile(magnet: magnet),
            const SizedBox(height: HydroSpacing.md),
          ],
      ],
    );
  }
}

/// 单条磁力链接：名称 / 体积 + 复制、发送到下载（aria2）。
class _MagnetTile extends ConsumerWidget {
  const _MagnetTile({required this.magnet});

  final MagnetLink magnet;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hydro;
    final theme = Theme.of(context);

    return SoftCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.link_rounded, color: c.sky),
              const SizedBox(width: HydroSpacing.sm),
              Expanded(
                child: Text(
                  magnet.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
              ),
              if (magnet.size != null)
                Text(
                  magnet.size!,
                  style:
                      theme.textTheme.bodySmall?.copyWith(color: c.inkMuted),
                ),
            ],
          ),
          const SizedBox(height: HydroSpacing.sm),
          Text(
            magnet.magnet,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              color: c.inkMuted,
              fontFamily: 'monospace',
            ),
          ),
          const SizedBox(height: HydroSpacing.md),
          Row(
            children: [
              PillButton(
                label: '复制磁力',
                icon: Icons.copy_rounded,
                color: c.surfaceMuted,
                onPressed: () => _copy(context, magnet.magnet),
              ),
              const SizedBox(width: HydroSpacing.md),
              PillButton(
                label: '发送到下载',
                icon: Icons.download_rounded,
                onPressed: () => _sendToDownload(context, ref, magnet.magnet),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _copy(BuildContext context, String magnet) async {
    await Clipboard.setData(ClipboardData(text: magnet));
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('磁力链接已复制到剪贴板')),
    );
  }

  Future<void> _sendToDownload(
    BuildContext context,
    WidgetRef ref,
    String magnet,
  ) async {
    try {
      final dir = await ref.read(effectiveDownloadDirProvider.future);
      final engine = ref.read(downloadEngineProvider);
      await engine.start();
      final gid = await engine.addMagnet(magnet, saveDir: dir);
      await ref.read(downloadHistoryRepositoryProvider).recordAdded(
            gid: gid,
            name: magnet,
            source: magnet,
            saveDir: dir,
          );
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('已发送到下载队列，可在「下载」页查看')),
      );
    } on AppException catch (e) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message)));
    }
  }
}

/// 收藏切换按钮：心形图标，已收藏为珊瑚红实心，未收藏为描边。
class _FavoriteButton extends ConsumerWidget {
  const _FavoriteButton({required this.detail});

  final ResourceDetail detail;

  /// 选取最优磁力用于收藏（优先高清，其次第一条）。
  String? _bestMagnet() {
    if (detail.magnets.isEmpty) return null;
    final hd = detail.magnets.where((m) => m.isHd);
    return (hd.isNotEmpty ? hd.first : detail.magnets.first).magnet;
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final c = context.hydro;
    final isFav = ref.watch(isFavoriteProvider(detail.id));

    return IconButton(
      tooltip: isFav ? '取消收藏' : '收藏',
      icon: Icon(
        isFav ? Icons.favorite_rounded : Icons.favorite_border_rounded,
        color: isFav ? c.coral : c.inkMuted,
      ),
      onPressed: () => _toggle(context, ref, isFav),
    );
  }

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    bool isFav,
  ) async {
    final repo = ref.read(favoritesRepositoryProvider);
    if (isFav) {
      await repo.removeByResourceId(detail.id);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('已取消收藏')));
      return;
    }
    final entry = FavoriteEntry()
      ..resourceId = detail.id
      ..title = detail.title
      ..coverUrl = detail.coverUrl
      ..source = detail.source
      ..magnet = _bestMagnet() ?? ''
      ..sizeBytes = detail.sizeBytes
      ..savedAt = DateTime.now();
    await repo.add(entry);
    if (!context.mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('已加入收藏')));
  }
}

/// 简介的 Markdown 渲染：套用糖果色主题，支持标题/列表/链接/代码块等。
class _MarkdownDescription extends StatelessWidget {
  const _MarkdownDescription({required this.data});

  final String data;

  String get _normalizedData {
    var text = data;
    // 1. 替换字面量 \n 和 \r 为实际换行
    text = text.replaceAll(r'\n', '\n').replaceAll(r'\r', '\r');
    // 2. 替换 <br> 为换行
    text = text.replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n');
    // 3. 为紧跟在普通文本后的标题补充空行
    text = text.replaceAllMapped(RegExp(r'([^\n])\s+(#{1,6}\s)'), (match) {
      return '${match[1]}\n\n${match[2]}';
    });
    // 4. 为连在一起的表格行补充换行 (将 "| |" 替换为 "|\n|")
    text = text.replaceAllMapped(RegExp(r'\|\s+\|'), (match) {
      return '|\n|';
    });
    // 5. 为紧跟在普通文本后的表格首行补充空行
    text = text.replaceAllMapped(
        RegExp(r'(^|\n)([^|\n]+?[a-zA-Z0-9.:])\s+(\|[^|\n]+\|.*?)(\n|$)'),
        (match) {
      return '${match[1]}${match[2]}\n\n${match[3]}${match[4]}';
    });
    // 6. 为紧跟在普通文本后的列表项补充空行
    text = text.replaceAllMapped(
        RegExp(r'([^\n])\s+((?:-\s|\*\s|\d+\.\s)[a-zA-Z0-9_*\[`])'),
        (match) {
      return '${match[1]}\n\n${match[2]}';
    });
    return text;
  }

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    final theme = Theme.of(context);
    final body = theme.textTheme.bodyMedium?.copyWith(height: 1.5);

    return MarkdownBody(
      data: _normalizedData,
      selectable: true,
      onTapLink: (text, href, title) {
        if (href == null) return;
        Clipboard.setData(ClipboardData(text: href));
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('链接已复制到剪贴板')));
      },
      styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
        p: body,
        listBullet: body,
        a: body?.copyWith(
          color: c.sky,
          decoration: TextDecoration.underline,
        ),
        code: theme.textTheme.bodySmall?.copyWith(
          fontFamily: 'monospace',
          backgroundColor: c.surfaceMuted,
          color: c.ink,
        ),
        codeblockDecoration: BoxDecoration(
          color: c.surfaceMuted,
          borderRadius: BorderRadius.circular(HydroRadius.medium),
        ),
        blockquoteDecoration: BoxDecoration(
          color: c.surfaceMuted.withValues(alpha: 0.5),
          borderRadius: BorderRadius.circular(HydroRadius.medium),
        ),
        h1: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
        h2: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        h3: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.label, required this.color});

  final String label;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    return Container(
      padding:
          const EdgeInsets.symmetric(horizontal: HydroSpacing.md, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(HydroRadius.pill),
      ),
      child: Text(
        label,
        style: Theme.of(context)
            .textTheme
            .labelMedium
            ?.copyWith(color: c.onAccent, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final c = context.hydro;
    return Padding(
      padding: const EdgeInsets.only(bottom: HydroSpacing.md, left: 4),
      child: Text(
        text,
        style: Theme.of(context)
            .textTheme
            .titleSmall
            ?.copyWith(color: c.inkMuted, fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _DetailSkeleton extends StatelessWidget {
  const _DetailSkeleton();

  @override
  Widget build(BuildContext context) {
    return ListView(
      children: const [
        SoftCard(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SkeletonBox(width: 96, height: 96, borderRadius: HydroRadius.medium),
              SizedBox(width: HydroSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SkeletonBox(height: 20),
                    SizedBox(height: HydroSpacing.md),
                    SkeletonBox(width: 120, height: 14),
                  ],
                ),
              ),
            ],
          ),
        ),
        SizedBox(height: HydroSpacing.lg),
        SoftCard(child: SkeletonBox(height: 60)),
        SizedBox(height: HydroSpacing.lg),
        SoftCard(child: SkeletonBox(height: 80)),
      ],
    );
  }
}
