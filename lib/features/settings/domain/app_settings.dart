import 'package:flutter/material.dart';

/// 应用可持久化配置（阶段 5 写入本地存储）。
class AppSettings {
  const AppSettings({
    this.themeMode = ThemeMode.system,
    this.proxyEnabled = false,
    this.proxyUrl = '',
    this.downloadDir = '',
  });

  /// 主题模式。
  final ThemeMode themeMode;

  /// 是否启用代理。
  final bool proxyEnabled;

  /// 代理地址，形如 `http://127.0.0.1:7890`。
  final String proxyUrl;

  /// 默认下载目录。
  final String downloadDir;

  AppSettings copyWith({
    ThemeMode? themeMode,
    bool? proxyEnabled,
    String? proxyUrl,
    String? downloadDir,
  }) {
    return AppSettings(
      themeMode: themeMode ?? this.themeMode,
      proxyEnabled: proxyEnabled ?? this.proxyEnabled,
      proxyUrl: proxyUrl ?? this.proxyUrl,
      downloadDir: downloadDir ?? this.downloadDir,
    );
  }
}
