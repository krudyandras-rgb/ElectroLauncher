#define AppName "Electro Launcher"
#ifndef AppVersion
  #define AppVersion "0.1.1"
#endif
#ifndef PayloadDir
  #define PayloadDir "..\..\build\installer\payload"
#endif
#ifndef OutputDirectory
  #define OutputDirectory "..\..\build\release"
#endif
#ifndef IconFile
  #define IconFile "..\..\packages\oneclient_app\icons\icon.ico"
#endif
#ifdef UPDATE_BUILD
  #define OutputBase "ElectroLauncherUpdate"
#else
  #define OutputBase "ElectroLauncherSetup"
#endif

[Setup]
AppId={{18B442C3-3D61-4E9B-9F3C-9D14E9D8A56D}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=Electro Launcher contributors
DefaultDirName={reg:HKCU\Software\Microsoft\Windows\CurrentVersion\Uninstall\ElectroLauncher,InstallLocation|{localappdata}\Programs\ElectroLauncher}
UsePreviousAppDir=yes
DefaultGroupName=Electro Launcher
DisableProgramGroupPage=yes
OutputDir={#OutputDirectory}
OutputBaseFilename={#OutputBase}
SetupIconFile={#IconFile}
UninstallDisplayIcon={app}\ElectroLauncher.exe
ArchitecturesInstallIn64BitMode=x64
PrivilegesRequired=lowest
WizardStyle=modern
VersionInfoCompany=Electro Launcher contributors
VersionInfoDescription=Electro Launcher {#OutputBase}
VersionInfoProductName=Electro Launcher
VersionInfoProductVersion={#AppVersion}
VersionInfoVersion={#AppVersion}
VersionInfoCopyright=© 2026 Polyfrost Inc. and Electro Launcher contributors
VersionInfoOriginalFileName={#OutputBase}.exe
Compression=lzma2
SolidCompression=yes
CloseApplications=yes
RestartApplications=no
#ifdef UPDATE_BUILD
DisableWelcomePage=yes
DisableDirPage=yes
#endif

[Tasks]
Name: "desktopicon"; Description: "Create a desktop shortcut"; GroupDescription: "Additional shortcuts:"; Flags: checkedonce

[Files]
Source: "{#PayloadDir}\ElectroLauncher.exe"; DestDir: "{app}"; Flags: ignoreversion restartreplace
Source: "{#PayloadDir}\msvcp140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#PayloadDir}\vcruntime140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#PayloadDir}\vcruntime140_1.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#PayloadDir}\LICENSE.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#PayloadDir}\README.txt"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#PayloadDir}\ATTRIBUTION.txt"; DestDir: "{app}"; Flags: ignoreversion

[InstallDelete]
Type: files; Name: "{app}\Uninstall Electro Launcher.exe"

[Registry]
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Uninstall\ElectroLauncher"; Flags: deletekey

[Icons]
Name: "{group}\Electro Launcher"; Filename: "{app}\ElectroLauncher.exe"
Name: "{group}\Uninstall Electro Launcher"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Electro Launcher"; Filename: "{app}\ElectroLauncher.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\ElectroLauncher.exe"; Description: "Launch Electro Launcher"; Flags: postinstall nowait skipifsilent
