import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/preferences.dart';

/// 「关闭窗口时最小化到系统托盘」开关，持久化到 [SharedPreferences]。
///
/// 默认开启：点关闭按钮时隐藏窗口到托盘而非退出进程，便于后台挂机下载。
/// 未注入持久化实例（单元测试）时退化为内存默认值，不抛异常。
class MinimizeToTrayNotifier extends Notifier<bool> {
  static const String prefKey = 'hydro.minimize_to_tray';

  @override
  bool build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return prefs?.getBool(prefKey) ?? true;
  }

  /// 设置并持久化开关状态。
  void set(bool enabled) {
    state = enabled;
    ref.read(sharedPreferencesProvider)?.setBool(prefKey, enabled);
  }
}

final minimizeToTrayProvider =
    NotifierProvider<MinimizeToTrayNotifier, bool>(MinimizeToTrayNotifier.new);
