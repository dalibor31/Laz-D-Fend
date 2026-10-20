unit ShortcutUnit;

{ Linux .desktop prečice za DOSBox profile - pandan oracle
  CreateLinuxShortCut (tamo shell skripta; ovdje .desktop entry
  koji direktno pokrece emulator sa -conf, conf se generise pored
  .desktop fajla). Windows .lnk se namjerno ne radi (TODO G9). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, GameProfileUnit;

{ oracle MakeFileSysOKFolderName pandan: zamjenjuje znakove
  koji nisu dozvoljeni u imenu fajla, trima tacke/razmake na kraju }
function MakeFileSysOKName(const S: string): string;
{ Navodnici za Exec= vrijednost (.desktop spec: ", $, ` i \ se
  escapuju unutar dvostrukih navodnika) }
function DesktopQuote(const S: string): string;
{ .desktop sadrzaj za DOSBox profil }
function BuildDesktopEntry(const AName, AComment, AExecLine,
  AIconFile: string): string;
{ Generise conf pored odredista (bez .desktop ekstenzije + .conf)
  i pise .desktop fajl. AIsScummVM=True -> greska bez upisa
  (oracle CreateLinuxShortCut odbija ScummVM/Windows profile). }
function WriteDOSBoxShortcut(AProfile: TGameProfile;
  const ADestFile, ALinkName, AComment, AIconFile: string;
  AIsScummVM: Boolean; out AError: string): Boolean;
{ Apsolutna putanja ikonice profila ili '' (relativna putanja iz
  profila, pa IconLibrary folder) }
function ProfileIconAbsPath(AProfile: TGameProfile): string;

implementation

uses
  DosBoxUnit, IconLibraryUnit;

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
    AError := 'No profile selected.';
    Exit;
  end;
  if AIsScummVM then
  begin
    AError := 'Linux shortcuts are not available for ScummVM profiles.';
    Exit;
  end;
  Emulator := FindDOSBox;
  if Emulator = '' then
  begin
    AError := 'DOSBox emulator not found.';
    Exit;
  end;
  ForceDirectories(ExtractFilePath(ADestFile));
  ConfFile := ChangeFileExt(ADestFile, '.conf');
  if not WriteProfileConfEx(AProfile, ConfFile, AProfile.GameExe,
      AProfile.GameParameters, False) then
  begin
    AError := 'Could not create DOSBox configuration file.';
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
        AError := 'Could not save shortcut: ' + E.Message;
        Exit;
      end;
    end;
  finally
    Lines.Free;
  end;
  Result := True;
end;

end.
