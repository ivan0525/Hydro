/// 通用格式化工具：体积、速度、时长。
///
/// 下载列表会高频调用这些方法（每秒刷新），保持纯函数、无副作用。
class Formatters {
  const Formatters._();

  static const List<String> _units = ['B', 'KB', 'MB', 'GB', 'TB', 'PB'];

  /// 将字节数格式化为人类可读体积，例如 `1536` -> `1.50 KB`。
  static String bytes(num bytes, {int fractionDigits = 2}) {
    if (bytes <= 0) return '0 B';
    var value = bytes.toDouble();
    var unitIndex = 0;
    while (value >= 1024 && unitIndex < _units.length - 1) {
      value /= 1024;
      unitIndex++;
    }
    final digits = unitIndex == 0 ? 0 : fractionDigits;
    return '${value.toStringAsFixed(digits)} ${_units[unitIndex]}';
  }

  /// 将每秒字节数格式化为速度，例如 `/s` 后缀。
  static String speed(num bytesPerSecond) => '${bytes(bytesPerSecond)}/s';

  /// 将剩余秒数格式化为 `mm:ss` / `hh:mm:ss`。负数返回占位符。
  static String duration(int seconds) {
    if (seconds < 0) return '--:--';
    final d = Duration(seconds: seconds);
    final h = d.inHours;
    final m = d.inMinutes % 60;
    final s = d.inSeconds % 60;
    String two(int n) => n.toString().padLeft(2, '0');
    return h > 0 ? '${two(h)}:${two(m)}:${two(s)}' : '${two(m)}:${two(s)}';
  }
}
