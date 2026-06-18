import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'app_dimens.dart';

/// 应用主题定义（明亮 / 暗黑）。
///
/// 基于 Material 3，叠加「柔和糖果色」设计语言：浅色背景、大圆角卡片、
/// 柔和阴影、奶黄选中态。具体色值由 [HydroColors] ThemeExtension 承载，
/// 组件取色时优先用扩展，避免散落硬编码。
class AppTheme {
  const AppTheme._();

  /// 用于派生 Material 默认组件配色的种子色（取自天蓝强调）。
  static const Color _seedColor = Color(0xFF5FB7D4);

  static ThemeData get light => _build(Brightness.light, HydroColors.light);

  static ThemeData get dark => _build(Brightness.dark, HydroColors.dark);

  static ThemeData _build(Brightness brightness, HydroColors c) {
    final base = brightness == Brightness.light
        ? ThemeData.light(useMaterial3: true)
        : ThemeData.dark(useMaterial3: true);

    final scheme = ColorScheme.fromSeed(
      seedColor: _seedColor,
      brightness: brightness,
    ).copyWith(
      surface: c.surface,
      onSurface: c.ink,
      surfaceContainerHighest: c.surfaceMuted,
      outline: c.inkMuted,
      outlineVariant: c.surfaceMuted,
    );

    final textTheme = base.textTheme.apply(
      bodyColor: c.ink,
      displayColor: c.ink,
      // 桌面端常见中文字体兜底，避免缺字方框。
      fontFamilyFallback: const [
        'PingFang SC',
        'Microsoft YaHei',
        'Noto Sans CJK SC',
        'Source Han Sans SC',
      ],
    );

    return base.copyWith(
      colorScheme: scheme,
      scaffoldBackgroundColor: c.background,
      canvasColor: c.background,
      textTheme: textTheme,
      iconTheme: IconThemeData(color: c.ink),
      extensions: <ThemeExtension<dynamic>>[c],
      dividerTheme: DividerThemeData(
        color: c.surfaceMuted,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: c.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(HydroRadius.card),
        ),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: WidgetStateProperty.resolveWith(
            (states) => states.contains(WidgetState.selected)
                ? c.cream
                : c.surfaceMuted,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? c.onAccent : c.ink,
          ),
          iconColor: WidgetStateProperty.resolveWith(
            (states) =>
                states.contains(WidgetState.selected) ? c.onAccent : c.ink,
          ),
          side: const WidgetStatePropertyAll(BorderSide(color: Colors.transparent)),
          shape: WidgetStatePropertyAll(
            RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(HydroRadius.medium),
            ),
          ),
        ),
      ),
    );
  }
}
