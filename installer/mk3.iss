; Mortal Kombat 3 - PC native: installer
; Build: ISCC installer\mk3.iss   (output: installer\Output\MK3-PC-Native-Setup.exe)
; The player supplies their own ROM; setup has the game check it and copy it
; next to the exe. No game data is in the installer.
; Silent install: MK3-PC-Native-Setup.exe /VERYSILENT /ROM="C:\path\Mortal Kombat 3 (USA).sfc"

#define AppName "Mortal Kombat 3 - PC native"
#define AppVersion "1.0"

[Setup]
AppId={{6B1F3C8E-4D2A-4C1B-9A55-A55B5C000007}
AppName={#AppName}
AppVersion={#AppVersion}
AppPublisher=kingzmanh
DefaultDirName={autopf}\Mortal Kombat 3 - PC native
DefaultGroupName=Mortal Kombat 3 - PC native
PrivilegesRequired=lowest
PrivilegesRequiredOverridesAllowed=dialog
OutputBaseFilename=MK3-PC-Native-Setup
SetupIconFile=..\res\mk3.ico
UninstallDisplayIcon={app}\mk3.exe
Compression=lzma2/max
SolidCompression=yes
WizardStyle=modern
ArchitecturesAllowed=x64compatible
ArchitecturesInstallIn64BitMode=x64compatible
DisableProgramGroupPage=yes

[Tasks]
Name: desktopicon; Description: "Create a desktop shortcut"; GroupDescription: "Shortcuts:"

[Files]
Source: "..\mk3.exe"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\SDL2.dll"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\README.md"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\Host Online.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\Join Online.bat"; DestDir: "{app}"; Flags: ignoreversion
Source: "..\third_party\LakeSnes\LICENSE.txt"; DestDir: "{app}"; DestName: "LakeSnes-LICENSE.txt"; Flags: ignoreversion

[Icons]
Name: "{group}\Mortal Kombat 3"; Filename: "{app}\mk3.exe"
Name: "{group}\Mortal Kombat 3 - host an online game"; Filename: "{app}\mk3.exe"; Parameters: "--mp host"
Name: "{group}\Mortal Kombat 3 - join an online game"; Filename: "{app}\mk3.exe"; Parameters: "--mp join"
Name: "{group}\Read me"; Filename: "{app}\README.md"
Name: "{group}\Uninstall"; Filename: "{uninstallexe}"
Name: "{autodesktop}\Mortal Kombat 3"; Filename: "{app}\mk3.exe"; Tasks: desktopicon

[Run]
Filename: "{app}\mk3.exe"; Description: "Play Mortal Kombat 3 now"; Flags: nowait postinstall skipifsilent

[UninstallDelete]
; the copied ROM and what the game writes, except the player's saves (mk3.srm)
Type: files; Name: "{app}\Mortal Kombat 3 (USA).sfc"
Type: files; Name: "{app}\mk3.log"
Type: files; Name: "{app}\settings.ini"
Type: filesandordirs; Name: "{app}\coverage"

[Code]
var
  RomPage: TInputFileWizardPage;

function InitializeSetup: Boolean;
begin
  Result := True;
  { a silent install must be told where the ROM is, or it stops here }
  if WizardSilent and not FileExists(ExpandConstant('{param:ROM|}')) then begin
    Log('Silent install needs /ROM= pointing at the Mortal Kombat 3 (USA) ROM file.');
    Result := False;
  end;
end;

procedure InitializeWizard;
begin
  RomPage := CreateInputFilePage(wpSelectDir,
    'Your game ROM',
    'The game runs from your own copy of Mortal Kombat 3.',
    'Pick your Mortal Kombat 3 (USA) ROM file. It is checked and copied into the game folder during setup.');
  RomPage.Add('Mortal Kombat 3 (USA) ROM (.sfc or .smc):', 'SNES ROM (*.sfc;*.smc)|*.sfc;*.smc|All files|*.*', '.sfc');
  RomPage.Values[0] := ExpandConstant('{param:ROM|}');
end;

function NextButtonClick(CurPageID: Integer): Boolean;
begin
  Result := True;
  if CurPageID = RomPage.ID then begin
    Log('ROM file: [' + RomPage.Values[0] + ']');
    if not FileExists(RomPage.Values[0]) then begin
      MsgBox('Please pick your Mortal Kombat 3 (USA) ROM file.', mbError, MB_OK);
      Result := False;
    end;
  end;
end;

procedure CurStepChanged(CurStep: TSetupStep);
var
  Code: Integer;
  App: String;
begin
  if CurStep = ssPostInstall then begin
    App := ExpandConstant('{app}');
    WizardForm.StatusLabel.Caption := 'Checking and copying your ROM...';
    if not Exec(App + '\mk3.exe', '--import "' + RomPage.Values[0] + '"', App, SW_HIDE, ewWaitUntilTerminated, Code) or (Code <> 0) then
      MsgBox('That file is not Mortal Kombat 3 (USA).' + #13#10 +
             'The game will ask for the ROM again when it starts.', mbError, MB_OK);
  end;
end;
