import 'package:cookie_jar/cookie_jar.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/network/http_client.dart';
import '../../../core/network/network_client.dart';
import '../../../core/storage/models/search_history_entry.dart';
import '../../settings/application/proxy_provider.dart';
import '../data/scrapers/academic_torrents_scraper.dart';
import '../data/scrapers/academic_torrents_source.dart';
import '../data/search_history_repository.dart';
import '../data/search_repository.dart';
import '../data/site_scraper.dart';
import '../domain/resource_detail.dart';

/// 全局 Cookie 罐（进程内；阶段 5 可替换为持久化 PersistCookieJar）。
final cookieJarProvider = Provider<CookieJar>((ref) => CookieJar());

/// 网络客户端：随代理配置变化自动重建。
final networkClientProvider = Provider<NetworkClient>((ref) {
  final proxy = ref.watch(proxyConfigProvider);
  final jar = ref.watch(cookieJarProvider);
  final dio = const HttpClientFactory()
      .create(proxy: proxy.effectiveUrl, cookieJar: jar);
  final client = NetworkClient(dio);
  ref.onDispose(client.close);
  return client;
});

/// 已启用的站点抓取器集合（当前内置 Academic Torrents 演示适配器）。
final scrapersProvider = Provider<List<SiteScraper>>((ref) {
  final client = ref.watch(networkClientProvider);
  final source = AcademicTorrentsSource(client);
  return [
    AcademicTorrentsScraper(fetchDatabase: source.load),
  ];
});

/// 聚合搜索仓库。
final searchRepositoryProvider = Provider<SearchRepository>((ref) {
  return SearchRepository(ref.watch(scrapersProvider));
});

/// 资源详情（按 infohash 拉取）。
final resourceDetailProvider =
    FutureProvider.family<ResourceDetail, String>((ref, id) {
  return ref.watch(searchRepositoryProvider).detail(id);
});

/// 最近搜索关键词（随历史变更自动刷新）。
final recentSearchesProvider =
    StreamProvider<List<SearchHistoryEntry>>((ref) async* {
  final repo = ref.watch(searchHistoryRepositoryProvider);
  await for (final _ in repo.watch()) {
    yield await repo.recent();
  }
});
