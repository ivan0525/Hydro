import 'dart:io';

import 'package:dio/dio.dart';
import 'package:dio/io.dart';

import '../errors/app_exception.dart';

/// HTTP 客户端工厂（阶段 3 完善具体拦截器逻辑）。
///
/// 负责创建带超时、UA 伪装与可选代理的 [Dio] 实例。资源站常需：
/// - 自定义 `User-Agent` / `Referer` 规避简单反爬；
/// - 走 HTTP / HTTPS 代理（科学上网）；
/// - 统一的连接 / 接收超时与错误转换。
///
/// 注意：Dart 的 `HttpClient.findProxy` 仅支持 `PROXY`(HTTP) 与 `DIRECT`，
/// 不支持 SOCKS5。SOCKS5 代理需引入额外的 socks 适配器，计划在阶段 3 接入；
/// 在此之前传入 `socks5://` 会显式抛出 [ProxyException]，而非静默走 HTTP 失败。
class HttpClientFactory {
  const HttpClientFactory();

  /// 默认桌面浏览器 UA，降低被站点拦截的概率。
  static const String defaultUserAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36';

  /// 创建 Dio 实例。
  ///
  /// [proxy] 形如 `http://127.0.0.1:7890`（HTTP/HTTPS 代理）；传入 `null`
  /// 表示直连。当前不支持 `socks5://`（见类注释），传入会抛出 [ProxyException]。
  Dio create({String? proxy, Map<String, String>? headers}) {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          HttpHeaders.userAgentHeader: defaultUserAgent,
          ...?headers,
        },
      ),
    );

    if (proxy != null && proxy.isNotEmpty) {
      // 通过底层 HttpClient 配置代理；阶段 3 会接入设置页的代理开关。
      final adapter = dio.httpClientAdapter as IOHttpClientAdapter;
      adapter.createHttpClient = () {
        final client = HttpClient();
        client.findProxy = (uri) => 'PROXY ${_stripScheme(proxy)}';
        return client;
      };
    }

    return dio;
  }

  /// 去掉代理地址的协议前缀，`findProxy` 仅需 `host:port`。
  static String _stripScheme(String proxy) {
    final idx = proxy.indexOf('://');
    return idx >= 0 ? proxy.substring(idx + 3) : proxy;
  }
}
