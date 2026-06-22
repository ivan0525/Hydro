# Hydro

跨平台桌面端 BT / 磁力下载与资源搜索器，基于 **Flutter Desktop**，支持 Windows 与 macOS。

## 功能特性

- **资源搜索**：关键词聚合搜索、无限滚动分页，详情页展示封面 / 体积 / 简介（支持 Markdown），一键复制磁力链接。
- **磁力下载**：详情页「发送到下载」或手动添加磁力，基于 aria2 内核提供实时进度 / 速度 / 剩余时间，支持暂停 / 恢复 / 删除与自定义下载目录。
- **资料库**：收藏夹、搜索历史、下载历史，可再次下载或清空。
- **桌面体验**：明 / 暗主题切换并持久化、HTTP/HTTPS/SOCKS5 代理设置、下载完成系统通知、关闭窗口最小化到系统托盘。

## 技术栈

| 关注点 | 选型 |
|---|---|
| UI / 框架 | Flutter Desktop（Material 3）|
| 状态管理 | Riverpod（`flutter_riverpod`）|
| 路由 | `go_router`（`StatefulShellRoute` 左侧导航骨架）|
| 网络 | `dio`（代理 / UA / 拦截器）|
| HTML 解析 | `html` |
| 本地存储 | `isar_community` |
| 桌面适配 | `window_manager` / `tray_manager` / `local_notifier` |
| 下载内核 | aria2 sidecar，经 WebSocket JSON-RPC 控制 |

下载内核以子进程方式捆绑 `aria2c`，代码层通过 `DownloadEngine` 抽象，便于后续替换。

## 目录结构

```
lib/
├─ main.dart                 # 入口：窗口初始化 + runApp
├─ app.dart                  # 根组件：MaterialApp.router + 主题
├─ core/                     # 跨模块基础设施
│  ├─ config/                # 全局常量（窗口尺寸、aria2 端口等）
│  ├─ network/               # Dio 客户端（代理 / UA）
│  ├─ storage/               # 本地存储（Isar）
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

## 本地运行

```bash
flutter pub get
flutter run -d windows   # 或 -d macos / -d linux
```

开发环境若未捆绑 `aria2c`，下载引擎会回退到系统 PATH 中的 `aria2c`
（如 `brew install aria2`、`apt install aria2`，或在 Windows 下将 `aria2c.exe` 加入 PATH）。

## 系统托盘 / 关闭行为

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

推送 `v*` 标签会触发 [`.github/workflows/release.yml`](.github/workflows/release.yml) 在
Windows / macOS runner 上自动打包并发布 Release。完整说明（含签名、公证、aria2 捆绑约定）见
[docs/packaging.md](docs/packaging.md)。
