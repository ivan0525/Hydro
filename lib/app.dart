import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:window_manager/window_manager.dart';

import 'core/config/app_config.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/theme/theme_provider.dart';
import 'core/window/system_tray_service.dart';
import 'features/settings/application/tray_settings_provider.dart';

/// 应用根组件。
///
/// 使用 `MaterialApp.router` 接入 go_router，根据 [themeModeProvider]
/// 在亮 / 暗主题间切换；同时在桌面端接管窗口关闭与系统托盘行为。
class HydroApp extends ConsumerStatefulWidget {
  const HydroApp({super.key});

  @override
  ConsumerState<HydroApp> createState() => _HydroAppState();
}

class _HydroAppState extends ConsumerState<HydroApp>
    with WindowListener, TrayListener {
  final SystemTrayService _tray = SystemTrayService();

  @override
  void initState() {
    super.initState();
    if (SystemTrayService.isSupported) {
      windowManager.addListener(this);
      trayManager.addListener(this);
      // 拦截关闭按钮，交由 onWindowClose 决定隐藏到托盘还是退出。
      windowManager.setPreventClose(true);
      _tray.init();
    }
  }

  @override
  void dispose() {
    if (SystemTrayService.isSupported) {
      windowManager.removeListener(this);
      trayManager.removeListener(this);
    }
    super.dispose();
  }

  /// 关闭按钮：开启「最小化到托盘」时隐藏窗口，否则真正退出。
  @override
  void onWindowClose() {
    final minimizeToTray = ref.read(minimizeToTrayProvider);
    if (minimizeToTray) {
      windowManager.hide();
    } else {
      _exit();
    }
  }

  @override
  void onTrayIconMouseDown() {
    _showWindow();
  }

  @override
  void onTrayIconRightMouseDown() {
    trayManager.popUpContextMenu();
  }

  @override
  void onTrayMenuItemClick(MenuItem menuItem) {
    switch (menuItem.key) {
      case SystemTrayService.menuKeyShow:
        _showWindow();
        break;
      case SystemTrayService.menuKeyExit:
        _exit();
        break;
    }
  }

  Future<void> _showWindow() async {
    await windowManager.show();
    await windowManager.focus();
  }

  Future<void> _exit() async {
    await _tray.destroy();
    await windowManager.destroy();
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    return MaterialApp.router(
      title: AppConfig.appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode,
      routerConfig: appRouter,
    );
  }
}
