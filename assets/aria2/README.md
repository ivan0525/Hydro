# aria2 sidecar 二进制

此目录用于存放随应用打包分发的 `aria2c` 下载内核（阶段 4 引入）。

预期布局：

- Windows: `aria2c.exe`
- macOS:   `aria2c`（注意可执行权限与签名/公证）

来源：https://github.com/aria2/aria2/releases

> 二进制体积较大，且各平台不同，正式集成时再加入版本管理与 `pubspec.yaml`
> 的 `assets:` 声明。当前为占位说明文件。
