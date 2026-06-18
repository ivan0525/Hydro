import 'dart:async';
import 'dart:convert';

import 'package:web_socket_channel/web_socket_channel.dart';

import '../../../../core/errors/app_exception.dart';

/// aria2 的 WebSocket JSON-RPC 客户端。
///
/// 负责：建立与 `ws://127.0.0.1:<port>/jsonrpc` 的连接、为每次调用注入
/// `token:<secret>` 鉴权、按请求 id 匹配响应、把 RPC error 映射为
/// [DownloadException]。仅在回环地址通信，secret 每次启动随机生成。
class Aria2RpcClient {
  Aria2RpcClient({
    required this.url,
    required this.secret,
    this.callTimeout = const Duration(seconds: 10),
  });

  /// 形如 `ws://127.0.0.1:6810/jsonrpc`。
  final String url;

  /// RPC 鉴权 secret（随进程启动生成）。
  final String secret;

  /// 单次调用超时。
  final Duration callTimeout;

  WebSocketChannel? _channel;
  StreamSubscription<dynamic>? _sub;
  final Map<String, Completer<dynamic>> _pending = <String, Completer<dynamic>>{};
  int _seq = 0;
  bool _closed = false;

  /// 建立连接。失败抛 [DownloadException]。
  Future<void> connect() async {
    _closed = false;
    final channel = WebSocketChannel.connect(Uri.parse(url));
    try {
      await channel.ready;
    } on Object catch (e) {
      throw DownloadException('无法连接 aria2 RPC：$url', cause: e);
    }
    _channel = channel;
    _sub = channel.stream.listen(
      _onMessage,
      onError: _onError,
      onDone: _onDone,
      cancelOnError: false,
    );
  }

  /// 调用一个 aria2 方法，自动注入鉴权 token。
  ///
  /// [params] 为方法的位置参数（不含 token）。返回 `result` 字段。
  Future<dynamic> call(String method, [List<dynamic> params = const []]) {
    final channel = _channel;
    if (channel == null || _closed) {
      return Future<dynamic>.error(
        const DownloadException('aria2 RPC 连接未就绪'),
      );
    }
    final id = '${_seq++}';
    final completer = Completer<dynamic>();
    _pending[id] = completer;

    final payload = jsonEncode(<String, dynamic>{
      'jsonrpc': '2.0',
      'id': id,
      'method': method,
      'params': <dynamic>['token:$secret', ...params],
    });
    channel.sink.add(payload);

    return completer.future.timeout(
      callTimeout,
      onTimeout: () {
        _pending.remove(id);
        throw DownloadException('aria2 RPC 调用超时：$method');
      },
    );
  }

  void _onMessage(dynamic data) {
    if (data is! String) return;
    final dynamic decoded = jsonDecode(data);
    if (decoded is! Map) return;

    // 通知（如 aria2.onDownloadStart）无 id，本阶段不处理。
    final dynamic rawId = decoded['id'];
    if (rawId == null) return;

    final completer = _pending.remove('$rawId');
    if (completer == null || completer.isCompleted) return;

    final dynamic error = decoded['error'];
    if (error != null) {
      final message = error is Map ? '${error['message']}' : '$error';
      completer.completeError(DownloadException('aria2 RPC 错误：$message'));
      return;
    }
    completer.complete(decoded['result']);
  }

  void _onError(Object error, StackTrace stackTrace) {
    _failAllPending(DownloadException('aria2 RPC 连接出错', cause: error));
  }

  void _onDone() {
    if (_closed) return;
    _failAllPending(const DownloadException('aria2 RPC 连接已断开'));
  }

  void _failAllPending(Object error) {
    if (_pending.isEmpty) return;
    final pending = List<Completer<dynamic>>.of(_pending.values);
    _pending.clear();
    for (final completer in pending) {
      if (!completer.isCompleted) completer.completeError(error);
    }
  }

  /// 关闭连接并失败所有未决调用。
  Future<void> close() async {
    _closed = true;
    _failAllPending(const DownloadException('aria2 RPC 客户端已关闭'));
    await _sub?.cancel();
    _sub = null;
    await _channel?.sink.close();
    _channel = null;
  }
}
