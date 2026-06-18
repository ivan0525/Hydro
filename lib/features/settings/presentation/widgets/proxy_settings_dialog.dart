import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_dimens.dart';
import '../../application/proxy_provider.dart';

/// 弹出代理设置对话框。
Future<void> showProxySettingsDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (_) => const _ProxySettingsDialog(),
  );
}

/// 代理配置对话框：开关 + 地址输入 + 简单格式校验。
class _ProxySettingsDialog extends ConsumerStatefulWidget {
  const _ProxySettingsDialog();

  @override
  ConsumerState<_ProxySettingsDialog> createState() =>
      _ProxySettingsDialogState();
}

class _ProxySettingsDialogState extends ConsumerState<_ProxySettingsDialog> {
  late final TextEditingController _urlController;
  late bool _enabled;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    final config = ref.read(proxyConfigProvider);
    _enabled = config.enabled;
    _urlController = TextEditingController(text: config.url);
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  /// 校验代理地址：启用时必须是 http/https/socks5 且含 host:port。
  String? _validate(String raw) {
    if (!_enabled) return null;
    final url = raw.trim();
    if (url.isEmpty) return '请输入代理地址';
    final uri = Uri.tryParse(url);
    const schemes = {'http', 'https', 'socks5', 'socks'};
    if (uri == null || !schemes.contains(uri.scheme.toLowerCase())) {
      return '协议需为 http / https / socks5';
    }
    if (uri.host.isEmpty || !uri.hasPort) {
      return '需包含主机与端口，如 http://127.0.0.1:7890';
    }
    return null;
  }

  void _save() {
    final url = _urlController.text.trim();
    final error = _validate(url);
    if (error != null) {
      setState(() => _errorText = error);
      return;
    }
    ref.read(proxyConfigProvider.notifier).update(enabled: _enabled, url: url);
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('代理设置'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('启用代理'),
            value: _enabled,
            onChanged: (v) => setState(() {
              _enabled = v;
              _errorText = null;
            }),
          ),
          const SizedBox(height: HydroSpacing.sm),
          TextField(
            controller: _urlController,
            enabled: _enabled,
            decoration: InputDecoration(
              labelText: '代理地址',
              hintText: 'http://127.0.0.1:7890 或 socks5://127.0.0.1:1080',
              errorText: _errorText,
              border: const OutlineInputBorder(),
            ),
          ),
        ],
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('取消'),
        ),
        FilledButton(onPressed: _save, child: const Text('保存')),
      ],
    );
  }
}
