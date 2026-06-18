import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hydro/core/errors/app_exception.dart';
import 'package:hydro/features/download/data/aria2/aria2_rpc_client.dart';

/// 一个最小的 aria2 风格 JSON-RPC over WebSocket 假服务器，用于离线测试客户端。
class _FakeAria2Server {
  _FakeAria2Server(this.secret);

  final String secret;
  late HttpServer _server;
  final List<List<dynamic>> receivedParams = <List<dynamic>>[];

  int get port => _server.port;
  String get url => 'ws://127.0.0.1:$port/jsonrpc';

  Future<void> start() async {
    _server = await HttpServer.bind(InternetAddress.loopbackIPv4, 0);
    _server.listen((req) async {
      final socket = await WebSocketTransformer.upgrade(req);
      socket.listen((dynamic data) {
        final map = jsonDecode(data as String) as Map<String, dynamic>;
        final id = map['id'];
        final method = map['method'] as String;
        final params = (map['params'] as List).cast<dynamic>();
        receivedParams.add(params);

        if (method == 'aria2.getVersion') {
          socket.add(jsonEncode(<String, dynamic>{
            'jsonrpc': '2.0',
            'id': id,
            'result': <String, dynamic>{'version': '1.36.0'},
          }));
        } else if (method == 'aria2.fail') {
          socket.add(jsonEncode(<String, dynamic>{
            'jsonrpc': '2.0',
            'id': id,
            'error': <String, dynamic>{'code': 1, 'message': 'boom'},
          }));
        } else {
          socket.add(jsonEncode(<String, dynamic>{
            'jsonrpc': '2.0',
            'id': id,
            'result': 'ok',
          }));
        }
      });
    });
  }

  Future<void> stop() => _server.close(force: true);
}

void main() {
  late _FakeAria2Server server;
  late Aria2RpcClient client;

  setUp(() async {
    server = _FakeAria2Server('s3cr3t');
    await server.start();
    client = Aria2RpcClient(url: server.url, secret: 's3cr3t');
    await client.connect();
  });

  tearDown(() async {
    await client.close();
    await server.stop();
  });

  test('调用成功返回 result 并注入 token', () async {
    final result = await client.call('aria2.getVersion');
    expect((result as Map)['version'], '1.36.0');
    // 第一个参数应为 token:<secret>。
    expect(server.receivedParams.first.first, 'token:s3cr3t');
  });

  test('位置参数被透传到 token 之后', () async {
    await client.call('aria2.addUri', <dynamic>[
      <String>['magnet:?xt=urn:btih:abc'],
      <String, dynamic>{'dir': '/tmp'},
    ]);
    final params = server.receivedParams.last;
    expect(params.first, 'token:s3cr3t');
    expect(params[1], <String>['magnet:?xt=urn:btih:abc']);
    expect(params[2], <String, dynamic>{'dir': '/tmp'});
  });

  test('RPC error 映射为 DownloadException', () async {
    expect(
      () => client.call('aria2.fail'),
      throwsA(isA<DownloadException>()),
    );
  });

  test('关闭后调用立即失败', () async {
    await client.close();
    expect(
      () => client.call('aria2.getVersion'),
      throwsA(isA<DownloadException>()),
    );
  });
}
