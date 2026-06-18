import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// 全局主题模式状态。
///
/// 默认跟随系统；用户可在设置页切换。阶段 5 接入本地存储后，
/// 这里将从持久化配置中读取初始值并在变更时写回。
class ThemeModeNotifier extends Notifier<ThemeMode> {
  @override
  ThemeMode build() => ThemeMode.system;

  /// 在亮/暗之间切换（用于顶栏快捷按钮）。
  void toggle() {
    state = state == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
  }

  /// 显式设置主题模式。
  void set(ThemeMode mode) => state = mode;
}

final themeModeProvider = NotifierProvider<ThemeModeNotifier, ThemeMode>(
  ThemeModeNotifier.new,
);
