unit ImageProfileUnit;

{ Image from profile core (without LCL/UI) - counterpart of oracle
  MakeBootImageFromProfileFormUnit.pas: from a DOSBox profile it creates
  a bootable FreeDOS harddisk image with a copy of the game folder and
  ExtraDirs, an autoexec that starts the game + finalization, and
  returns a new profile copy that starts that image. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, GameProfileUnit;

type
  { User confirmation (Yes/No); nil = skip the dialog and continue
    (for headless tests). }
  TConfirmTextFunc = function(const AMsg: string): Boolean;

function MakeBootImageFromProfileForGame(Game: TGameProfile;
  const AProfileBaseDir: string; AFreeSizeMB: Integer;
  AMemoryManager: Boolean; Confirm: TConfirmTextFunc;
  out NewProfile: TGameProfile; out Error: string): Boolean;

implementation

uses
  PrgSetupUnit, LanguageSetupUnit, CreateImageToolsUnit, DosBoxUnit;

function NormalizeSlashes(const S: string): string;
begin
  Result := StringReplace(S, '\', '/', [rfReplaceAll]);
end;

function IsDirectSubDir(const AParent, ATestDir: string): Boolean;
var
  P, T, Rem: string;
begin
  Result := False;
  P := IncludeTrailingPathDelimiter(
    ExcludeTrailingPathDelimiter(NormalizeSlashes(AParent)));
  T := IncludeTrailingPathDelimiter(
    ExcludeTrailingPathDelimiter(NormalizeSlashes(ATestDir)));
  if (P = '') or (T = '') or (Length(T) <= Length(P)) then Exit;
  if not SameText(Copy(T, 1, Length(P)), P) then Exit;
  Rem := Copy(T, Length(P) + 1, MaxInt);
  Rem := ExcludeTrailingPathDelimiter(Rem);
  Result := (Rem <> '') and (Pos('/', Rem) = 0);
end;

procedure CalcDestDirs(SourceDirs, DestDirs: TStringList);
var
  i, j: Integer;
  S, T: string;
begin
  for i := 0 to SourceDirs.Count - 1 do
  begin
    T := NormalizeSlashes(SourceDirs[i]);
    T := ExcludeTrailingPathDelimiter(T);
    T := ExtractFileName(T);
    S := '';
    for j := 1 to Length(T) do
    begin
      if T[j] <> ' ' then S := S + T[j];
      if Length(S) >= 8 then Break;
    end;
    if S = '' then S := 'FOLDER';
    T := UpperCase(S);
    S := T;
    j := 1;
    while DestDirs.IndexOf(S) >= 0 do
    begin
      S := '~' + IntToStr(j);
      S := Copy(T, 1, 8 - Length(S)) + S;
      Inc(j);
    end;
    DestDirs.Add(S);
  end;
end;

function EncodeExtraDirs(const S: string): string;
begin
  Result := StringReplace(Trim(S), ';', '<semicolon>', [rfReplaceAll]);
end;

function GetFoldersToCopy(Game: TGameProfile; SourceDirs,
  DestDirs: TStringList; Confirm: TConfirmTextFunc): Boolean;
var
  GameDir, GamesDirAbs, S: string;
  ExtraDirs: TStringList;
  i: Integer;
begin
  Result := False;
  GameDir := IncludeTrailingPathDelimiter(ExtractFilePath(
    NormalizeSlashes(Game.ResolvePath(Game.GameExe))));
  if PrgSetup <> nil then
    GamesDirAbs := MakeAbsPath(PrgSetup.GamesDir, PrgSetup.BaseDir)
  else
    GamesDirAbs := '';
  ExtraDirs := ValueToList(Game.ExtraDirs);
  try
    for i := ExtraDirs.Count - 1 downto 0 do
      if Trim(ExtraDirs[i]) = '' then ExtraDirs.Delete(i);

    if not IsDirectSubDir(GamesDirAbs, GameDir) then
    begin
      if (ExtraDirs.Count > 0) and Assigned(Confirm) then
        if not Confirm(Format(LangStr('ImageFromProfile',
            'Confirmation.GameDirectoryNotInGamesDirectory',
            'The game directory %s is not a direct subdirectory of the games directory %s. In this case the extra directories cannot be added to the image. Do you want to skip the extra directories and continue creating the disk image?'),
            [GameDir, GamesDirAbs])) then
          Exit;
      SourceDirs.Add(GameDir);
      CalcDestDirs(SourceDirs, DestDirs);
    end
    else
    begin
      SourceDirs.Add(GameDir);
      for i := 0 to ExtraDirs.Count - 1 do
      begin
        S := Game.ResolvePath(ExtraDirs[i]);
        if not IsDirectSubDir(GamesDirAbs, S) then
        begin
          if Assigned(Confirm) then
            if not Confirm(Format(LangStr('ImageFromProfile',
                'Confirmation.ExtraDirectoryNotInGamesDirectory',
                'The extra directory %s is not a subdirectory of the games directory %s and therefore cannot be added to the disk image. Do you want to skip this extra directory and continue creating the disk image?'),
                [ExtraDirs[i], GamesDirAbs])) then
              Exit;
        end
        else
          SourceDirs.Add(S);
      end;
      CalcDestDirs(SourceDirs, DestDirs);
    end;
    Result := True;
  finally
    ExtraDirs.Free;
  end;
end;

function MakeImageFile(const SourceDirs, DestDirs: TStringList;
  const ImageFile: string; Game: TGameProfile; const NewGameDir: string;
  FreeSizeMB: Integer; MemoryManager: Boolean): Boolean;
const
  UpgradesWithoutMM = [dicuMakeBootable, dicuKeyboardDriver, dicuMouseDriver,
    dicuEditor, dicuAutoexecAddLines, dicuCopyFolder];
  UpgradesWithMM = [dicuMakeBootable, dicuKeyboardDriver, dicuMouseDriver,
    dicuMemoryManager, dicuEditor, dicuAutoexecAddLines, dicuCopyFolder];
var
  ImageSize, SizeMB: Integer;
  St, St2: TStringList;
  S, T: string;
  p: Integer;
  Upgrades: TDiskImageCreatorUpgrades;
begin
  Result := False;
  if MemoryManager then Upgrades := UpgradesWithMM
  else Upgrades := UpgradesWithoutMM;

  ImageSize := DiskImageCreatorUpgradeSize(True, Upgrades, SourceDirs,
    FreeSizeMB);
  SizeMB := ImageSize div 1024 div 1024 + 1;
  if not DiskImageCreatorHD(SizeMB, ImageFile, True) then Exit;

  St := TStringList.Create;
  try
    if Trim(Game.Autoexec) <> '' then
    begin
      St2 := TStringList.Create;
      try
        St2.Text := Game.Autoexec;
        St.AddStrings(St2);
      finally
        St2.Free;
      end;
    end;
    S := Trim(NewGameDir);
    while S <> '' do
    begin
      p := Pos('\', S);
      if p = 0 then p := Pos('/', S);
      if p > 0 then
      begin
        T := Trim(Copy(S, 1, p - 1));
        S := Trim(Copy(S, p + 1, MaxInt));
      end
      else
      begin
        T := Trim(S);
        S := '';
      end;
      if T <> '' then St.Add('cd ' + T);
    end;
    St.Add(ExtractFileName(NormalizeSlashes(Game.GameExe)));
    if Trim(Game.AutoexecFinalization) <> '' then
    begin
      St2 := TStringList.Create;
      try
        St2.Text := Game.AutoexecFinalization;
        St.AddStrings(St2);
      finally
        St2.Free;
      end;
    end;
    if Game.SwapMouseButtons then Include(Upgrades, dicuSwapMouseButtons);
    if Game.Force2ButtonMouseMode then
      Include(Upgrades, dicuForce2ButtonMouseMode);
    Result := DiskImageCreatorUpgrade(ImageFile, True, Upgrades,
      SourceDirs, DestDirs, St);
  finally
    St.Free;
  end;
end;

function MakeBootImageFromProfileForGame(Game: TGameProfile;
  const AProfileBaseDir: string; AFreeSizeMB: Integer;
  AMemoryManager: Boolean; Confirm: TConfirmTextFunc;
  out NewProfile: TGameProfile; out Error: string): Boolean;
var
  GameDir, NewGameDir, ImageFileName, NewGameName, BaseName,
    RelImageDir: string;
  i: Integer;
  SourceDirs, DestDirs: TStringList;
begin
  Result := False;
  NewProfile := nil;
  Error := '';
  if Game = nil then
  begin
    Error := LangStr('LazDFend', 'ErrNoProfileSelected', 'No profile selected.');
    Exit;
  end;
  if Trim(Game.GameExe) = '' then
  begin
    Error := LangStr('LazDFend', 'ImageProfileNoProgramFile',
      'The selected profile has no program file.');
    Exit;
  end;

  SourceDirs := TStringList.Create;
  DestDirs := TStringList.Create;
  try
    if not GetFoldersToCopy(Game, SourceDirs, DestDirs, Confirm) then
      Exit;

    GameDir := IncludeTrailingPathDelimiter(ExtractFilePath(
      ExcludeTrailingPathDelimiter(NormalizeSlashes(
        Game.ResolvePath(Game.GameExe)))));
    NewGameDir := ExcludeTrailingPathDelimiter(GameDir) + '-Boot';
    i := 0;
    while ((PrgSetup = nil) or (not PrgSetup.IgnoreDirectoryCollisions)) and
          DirectoryExists(NewGameDir) do
    begin
      Inc(i);
      NewGameDir := ExcludeTrailingPathDelimiter(GameDir) + '-Boot' +
        IntToStr(i);
    end;
    NewGameDir := IncludeTrailingPathDelimiter(NewGameDir);
    if not ForceDirectories(NewGameDir) then
    begin
      Error := Format(LangStr('LazDFend', 'CouldNotCreateFolder',
        'Could not create folder: %s'), [NewGameDir]);
      Exit;
    end;

    BaseName := MakeFileSysOKFolderName(Trim(Game.Name));
    if BaseName = '' then BaseName := 'Game';
    ImageFileName := NewGameDir + BaseName + '-Harddisk.img';
    if not MakeImageFile(SourceDirs, DestDirs, ImageFileName, Game,
      DestDirs[0], AFreeSizeMB, AMemoryManager) then
    begin
      Error := Format(LangStr('LazDFend', 'CouldNotCreateTheImageFile',
        'Could not create the image file:[13][10]%s'), [ImageFileName]);
      Exit;
    end;

    NewGameName := Game.Name + ' (' + LangStr('ImageFromProfile',
      'ProfileNameAdd', 'FreeDOS boot image') + ')';
    NewProfile := Game.Clone;
    try
      NewProfile.Name := NewGameName;
      NewProfile.BaseDir := AProfileBaseDir;
      NewProfile.GameExe := '';
      NewProfile.GameExeMD5 := '';
      NewProfile.SetupExe := '';
      NewProfile.SetupExeMD5 := '';
      NewProfile.GameParameters := '';
      NewProfile.SetupParameters := '';
      NewProfile.Autoexec := '';
      NewProfile.AutoexecFinalization := '';
      NewProfile.DataDir := '';
      for i := 0 to 49 do
      begin
        NewProfile.ExtraPrgFile[i] := '';
        NewProfile.ExtraPrgFileParameter[i] := '';
      end;
      NewProfile.Mounts.Clear;
      NewProfile.Mounts.Add(MakeRelPath(ImageFileName, AProfileBaseDir) +
        ';IMAGE;2;;;' + GetGeometryFromFile(ImageFileName));
      NewProfile.AutoexecBootImage := '2';
      RelImageDir := MakeRelPath(IncludeTrailingPathDelimiter(NewGameDir),
        AProfileBaseDir);
      NewProfile.ExtraDirs := EncodeExtraDirs(RelImageDir);
      NewProfile.CaptureDir := MakeProfileCaptureDir(NewGameName,
        AProfileBaseDir);
      NewProfile.ProfileFile := '';
      Result := True;
    except
      NewProfile.Free;
      NewProfile := nil;
      raise;
    end;
  finally
    SourceDirs.Free;
    DestDirs.Free;
  end;
end;

end.
