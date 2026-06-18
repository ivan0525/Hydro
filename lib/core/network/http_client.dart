import 'dart:io';

import 'package:cookie_jar/cookie_jar.dart';
import 'package:dio/dio.dart';
import 'package:dio/io.dart';
import 'package:dio_cookie_manager/dio_cookie_manager.dart';
import 'package:socks5_proxy/socks_client.dart';

import '../errors/app_exception.dart';
import 'retry_interceptor.dart';
import 'user_agents.dart';

/// HTTP 客户端工厂。
///
/// 负责创建带超时、UA 伪装、Cookie 管理、失败重试与可选代理（HTTP/HTTPS/
/// SOCKS5）的 [Dio] 实例。资源站常需：
/// - 自定义 `User-Agent` / `Referer` 规避简单反爬；
/// - 走 HTTP / HTTPS / SOCKS5 代理（科学上网）；
/// - 持久化 Cookie（部分站点需先种 Cookie 才能正常访问）；
/// - 统一的连接 / 接收超时与瞬时错误重试。
class HttpClientFactory {
  const HttpClientFactory();

  /// 默认桌面浏览器 UA（与 [UserAgents.defaultUserAgent] 一致）。
  static const String defaultUserAgent = UserAgents.defaultUserAgent;

  /// 创建 Dio 实例。
  ///
  /// - [proxy]：形如 `http://127.0.0.1:7890` 或 `socks5://127.0.0.1:1080`；
  ///   传 `null` 或空串表示直连。无法识别的协议会抛出 [ProxyException]。
  /// - [cookieJar]：传入则自动管理 Cookie；不传则不持久化 Cookie。
  /// - [headers]：附加的默认请求头（会与 UA 合并）。
  /// - [maxRetries]：瞬时错误的最大重试次数。
  Dio create({
    String? proxy,
    Map<String, String>? headers,
    CookieJar? cookieJar,
    int maxRetries = 2,
  }) {
    final dio = Dio(
      BaseOptions(
        connectTimeout: const Duration(seconds: 15),
        receiveTimeout: const Duration(seconds: 30),
        headers: {
          HttpHeaders.userAgentHeader: UserAgents.random(),
          HttpHeaders.acceptHeader:
              'text/html,application/xhtml+xml,application/xml;q=0.9,*/*;q=0.8',
          ...?headers,
        },
      ),
    );

    final trimmedProxy = proxy?.trim() ?? '';
    if (trimmedProxy.isNotEmpty) {
      _applyProxy(dio, trimmedProxy);
    }

    if (cookieJar != null) {
      dio.interceptors.add(CookieManager(cookieJar));
    }
    dio.interceptors.add(RetryInterceptor(dio: dio, maxRetries: maxRetries));

    return dio;
  }

  /// 按代理 URL 的协议配置底层 [HttpClient]。
  void _applyProxy(Dio dio, String proxy) {
    final uri = Uri.tryParse(proxy);
    final scheme = uri?.scheme.toLowerCase() ?? '';

    final adapter = dio.httpClientAdapter as IOHttpClientAdapter;

    switch (scheme) {
      case 'http':
      case 'https':
        adapter.createHttpClient = () {
          final client = HttpClient();
          client.findProxy = (_) => 'PROXY ${uri!.host}:${uri.port}';
          // 代理常用自签证书，放宽校验交由用户自行承担风险。
          client.badCertificateCallback = (_, _, _) => true;
          return client;
        };
      case 'socks5':
      case 'socks':
        final host = uri?.host ?? '';
        final port = uri?.port ?? 0;
        if (host.isEmpty || port == 0) {
          throw ProxyException('SOCKS5 代理地址不合法：$proxy');
        }
        adapter.createHttpClient = () {
          final client = HttpClient();
          final address = InternetAddress.tryParse(host);
          if (address == null) {
            throw ProxyException('SOCKS5 代理主机需为 IP 地址：$proxy');
          }
          SocksTCPClient.assignToHttpClient(client, [
            ProxySettings(address, port),
          ]);
          client.badCertificateCallback = (_, _, _) => true;
          return client;
        };
      default:
        throw ProxyException('不支持的代理协议：$proxy（仅支持 http/https/socks5）');
    }
  }
}
