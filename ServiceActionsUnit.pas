unit ServiceActionsUnit;

{ Service akcije nad svim profilima (oracle GameDBToolsUnit:
  DeleteOldFiles, ReplaceAbsoluteDirs, CreateCheckSumsForAllGames,
  CreateFoldersForAllGames, ClearPackageCache). Operisu direktno
  nad .prof fajlovima u folderu profila; setup Service stranica ih
  zove uz potvrdu korisnika. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

{ Brisanje starih pomocnih fajlova (oracle DeleteOldFiles):
  *.conf/tempprof.* u folderu profila, temp.* i *.dat/stderr/stdout
  u BaseDir. Vraca broj obrisanih fajlova. }
function ServiceDeleteOldFiles(const AProfilesDir: string): Integer;
{ Apsolutne putanje u profilima -> relativne (oracle
  ReplaceAbsoluteDirs): GameExe/SetupExe/CaptureDir/DataDir +
  mount putanje ('$'-razdvojene liste). AChanged = broj izmijenjenih
  profila. }
function ServiceReplaceAbsoluteDirs(const AProfilesDir: string;
  out AChanged: Integer): Boolean;
{ MD5 checksume za sve profile ciji exe fajl postoji
  (oracle CreateCheckSumsForAllGames). AProcessed = broj profila
  sa bar jednom novom/izmijenjenom checksumom. }
function ServiceCreateChecksums(const AProfilesDir: string;
  out AProcessed: Integer): Boolean;
{ Kreira capture (ACapture=True) ili data foldere svih profila
  (oracle CreateFoldersForAllGames). ACreated = broj novo
  kreiranih foldera. }
function ServiceCreateFolders(const AProfilesDir: string;
  ACapture: Boolean; out ACreated: Integer): Boolean;
{ Brise disk kes thumbnailova (kod nas ekvivalent oracleovom
  ClearPackageCache - kes paketa jos ne postoji, G6).
  Vraca broj obrisanih fajlova. }
function ServiceClearThumbnailCache: Integer;

implementation

uses
  GameProfileUnit, PrgSetupUnit, DosBoxUnit;

function ProfFiles(const ADir: string): TStringList;
var
  Rec: TSearchRec;
  Base: string;
begin
  Result := TStringList.Create;
  if ADir = '' then Exit;
  Base := IncludeTrailingPathDelimiter(ADir);
  if FindFirst(Base + '*.prof', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Attr and faDirectory) = 0 then
        Result.Add(Base + Rec.Name);
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
  Result.Sort;
end;

function RemoveBackslash(const S: string): string;
begin
  if S = '\' then Result := '' else Result := S;
end;

function RelOrKeep(const S: string): string;
var
  IsAbs: Boolean;
begin
  Result := S;
  if (S = '') or (PrgSetup = nil) then Exit;
  { Samo apsolutne putanje se relativizuju; relativne (vecina
    nasih profila) ostaju netaknute }
  IsAbs := (S[1] = '/') or ((Length(S) > 1) and (S[2] = ':'));
  if not IsAbs then Exit;
  Result := RemoveBackslash(MakeRelPath(S, PrgSetup.BaseDir));
end;

function SplitSemicolon(const Value: string): TStringList;
var
  S: string;
  I, J: Integer;
begin
  Result := TStringList.Create;
  S := Trim(Value);
  while S <> '' do
  begin
    I := 0;
    for J := 1 to Length(S) do
      if S[J] = ';' then
      begin
        I := J;
        Break;
      end;
    if I > 0 then
    begin
      Result.Add(Trim(Copy(S, 1, I - 1)));
      S := Trim(Copy(S, I + 1, MaxInt));
    end
    else
    begin
      Result.Add(Trim(S));
      S := '';
    end;
  end;
end;

function JoinSemicolon(L: TStringList): string;
var
  i: Integer;
begin
  Result := '';
  for i := 0 to L.Count - 1 do
  begin
    if i > 0 then Result := Result + ';';
    Result := Result + L[i];
  end;
end;

function DeleteByMask(const ADir, AMask: string): Integer;
var
  Rec: TSearchRec;
  Base: string;
  Names: TStringList;
  i: Integer;
begin
  Result := 0;
  if ADir = '' then Exit;
  Base := IncludeTrailingPathDelimiter(ADir);
  Names := TStringList.Create;
  try
    if FindFirst(Base + AMask, faAnyFile, Rec) = 0 then
    try
      repeat
        if (Rec.Attr and faDirectory) = 0 then
          Names.Add(Base + Rec.Name);
      until FindNext(Rec) <> 0;
    finally
      FindClose(Rec);
    end;
    for i := 0 to Names.Count - 1 do
      if SysUtils.DeleteFile(Names[i]) then
        Inc(Result);
  finally
    Names.Free;
  end;
end;

function ServiceDeleteOldFiles(const AProfilesDir: string): Integer;
const
  StaleNames: array[0..7] of string = (
    'Developers.dat', 'Genres.dat', 'Profiles.dat', 'Publisher.dat',
    'Templates.dat', 'Years.dat', 'stderr.txt', 'stdout.txt');
var
  i: Integer;
  BaseDir: string;
begin
  Result := 0;
  if (PrgSetup <> nil) and (not PrgSetup.CreateConfFilesForProfiles) then
    Result := Result + DeleteByMask(AProfilesDir, '*.conf');
  Result := Result + DeleteByMask(AProfilesDir, 'tempprof.*');
  if PrgSetup <> nil then
  begin
    BaseDir := PrgSetup.BaseDir;
    for i := 0 to High(StaleNames) do
      if SysUtils.DeleteFile(IncludeTrailingPathDelimiter(BaseDir) +
          StaleNames[i]) then
        Inc(Result);
    Result := Result + DeleteByMask(BaseDir, 'temp.*');
  end;
end;

function ServiceReplaceAbsoluteDirs(const AProfilesDir: string;
  out AChanged: Integer): Boolean;
var
  Files: TStringList;
  i, j, K: Integer;
  P: TGameProfile;
  St: TStringList;
  S, T, NewVal: string;
  Changed: Boolean;
begin
  Result := False;
  AChanged := 0;
  Files := ProfFiles(AProfilesDir);
  try
    for i := 0 to Files.Count - 1 do
    begin
      P := TGameProfile.Create;
      try
        if not P.LoadFromFile(Files[i]) then Continue;
        Changed := False;

        NewVal := RelOrKeep(P.GameExe);
        if NewVal <> P.GameExe then begin P.GameExe := NewVal; Changed := True; end;
        NewVal := RelOrKeep(P.SetupExe);
        if NewVal <> P.SetupExe then begin P.SetupExe := NewVal; Changed := True; end;
        NewVal := RelOrKeep(P.CaptureDir);
        if NewVal <> P.CaptureDir then begin P.CaptureDir := NewVal; Changed := True; end;
        NewVal := RelOrKeep(P.DataDir);
        if NewVal <> P.DataDir then begin P.DataDir := NewVal; Changed := True; end;

        for j := 0 to P.Mounts.Count - 1 do
        begin
          St := SplitSemicolon(P.Mounts[j]);
          try
            if St.Count = 0 then Continue;
            S := Trim(St[0]);
            T := '';
            K := Pos('$', S);
            while K > 0 do
            begin
              T := T + RelOrKeep(Trim(Copy(S, 1, K - 1))) + '$';
              S := Trim(Copy(S, K + 1, MaxInt));
              K := Pos('$', S);
            end;
            T := T + RelOrKeep(Trim(S));
            if T <> St[0] then
            begin
              St[0] := T;
              P.Mounts[j] := JoinSemicolon(St);
              Changed := True;
            end;
          finally
            St.Free;
          end;
        end;

        if Changed then
        begin
          P.SaveToFile(Files[i]);
          Inc(AChanged);
        end;
      finally
        P.Free;
      end;
    end;
    Result := True;
  finally
    Files.Free;
  end;
end;

function ServiceCreateChecksums(const AProfilesDir: string;
  out AProcessed: Integer): Boolean;
var
  Files: TStringList;
  i: Integer;
  P: TGameProfile;
  AbsPath, Sum: string;
  Changed: Boolean;
begin
  Result := False;
  AProcessed := 0;
  Files := ProfFiles(AProfilesDir);
  try
    for i := 0 to Files.Count - 1 do
    begin
      P := TGameProfile.Create;
      try
        if not P.LoadFromFile(Files[i]) then Continue;
        Changed := False;
        if Trim(P.GameExe) <> '' then
        begin
          AbsPath := P.ResolvePath(P.GameExe);
          Sum := FileMD5Hex(AbsPath);
          if (Sum <> '') and not SameText(Sum, Trim(P.GameExeMD5)) then
          begin
            P.GameExeMD5 := Sum;
            Changed := True;
          end;
        end;
        if Trim(P.SetupExe) <> '' then
        begin
          AbsPath := P.ResolvePath(P.SetupExe);
          Sum := FileMD5Hex(AbsPath);
          if (Sum <> '') and not SameText(Sum, Trim(P.SetupExeMD5)) then
          begin
            P.SetupExeMD5 := Sum;
            Changed := True;
          end;
        end;
        if Changed then
        begin
          P.SaveToFile(Files[i]);
          Inc(AProcessed);
        end;
      finally
        P.Free;
      end;
    end;
    Result := True;
  finally
    Files.Free;
  end;
end;

function ServiceCreateFolders(const AProfilesDir: string;
  ACapture: Boolean; out ACreated: Integer): Boolean;
var
  Files: TStringList;
  i: Integer;
  P: TGameProfile;
  Folder: string;
begin
  Result := False;
  ACreated := 0;
  Files := ProfFiles(AProfilesDir);
  try
    for i := 0 to Files.Count - 1 do
    begin
      P := TGameProfile.Create;
      try
        if not P.LoadFromFile(Files[i]) then Continue;
        if ACapture then
          Folder := P.CaptureDir
        else
          Folder := P.DataDir;
        if Trim(Folder) = '' then Continue;
        Folder := IncludeTrailingPathDelimiter(P.ResolvePath(Folder));
        if (Folder <> '') and (not DirectoryExists(Folder)) then
          if ForceDirectories(Folder) then
            Inc(ACreated);
      finally
        P.Free;
      end;
    end;
    Result := True;
  finally
    Files.Free;
  end;
end;

function ServiceClearThumbnailCache: Integer;
var
  CacheDir: string;
begin
  CacheDir := FindProgramDir + 'Cache' + PathDelim + 'thumbs' + PathDelim;
  Result := DeleteByMask(CacheDir, '*.png');
end;

end.
