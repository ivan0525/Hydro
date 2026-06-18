import 'dart:io';

/// 负责 aria2c sidecar 子进程的生命周期管理（阶段 4 实现具体逻辑）。
///
/// 职责：
/// - 定位随包附带的 aria2c 二进制（Windows: `assets/aria2/aria2c.exe`，
///   macOS: `assets/aria2/aria2c`）；
/// - 以指定 RPC 端口 / 密钥启动进程；
/// - 健康检查与崩溃自动重启；
/// - 应用退出时优雅关闭，避免残留进程。
class Aria2ProcessManager {
  Aria2ProcessManager({required this.rpcPort, required this.rpcSecret});

  final int rpcPort;
  final String rpcSecret;

  Process? _process;

  /// 当前 sidecar 是否在运行。
  bool get isRunning => _process != null;

  /// 启动 aria2c 进程。
  ///
  /// TODO(阶段4): 解析二进制路径、拼接启动参数（`--enable-rpc`、
  /// `--rpc-listen-port`、`--rpc-secret` 等）、监听 stdout/stderr 与退出码。
  Future<void> start() async {
    throw UnimplementedError('aria2 进程启动将在阶段 4 实现');
  }

  /// 停止进程。
  Future<void> stop() async {
    _process?.kill();
    _process = null;
  }
}
