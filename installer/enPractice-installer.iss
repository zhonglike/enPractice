; enPractice 英文打字练习 - Windows 安装包脚本
; 用法: ISCC.exe enPractice-installer.iss

#define MyAppName "enPractice 英文打字练习"
#define MyAppVersion "1.2.1"
#define MyAppExeName "enpractice.exe"
#define MyAppPublisher "enPractice"

[Setup]
AppId={{A7E0B9C4-3E2A-4F9B-8D41-0E6C9A2B5F11}
AppName={#MyAppName}
AppVersion={#MyAppVersion}
AppPublisher={#MyAppPublisher}
DefaultDirName={autopf}\enPractice
DefaultGroupName=enPractice
UninstallDisplayIcon={app}\{#MyAppExeName}
OutputDir=..\dist
OutputBaseFilename=enPractice-setup-{#MyAppVersion}
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes
PrivilegesRequiredOverridesAllowed=dialog

[Languages]
Name: "chinesesimp"; MessagesFile: "Languages\ChineseSimplified.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "创建桌面快捷方式"; GroupDescription: "附加任务:"; Flags: unchecked

[Files]
Source: "..\build\windows\x64\runner\Release\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\enPractice"; Filename: "{app}\{#MyAppExeName}"
Name: "{autodesktop}\enPractice"; Filename: "{app}\{#MyAppExeName}"; Tasks: desktopicon

[Run]
Filename: "{app}\{#MyAppExeName}"; Description: "运行 enPractice"; Flags: nowait postinstall skipifsilent
