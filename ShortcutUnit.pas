unit ShortcutUnit;

{ Linux .desktop shortcuts for DOSBox profiles - counterpart of oracle
  CreateLinuxShortCut (there a shell script; here a .desktop entry
  that directly launches the emulator with -conf, the conf is generated next to
  the .desktop file). Windows .lnk is intentionally not done (TODO G9). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, GameProfileUnit;

{ counterpart of oracle MakeFileSysOKFolderName: replaces characters
  not allowed in a file name, trims trailing dots/spaces }
function MakeFileSysOKName(const S: string): string;
{ Quoting for the Exec= value (.desktop spec: ", $, ` and \ are
  escaped inside double quotes) }
function DesktopQuote(const S: string): string;
{ .desktop content for a DOSBox profile }
function BuildDesktopEntry(const AName, AComment, AExecLine,
  AIconFile: string): string;
{ Generates a conf next to the destination (without the .desktop extension + .conf)
  and writes the .desktop file. AIsScummVM=True -> error without writing
  (oracle CreateLinuxShortCut rejects ScummVM/Windows profiles). }
function WriteDOSBoxShortcut(AProfile: TGameProfile;
  const ADestFile, ALinkName, AComment, AIconFile: string;
  AIsScummVM: Boolean; out AError: string): Boolean;
{ Absolute path of the profile icon or '' (relative path from
  the profile, then the IconLibrary folder) }
function ProfileIconAbsPath(AProfile: TGameProfile): string;

implementation

uses
  DosBoxUnit, IconLibraryUnit, LanguageSetupUnit;

function MakeFileSysOKName(const S: string): string;
var
  i: Integer;
begin
  Result := S;
  for i := 1 to Length(Result) do
    if Result[i] in ['\', '/', ':', '*', '?', '"', '<', '>', '|'] then
      Result[i] := '_';
  while (Length(Result) > 0) and (Result[Length(Result)] in ['.', ' ']) do
    Delete(Result, Length(Result), 1);
  if Result = '' then Result := 'shortcut';
end;

function DesktopQuote(const S: string): string;
var
  T: string;
begin
  T := StringReplace(S, '\', '\\', [rfReplaceAll]);
  T := StringReplace(T, '"', '\"', [rfReplaceAll]);
  T := StringReplace(T, '$', '\$', [rfReplaceAll]);
  T := StringReplace(T, '`', '\`', [rfReplaceAll]);
  Result := '"' + T + '"';
end;

function BuildDesktopEntry(const AName, AComment, AExecLine,
  AIconFile: string): string;
begin
  Result := '[Desktop Entry]' + LineEnding +
    'Type=Application' + LineEnding +
    'Version=1.0' + LineEnding +
    'Name=' + AName + LineEnding;
  if AComment <> '' then
    Result := Result + 'Comment=' + AComment + LineEnding;
  Result := Result + 'Exec=' + AExecLine + LineEnding;
  if AIconFile <> '' then
    Result := Result + 'Icon=' + AIconFile + LineEnding;
  Result := Result + 'Terminal=false' + LineEnding +
    'Categories=Game;' + LineEnding +
    'StartupNotify=true' + LineEnding;
end;

function ProfileIconAbsPath(AProfile: TGameProfile): string;
var
  Cand: string;
begin
  Result := '';
  if (AProfile = nil) or (Trim(AProfile.Icon) = '') then Exit;
  Cand := AProfile.ResolvePath(AProfile.Icon);
  if (Cand <> '') and FileExists(Cand) then
  begin
    Result := Cand;
    Exit;
  end;
  Cand := IconLibraryDir + ExtractFileName(AProfile.Icon);
  if FileExists(Cand) then
    Result := Cand;
end;

function WriteDOSBoxShortcut(AProfile: TGameProfile;
  const ADestFile, ALinkName, AComment, AIconFile: string;
  AIsScummVM: Boolean; out AError: string): Boolean;
var
  ConfFile, Emulator, ExecLine: string;
  Lines: TStringList;
begin
  Result := False;
  AError := '';
  if AProfile = nil then
  begin
    AError := LangStr('LazDFend', 'ErrNoProfileSelected', 'No profile selected.');
    Exit;
  end;
  if AIsScummVM then
  begin
    AError := LangStr('LazDFend', 'LinuxShortcutsAreNotAvailableForScummVM',
      'Linux shortcuts are not available for ScummVM profiles.');
    Exit;
  end;
  Emulator := FindDOSBox;
  if Emulator = '' then
  begin
    AError := LangStr('LazDFend', 'ShortcutDOSBoxNotFound',
      'DOSBox emulator not found.');
    Exit;
  end;
  ForceDirectories(ExtractFilePath(ADestFile));
  ConfFile := ChangeFileExt(ADestFile, '.conf');
  if not WriteProfileConfEx(AProfile, ConfFile, AProfile.GameExe,
      AProfile.GameParameters, False) then
  begin
    AError := LangStr('LazDFend', 'ShortcutCouldNotCreateConf',
      'Could not create DOSBox configuration file.');
    Exit;
  end;
  ExecLine := DesktopQuote(Emulator) + ' -conf ' + DesktopQuote(ConfFile);
  Lines := TStringList.Create;
  try
    Lines.Text := BuildDesktopEntry(ALinkName, AComment, ExecLine, AIconFile);
    try
      Lines.SaveToFile(ADestFile);
    except
      on E: Exception do
      begin
        AError := Format(LangStr('LazDFend', 'ShortcutCouldNotSave',
          'Could not save shortcut: %s'), [E.Message]);
        Exit;
      end;
    end;
  finally
    Lines.Free;
  end;
  Result := True;
end;

end.
