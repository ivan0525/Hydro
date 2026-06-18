/// 设计度量 token：圆角、间距、控件尺寸。
///
/// 集中管理以保证「柔和糖果色」风格在各页面/组件间一致。
class HydroRadius {
  const HydroRadius._();

  /// 卡片大圆角。
  static const double card = 24;

  /// 中等圆角（输入框、分段按钮、列表项）。
  static const double medium = 16;

  /// 胶囊（按钮、导航选中态）。
  static const double pill = 999;
}

/// 间距阶梯（4 的倍数）。
class HydroSpacing {
  const HydroSpacing._();

  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}
