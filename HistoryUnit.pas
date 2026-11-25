unit HistoryUnit;

{ Istorija pokretanja - pandan oracle HistoryUnit.pas:
  fajl Settings/History.dat, linije 'Ime;Datum;Vrijeme'.
  Snima se pri pokretanju igre (DosBoxUnit/ScummVMUnit),
  sluzi za kolonu 'Number of starts', tray Recently started
  i View history dijalog. Za razliku od oracleovog kesiranog
  modela sa file-watchom, ovdje se fajl cita pri svakom
  pozivu (mali fajl, jednostavnije i svjezije). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Contnrs;

type
  THistoryEntry = class
    Name: string;
    DateTimeText: string;  { 'yyyy-mm-dd hh:nn:ss' za prikaz }
    Count: Integer;        { kumulativni broj za history listu }
    FirstText: string;     { za statistics listu }
    LastText: string;
  end;

function HistoryFilePath: string;
procedure HistoryAdd(const AGameName: string);
function HistoryClear: Boolean;
function HistoryGameStartCount(const AGameName: string): Integer;
function HistoryGetRecentlyStarted(AMaxGames: Integer): TStringList;
{ Stavke redoslijedom iz fajla; Count = ukupan broj pokretanja
  tog imena u fajlu. Pozivalac oslobadja listu i stavke. }
procedure HistoryLoadEntries(AList: TObjectList);
{ Agregati po imenu, sortirano po imenu (Name, Count, First, Last) }
procedure HistoryLoadStatistics(AList: TObjectList);

implementation

uses
  PrgSetupUnit, LanguageSetupUnit, Process;

function HistoryFilePath: string;
begin
  Result := FindProgramDir + 'Settings' + PathDelim + 'History.dat';
end;

function ParseHistoryLine(const S: string; out AName, ADate, ATime: string): Boolean;
var
  St: TStringList;
  i: Integer;
begin
  Result := False;
  AName := '';
  ADate := '';
  ATime := '';
  St := TStringList.Create;
  try
    St.Delimiter := ';';
    St.StrictDelimiter := True;
    St.DelimitedText := S;
    if St.Count < 3 then Exit;
    while St.Count > 3 do
    begin
      St[0] := St[0] + ';' + St[1];
      St.Delete(1);
    end;
    for i := 0 to St.Count - 1 do
      St[i] := StringReplace(St[i], '<semicolon>', ';', [rfReplaceAll]);
    AName := Trim(St[0]);
    ADate := Trim(St[1]);
    ATime := Trim(St[2]);
    Result := AName <> '';
  finally
    St.Free;
  end;
end;

procedure HistoryAdd(const AGameName: string);
var
  F: TFileStream;
  S: string;
begin
  if Trim(AGameName) = '' then Exit;
  if (PrgSetup <> nil) and (not PrgSetup.StoreHistory) then Exit;
  S := AGameName + ';' + FormatDateTime('yyyy-mm-dd', Now) + ';' +
    FormatDateTime('hh:nn:ss', Now) + LineEnding;
  try
    ForceDirectories(ExtractFilePath(HistoryFilePath));
    if FileExists(HistoryFilePath) then
      F := TFileStream.Create(HistoryFilePath, fmOpenReadWrite)
    else
      F := TFileStream.Create(HistoryFilePath, fmCreate);
    try
      F.Position := F.Size;
      F.WriteBuffer(S[1], Length(S));
    finally
      F.Free;
    end;
  except
    { snimanje istorije nikad ne smije da obori pokretanje igre }
  end;
end;

function TrashHistoryFile(const APath: string): Boolean;
{$IFDEF UNIX}
var
  TrashRoot, FilesDir, InfoDir, BaseName, Dest, InfoFile: string;
  n: Integer;
  F: TextFile;
  Proc: TProcess;
begin
  Result := False;
  TrashRoot := SysUtils.GetEnvironmentVariable('XDG_DATA_HOME');
  if TrashRoot = '' then
  begin
    TrashRoot := SysUtils.GetEnvironmentVariable('HOME');
    if TrashRoot <> '' then
      TrashRoot := TrashRoot + PathDelim + '.local' + PathDelim + 'share';
  end;
  if TrashRoot = '' then Exit;
  TrashRoot := IncludeTrailingPathDelimiter(TrashRoot + PathDelim + 'Trash');
  FilesDir := TrashRoot + 'files';
  InfoDir := TrashRoot + 'info';
  ForceDirectories(FilesDir);
  ForceDirectories(InfoDir);
  BaseName := ExtractFileName(APath);
  Dest := FilesDir + PathDelim + BaseName;
  n := 1;
  while FileExists(Dest) do
  begin
    Dest := FilesDir + PathDelim + BaseName + '.' + IntToStr(n);
    Inc(n);
  end;
  InfoFile := InfoDir + PathDelim + ExtractFileName(Dest) + '.trashinfo';
  try
    AssignFile(F, InfoFile);
    Rewrite(F);
    WriteLn(F, '[Trash Info]');
    WriteLn(F, 'Path=' + ExpandFileName(APath));
    WriteLn(F, 'DeletionDate=' + FormatDateTime('yyyy-mm-dd', Now) +
      'T' + FormatDateTime('hh:nn:ss', Now));
    CloseFile(F);
  except
    Exit;
  end;
  if RenameFile(APath, Dest) then
  begin
    Result := True;
    Exit;
  end;
  SysUtils.DeleteFile(InfoFile);
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := 'gio';
    Proc.Parameters.Add('trash');
    Proc.Parameters.Add(APath);
    Proc.Options := [poWaitOnExit];
    try
      Proc.Execute;
      Result := not FileExists(APath);
    except
      Result := False;
    end;
  finally
    Proc.Free;
  end;
  if not Result then
    Result := SysUtils.DeleteFile(APath);
end;
{$ELSE}
begin
  Result := SysUtils.DeleteFile(APath);
end;
{$ENDIF}

function HistoryClear: Boolean;
begin
  Result := True;
  if not FileExists(HistoryFilePath) then Exit;
  Result := TrashHistoryFile(HistoryFilePath);
end;

procedure HistoryLoadEntries(AList: TObjectList);
var
  Raw: TStringList;
  i, Idx: Integer;
  Nm, Dt, Tm: string;
  E, Existing: THistoryEntry;
begin
  AList.Clear;
  if not FileExists(HistoryFilePath) then Exit;
  Raw := TStringList.Create;
  try
    try
      Raw.LoadFromFile(HistoryFilePath);
    except
      Exit;
    end;
    for i := 0 to Raw.Count - 1 do
    begin
      if not ParseHistoryLine(Trim(Raw[i]), Nm, Dt, Tm) then Continue;
      E := THistoryEntry.Create;
      E.Name := Nm;
      E.DateTimeText := Trim(Dt + ' ' + Tm);
      E.FirstText := E.DateTimeText;
      E.LastText := E.DateTimeText;
      { ukupan broj pokretanja ovog imena (oracle StartData.Count) }
      E.Count := 1;
      for Idx := 0 to AList.Count - 1 do
      begin
        Existing := THistoryEntry(AList[Idx]);
        if SameText(Existing.Name, Nm) then
        begin
          Inc(E.Count);
          Existing.Count := E.Count;
        end;
      end;
      AList.Add(E);
    end;
  finally
    Raw.Free;
  end;
end;

procedure HistoryLoadStatistics(AList: TObjectList);
var
  Entries: TObjectList;
  i, Idx: Integer;
  E, Found: THistoryEntry;
begin
  AList.Clear;
  Entries := TObjectList.Create(True);
  try
    HistoryLoadEntries(Entries);
    for i := 0 to Entries.Count - 1 do
    begin
      E := THistoryEntry(Entries[i]);
      Found := nil;
      for Idx := 0 to AList.Count - 1 do
        if SameText(THistoryEntry(AList[Idx]).Name, E.Name) then
        begin
          Found := THistoryEntry(AList[Idx]);
          Break;
        end;
      if Found = nil then
      begin
        Found := THistoryEntry.Create;
        Found.Name := E.Name;
        Found.Count := 1;
        Found.FirstText := E.DateTimeText;
        Found.LastText := E.DateTimeText;
        AList.Add(Found);
      end
      else
      begin
        Inc(Found.Count);
        if E.DateTimeText < Found.FirstText then
          Found.FirstText := E.DateTimeText;
        if E.DateTimeText > Found.LastText then
          Found.LastText := E.DateTimeText;
      end;
    end;
    { sort po imenu (bubble restart) }
    Idx := 0;
    while Idx < AList.Count - 1 do
    begin
      if CompareText(THistoryEntry(AList[Idx]).Name,
          THistoryEntry(AList[Idx + 1]).Name) > 0 then
      begin
        AList.Exchange(Idx, Idx + 1);
        Idx := 0;
      end
      else
        Inc(Idx);
    end;
  finally
    Entries.Free;
  end;
end;

function HistoryGameStartCount(const AGameName: string): Integer;
var
  Entries: TObjectList;
  i: Integer;
begin
  Result := 0;
  Entries := TObjectList.Create(True);
  try
    HistoryLoadEntries(Entries);
    for i := 0 to Entries.Count - 1 do
      if SameText(THistoryEntry(Entries[i]).Name, AGameName) then
        Inc(Result);
  finally
    Entries.Free;
  end;
end;

function HistoryGetRecentlyStarted(AMaxGames: Integer): TStringList;
var
  Entries: TObjectList;
  i: Integer;
  Nm: string;
begin
  Result := TStringList.Create;
  Entries := TObjectList.Create(True);
  try
    HistoryLoadEntries(Entries);
    for i := Entries.Count - 1 downto 0 do
    begin
      Nm := THistoryEntry(Entries[i]).Name;
      if Result.IndexOf(Nm) < 0 then
        Result.Add(Nm);
      if Result.Count >= AMaxGames then Break;
    end;
  finally
    Entries.Free;
  end;
end;

end.
