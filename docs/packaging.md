# Hydro 打包指南（Windows / macOS）

本文档说明如何把 Hydro 打包为可分发安装包，并正确捆绑 aria2 下载内核。

## aria2 二进制捆绑约定

运行时按「**可执行文件同级 `aria2/` 子目录**」定位 aria2c，找不到再回退系统 PATH
（见 `lib/features/download/data/aria2/aria2_process_manager.dart`）：

| 平台 | 期望路径 |
|---|---|
| Windows | `<安装目录>\aria2\aria2c.exe` |
| macOS | `Hydro.app/Contents/MacOS/aria2/aria2c` |
| Linux | `<bundle>/aria2/aria2c` |

仓库**不附带**第三方二进制（供应链/体积考虑）。请从 aria2 官方发布页获取：
<https://github.com/aria2/aria2/releases>（macOS 也可 `brew install aria2`）。
打包脚本会把你提供的二进制复制到上述位置。

---

## Windows（Inno Setup）

前置：Flutter（Windows desktop 已启用）、Visual Studio 生成工具、
[Inno Setup 6](https://jrsoftware.org/isdl.php)（`ISCC.exe` 加入 PATH）。

一键脚本：

```powershell
./scripts/package_windows.ps1 -Aria2Path C:\path\to\aria2c.exe -Version 1.0.0
```

脚本依次执行：`flutter build windows --release` → 复制 `aria2c.exe` 到
`build\windows\x64\runner\Release\aria2\` → 用 `installers\windows\hydro.iss`
编译安装包，输出到 `installers\windows\Output\HydroSetup-<version>.exe`。

手动方式：

```powershell
flutter build windows --release
# 将 aria2c.exe 放到 build\windows\x64\runner\Release\aria2\aria2c.exe
ISCC /DMyAppVersion=1.0.0 installers\windows\hydro.iss
```

---

## macOS（dmg）

前置：Flutter（macOS desktop 已启用）、Xcode 命令行工具。分发还需 Apple
开发者证书用于签名与公证。

一键脚本：

```bash
ARIA2_PATH="$(brew --prefix aria2)/bin/aria2c" \
SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
VERSION=1.0.0 \
./scripts/package_macos.sh
```

脚本依次执行：`flutter build macos --release` → 把 aria2c 复制进
`Hydro.app/Contents/MacOS/aria2/` → （提供 `SIGN_IDENTITY` 时）codesign 主程序
与 sidecar → `hdiutil` 生成 `build/Hydro-<version>.dmg`。

### App Sandbox 与 sidecar 签名

`macos/Runner/*.entitlements` 已开启 App Sandbox 并声明：

- `network.client`：搜索抓取与下载的出站连接
- `network.server`：aria2 本地回环 JSON-RPC 监听
- `files.user-selected.read-write`：用户选择的下载目录
- `files.downloads.read-write`：默认下载目录写入

在 App Sandbox 下，捆绑的 `aria2c` 必须与主程序使用**同一证书签名**，否则无法
作为子进程启动。脚本在提供 `SIGN_IDENTITY` 时会先单独签名 `aria2c` 再签名 .app。

### 公证（notarization）

签名后分发前需公证：

```bash
xcrun notarytool submit build/Hydro-1.0.0.dmg \
  --apple-id "you@example.com" --team-id "TEAMID" --password "<app-专用密码>" --wait
xcrun stapler staple build/Hydro-1.0.0.dmg
```

---

## GitHub Actions 自动打包

`.github/workflows/release.yml` 在推送 `v*` 标签时，于 Windows 与 macOS runner 上
分别构建安装包/ dmg（从 aria2 官方渠道获取 aria2c 捆绑），随后创建一个 **GitHub
Release** 并把安装包与 dmg 作为附件上传、自动生成发布说明。手动触发
（workflow_dispatch）则只上传临时构建产物、不创建 Release。

发布首个版本：

```bash
git tag v0.1.0
git push origin v0.1.0
```

CI 默认**不签名** macOS 产物；如需签名+公证，请在仓库 Secrets 中配置证书并扩展
工作流。
