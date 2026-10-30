unit PackageUnit;

{ DFR zip paketi (G6) - pandan oracle ZipPackageUnit
  BuildZipPackage/ImportZipPackage (pojednostavljeno):
  paket = .zip sa .prof u korijenu i fajlovima igre pod
  BaseDir-relativnim putanjama (npr. VirtualHD/<igra>/...).
  Instalacija raspakuje u BaseDir i registruje profil u
  folder profila. Online repositories/PackageDB iz oraclea
  nisu preneseni (lokalni paketi); generisani .conf se ne
  pakuje (pravi se pri pokretanju iz profila). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, GameProfileUnit;

{ Pravi paket od profila: prof (klon za fajl) + svi fajlovi
  DataDir foldera (rekurzivno) ili foldera GameExe fajla.
  Putanje u profu moraju biti relativne u odnosu na BaseDir
  profila (inace greska). }
function CreateGamePackage(AProfile: TGameProfile;
  const AZipPath: string; out AError: string): Boolean;
{ Instalira paket: raspakuje u ABaseDir, kopira prof u
  AProfilesDir (jedinstveno ime), vraca ucitan profil
  (vlasnistvo prelazi na pozivaoca) ili nil uz AError. }
function InstallGamePackage(const AZipPath, AProfilesDir,
  ABaseDir: string; out AError: string): TGameProfile;

implementation

uses
  ZipManagerUnit, ShortcutUnit, PrgSetupUnit;

function NormSl(const S: string): string;
begin
  Result := StringReplace(S, '\', '/', [rfReplaceAll]);
end;

function IsAbsPath(const S: string): Boolean;
begin
  Result := (S <> '') and ((S[1] = '/') or
    ((Length(S) > 1) and (S[2] = ':')));
end;

procedure ListFilesRecursive(const ADir: string; AFiles: TStringList);
var
  Rec: TSearchRec;
  Base: string;
begin
  Base := IncludeTrailingPathDelimiter(ADir);
  if FindFirst(Base + '*', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Attr and faDirectory) = 0 then
        AFiles.Add(Base + Rec.Name);
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
  if FindFirst(Base + '*', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Attr and faDirectory) <> 0 then
        if (Rec.Name <> '.') and (Rec.Name <> '..') then
          ListFilesRecursive(Base + Rec.Name, AFiles);
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
end;

procedure DeleteFolderTree(const ADir: string);
var
  Rec: TSearchRec;
  Base: string;
  Names: TStringList;
  i: Integer;
begin
  Base := IncludeTrailingPathDelimiter(ADir);
  Names := TStringList.Create;
  try
    if FindFirst(Base + '*', faAnyFile, Rec) = 0 then
    try
      repeat
        if (Rec.Attr and faDirectory) <> 0 then
        begin
          if (Rec.Name <> '.') and (Rec.Name <> '..') then
            DeleteFolderTree(Base + Rec.Name);
        end
        else
          Names.Add(Base + Rec.Name);
      until FindNext(Rec) <> 0;
    finally
      FindClose(Rec);
    end;
    for i := 0 to Names.Count - 1 do
      SysUtils.DeleteFile(Names[i]);
    RemoveDir(Base);
  finally
    Names.Free;
  end;
end;

function CopyFolderContents(const ASrc, ADest: string): Boolean;
var
  Files: TStringList;
  i: Integer;
  Rel, DestFile: string;
  MS: TMemoryStream;
begin
  Result := False;
  Files := TStringList.Create;
  try
    ListFilesRecursive(ASrc, Files);
    for i := 0 to Files.Count - 1 do
    begin
      Rel := Copy(Files[i], Length(IncludeTrailingPathDelimiter(ASrc)) + 1, MaxInt);
      DestFile := IncludeTrailingPathDelimiter(ADest) + Rel;
      ForceDirectories(ExtractFilePath(DestFile));
      MS := TMemoryStream.Create;
      try
        try
          MS.LoadFromFile(Files[i]);
          MS.SaveToFile(DestFile);
        except
          Exit;
        end;
      finally
        MS.Free;
      end;
    end;
    Result := True;
  finally
    Files.Free;
  end;
end;

function CopyFileBytes(const ASrc, ADest: string): Boolean;
var
  MS: TMemoryStream;
begin
  Result := False;
  ForceDirectories(ExtractFilePath(ADest));
  MS := TMemoryStream.Create;
  try
    try
      MS.LoadFromFile(ASrc);
      MS.SaveToFile(ADest);
      Result := True;
    except
      Result := False;
    end;
  finally
    MS.Free;
  end;
end;

function CreateGamePackage(AProfile: TGameProfile;
  const AZipPath: string; out AError: string): Boolean;
var
  Files: TStringList;
  GameDir, ProfTemp, Base: string;
  Clone: TGameProfile;
begin
  Result := False;
  AError := '';
  if AProfile = nil then
  begin
    AError := 'No profile selected.';
    Exit;
  end;
  Base := AProfile.BaseDir;
  { Folder igre: DataDir, inace folder GameExe fajla }
  GameDir := '';
  if Trim(AProfile.DataDir) <> '' then
    GameDir := AProfile.ResolvePath(AProfile.DataDir);
  if (GameDir = '') and (Trim(AProfile.GameExe) <> '') then
    GameDir := ExtractFilePath(AProfile.ResolvePath(AProfile.GameExe));
  if (GameDir = '') or (not DirectoryExists(GameDir)) then
  begin
    AError := 'Game folder not found: ' + GameDir;
    Exit;
  end;
  { Putanje moraju biti relativne u odnosu na BaseDir (oracle) }
  if Base = '' then Base := FindProgramDir;
  if not SameText(Copy(NormSl(GameDir), 1,
      Length(NormSl(IncludeTrailingPathDelimiter(Base)))),
      NormSl(IncludeTrailingPathDelimiter(Base))) then
  begin
    AError := 'Game folder is outside the base folder and cannot be packed: ' +
      GameDir;
    Exit;
  end;

  Files := TStringList.Create;
  Clone := nil;
  ProfTemp := '';
  try
    ListFilesRecursive(GameDir, Files);
    { Prof za paket: klon sa sacuvanim (relativnim) putanjama,
      fajl u temp folderu pod svojim imenom }
    ProfTemp := GetTempDir + 'lazdfend-pkg-' +
      MakeFileSysOKName(AProfile.Name) + '.prof';
    if (AProfile.ProfileFile <> '') and FileExists(AProfile.ProfileFile) then
    begin
      { kopija originalnog fajla cuva i passthrough kljuceve }
      if not CopyFileBytes(AProfile.ProfileFile, ProfTemp) then
      begin
        AError := 'Could not copy profile for packaging.';
        Exit;
      end;
    end
    else
    begin
      Clone := AProfile.Clone;
      if not Clone.SaveToFile(ProfTemp) then
      begin
        AError := 'Could not write profile for packaging.';
        Exit;
      end;
    end;
    Files.Add(ProfTemp);
    if not ZipCreate(AZipPath, Files, Base) then
    begin
      AError := 'Could not create package file: ' + AZipPath;
      Exit;
    end;
    Result := True;
  finally
    if ProfTemp <> '' then SysUtils.DeleteFile(ProfTemp);
    Clone.Free;
    Files.Free;
  end;
end;

function FindProfInRoot(const ADir: string): string;
var
  Rec: TSearchRec;
  Base: string;
begin
  Result := '';
  Base := IncludeTrailingPathDelimiter(ADir);
  if FindFirst(Base + '*.prof', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Attr and faDirectory) = 0 then
      begin
        Result := Base + Rec.Name;
        Exit;
      end;
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
end;

function InstallGamePackage(const AZipPath, AProfilesDir,
  ABaseDir: string; out AError: string): TGameProfile;
var
  TmpDir, ProfFile, DestProfFile, RelGameDir, ExecBase, DestDir, SafeName: string;
  P: TGameProfile;
  i, N: Integer;
  St: TStringList;
begin
  Result := nil;
  AError := '';
  if not FileExists(AZipPath) then
  begin
    AError := 'Package file not found: ' + AZipPath;
    Exit;
  end;
  TmpDir := GetTempDir + 'lazdfend-pkgin-' + IntToStr(GetTickCount64) + PathDelim;
  try
    if not ZipExtractAll(AZipPath, TmpDir) then
    begin
      AError := 'Could not extract package: ' + AZipPath;
      Exit;
    end;
    ProfFile := FindProfInRoot(TmpDir);
    if ProfFile = '' then
    begin
      AError := 'No .prof profile found in package.';
      Exit;
    end;
    { Odredišni prof fajl: kopija temp profa (FIni se veže za
      odredište; passthrough ključevi se čuvaju) }
    DestProfFile := '';
    P := nil;
    try
      P := TGameProfile.Create;
      { ime se određuje poslije učitavanja (treba Name iz profa);
        ovdje samo učitavamo temp prof pa ga kopiramo dolje }
      if not P.LoadFromFile(ProfFile) then
      begin
        AError := 'Could not load profile from package.';
        P.Free;
        Exit;
      end;
      P.BaseDir := ABaseDir;
      { Folder igre iz profa (relativna putanja u odnosu na BaseDir) }
      RelGameDir := '';
      if Trim(P.DataDir) <> '' then
        RelGameDir := NormSl(P.DataDir)
      else if Trim(P.GameExe) <> '' then
        RelGameDir := NormSl(ExtractFilePath(P.GameExe));
      RelGameDir := StringReplace(RelGameDir, '/', PathDelim, [rfReplaceAll]);
      while (Length(RelGameDir) > 0) and
            ((RelGameDir[1] = '.') or (RelGameDir[1] = PathDelim)) do
        Delete(RelGameDir, 1, 1);
      if RelGameDir <> '' then
      begin
        DestDir := IncludeTrailingPathDelimiter(ABaseDir) + RelGameDir;
        if DirectoryExists(TmpDir + RelGameDir) then
          CopyFolderContents(TmpDir + RelGameDir, DestDir)
        else if DirectoryExists(TmpDir) then
          CopyFolderContents(TmpDir, DestDir);
      end;
      { Apsolutne (npr. Windows) putanje u profu -> relativne }
      ExecBase := ExtractFileName(P.GameExe);
      if ExecBase <> '' then
      begin
        if IsAbsPath(P.GameExe) or (Pos(PathDelim, P.GameExe) = 0) then
        begin
          if RelGameDir <> '' then
            P.GameExe := '.' + PathDelim + RelGameDir + ExecBase
          else
            P.GameExe := ExecBase;
        end;
        if Trim(P.DataDir) = '' then
          P.DataDir := '.' + PathDelim + RelGameDir;
      end;
      if Trim(P.SetupExe) <> '' then
        P.SetupExe := ExtractFileName(P.SetupExe);
      for i := 0 to P.Mounts.Count - 1 do
      begin
        St := TStringList.Create;
        try
          St.Delimiter := ';';
          St.StrictDelimiter := True;
          St.DelimitedText := P.Mounts[i];
          if (St.Count > 0) and IsAbsPath(Trim(St[0])) and
             (RelGameDir <> '') then
            St[0] := '.' + PathDelim + RelGameDir;
          P.Mounts[i] := St.DelimitedText;
        finally
          St.Free;
        end;
      end;
      { Jedinstveno ime prof fajla u folderu profila + kopija
        temp profa na odredište (FIni se ponovo veže učitavanjem) }
      SafeName := MakeFileSysOKName(P.Name);
      if SafeName = '' then SafeName := 'game';
      ForceDirectories(AProfilesDir);
      DestProfFile := IncludeTrailingPathDelimiter(AProfilesDir) + SafeName + '.prof';
      N := 2;
      while FileExists(DestProfFile) do
      begin
        DestProfFile := IncludeTrailingPathDelimiter(AProfilesDir) + SafeName +
          ' (' + IntToStr(N) + ').prof';
        Inc(N);
      end;
      if not CopyFileBytes(ProfFile, DestProfFile) then
      begin
        AError := 'Could not save installed profile.';
        P.Free;
        Exit;
      end;
      P.Free;
      P := TGameProfile.Create;
      if not P.LoadFromFile(DestProfFile) then
      begin
        AError := 'Could not load installed profile.';
        P.Free;
        Exit;
      end;
      P.BaseDir := ABaseDir;
      if not P.SaveToFile(DestProfFile) then
      begin
        AError := 'Could not save installed profile.';
        P.Free;
        Exit;
      end;
      Result := P;
    except
      on E: Exception do
      begin
        AError := 'Install failed: ' + E.Message;
        if P <> nil then P.Free;
        Result := nil;
      end;
    end;
  finally
    DeleteFolderTree(TmpDir);
  end;
end;

end.
