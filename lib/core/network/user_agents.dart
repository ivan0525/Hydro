import 'dart:math';

/// 桌面浏览器 User-Agent 池。
///
/// 资源站常依据 UA 做简单反爬；轮换主流桌面 UA 可降低被拦截概率。
/// 池内均为常见 Windows / macOS Chrome / Safari UA，避免使用过于罕见的值。
class UserAgents {
  const UserAgents._();

  static final Random _random = Random();

  /// 候选 UA 列表（主流桌面浏览器）。
  static const List<String> pool = [
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36',
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/125.0.0.0 Safari/537.36',
    'Mozilla/5.0 (Macintosh; Intel Mac OS X 10_15_7) AppleWebKit/605.1.15 '
        '(KHTML, like Gecko) Version/17.4 Safari/605.1.15',
    'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
        '(KHTML, like Gecko) Chrome/124.0.0.0 Safari/537.36 Edg/124.0.0.0',
  ];

  /// 默认 UA（池首项，稳定可预测）。
  static const String defaultUserAgent =
      'Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 '
      '(KHTML, like Gecko) Chrome/126.0.0.0 Safari/537.36';

  /// 随机取一个 UA。
  static String random() => pool[_random.nextInt(pool.length)];
}
