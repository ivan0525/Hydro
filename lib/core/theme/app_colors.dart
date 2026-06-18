import 'package:flutter/material.dart';

/// 设计基色板（柔和糖果色 / soft pastel）。
///
/// 这里仅存放「原始色值常量」；运行期请通过 [HydroColors] 这个 ThemeExtension
/// 取色，从而自动适配明 / 暗两套主题，避免在各处硬编码常量。
class HydroPalette {
  const HydroPalette._();

  // —— 低饱和马卡龙强调色（明暗共用）——
  /// 天蓝：主进度 / 信息强调。
  static const Color sky = Color(0xFFAFDDEC);

  /// 薄荷绿：次要强调 / 进度。
  static const Color mint = Color(0xFFCDE6B4);

  /// 奶黄：主行动按钮与选中态。
  static const Color cream = Color(0xFFF6E98C);

  /// 珊瑚橙：完成 / 警示强调。
  static const Color coral = Color(0xFFF2A98C);

  // —— 明亮主题中性色 ——
  static const Color lightBackground = Color(0xFFF6F7F9);
  static const Color lightSurface = Color(0xFFFFFFFF);
  static const Color lightSurfaceMuted = Color(0xFFEDEFF2);
  static const Color lightInk = Color(0xFF1F2733);
  static const Color lightInkMuted = Color(0xFF8A93A2);

  // —— 暗黑主题中性色 ——
  static const Color darkBackground = Color(0xFF14171C);
  static const Color darkSurface = Color(0xFF1E232B);
  static const Color darkSurfaceMuted = Color(0xFF2A313C);
  static const Color darkInk = Color(0xFFEAEDF1);
  static const Color darkInkMuted = Color(0xFF96A0AE);

  /// 落在 cream / mint / coral 等浅色强调上的文字色，
  /// 始终用深墨色以保证可读对比度（明暗主题一致）。
  static const Color onAccentInk = Color(0xFF1F2733);
}

/// 语义化颜色扩展。
///
/// 组件统一通过 `Theme.of(context).extension<HydroColors>()!` 取色，
/// 由 [light] / [dark] 两个实例分别承载明 / 暗主题的具体色值。
@immutable
class HydroColors extends ThemeExtension<HydroColors> {
  const HydroColors({
    required this.background,
    required this.surface,
    required this.surfaceMuted,
    required this.ink,
    required this.inkMuted,
    required this.sky,
    required this.mint,
    required this.cream,
    required this.coral,
    required this.onAccent,
    required this.shadow,
  });

  /// 窗口 / 页面背景。
  final Color background;

  /// 卡片 / 凸起面。
  final Color surface;

  /// 次级面（输入框、未选中 chip、骨架底色）。
  final Color surfaceMuted;

  /// 主文字色。
  final Color ink;

  /// 次级文字色（标签、说明）。
  final Color inkMuted;

  final Color sky;
  final Color mint;
  final Color cream;
  final Color coral;

  /// 浅色强调上的文字 / 图标色。
  final Color onAccent;

  /// 卡片柔和阴影色。
  final Color shadow;

  /// 明亮主题色值。
  static const HydroColors light = HydroColors(
    background: HydroPalette.lightBackground,
    surface: HydroPalette.lightSurface,
    surfaceMuted: HydroPalette.lightSurfaceMuted,
    ink: HydroPalette.lightInk,
    inkMuted: HydroPalette.lightInkMuted,
    sky: HydroPalette.sky,
    mint: HydroPalette.mint,
    cream: HydroPalette.cream,
    coral: HydroPalette.coral,
    onAccent: HydroPalette.onAccentInk,
    shadow: Color(0x14000000),
  );

  /// 暗黑主题色值。
  static const HydroColors dark = HydroColors(
    background: HydroPalette.darkBackground,
    surface: HydroPalette.darkSurface,
    surfaceMuted: HydroPalette.darkSurfaceMuted,
    ink: HydroPalette.darkInk,
    inkMuted: HydroPalette.darkInkMuted,
    sky: HydroPalette.sky,
    mint: HydroPalette.mint,
    cream: HydroPalette.cream,
    coral: HydroPalette.coral,
    onAccent: HydroPalette.onAccentInk,
    shadow: Color(0x4D000000),
  );

  @override
  HydroColors copyWith({
    Color? background,
    Color? surface,
    Color? surfaceMuted,
    Color? ink,
    Color? inkMuted,
    Color? sky,
    Color? mint,
    Color? cream,
    Color? coral,
    Color? onAccent,
    Color? shadow,
  }) {
    return HydroColors(
      background: background ?? this.background,
      surface: surface ?? this.surface,
      surfaceMuted: surfaceMuted ?? this.surfaceMuted,
      ink: ink ?? this.ink,
      inkMuted: inkMuted ?? this.inkMuted,
      sky: sky ?? this.sky,
      mint: mint ?? this.mint,
      cream: cream ?? this.cream,
      coral: coral ?? this.coral,
      onAccent: onAccent ?? this.onAccent,
      shadow: shadow ?? this.shadow,
    );
  }

  @override
  HydroColors lerp(ThemeExtension<HydroColors>? other, double t) {
    if (other is! HydroColors) return this;
    return HydroColors(
      background: Color.lerp(background, other.background, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surfaceMuted: Color.lerp(surfaceMuted, other.surfaceMuted, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      inkMuted: Color.lerp(inkMuted, other.inkMuted, t)!,
      sky: Color.lerp(sky, other.sky, t)!,
      mint: Color.lerp(mint, other.mint, t)!,
      cream: Color.lerp(cream, other.cream, t)!,
      coral: Color.lerp(coral, other.coral, t)!,
      onAccent: Color.lerp(onAccent, other.onAccent, t)!,
      shadow: Color.lerp(shadow, other.shadow, t)!,
    );
  }
}

/// 便捷取色扩展：`context.hydro` 直接拿到当前主题的 [HydroColors]。
extension HydroColorsX on BuildContext {
  HydroColors get hydro => Theme.of(this).extension<HydroColors>()!;
}
