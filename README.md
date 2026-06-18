# Hydro

桌面端 BT 磁力链接下载与资源搜索器（Windows / macOS），基于 **Flutter Desktop**。

## 技术栈

| 关注点 | 选型 |
|---|---|
| UI / 框架 | Flutter Desktop (Material 3) |
| 状态管理 | Riverpod (`flutter_riverpod`) |
| 路由 | `go_router`（`StatefulShellRoute` 实现左侧导航骨架）|
| 网络 | `dio`（代理 / UA 伪装 / 拦截器）|
| HTML 解析 | `html` |
| 本地存储 | `isar_community`（Isar 社区维护分支，兼容当前 Dart 工具链）|
| 桌面适配 | `window_manager` / `tray_manager` / `local_notifier` |
| 下载内核 | **aria2 sidecar + JSON-RPC**（捆绑 `aria2c` 子进程，经 WebSocket RPC 控制）|

> 下载引擎选型说明：经评估纯 Dart 库协议完整度不足，Rust FFI 维护成本较高；
> aria2 为产品级内核（磁力 / 断点续传 / 选文件 / 限速开箱即用），且崩溃隔离、
> 跨端打包简单，故作为首选。代码层通过 `DownloadEngine` 抽象，未来可无痛替换。

## 目录结构

```
lib/
├─ main.dart                 # 入口：窗口初始化 + runApp
├─ app.dart                  # 根组件：MaterialApp.router + 主题
├─ core/                     # 跨模块基础设施
│  ├─ config/                # 全局常量（窗口尺寸、aria2 端口等）
│  ├─ network/               # Dio 客户端（代理 / UA）
│  ├─ storage/               # 本地存储抽象（阶段 5 实现）
│  ├─ theme/                 # 明暗主题 + 主题状态
│  ├─ router/                # go_router 路由
│  ├─ notifications/         # 系统通知封装
│  ├─ errors/                # 统一异常体系
│  └─ utils/                 # 体积 / 速度 / 时长格式化
├─ features/                 # 按功能切分（data / domain / presentation）
│  ├─ search/                # 资源搜索（多站抓取器抽象）
│  ├─ detail/                # 资源详情
│  ├─ download/              # 下载管理（DownloadEngine + aria2 实现）
│  ├─ library/               # 收藏 / 历史
│  └─ settings/              # 代理 / 主题 / 下载目录
└─ shared/                   # 通用组件
   ├─ layout/                # HomeShell（导航 + 内容区）
   └─ widgets/               # 空态 / 骨架屏等
```

## 开发进度（分阶段）

- [x] **阶段 1**：技术选型 + 项目脚手架与目录骨架
- [ ] 阶段 2：UI 骨架与桌面适配（窗口限制、暗色、骨架屏）
- [ ] 阶段 3：资源搜索与 HTML 解析（代理、分页、聚合）
- [ ] 阶段 4：aria2 下载引擎集成（进程管理 + JSON-RPC）
- [ ] 阶段 5：Isar 本地存储与任务恢复
- [ ] 阶段 6：双端打磨与打包（dmg / exe）

## 本地运行

```bash
flutter pub get
flutter run -d windows   # 或 -d macos
```
