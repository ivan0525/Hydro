import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage/preferences.dart';

/// 全局主题模式状态，并持久化到 [SharedPreferences]。
///
/// 默认跟随系统；用户在设置页或顶栏切换后写回本地，应用重启自动恢复。
/// 当未注入持久化实例（如单元测试）时退化为内存状态，不抛异常。
class ThemeModeNotifier extends Notifier<ThemeMode> {
  /// 持久化键名。
  static const String prefKey = 'hydro.theme_mode';

  @override
  ThemeMode build() {
    final prefs = ref.read(sharedPreferencesProvider);
    return _decode(prefs?.getString(prefKey));
  }

  /// 在亮 / 暗之间切换（顶栏快捷按钮使用）。
  void toggle() {
    set(state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark);
  }

  /// 显式设置主题模式并持久化。
  void set(ThemeMode mode) {
    state = mode;
    // 写入失败（如存储不可用）不应影响界面切换，故仅尽力而为。
    ref.read(sharedPreferencesProvider)?.setString(prefKey, mode.name);
  }

  static ThemeMode _decode(String? raw) {
    return ThemeMode.values.firstWhere(
      (m) => m.name == raw,
      orElse: () => ThemeMode.system,
    );
  }
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
