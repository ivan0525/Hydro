import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:tray_manager/tray_manager.dart';

/// 系统托盘封装：负责托盘图标、提示与右键菜单的初始化与销毁。
///
/// 主要面向 Windows「关闭即最小化到托盘」场景；macOS / Linux 同样可用。
/// 点击事件与菜单回调由上层（窗口监听器）通过 [TrayListener] 处理。
class SystemTrayService {
  /// 右键菜单项 key：显示/恢复主窗口。
  static const String menuKeyShow = 'tray_show_window';

  /// 右键菜单项 key：退出应用。
  static const String menuKeyExit = 'tray_exit_app';

  /// 仅桌面平台支持系统托盘。
  static bool get isSupported =>
      !kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux);

  /// 初始化托盘图标、提示文案与右键菜单。非桌面平台直接跳过。
  Future<void> init() async {
    if (!isSupported) return;
    await trayManager.setIcon(_iconPath);
    // macOS 菜单栏图标不显示 tooltip。
    if (!Platform.isMacOS) {
      await trayManager.setToolTip('Hydro');
    }
    await trayManager.setContextMenu(_buildMenu());
  }

  Menu _buildMenu() {
    return Menu(
      items: [
        MenuItem(key: menuKeyShow, label: '显示 Hydro'),
        MenuItem.separator(),
        MenuItem(key: menuKeyExit, label: '退出'),
      ],
    );
  }

  // Windows 托盘需 .ico；其余平台使用 png。
  String get _iconPath => Platform.isWindows
      ? 'assets/tray/tray_icon.ico'
      : 'assets/tray/tray_icon.png';

  /// 移除托盘图标。
  Future<void> destroy() async {
    if (!isSupported) return;
    await trayManager.destroy();
  }
}
