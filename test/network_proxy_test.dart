// 网络代理相关单元测试。
//
// 验证：ProxyConfig 持久化；HttpClientFactory 对各类代理协议的处理。

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hydro/core/errors/app_exception.dart';
import 'package:hydro/core/network/http_client.dart';
import 'package:hydro/core/storage/preferences.dart';
import 'package:hydro/features/settings/application/proxy_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('ProxyConfig', () {
    test('effectiveUrl 仅在启用且非空时返回地址', () {
      expect(const ProxyConfig(enabled: false, url: 'http://x:1').effectiveUrl,
          isNull);
      expect(const ProxyConfig(enabled: true, url: '   ').effectiveUrl, isNull);
      expect(
        const ProxyConfig(enabled: true, url: 'http://127.0.0.1:7890')
            .effectiveUrl,
        'http://127.0.0.1:7890',
      );
    });

    test('更新会写回 SharedPreferences 并可重启恢复', () async {
      SharedPreferences.setMockInitialValues({});
      final prefs = await SharedPreferences.getInstance();
      final container = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(container.dispose);

      container
          .read(proxyConfigProvider.notifier)
          .update(enabled: true, url: 'socks5://127.0.0.1:1080');

      expect(prefs.getBool(ProxyConfigNotifier.enabledKey), isTrue);
      expect(prefs.getString(ProxyConfigNotifier.urlKey),
          'socks5://127.0.0.1:1080');

      final restarted = ProviderContainer(
        overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      );
      addTearDown(restarted.dispose);
      final restored = restarted.read(proxyConfigProvider);
      expect(restored.enabled, isTrue);
      expect(restored.url, 'socks5://127.0.0.1:1080');
    });
  });

  group('HttpClientFactory', () {
    const factory = HttpClientFactory();

    test('无代理直连可创建', () {
      expect(factory.create(), isNotNull);
      expect(factory.create(proxy: ''), isNotNull);
    });

    test('http / socks5 代理可配置', () {
      expect(factory.create(proxy: 'http://127.0.0.1:7890'), isNotNull);
      expect(factory.create(proxy: 'socks5://127.0.0.1:1080'), isNotNull);
    });

    test('不支持的协议抛 ProxyException', () {
      expect(
        () => factory.create(proxy: 'ftp://127.0.0.1:21'),
        throwsA(isA<ProxyException>()),
      );
    });

    test('SOCKS5 缺少端口抛 ProxyException', () {
      expect(
        () => factory.create(proxy: 'socks5://127.0.0.1'),
        throwsA(isA<ProxyException>()),
      );
    });
  });
}
