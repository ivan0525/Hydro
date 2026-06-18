; Hydro Windows 安装包脚本（Inno Setup 6+）
;
; 用法：
;   1. flutter build windows --release
;   2. 将官方 aria2c.exe 放到 build\windows\x64\runner\Release\aria2\aria2c.exe
;      （运行时按「可执行文件同级 aria2\aria2c.exe」定位，见 aria2_process_manager.dart）
;   3. 用 Inno Setup 编译本脚本：
;        ISCC installers\windows\hydro.iss
;      或携带版本号： ISCC /DMyAppVersion=1.0.0 installers\windows\hydro.iss
;
; 输出：installers\windows\Output\HydroSetup-<version>.exe

#ifndef MyAppVersion
  #define MyAppVersion "0.1.0"
#endif

#define MyAppName "Hydro"
#define MyAppPublisher "Hydro"
#define MyAppExeName "hydro.exe"
; 相对本 .iss 文件的 Flutter release 产物目录
#define BuildDir "..\..\build\windows\x64\runner\Release"

[Setup]
AppId={{B9A0F0B2-7C3E-4D1A-9E2B-7A1C5D2E9F10}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\{#MyAppName}
DefaultGroupName={#MyAppName}
UninstallDisplayIcon={app}\{#MyAppExeName}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
OutputDir=Output
OutputBaseFilename=HydroSetup-{#MyAppVersion}
; 仅 64 位
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible

[Languages]
Name: "chinesesimplified"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "创建桌面快捷方式"; GroupDescription: "附加图标:"; Flags: unchecked

[Files]
; 打包整个 Release 目录（含 flutter_assets、引擎 dll、以及随包的 aria2\ 子目录）
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: recursesubdirs createallsubdirs ignoreversion

[Icons]
Name: "{group}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"
Name: "{group}\卸载 {#MyAppName}"; Filename: "{uninstallexe}"
Name: "{autodesktop}\{#MyAppName}"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "立即启动 {#MyAppName}"; Flags: nowait postinstall skipifsilent
