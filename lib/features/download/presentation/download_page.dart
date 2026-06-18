import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../shared/widgets/empty_state.dart';

/// 下载管理页（阶段 4 展示任务列表：进度、速度、ETA、暂停/恢复/删除）。
class DownloadPage extends ConsumerWidget {
  const DownloadPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: const Text('下载管理')),
      body: const EmptyState(
        icon: Icons.download_done,
        title: '暂无下载任务',
        description: '下载引擎（aria2）将在阶段 4 集成',
      ),
    );
  }
}
