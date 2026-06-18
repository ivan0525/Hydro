import 'package:dio/dio.dart';

import '../errors/app_exception.dart';

/// 网络请求门面。
///
/// 封装 [Dio]，对外暴露简洁的取文本 / 取字节方法，并把底层
/// [DioException] 统一映射为语义化的 [NetworkException]，使上层（解析器、
/// Repository）无需直接处理 Dio 细节。
class NetworkClient {
  NetworkClient(this._dio);

  final Dio _dio;

  /// 拉取纯文本（HTML / XML / JSON 文本）。
  ///
  /// [referer] 可伪装来源页，规避部分站点的防盗链。非 2xx 响应与网络错误
  /// 都会转换为 [NetworkException]。
  Future<String> getString(
    String url, {
    Map<String, dynamic>? query,
    String? referer,
  }) async {
    try {
      final response = await _dio.get<String>(
        url,
        queryParameters: query,
        options: Options(
          responseType: ResponseType.plain,
          headers: referer == null ? null : {'referer': referer},
        ),
      );
      final data = response.data;
      if (data == null || data.isEmpty) {
        throw const NetworkException('服务器返回了空内容');
      }
      return data;
    } on DioException catch (e) {
      throw _mapError(e, url);
    }
  }

  /// 释放底层连接。
  void close() => _dio.close(force: true);

  /// 将 [DioException] 翻译成面向用户的 [NetworkException]。
  NetworkException _mapError(DioException e, String url) {
    final message = switch (e.type) {
      DioExceptionType.connectionTimeout ||
      DioExceptionType.sendTimeout ||
      DioExceptionType.receiveTimeout =>
        '网络超时，请检查网络或代理设置',
      DioExceptionType.connectionError => '无法连接到站点，请检查网络或代理',
      DioExceptionType.badCertificate => '站点证书校验失败',
      DioExceptionType.badResponse =>
        '站点返回异常状态码：${e.response?.statusCode ?? '未知'}',
      DioExceptionType.cancel => '请求已取消',
      DioExceptionType.unknown => '网络请求失败：${e.message ?? '未知错误'}',
    };
    return NetworkException(message, cause: e);
  }
}
