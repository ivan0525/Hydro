import 'package:flutter/widgets.dart';

/// 全局静态配置常量。
///
/// 仅存放编译期常量；运行期可变配置（代理、下载目录、主题等）由
/// `settings` 功能模块与本地存储负责。
class AppConfig {
  const AppConfig._();

  /// 应用名称（用于窗口标题、系统通知等）。
  static const String appName = 'Hydro';

  /// 默认窗口尺寸。
  static const Size defaultWindowSize = Size(1280, 800);

  /// 最小窗口尺寸，防止响应式布局在过窄时崩坏。
  static const Size minWindowSize = Size(960, 600);
}
