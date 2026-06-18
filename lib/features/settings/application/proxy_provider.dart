import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences.dart';

/// 网络代理配置（运行期可变，持久化到 SharedPreferences）。
class ProxyConfig {
  const ProxyConfig({this.enabled = false, this.url = ''});

  /// 是否启用代理。
  final bool enabled;

  /// 代理地址，形如 `http://127.0.0.1:7890` 或 `socks5://127.0.0.1:1080`。
  final String url;

  /// 实际生效的代理地址：未启用或为空时返回 null（直连）。
  String? get effectiveUrl =>
      enabled && url.trim().isNotEmpty ? url.trim() : null;

  ProxyConfig copyWith({bool? enabled, String? url}) =>
      ProxyConfig(enabled: enabled ?? this.enabled, url: url ?? this.url);
}

/// 代理配置状态，读写 SharedPreferences。
class ProxyConfigNotifier extends Notifier<ProxyConfig> {
  static const String enabledKey = 'hydro.proxy_enabled';
  static const String urlKey = 'hydro.proxy_url';

  @override
  ProxyConfig build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return ProxyConfig(
      enabled: prefs?.getBool(enabledKey) ?? false,
      url: prefs?.getString(urlKey) ?? '',
    );
  }

  /// 更新并持久化代理配置。
  void update({bool? enabled, String? url}) {
    state = state.copyWith(enabled: enabled, url: url);
    final prefs = ref.read(sharedPreferencesProvider);
    prefs?.setBool(enabledKey, state.enabled);
    prefs?.setString(urlKey, state.url);
  }
}

final proxyConfigProvider =
    NotifierProvider<ProxyConfigNotifier, ProxyConfig>(ProxyConfigNotifier.new);
