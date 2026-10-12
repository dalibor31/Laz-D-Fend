unit ProgramUpdateCheckUnit;

{ Program update check - pandan oracle ProgramUpdateCheckUnit.pas.
  Skida PrgSetup.UpdateCheckURL (prva linija fajla je verzija) i
  poredi sa nasom verzijom. Oracle poslije toga pokrece eksterni
  updater (UpdateCheck.exe / DFendReloadedUpdate.exe); mi updater
  nemamo, pa check samo prijavljuje da je novija verzija dostupna
  (status/dijalog), bez instalacije. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  { Nas razvoji broj verzije za update poredjenje (oracle koristi
    verziju iz fajla; mi je jos nemamo u resursima) }
  LazDFendVersion = '0.1.0';

type
  TUpdateResult = (urNoUpdatesAvailable, urUpdateAvailable, urCheckFailed);

{ oracle CommonTools.VersionToInt: tačkama razdvojeni brojevi,
  svaki *100 }
function VersionToInt(const AVersion: string): Integer;
{ Da li je automatski check dospio (CheckForUpdates: 0=nikad,
  1=sedmicno, 2=dnevno, 3=svaki start; LastUpdateCheck je
  Round(Int(Date)) od posljednjeg uspjesnog skidanja) }
function ProgramUpdateDue: Boolean;
{ Bez UI-ja (pozivalac prikazuje dijalog/status): skida URL,
  azurira LastUpdateCheck i cuva setup; AError nosi poruku greske
  za nedohvatni URL/necitljiv fajl. }
function CheckForProgramUpdate(out AFoundVersion, AError: string): TUpdateResult;

implementation

uses
  PrgSetupUnit, DataReaderTGDBUnit;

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
  // Err (download) se mapira u AError; URL se koristi u poruci
  Lines: TStringList;
begin
  Result := urCheckFailed;
  AFoundVersion := '';
  AError := '';
  if PrgSetup = nil then
  begin
    AError := 'Program settings are not loaded.';
    Exit;
  end;
  URL := PrgSetup.UpdateCheckURL;
  if PrgSetup.VersionSpecificUpdateCheck then
    URL := URL + '?Version=' + LazDFendVersion;
  TempFile := GetTempDir + 'lazdfend-updateinfo.txt';
  if not TGDBDownloadFile(URL, TempFile, Err) then
  begin
    AError := 'Update check failed: ' + Err + ' (' + URL + ')';
    Exit;
  end;
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(TempFile);
    except
      on E: Exception do
      begin
        AError := 'Could not read update info: ' + E.Message;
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
