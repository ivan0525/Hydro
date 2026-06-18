/// 统一的应用异常体系。
///
/// 各层（网络、解析、下载、存储）抛出语义化异常，便于 UI 层做差异化提示，
/// 而非把原始的 `DioException` / `FormatException` 直接暴露给用户。
sealed class AppException implements Exception {
  const AppException(this.message, {this.cause});

  /// 面向用户的可读信息（中文）。
  final String message;

  /// 原始异常，便于日志排查。
  final Object? cause;

  @override
  String toString() => '$runtimeType: $message';
}

/// 网络相关错误（超时、连接失败、HTTP 非 2xx 等）。
class NetworkException extends AppException {
  const NetworkException(super.message, {super.cause});
}

/// 代理配置或代理连接错误。
class ProxyException extends AppException {
  const ProxyException(super.message, {super.cause});
}

/// HTML / JSON 解析错误（站点改版、字段缺失等）。
class ParseException extends AppException {
  const ParseException(super.message, {super.cause});
}

/// 下载引擎（aria2）相关错误。
class DownloadException extends AppException {
  const DownloadException(super.message, {super.cause});
}

/// 本地存储读写错误。
class StorageException extends AppException {
  const StorageException(super.message, {super.cause});
}
