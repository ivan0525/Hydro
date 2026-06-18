import 'package:dio/dio.dart';

/// 失败重试拦截器。
///
/// 仅对「瞬时网络错误」（连接 / 收发超时、连接中断）做有限次重试，
/// 采用线性退避。对 HTTP 4xx/5xx 等业务性错误不重试，避免放大无效请求。
class RetryInterceptor extends Interceptor {
  RetryInterceptor({
    required this.dio,
    this.maxRetries = 2,
    this.baseDelay = const Duration(milliseconds: 500),
  });

  /// 用于重放请求的 Dio 实例。
  final Dio dio;

  /// 最大重试次数。
  final int maxRetries;

  /// 退避基准时长（第 n 次重试等待 baseDelay * n）。
  final Duration baseDelay;

  static const String _attemptKey = 'retry_attempt';

  @override
  Future<void> onError(
    DioException err,
    ErrorInterceptorHandler handler,
  ) async {
    final attempt = (err.requestOptions.extra[_attemptKey] as int?) ?? 0;

    if (!_shouldRetry(err) || attempt >= maxRetries) {
      handler.next(err);
      return;
    }

    await Future<void>.delayed(baseDelay * (attempt + 1));
    err.requestOptions.extra[_attemptKey] = attempt + 1;

    try {
      final response = await dio.fetch<dynamic>(err.requestOptions);
      handler.resolve(response);
    } on DioException catch (e) {
      handler.next(e);
    }
  }

  /// 仅瞬时错误才值得重试。
  bool _shouldRetry(DioException err) {
    switch (err.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.connectionError:
        return true;
      case DioExceptionType.badResponse:
      case DioExceptionType.cancel:
      case DioExceptionType.badCertificate:
      case DioExceptionType.unknown:
        return false;
    }
  }
}
