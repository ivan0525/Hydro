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

前置：Flutter（macOS desktop 已启用）、Xcode 命令行工具、`dylibbundler`
（`brew install dylibbundler`）。分发还需 Apple 开发者证书用于签名与公证。

一键脚本：

```bash
ARIA2_PATH="$(brew --prefix aria2)/bin/aria2c" \
SIGN_IDENTITY="Developer ID Application: Your Name (TEAMID)" \
VERSION=1.0.0 \
./scripts/package_macos.sh
```

脚本依次执行：`flutter build macos --release` → 把 aria2c 复制进
`Hydro.app/Contents/MacOS/aria2/` → **`dylibbundler` 把 aria2c 依赖的非系统
`.dylib` 打包进 `aria2/libs/` 并改写加载路径**（自包含，不依赖目标机的
Homebrew）→ codesign（提供 `SIGN_IDENTITY` 时正式签名，否则 **ad-hoc** 签名）
→ `hdiutil` 生成 `build/Hydro-<version>.dmg`。

> Homebrew 版 aria2c 动态依赖 `libssh2`/`libgcrypt`/`gnutls` 等只存在于
> `/opt/homebrew` 的库；不打包这些依赖，aria2c 在没装 Homebrew 的机器上一启动
> 就会因找不到 dylib 而 abort（下载引擎卡在「正在启动」）。dylibbundler 改写过
> 二进制后会使原签名失效，因此**必须重新签名**（Apple Silicon 上未签名会被 kill），
> 脚本无证书时会自动 ad-hoc 签名。

### 为什么不开启 App Sandbox

Hydro 走**直接分发（dmg）**，不上架 Mac App Store，因此 `macos/Runner/*.entitlements`
**不开启 App Sandbox**。原因：沙箱会禁止应用启动捆绑的 `aria2c` 子进程（下载引擎
无法启动），并把网络/文件访问限制在容器内（搜索抓取拿不到数据）。

entitlements 仅保留 Hardened Runtime 所需：

- `cs.allow-jit`
- `cs.disable-library-validation`：允许加载随包的 `libisar` 原生库（非本团队签名）

> App Sandbox 仅在上架 Mac App Store 时才需要；直接分发用 Developer ID + Hardened
> Runtime + 公证即可。

### 签名与公证（notarization）

提供 `SIGN_IDENTITY` 时，脚本会以 Hardened Runtime（`--options runtime`）签名 sidecar
与 .app。分发前公证：

```bash
xcrun notarytool submit build/Hydro-1.0.0.dmg \
  --apple-id "you@example.com" --team-id "TEAMID" --password "<app-专用密码>" --wait
xcrun stapler staple build/Hydro-1.0.0.dmg
```

### 未签名/未公证的测试包（如 CI 产物）

CI 默认产出**未签名**的 dmg。下载后系统会给 .app 及内部的 `aria2c` 打隔离标记，
导致无法启动子进程。本机测试可手动去除隔离（拖入 `/Applications` 后属主为 root，
需 `sudo`，否则内部的 `aria2c` 会报 Permission denied）：

```bash
sudo xattr -dr com.apple.quarantine /Applications/hydro.app
```

正式对外分发请务必签名 + 公证，不要让用户手动去隔离。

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
