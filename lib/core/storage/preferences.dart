import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// 全局 [SharedPreferences] 实例 Provider。
///
/// 在 `main()` 中通过 `overrideWithValue` 注入已初始化的实例；未注入时为
/// `null`（如纯单元测试场景），上层据此回退到内存默认值，保证可测试性。
final sharedPreferencesProvider = Provider<SharedPreferences?>((ref) => null);
