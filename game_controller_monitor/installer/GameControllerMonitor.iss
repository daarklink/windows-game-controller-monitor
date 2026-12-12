; Installer of Game Controller Monitor, for Inno Setup 6.
; Build it with build_installer.ps1, which compiles the release build first
; and passes the version read from pubspec.yaml.

#ifndef AppVersion
  #define AppVersion "0.0.0"
#endif
#ifndef BuildDir
  #define BuildDir "..\build\windows\x64\runner\Release"
#endif

#define AppName "Game Controller Monitor"
; Visual C++ runtime of the build machine, needed by Flutter and by
; devquery_forwarder.dll; installed next to the executable. The app is 64-bit
; but ISCC.exe is 32-bit: Windows redirects its System32 to SysWOW64, which
; holds the 32-bit DLLs and no vcruntime140_1.dll. Sysnative, only visible to
; 32-bit processes, is the real 64-bit System32.
#if DirExists(GetEnv("SystemRoot") + "\Sysnative")
  #define VcRuntimeDir GetEnv("SystemRoot") + "\Sysnative"
#else
  #define VcRuntimeDir GetEnv("SystemRoot") + "\System32"
#endif
#define AppExeName "GameControllerMonitor.exe"
#define StartupValueName "GameControllerMonitor"

[Setup]
; Never change AppId: Windows recognises updates and the uninstaller by it.
AppId={{21D5CC71-A7E3-4017-8BCC-94C77B45B710}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher={#AppName}
DefaultDirName={autopf}\{#AppName}
DefaultGroupName={#AppName}
DisableProgramGroupPage=yes
UninstallDisplayIcon={app}\{#AppExeName}
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
; Windows 10 1809: first version with the DevQuery API used by the app.
MinVersion=10.0.17763
; Program Files by default; the user may pick a per-user install instead.
PrivilegesRequired=admin
PrivilegesRequiredOverridesAllowed=dialog
; The only user area touched is the start-up entry, removed at uninstall.
UsedUserAreasWarning=no
CloseApplications=yes
; Created by the running app (windows/runner/single_instance.cpp). Closing
; the window only hides it in the notification area: setup asks the user to
; quit it from the icon menu before updating.
AppMutex=GameControllerMonitorRunning
OutputDir=..\build\installer
OutputBaseFilename=GameControllerMonitor-{#AppVersion}-setup
Compression=lzma2
SolidCompression=yes
WizardStyle=modern
SetupIconFile=..\icons\application.ico

[Languages]
Name: "french"; MessagesFile: "compiler:Languages\French.isl"
Name: "english"; MessagesFile: "compiler:Default.isl"

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; GroupDescription: "{cm:AdditionalIcons}"; Flags: unchecked

[Files]
; The whole release bundle: executable, Flutter engine, data folder and
; devquery_forwarder.dll.
Source: "{#BuildDir}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs
Source: "{#VcRuntimeDir}\msvcp140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#VcRuntimeDir}\vcruntime140.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "{#VcRuntimeDir}\vcruntime140_1.dll"; DestDir: "{app}"; Flags: ignoreversion

[Icons]
Name: "{autoprograms}\{#AppName}"; Filename: "{app}\{#AppExeName}"
Name: "{autodesktop}\{#AppName}"; Filename: "{app}\{#AppExeName}"; Tasks: desktopicon

[Registry]
; The app creates this entry itself ("Démarrer avec Windows" setting); the
; installer only removes it on uninstall (ValueType none creates nothing).
Root: HKCU; Subkey: "Software\Microsoft\Windows\CurrentVersion\Run"; ValueType: none; ValueName: "{#StartupValueName}"; Flags: uninsdeletevalue

[Run]
Filename: "{app}\{#AppExeName}"; Description: "{cm:LaunchProgram,{#AppName}}"; Flags: nowait postinstall skipifsilent
