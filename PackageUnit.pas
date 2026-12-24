unit PackageUnit;

{ DFR zip packages (G6) - counterpart of oracle ZipPackageUnit
  BuildZipPackage/ImportZipPackage (simplified):
  package = .zip with .prof in root and game files under
  BaseDir-relative paths (e.g. VirtualHD/<game>/...).
  Installation extracts into BaseDir and registers the profile in
  the profiles folder. Online repositories/PackageDB from oracle
  were not ported (local packages); generated .conf is not
  packed (it is created on launch from profile). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, GameProfileUnit;

{ Creates package from profile: prof (clone for the file) + all files
  of DataDir folder (recursively) or of GameExe file folder.
  Paths in profile must be relative to profile's BaseDir
  (otherwise error). }
function CreateGamePackage(AProfile: TGameProfile;
  const AZipPath: string; out AError: string): Boolean;
{ Installs package: extracts into ABaseDir, copies prof into
  AProfilesDir (unique name), returns loaded profile
  (ownership passes to caller) or nil with AError. }
function InstallGamePackage(const AZipPath, AProfilesDir,
  ABaseDir: string; out AError: string): TGameProfile;

implementation

uses
  ZipManagerUnit, ShortcutUnit, PrgSetupUnit, LanguageSetupUnit;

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
    AError := LangStr('LazDFend', 'ErrNoProfileSelected', 'No profile selected.');
    Exit;
  end;
  Base := AProfile.BaseDir;
  { Game folder: DataDir, otherwise GameExe file folder }
  GameDir := '';
  if Trim(AProfile.DataDir) <> '' then
    GameDir := AProfile.ResolvePath(AProfile.DataDir);
  if (GameDir = '') and (Trim(AProfile.GameExe) <> '') then
    GameDir := ExtractFilePath(AProfile.ResolvePath(AProfile.GameExe));
  if (GameDir = '') or (not DirectoryExists(GameDir)) then
  begin
    AError := Format(LangStr('LazDFend', 'PackageGameFolderNotFound',
      'Game folder not found: %s'), [GameDir]);
    Exit;
  end;
  { Paths must be relative to BaseDir (oracle) }
  if Base = '' then Base := FindProgramDir;
  if not SameText(Copy(NormSl(GameDir), 1,
      Length(NormSl(IncludeTrailingPathDelimiter(Base)))),
      NormSl(IncludeTrailingPathDelimiter(Base))) then
  begin
    AError := Format(LangStr('LazDFend', 'PackageGameFolderOutsideBase',
      'Game folder is outside the base folder and cannot be packed: %s'), [GameDir]);
    Exit;
  end;

  Files := TStringList.Create;
  Clone := nil;
  ProfTemp := '';
  try
    ListFilesRecursive(GameDir, Files);
    { Profile for package: clone with saved (relative) paths,
      file in temp folder under its own name }
    ProfTemp := GetTempDir + 'lazdfend-pkg-' +
      MakeFileSysOKName(AProfile.Name) + '.prof';
    if (AProfile.ProfileFile <> '') and FileExists(AProfile.ProfileFile) then
    begin
      { copy of original file preserves passthrough keys too }
      if not CopyFileBytes(AProfile.ProfileFile, ProfTemp) then
      begin
        AError := LangStr('LazDFend', 'PackageCouldNotCopyProfile',
          'Could not copy profile for packaging.');
        Exit;
      end;
    end
    else
    begin
      Clone := AProfile.Clone;
      if not Clone.SaveToFile(ProfTemp) then
      begin
        AError := LangStr('LazDFend', 'PackageCouldNotWriteProfile',
          'Could not write profile for packaging.');
        Exit;
      end;
    end;
    Files.Add(ProfTemp);
    if not ZipCreate(AZipPath, Files, Base) then
    begin
      AError := Format(LangStr('LazDFend', 'PackageCouldNotCreateFile',
        'Could not create package file: %s'), [AZipPath]);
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
    AError := Format(LangStr('LazDFend', 'PackageFileNotFound',
      'Package file not found: %s'), [AZipPath]);
    Exit;
  end;
  TmpDir := GetTempDir + 'lazdfend-pkgin-' + IntToStr(GetTickCount64) + PathDelim;
  try
    if not ZipExtractAll(AZipPath, TmpDir) then
    begin
      AError := Format(LangStr('LazDFend', 'PackageCouldNotExtract',
        'Could not extract package: %s'), [AZipPath]);
      Exit;
    end;
    ProfFile := FindProfInRoot(TmpDir);
    if ProfFile = '' then
    begin
      AError := LangStr('LazDFend', 'PackageNoProfInPackage',
        'No .prof profile found in package.');
      Exit;
    end;
    { Destination prof file: copy of temp prof (FIni is bound to
      destination; passthrough keys are preserved) }
    DestProfFile := '';
    P := nil;
    try
      P := TGameProfile.Create;
      { name is determined after loading (Name from prof is needed);
        here we only load temp prof then copy it below }
      if not P.LoadFromFile(ProfFile) then
      begin
        AError := LangStr('LazDFend', 'PackageCouldNotLoadProfile',
          'Could not load profile from package.');
        P.Free;
        Exit;
      end;
      P.BaseDir := ABaseDir;
      { Game folder from profile (relative path to BaseDir) }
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
      { Absolute (e.g. Windows) paths in profile -> relative }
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
      { Unique prof file name in profiles folder + copy
        of temp prof to destination (FIni is re-bound by loading) }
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
        AError := LangStr('LazDFend', 'PackageCouldNotSaveInstalledProfile',
          'Could not save installed profile.');
        P.Free;
        Exit;
      end;
      P.Free;
      P := TGameProfile.Create;
      if not P.LoadFromFile(DestProfFile) then
      begin
        AError := LangStr('LazDFend', 'PackageCouldNotLoadInstalledProfile',
          'Could not load installed profile.');
        P.Free;
        Exit;
      end;
      P.BaseDir := ABaseDir;
      if not P.SaveToFile(DestProfFile) then
      begin
        AError := LangStr('LazDFend', 'PackageCouldNotSaveInstalledProfile',
          'Could not save installed profile.');
        P.Free;
        Exit;
      end;
      Result := P;
    except
      on E: Exception do
      begin
        AError := Format(LangStr('LazDFend', 'InstallFailed',
          'Install failed: %s'), [E.Message]);
        if P <> nil then P.Free;
        Result := nil;
      end;
    end;
  finally
    DeleteFolderTree(TmpDir);
  end;
end;

end.
