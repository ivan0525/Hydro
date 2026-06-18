import 'package:flutter/material.dart';

/// 应用主题定义（明亮 / 暗黑）。
///
/// 基于 Material 3，使用统一的种子色生成配色方案，保证两套主题观感一致。
class AppTheme {
  const AppTheme._();

  /// 主题种子色。
  static const Color _seedColor = Color(0xFF2563EB);

  static ThemeData get light => _build(Brightness.light);

  static ThemeData get dark => _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    final colorScheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colorScheme.surface,
      visualDensity: VisualDensity.standard,
    );
  }
}
