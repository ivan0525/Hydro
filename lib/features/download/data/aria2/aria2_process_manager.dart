import 'dart:async';
import 'dart:io';
import 'dart:math';

import 'package:path_provider/path_provider.dart';

import '../../../../core/errors/app_exception.dart';

/// 负责 aria2c sidecar 子进程的生命周期管理。
///
/// 职责：
/// - 定位二进制：优先随包附带（可执行文件同级 `aria2/`），回退系统 PATH 的
///   `aria2c`；
/// - 以随机空闲端口 + 随机 secret 启动，仅监听回环（`--rpc-listen-all=false`）；
/// - 监听进程退出，非主动停止时按退避自动重启（最多 [maxRestarts] 次）；
/// - 应用退出时优雅关闭，避免残留进程。
class Aria2ProcessManager {
  Aria2ProcessManager({this.maxRestarts = 3});

  /// 崩溃后最大自动重启次数。
  final int maxRestarts;

  Process? _process;
  StreamSubscription<dynamic>? _stdoutSub;
  StreamSubscription<dynamic>? _stderrSub;
  bool _stopping = false;
  int _restarts = 0;

  /// RPC 监听端口（启动时分配的空闲端口）。
  late int rpcPort;

  /// RPC 鉴权 secret（启动时随机生成）。
  late String rpcSecret;

  /// 当前 sidecar 是否在运行。
  bool get isRunning => _process != null;

  /// WebSocket JSON-RPC 地址。
  String get rpcUrl => 'ws://127.0.0.1:$rpcPort/jsonrpc';

  /// 启动 aria2c 进程。重复调用安全（已运行则直接返回）。
  Future<void> start() async {
    if (_process != null) return;
    _stopping = false;
    _restarts = 0;
    rpcPort = await _findFreePort();
    rpcSecret = _generateSecret();
    await _spawn();
  }

  Future<void> _spawn() async {
    final binary = await _resolveBinary();
    final sessionFile = await _resolveSessionFile();
    final args = <String>[
      '--enable-rpc',
      '--rpc-listen-all=false',
      '--rpc-listen-port=$rpcPort',
      '--rpc-secret=$rpcSecret',
      '--continue=true',
      '--bt-save-metadata=true',
      '--rpc-save-upload-metadata=false',
      '--auto-save-interval=5',
      // 会话持久化：周期与退出时写盘，重启时载入以恢复未完成任务。
      '--save-session=$sessionFile',
      '--save-session-interval=10',
      '--force-save=true',
      // 仅当会话文件已存在时载入，避免首次启动因文件缺失而报错。
      if (await File(sessionFile).exists()) '--input-file=$sessionFile',
    ];

    final Process process;
    try {
      process = await Process.start(binary, args);
    } on ProcessException catch (e) {
      throw DownloadException(
        '无法启动 aria2c（$binary）。请确认已安装 aria2 或随包附带二进制。',
        cause: e,
      );
    }
    _process = process;

    // 吞掉 stdout/stderr，避免管道缓冲填满阻塞子进程。
    _stdoutSub = process.stdout.listen((_) {});
    _stderrSub = process.stderr.listen((_) {});

    unawaited(process.exitCode.then(_onExit));
  }

  Future<void> _onExit(int code) async {
    await _stdoutSub?.cancel();
    await _stderrSub?.cancel();
    _stdoutSub = null;
    _stderrSub = null;
    _process = null;

    if (_stopping) return;
    if (_restarts >= maxRestarts) return;

    _restarts++;
    // 线性退避，给端口释放与系统恢复留出时间。
    await Future<void>.delayed(Duration(milliseconds: 300 * _restarts));
    if (_stopping) return;
    await _spawn();
  }

  /// 停止进程：先尝试优雅退出，超时再强杀。
  Future<void> stop() async {
    _stopping = true;
    final process = _process;
    if (process == null) return;

    process.kill(ProcessSignal.sigterm);
    try {
      await process.exitCode.timeout(const Duration(seconds: 3));
    } on TimeoutException {
      process.kill(ProcessSignal.sigkill);
    }
    await _stdoutSub?.cancel();
    await _stderrSub?.cancel();
    _stdoutSub = null;
    _stderrSub = null;
    _process = null;
  }

  /// 解析 aria2c 可执行文件路径。
  ///
  /// 顺序：可执行文件同级 `aria2/aria2c[.exe]`（随包附带）→ 系统 PATH 的
  /// `aria2c`（开发/测试环境常见）。
  Future<String> _resolveBinary() async {
    final exeName = Platform.isWindows ? 'aria2c.exe' : 'aria2c';
    final exeDir = File(Platform.resolvedExecutable).parent.path;
    final bundled = File('$exeDir${Platform.pathSeparator}aria2'
        '${Platform.pathSeparator}$exeName');
    if (await bundled.exists()) return bundled.path;
    return exeName == 'aria2c.exe' ? exeName : 'aria2c';
  }

  /// 解析 aria2 会话文件路径（应用支持目录下 `aria2.session`），并确保父目录存在。
  Future<String> _resolveSessionFile() async {
    final dir = await getApplicationSupportDirectory();
    if (!await dir.exists()) await dir.create(recursive: true);
    return '${dir.path}${Platform.pathSeparator}aria2.session';
  }

  /// 绑定回环 0 端口以拿到一个空闲端口，随后立即释放供 aria2c 使用。
  Future<int> _findFreePort() async {
    final socket = await ServerSocket.bind(InternetAddress.loopbackIPv4, 0);
    final port = socket.port;
    await socket.close();
    return port;
  }

  String _generateSecret() {
    final rng = Random.secure();
    final bytes = List<int>.generate(16, (_) => rng.nextInt(256));
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }
}
