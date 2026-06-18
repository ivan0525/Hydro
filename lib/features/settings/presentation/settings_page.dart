import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_dimens.dart';
import '../../../core/theme/theme_provider.dart';
import '../../../shared/layout/page_scaffold.dart';
import '../../../shared/widgets/soft_card.dart';
import '../../../shared/widgets/soft_list_tile.dart';
import '../application/proxy_provider.dart';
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
          SoftListTile(
            icon: Icons.folder_open_rounded,
            iconColor: c.mint,
            title: '默认下载目录',
            subtitle: '阶段 4 接入：选择目录并传递给 aria2',
            trailing: Icon(Icons.chevron_right_rounded, color: c.inkMuted),
            onTap: () {},
          ),
        ],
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
