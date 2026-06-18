<#
.SYNOPSIS
  构建 Hydro Windows Release 并打包为 Inno Setup 安装程序。

.DESCRIPTION
  步骤：
    1. flutter build windows --release
    2. 将官方 aria2c.exe 复制到 Release\aria2\aria2c.exe（运行时同级定位）
    3. 调用 ISCC 编译 installers\windows\hydro.iss 生成安装包

.PARAMETER Aria2Path
  官方 aria2c.exe 的路径。请从 https://github.com/aria2/aria2/releases 下载
  Windows 版后传入。未提供则跳过捆绑（用户需自行放入 Release\aria2\）。

.PARAMETER Version
  安装包版本号（默认 0.1.0）。

.EXAMPLE
  ./scripts/package_windows.ps1 -Aria2Path C:\tools\aria2c.exe -Version 1.0.0
#>
param(
  [string]$Aria2Path = "",
  [string]$Version = "0.1.0"
)

$ErrorActionPreference = "Stop"
$repoRoot = Resolve-Path (Join-Path $PSScriptRoot "..")
Set-Location $repoRoot

Write-Host "==> flutter build windows --release"
flutter build windows --release

$releaseDir = Join-Path $repoRoot "build\windows\x64\runner\Release"
if (-not (Test-Path $releaseDir)) {
  throw "未找到 Release 产物目录：$releaseDir"
}

$aria2Dir = Join-Path $releaseDir "aria2"
New-Item -ItemType Directory -Force -Path $aria2Dir | Out-Null
if ($Aria2Path -ne "") {
  Write-Host "==> 捆绑 aria2c.exe: $Aria2Path"
  Copy-Item -Force $Aria2Path (Join-Path $aria2Dir "aria2c.exe")
} else {
  Write-Warning "未提供 -Aria2Path，跳过 aria2c 捆绑。请手动放入 $aria2Dir\aria2c.exe"
}

$iscc = Get-Command "ISCC.exe" -ErrorAction SilentlyContinue
if (-not $iscc) {
  throw "未找到 ISCC.exe，请安装 Inno Setup 6 并加入 PATH：https://jrsoftware.org/isdl.php"
}

Write-Host "==> ISCC 编译安装包 (version=$Version)"
& $iscc.Source "/DMyAppVersion=$Version" (Join-Path $repoRoot "installers\windows\hydro.iss")

Write-Host "==> 完成。安装包位于 installers\windows\Output\HydroSetup-$Version.exe"
