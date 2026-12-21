[Setup]
AppId={{49C82687-D820-47EC-B28F-D2CD086E3617}
AppName=Floor 404
AppVersion={#GameVersion}
AppPublisher=Peter Petropoulos
DefaultDirName={localappdata}\Programs\Floor 404
DefaultGroupName=Floor 404
DisableProgramGroupPage=yes
PrivilegesRequired=lowest
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
MinVersion=10.0
UninstallDisplayIcon={app}\Floor404.exe
SetupIconFile={#Payload}\Floor404.ico
OutputBaseFilename=Floor404_Setup_v{#GameVersion}
Compression=lzma2/fast
SolidCompression=yes
WizardStyle=modern
VersionInfoVersion={#GameVersion}.0

[Tasks]
Name: "desktopicon"; Description: "{cm:CreateDesktopIcon}"; Flags: unchecked

[Files]
Source: "{#Payload}\*"; DestDir: "{app}"; Flags: ignoreversion recursesubdirs createallsubdirs

[Icons]
Name: "{group}\Floor 404"; Filename: "{app}\Floor404.exe"; WorkingDir: "{app}"; IconFilename: "{app}\Floor404.ico"
Name: "{group}\Floor 404 - Compatibility"; Filename: "{app}\Floor404.exe"; Parameters: "--rendering-method gl_compatibility --rendering-driver opengl3"; WorkingDir: "{app}"; IconFilename: "{app}\Floor404.ico"
Name: "{autodesktop}\Floor 404"; Filename: "{app}\Floor404.exe"; WorkingDir: "{app}"; IconFilename: "{app}\Floor404.ico"; Tasks: desktopicon

[Run]
Filename: "{app}\Floor404.exe"; Description: "Play Floor 404"; Flags: nowait postinstall skipifsilent unchecked
