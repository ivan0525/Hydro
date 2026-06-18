import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../shared/layout/page_scaffold.dart';
import '../../../shared/widgets/soft_card.dart';
import '../../../shared/widgets/soft_list_tile.dart';
import '../application/download_settings_provider.dart';
import '../application/proxy_provider.dart';
import '../application/tray_settings_provider.dart';
import 'widgets/proxy_settings_dialog.dart';

/// 设置页。
///
/// 主题切换已可用且持久化；代理与下载目录为占位（阶段 3/4 接入生效逻辑）。
class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final proxy = ref.watch(proxyConfigProvider);
    final c = context.hydro;

    return PageScaffold(
      title: '设置',
      subtitle: '外观、网络与下载偏好',
      body: ListView(
        children: [
          const _SectionTitle('外观'),
          SoftCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '主题模式',
                  style: Theme.of(context)
                      .textTheme
                      .titleMedium
                      ?.copyWith(fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: HydroSpacing.md),
                SegmentedButton<ThemeMode>(
                  segments: const [
                    ButtonSegment(
                      value: ThemeMode.system,
                      label: Text('跟随系统'),
                      icon: Icon(Icons.brightness_auto),
                    ),
                    ButtonSegment(
                      value: ThemeMode.light,
                      label: Text('亮色'),
                      icon: Icon(Icons.light_mode),
                    ),
                    ButtonSegment(
                      value: ThemeMode.dark,
                      label: Text('暗色'),
                      icon: Icon(Icons.dark_mode),
                    ),
                  ],
                  selected: {themeMode},
                  showSelectedIcon: false,
                  onSelectionChanged: (selection) => ref
                      .read(themeModeProvider.notifier)
                      .set(selection.first),
                ),
              ],
            ),
          ),
          const SizedBox(height: HydroSpacing.xl),
          const _SectionTitle('网络代理'),
          SoftListTile(
            icon: Icons.vpn_lock_rounded,
            iconColor: c.sky,
            title: '代理设置',
            subtitle: proxy.enabled && proxy.url.isNotEmpty
                ? '已启用：${proxy.url}'
                : '未启用（支持 HTTP/HTTPS/SOCKS5）',
            trailing: Icon(Icons.chevron_right_rounded, color: c.inkMuted),
            onTap: () => showProxySettingsDialog(context),
          ),
          const SizedBox(height: HydroSpacing.md),
          const _SectionTitle('下载'),
          Consumer(
            builder: (context, ref, _) {
              final override = ref.watch(downloadDirOverrideProvider);
              final effective = ref.watch(effectiveDownloadDirProvider);
              final subtitle = override.isNotEmpty
                  ? override
                  : effective.maybeWhen(
                      data: (d) => '默认：$d',
                      orElse: () => '默认系统下载目录下的 Hydro',
                    );
              return SoftListTile(
                icon: Icons.folder_open_rounded,
                iconColor: c.mint,
                title: '下载目录',
                subtitle: subtitle,
                trailing: Icon(Icons.chevron_right_rounded, color: c.inkMuted),
                onTap: () => _editDownloadDir(context, ref, override),
              );
            },
          ),
          const SizedBox(height: HydroSpacing.xl),
          const _SectionTitle('窗口'),
          Builder(
            builder: (context) {
              final minimizeToTray = ref.watch(minimizeToTrayProvider);
              return SoftListTile(
                icon: Icons.minimize_rounded,
                iconColor: c.coral,
                title: '关闭时最小化到托盘',
                subtitle: minimizeToTray
                    ? '点关闭按钮时隐藏到系统托盘，后台继续下载'
                    : '点关闭按钮时直接退出应用',
                trailing: Switch(
                  value: minimizeToTray,
                  onChanged: (v) =>
                      ref.read(minimizeToTrayProvider.notifier).set(v),
                ),
                onTap: () => ref
                    .read(minimizeToTrayProvider.notifier)
                    .set(!minimizeToTray),
              );
            },
          ),
        ],
      ),
    );
  }
}

Future<void> _editDownloadDir(
  BuildContext context,
  WidgetRef ref,
  String current,
) async {
  final controller = TextEditingController(text: current);
  final result = await showDialog<String?>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('下载目录'),
      content: TextField(
        controller: controller,
        autofocus: true,
        decoration: const InputDecoration(
          hintText: '留空使用默认（系统下载/Hydro）',
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(),
          child: const Text('取消'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(''),
          child: const Text('恢复默认'),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
          child: const Text('保存'),
        ),
      ],
    ),
  );
  if (result == null) return;
  ref.read(downloadDirOverrideProvider.notifier).setDir(result);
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
