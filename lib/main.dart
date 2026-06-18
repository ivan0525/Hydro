import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:window_manager/window_manager.dart';

import 'app.dart';
import 'core/config/app_config.dart';
import 'core/storage/preferences.dart';

/// 应用入口。
///
/// 在 `runApp` 之前完成桌面端窗口的初始化（最小尺寸、标题、居中显示），
/// 保证 Windows / macOS 上窗口行为一致。
Future<void> main() async {
  // 确保在调用任何平台通道（window_manager 等）前 Flutter 引擎已绑定。
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化桌面窗口管理器，设置最小尺寸，避免布局在过小窗口下错乱。
  await windowManager.ensureInitialized();
  const windowOptions = WindowOptions(
    size: AppConfig.defaultWindowSize,
    minimumSize: AppConfig.minWindowSize,
    center: true,
    title: AppConfig.appName,
    titleBarStyle: TitleBarStyle.normal,
  );
  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  // 加载本地配置（如主题模式），注入到 Riverpod 供同步读取。
  final prefs = await SharedPreferences.getInstance();

  // ProviderScope 是 Riverpod 的根容器，承载全局状态。
  runApp(
    ProviderScope(
      overrides: [sharedPreferencesProvider.overrideWithValue(prefs)],
      child: const HydroApp(),
    ),
  );
}
