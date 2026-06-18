# aria2 sidecar 二进制

此目录用于存放随应用打包分发的 `aria2c` 下载内核。

## 运行时定位顺序

`Aria2ProcessManager` 按以下顺序解析可执行文件：

1. **随包附带**：可执行文件同级目录下的 `aria2/aria2c`（Windows 为 `aria2/aria2c.exe`）。
   正式打包（阶段 6）时把对应平台的二进制放到应用包内此位置。
2. **系统 PATH**：回退到系统已安装的 `aria2c`（开发 / 测试环境常用，
   如 `apt install aria2`、`brew install aria2`）。

## 预期布局（打包后）

- Windows: `aria2c.exe`
- macOS:   `aria2c`（注意可执行权限与签名/公证）

来源：https://github.com/aria2/aria2/releases

> 二进制体积较大且各平台不同，仓库内不纳入版本管理；由打包脚本在构建时注入。

## 打包集成（阶段 6）

打包脚本会把官方 aria2c 复制到「可执行文件同级 `aria2/`」位置：

- Windows：`scripts/package_windows.ps1 -Aria2Path <aria2c.exe 路径>`
- macOS：`ARIA2_PATH=<aria2c 路径> ./scripts/package_macos.sh`
- CI：`.github/workflows/release.yml` 从官方渠道自动获取并捆绑

详见 [docs/packaging.md](../../docs/packaging.md)。
