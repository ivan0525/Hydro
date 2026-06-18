import '../domain/resource_detail.dart';
import '../domain/search_result.dart';

/// 资源站点抓取器抽象（阶段 3 为每个目标站点提供实现）。
///
/// 多站聚合：上层持有一组 [SiteScraper]，并行调用 [search] 后合并结果。
/// 每个实现负责自己的 URL 拼接、HTML 解析与字段提取，并复用核心层的
/// 代理 / UA 配置。
abstract interface class SiteScraper {
  /// 站点唯一标识（用于结果来源标注与开关）。
  String get siteId;

  /// 站点展示名。
  String get displayName;

  /// 按关键词分页搜索。[page] 为 1-based 页码。
  Future<SearchPage> search(String keyword, {int page = 1});

  /// 获取资源详情（含磁力链接列表）。
  Future<ResourceDetail> detail(String id);
}
