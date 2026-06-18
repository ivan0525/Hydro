import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'notification_service.dart';

/// 全局系统通知服务 Provider。
///
/// 在 `main()` 中完成 `init()` 后通过 `overrideWithValue` 注入；未注入时为
/// 一个未初始化实例（测试/无桌面环境下调用 show 为无害的尽力而为）。
final notificationServiceProvider =
    Provider<NotificationService>((ref) => NotificationService());
