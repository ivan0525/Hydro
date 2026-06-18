import 'package:local_notifier/local_notifier.dart';

/// 系统通知封装（下载完成、错误提醒等）。
///
/// 阶段 4/6 会在下载状态变更时触发通知。此处提供初始化与发送的薄封装，
/// 隔离 `local_notifier` 的直接依赖，便于后续替换或在测试中打桩。
class NotificationService {
  bool _initialized = false;

  /// 初始化本地通知（须在使用前调用一次）。
  Future<void> init() async {
    if (_initialized) return;
    await localNotifier.setup(appName: 'Hydro');
    _initialized = true;
  }

  /// 发送一条系统通知。
  Future<void> show({required String title, String? body}) async {
    final notification = LocalNotification(title: title, body: body);
    await notification.show();
  }
}
