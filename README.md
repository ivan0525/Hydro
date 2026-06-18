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

## 功能总览（分阶段）

- [x] **阶段 1**：技术选型 + 项目脚手架与目录骨架
- [x] **阶段 2**：UI 骨架与桌面适配（最小窗口尺寸、明/暗主题持久化、软风格组件与骨架屏）
- [x] **阶段 3**：资源搜索与解析（支持代理/UA/Cookie 的 Dio 核心、可插拔抓取器、聚合 + 无限滚动分页、详情页复制磁力）
- [x] **阶段 4**：aria2 下载引擎集成（sidecar 进程生命周期 + WebSocket JSON-RPC，真实进度/速度/ETA，暂停/恢复/删除，自定义下载目录）
- [x] **阶段 5**：本地存储与持久化（Isar 三集合：搜索历史/收藏/下载历史；aria2 `--save-session` 重启续传 + Isar 兜底重建；下载完成系统通知）
- [x] **阶段 6**：双端打磨与打包（macOS App Sandbox 权限、Windows 系统托盘 + 关闭最小化到托盘、Inno Setup/dmg 打包脚本 + GitHub Actions release）

### 主要功能

- **资源搜索**：关键词聚合搜索、无限滚动、详情页（封面/体积/磁力，一键复制）
- **磁力下载**：详情页「发送到下载」或手动添加磁力；实时进度/速度/ETA、暂停/恢复/删除、自定义下载目录
- **资料库**：收藏夹、搜索历史、下载历史（再次下载 / 清空）
- **桌面体验**：明/暗主题切换并持久化、代理设置（HTTP/HTTPS/SOCKS5）、下载完成系统通知、关闭最小化到系统托盘

## 本地运行

```bash
flutter pub get
flutter run -d windows   # 或 -d macos / -d linux
```

开发 / 测试环境若未捆绑 `aria2c`，下载引擎会回退到系统 PATH 的 `aria2c`
（如 `brew install aria2`、`apt install aria2`、Windows 下将 `aria2c.exe` 加入 PATH）。

### 系统托盘 / 关闭行为

默认「关闭窗口时最小化到系统托盘」，应用在后台继续下载；右键托盘图标可「显示 Hydro」
或「退出」。可在 **设置 → 窗口 → 关闭时最小化到托盘** 关闭该行为（改为点关闭即退出）。

## 打包分发

按平台运行打包脚本（会把官方 `aria2c` 捆绑到「可执行文件同级 `aria2/`」）：

```bash
# Windows（需 Inno Setup 6）
./scripts/package_windows.ps1 -Aria2Path C:\path\to\aria2c.exe -Version 1.0.0

# macOS（需 Xcode 命令行工具；分发需签名 + 公证）
ARIA2_PATH="$(brew --prefix aria2)/bin/aria2c" VERSION=1.0.0 ./scripts/package_macos.sh
```

推送 `v*` 标签会触发 `.github/workflows/release.yml` 在 Windows/macOS runner 上自动
打包并上传产物。完整说明（含签名、公证、aria2 捆绑约定）见 [docs/packaging.md](docs/packaging.md)。
