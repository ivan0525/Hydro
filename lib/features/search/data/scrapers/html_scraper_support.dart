import 'package:html/dom.dart';
import 'package:html/parser.dart' as html_parser;

import '../../../../core/errors/app_exception.dart';

/// 基于 CSS 选择器的 HTML 解析辅助。
///
/// 为后续接入「需要 HTML 抓取」的站点（每站一个 [SiteScraper] 实现）提供
/// 通用、容错的字段提取工具：字段缺失返回空 / null 而非抛异常，避免站点
/// 局部改版导致整页解析失败。仅在整段 HTML 无法解析时抛 [ParseException]。
class HtmlScraperSupport {
  const HtmlScraperSupport._();

  /// 解析 HTML 文档，失败抛 [ParseException]。
  static Document parse(String html) {
    try {
      return html_parser.parse(html);
    } catch (e) {
      throw ParseException('HTML 解析失败', cause: e);
    }
  }

  /// 取选择器命中的首个元素的文本（去首尾空白）；未命中返回空串。
  static String text(Element root, String selector) {
    return root.querySelector(selector)?.text.trim() ?? '';
  }

  /// 取首个命中元素的属性值；未命中或无该属性返回 null。
  static String? attr(Element root, String selector, String name) {
    return root.querySelector(selector)?.attributes[name];
  }

  /// 将站点相对链接补全为绝对 URL；解析失败返回原值。
  static String absoluteUrl(String base, String href) {
    if (href.isEmpty) return href;
    try {
      return Uri.parse(base).resolve(href).toString();
    } catch (_) {
      return href;
    }
  }
}
