unit ProgramUpdateCheckUnit;

{ Program update check - counterpart of oracle ProgramUpdateCheckUnit.pas.
  Downloads PrgSetup.UpdateCheckURL (the first line of the file is the version) and
  compares it with our version. Oracle then starts an external
  updater (UpdateCheck.exe / DFendReloadedUpdate.exe); we don't
  have an updater, so the check only reports that a newer version is available
  (status/dialog), without installation. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  { Our development version number for update comparison (oracle uses
    the version from the file; we don't have it in resources yet) }
  LazDFendVersion = '0.1.0';

type
  TUpdateResult = (urNoUpdatesAvailable, urUpdateAvailable, urCheckFailed);

{ oracle CommonTools.VersionToInt: dot-separated numbers,
  each *100 }
function VersionToInt(const AVersion: string): Integer;
{ Whether the automatic check is due (CheckForUpdates: 0=never,
  1=weekly, 2=daily, 3=every start; LastUpdateCheck is
  Round(Int(Date)) of the last successful download) }
function ProgramUpdateDue: Boolean;
{ No UI (the caller shows a dialog/status): downloads the URL,
  updates LastUpdateCheck and saves setup; AError carries the error
  message for an unreachable URL/unreadable file. }
function CheckForProgramUpdate(out AFoundVersion, AError: string): TUpdateResult;

implementation

uses
  PrgSetupUnit, DataReaderTGDBUnit, LanguageSetupUnit;

function VersionToInt(const AVersion: string): Integer;
var
  S: string;
  I, J: Integer;
begin
  Result := 0;
  S := AVersion;
  I := Pos('.', S);
  while I > 0 do
  begin
    J := 0;
    TryStrToInt(Copy(S, 1, I - 1), J);
    S := Copy(S, I + 1, MaxInt);
    Result := Result * 100 + J;
    I := Pos('.', S);
  end;
  J := 0;
  TryStrToInt(S, J);
  Result := Result * 100 + J;
end;

function ProgramUpdateDue: Boolean;
var
  Today: Integer;
begin
  Result := False;
  if PrgSetup = nil then Exit;
  Today := Round(Int(Date));
  case PrgSetup.CheckForUpdates of
    1: Result := Today >= PrgSetup.LastUpdateCheck + 7;
    2: Result := Today >= PrgSetup.LastUpdateCheck + 1;
    3: Result := True;
  end;
end;

function CheckForProgramUpdate(out AFoundVersion, AError: string): TUpdateResult;
var
  URL, TempFile, Err, Latest: string;
  // Err (download) is mapped to AError; URL is used in the message
  Lines: TStringList;
begin
  Result := urCheckFailed;
  AFoundVersion := '';
  AError := '';
  if PrgSetup = nil then
  begin
    AError := LangStr('LazDFend', 'UpdateProgramSettingsNotLoaded',
      'Program settings are not loaded.');
    Exit;
  end;
  URL := PrgSetup.UpdateCheckURL;
  if PrgSetup.VersionSpecificUpdateCheck then
    URL := URL + '?Version=' + LazDFendVersion;
  TempFile := GetTempDir + 'lazdfend-updateinfo.txt';
  if not TGDBDownloadFile(URL, TempFile, Err) then
  begin
    AError := Format(LangStr('LazDFend', 'UpdateCheckFailed',
      'Update check failed: %s (%s)'), [Err, URL]);
    Exit;
  end;
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(TempFile);
    except
      on E: Exception do
      begin
        AError := Format(LangStr('LazDFend', 'UpdateCouldNotReadInfo',
          'Could not read update info: %s'), [E.Message]);
        Exit;
      end;
    end;
    PrgSetup.LastUpdateCheck := Round(Int(Date));
    PrgSetup.Save;
    if Lines.Count = 0 then
    begin
      Result := urNoUpdatesAvailable;
      Exit;
    end;
    Latest := Trim(Lines[0]);
    AFoundVersion := Latest;
    if VersionToInt(Latest) > VersionToInt(LazDFendVersion) then
      Result := urUpdateAvailable
    else
      Result := urNoUpdatesAvailable;
  finally
    Lines.Free;
    SysUtils.DeleteFile(TempFile);
  end;
end;

end.
