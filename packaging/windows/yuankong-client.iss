; Modified by Yuankong fork (2027-01-01): Windows client installer.
#define AppName "远控"
#define AppVersion "1.5.5"
#define AppExe "远控.exe"
#define SourceDir "..\..\flutter\build\windows\x64\runner\Release"

[Setup]
AppId={{B6A5A4C4-3D8F-4E7A-9B0C-2E6D8A1F5C73}
AppName={#AppName}
AppVersion={#AppVersion}
AppVerName={#AppName} {#AppVersion}
AppPublisher=远控
AppPublisherURL=https://github.com/xx777an/yuankong-rustdesk
AppSupportURL=https://github.com/xx777an/yuankong-rustdesk
AppUpdatesURL=https://github.com/xx777an/yuankong-rustdesk
DefaultDirName={autopf}\远控
DefaultGroupName=远控
DisableProgramGroupPage=no
PrivilegesRequired=admin
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
OutputDir=..\..\dist
OutputBaseFilename=远控-{#AppVersion}-Windows-x64-Setup
SetupIconFile=..\..\res\icon.ico
UninstallDisplayIcon={app}\{#AppExe}
UninstallDisplayName={#AppName}
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
LicenseFile=..\..\LICENCE
InfoBeforeFile=SOURCE-OFFER.txt
CloseApplications=yes
RestartApplications=no
MinVersion=10.0

[Languages]
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut for 远控"; GroupDescription: "Additional tasks:"

[Files]
Source: "{#SourceDir}\*"; Excludes: "rustdesk.exe"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#SourceDir}\rustdesk.exe"; DestName: "远控.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\LICENCE"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\..\NOTICE"; DestDir: "{app}"; Flags: ignoreversion
Source: "SOURCE-OFFER.txt"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{group}\远控"; Filename: "{app}\{#AppExe}"
Name: "{group}\远控 源码与许可说明"; Filename: "{app}\SOURCE-OFFER.txt"
Name: "{autodesktop}\远控"; Filename: "{app}\{#AppExe}"; Tasks: desktopicon

[Registry]
Root: HKLM; Subkey: "Software\远控\InstallState\远控"; ValueType: string; ValueName: "InstallLocation"; ValueData: "{app}"; Flags: uninsdeletekey

[Run]
Filename: "{app}\{#AppExe}"; Parameters: "--install-service"; Flags: runhidden waituntilterminated
Filename: "{app}\{#AppExe}"; Description: "Launch 远控"; Flags: nowait postinstall skipifsilent

[UninstallRun]
Filename: "{sys}\sc.exe"; Parameters: "stop 远控"; Flags: runhidden; RunOnceId: "StopYuankongService"
Filename: "{sys}\sc.exe"; Parameters: "delete 远控"; Flags: runhidden; RunOnceId: "DeleteYuankongService"
Filename: "{sys}\taskkill.exe"; Parameters: "/F /IM 远控.exe"; Flags: runhidden; RunOnceId: "KillYuankong"

[Code]
function PrepareToInstall(var NeedsRestart: Boolean): String;
var
  ResultCode: Integer;
begin
  { Stop the running service/UI before replacing files so in-place upgrades do not fail with access denied. }
  Exec(ExpandConstant('{sys}\sc.exe'), 'stop 远控', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Sleep(2000);
  Exec(ExpandConstant('{sys}\taskkill.exe'), '/F /IM 远控.exe', '', SW_HIDE, ewWaitUntilTerminated, ResultCode);
  Sleep(500);
  Result := '';
end;
