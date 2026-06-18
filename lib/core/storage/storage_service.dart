/// 本地存储服务抽象（阶段 5 用 isar_community 实现）。
///
/// 这里只声明接口，具体集合（搜索历史、收藏、下载历史）与 `@collection`
/// 注解模型将在阶段 5 引入，并通过 build_runner 生成代码。
///
/// 设计为接口的目的：上层（Repository/Notifier）依赖抽象而非具体数据库，
/// 便于单元测试时替换为内存实现。
abstract interface class StorageService {
  /// 初始化数据库（打开 Isar 实例、注册 schema）。
  Future<void> init();

  /// 释放资源（应用退出时调用）。
  Future<void> dispose();
}
