unit TransferCopyUnit;

{ Transfer copying - counterpart of oracle TransferFormUnit CopyDir/
  CopyFiles/CopySingleFile/TransferGame/CopyInstallation
  (simplified for our portable layout: the destination is
  always a portable installation, BaseDir = destination folder).
  Pure file logic without GUI (the dialog is in TransferFormUnit). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, GameProfileUnit;

function TransferCopyDirTree(const ASrcDir, ADestDir: string;
  out AError: string): Boolean;
function TransferCopyFile(const ASrc, ADest: string;
  out AError: string): Boolean;
{ Copies a single profile to the destination BaseDir (Confs subfolder +
  all components with relative paths). }
function TransferProfileTo(AProfile: TGameProfile;
  const ADestBase: string; out AError: string): Boolean;
{ Creates a portable installation in ADestDir: exe, DOSBoxStaging,
  Lang, IconSets, IconLibrary, Templates, AutoSetup, Help,
  Settings (ConfOpt.dat + configured LazDFend.ini), marker file. }
function TransferCopyInstallation(const ADestDir: string;
  out AError: string): Boolean;

implementation

uses
  PrgSetupUnit, LanguageSetupUnit;

function CopyStreamFile(const ASrc, ADest: string): Boolean;
var
  InF, OutF: TFileStream;
  Buf: array[0..16383] of Byte;
  N: Integer;
begin
  Result := False;
  try
    InF := TFileStream.Create(ASrc, fmOpenRead);
    try
      OutF := TFileStream.Create(ADest, fmCreate);
      try
        repeat
          N := InF.Read(Buf, SizeOf(Buf));
          if N > 0 then OutF.Write(Buf, N);
        until N < SizeOf(Buf);
        Result := True;
      finally
        OutF.Free;
      end;
    finally
      InF.Free;
    end;
  except
    Result := False;
  end;
end;

function TransferCopyFile(const ASrc, ADest: string;
  out AError: string): Boolean;
begin
  Result := False;
  AError := '';
  if not FileExists(ASrc) then
  begin
    AError := Format(LangStr('Messages', 'CouldNotCopyFile',
      'Could not copy file %s to %s.'), [ASrc, ADest]);
    Exit;
  end;
  if not ForceDirectories(ExtractFilePath(ADest)) then
  begin
    AError := Format(LangStr('Messages', 'CouldNotCreateDir',
      'Could not create folder "%s".'), [ExtractFilePath(ADest)]);
    Exit;
  end;
  Result := CopyStreamFile(ASrc, ADest);
  if not Result then
    AError := Format(LangStr('Messages', 'CouldNotCopyFile',
      'Could not copy file %s to %s.'), [ASrc, ADest]);
end;

function TransferCopyDirTree(const ASrcDir, ADestDir: string;
  out AError: string): Boolean;
var
  Rec: TSearchRec;
  SrcN, DstN: string;
begin
  Result := False;
  AError := '';
  if not ForceDirectories(ADestDir) then
  begin
    AError := Format(LangStr('Messages', 'CouldNotCreateDir',
      'Could not create folder "%s".'), [ADestDir]);
    Exit;
  end;
  if not DirectoryExists(ASrcDir) then
  begin
    Result := True;
    Exit;
  end;
  if FindFirst(IncludeTrailingPathDelimiter(ASrcDir) + '*',
      faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Name = '.') or (Rec.Name = '..') then Continue;
      SrcN := IncludeTrailingPathDelimiter(ASrcDir) + Rec.Name;
      DstN := IncludeTrailingPathDelimiter(ADestDir) + Rec.Name;
      if (Rec.Attr and faDirectory) <> 0 then
      begin
        if not TransferCopyDirTree(SrcN, DstN, AError) then Exit;
      end
      else if not TransferCopyFile(SrcN, DstN, AError) then
        Exit;
    until FindNext(Rec) <> 0;
  finally
    SysUtils.FindClose(Rec);
  end;
  Result := True;
end;

function IsAbsolutePathStr(const S: string): Boolean;
begin
  Result := (Length(S) >= 1) and (S[1] = '/');
  if not Result and (Length(S) >= 3) then
    Result := (S[2] = ':') and ((S[3] = '\') or (S[3] = '/'));
end;

{ Oracle relativity check: MakeRelPath must produce the '.\...' form }
function CheckRelative(const AStored, ASourceBase, AGameName: string;
  out AError: string): Boolean;
var
  Rel: string;
begin
  Rel := MakeRelPath(AStored, ASourceBase);
  Result := not IsAbsolutePathStr(Rel);
  if not Result then
    AError := Format(LangStr('Messages', 'PathNotRelative',
      'The folder %s used in the profile "%s" is not a directory of the %s subtree.'),
      [AStored, AGameName, ASourceBase]);
end;

function CopyRelDir(const AStoredRel: string; const ASourceBase,
  ADestBase: string; out AError: string): Boolean;
var
  Src, Dst: string;
begin
  Src := MakeAbsPath(AStoredRel, ASourceBase);
  Dst := MakeAbsPath(AStoredRel, ADestBase);
  Result := TransferCopyDirTree(Src, Dst, AError);
end;

function CopyRelFile(const AStoredRel: string; const ASourceBase,
  ADestBase: string; out AError: string): Boolean;
var
  Src, Dst: string;
begin
  Src := MakeAbsPath(AStoredRel, ASourceBase);
  Dst := MakeAbsPath(AStoredRel, ADestBase);
  Result := TransferCopyFile(Src, Dst, AError);
end;

function SuffixedStored(const AStored: string; ANum: Integer): string;
var
  Sep: Char;
  Core: string;
begin
  Sep := '\';
  if Pos('/', AStored) > 0 then Sep := '/';
  Core := ExcludeTrailingPathDelimiter(AStored);
  Result := Core + IntToStr(ANum) + Sep;
end;

function TransferProfileTo(AProfile: TGameProfile;
  const ADestBase: string; out AError: string): Boolean;
var
  SourceBase, DestConfs, DestProfFile: string;
  S, TmpStored: string;
  St: TStringList;
  i, Num: Integer;
  DestProf: TGameProfile;
begin
  Result := False;
  AError := '';
  if AProfile = nil then Exit;
  SourceBase := Trim(AProfile.BaseDir);
  if SourceBase = '' then SourceBase := PrgSetup.BaseDir;
  DestConfs := IncludeTrailingPathDelimiter(ADestBase) + 'Confs';
  if not ForceDirectories(DestConfs) then
  begin
    AError := Format(LangStr('Messages', 'CouldNotCreateDir',
      'Could not create folder "%s".'), [DestConfs]);
    Exit;
  end;

  if AProfile.ProfileFile <> '' then
    AProfile.SaveToFile(AProfile.ProfileFile);
  DestProfFile := DestConfs + PathDelim + ExtractFileName(AProfile.ProfileFile);
  Num := 0;
  while FileExists(DestProfFile) do
  begin
    Inc(Num);
    DestProfFile := ChangeFileExt(
      DestConfs + PathDelim + ExtractFileName(AProfile.ProfileFile),
      IntToStr(Num) + '.prof');
  end;
  if not TransferCopyFile(AProfile.ProfileFile, DestProfFile, AError) then
    Exit;

  if SameText(Trim(AProfile.ProfileMode), 'ScummVM') then
  begin
    S := Trim(AProfile.ScummVMGamePath);
    if S <> '' then
    begin
      if not CheckRelative(S, SourceBase, AProfile.Name, AError) then Exit;
      if not CopyRelDir(S, SourceBase, ADestBase, AError) then Exit;
    end;
    S := Trim(AProfile.ScummVMGameZipFile);
    if S <> '' then
    begin
      if not CheckRelative(S, SourceBase, AProfile.Name, AError) then Exit;
      if not CopyRelFile(S, SourceBase, ADestBase, AError) then Exit;
    end;
    S := Trim(AProfile.ScummVMSavePath);
    if S <> '' then
    begin
      if not CheckRelative(S, SourceBase, AProfile.Name, AError) then Exit;
      if not CopyRelDir(S, SourceBase, ADestBase, AError) then Exit;
    end;
  end
  else
  begin
    S := Trim(AProfile.GameExe);
    if Copy(UpperCase(S), 1, 7) = 'DOSBOX:' then S := '';
    if S = '' then
    begin
      S := Trim(AProfile.SetupExe);
      if Copy(UpperCase(S), 1, 7) = 'DOSBOX:' then S := '';
    end;
    if S <> '' then
    begin
      S := ExtractFilePath(S);
      if Trim(S) <> '' then
      begin
        if not CheckRelative(S, SourceBase, AProfile.Name, AError) then Exit;
        if not CopyRelDir(S, SourceBase, ADestBase, AError) then Exit;
      end;
    end;
  end;

  { Capture folder (with collision handling and rewrite in the destination profile) }
  S := Trim(AProfile.CaptureDir);
  if S <> '' then
  begin
    if not CheckRelative(S, SourceBase, AProfile.Name, AError) then Exit;
    TmpStored := S;
    if (PrgSetup = nil) or (not PrgSetup.IgnoreDirectoryCollisions) then
    begin
      Num := 0;
      while DirectoryExists(MakeAbsPath(TmpStored, ADestBase)) do
      begin
        Inc(Num);
        TmpStored := SuffixedStored(S, Num);
      end;
      if Num > 0 then
      begin
        DestProf := TGameProfile.Create;
        try
          if DestProf.LoadFromFile(DestProfFile) then
          begin
            DestProf.CaptureDir := TmpStored;
            DestProf.SaveToFile(DestProfFile);
          end;
        finally
          DestProf.Free;
        end;
      end;
    end;
    if not TransferCopyDirTree(MakeAbsPath(S, SourceBase),
        MakeAbsPath(TmpStored, ADestBase), AError) then Exit;
  end;

  { Icon }
  S := Trim(AProfile.Icon);
  if S <> '' then
  begin
    if ExtractFilePath(S) = '' then
    begin
      if not TransferCopyFile(
          FindProgramDir + 'IconLibrary' + PathDelim + S,
          IncludeTrailingPathDelimiter(ADestBase) + 'IconLibrary' +
            PathDelim + S, AError) then Exit;
    end
    else
    begin
      if not CheckRelative(S, SourceBase, AProfile.Name, AError) then Exit;
      if not CopyRelFile(S, SourceBase, ADestBase, AError) then Exit;
    end;
  end;

  { Data folder (like capture) }
  S := Trim(AProfile.DataDir);
  if S <> '' then
  begin
    if not CheckRelative(S, SourceBase, AProfile.Name, AError) then Exit;
    TmpStored := S;
    if (PrgSetup = nil) or (not PrgSetup.IgnoreDirectoryCollisions) then
    begin
      Num := 0;
      while DirectoryExists(MakeAbsPath(TmpStored, ADestBase)) do
      begin
        Inc(Num);
        TmpStored := SuffixedStored(S, Num);
      end;
      if Num > 0 then
      begin
        DestProf := TGameProfile.Create;
        try
          if DestProf.LoadFromFile(DestProfFile) then
          begin
            DestProf.DataDir := TmpStored;
            DestProf.SaveToFile(DestProfFile);
          end;
        finally
          DestProf.Free;
        end;
      end;
    end;
    if not TransferCopyDirTree(MakeAbsPath(S, SourceBase),
        MakeAbsPath(TmpStored, ADestBase), AError) then Exit;
  end;

  { Extra files }
  St := TStringList.Create;
  try
    St.Delimiter := ';';
    St.StrictDelimiter := True;
    St.DelimitedText := AProfile.IniReadString('Extra', 'ExtraFiles', '');
    for i := 0 to St.Count - 1 do
      if Trim(St[i]) <> '' then
      begin
        if not CopyRelFile(Trim(St[i]), SourceBase, ADestBase, AError) then
          Exit;
      end;
  finally
    St.Free;
  end;

  { Extra dirs }
  St := TStringList.Create;
  try
    St.Delimiter := ';';
    St.StrictDelimiter := True;
    St.DelimitedText := AProfile.IniReadString('Extra', 'ExtraDirs', '');
    for i := 0 to St.Count - 1 do
      if Trim(St[i]) <> '' then
      begin
        if not CopyRelDir(Trim(St[i]), SourceBase, ADestBase, AError) then
          Exit;
      end;
  finally
    St.Free;
  end;

  { Mount files/folders }
  for i := 0 to AProfile.Mounts.Count - 1 do
  begin
    S := Trim(AProfile.Mounts[i]);
    if S = '' then Continue;
    if Pos(';', S) > 0 then
      S := Trim(Copy(S, 1, Pos(';', S) - 1));
    if S = '' then Continue;
    if not CheckRelative(S, SourceBase, AProfile.Name, AError) then Exit;
    if FileExists(MakeAbsPath(S, SourceBase)) then
    begin
      if not CopyRelFile(S, SourceBase, ADestBase, AError) then Exit;
    end
    else if DirectoryExists(MakeAbsPath(S, SourceBase)) then
    begin
      if not CopyRelDir(S, SourceBase, ADestBase, AError) then Exit;
    end;
  end;

  Result := True;
end;

function TransferCopyInstallation(const ADestDir: string;
  out AError: string): Boolean;
var
  SrcRoot, DestRoot: string;
  NewSetup: TPrgSetup;
  DestIni: string;
  Marker: TStringList;
  i: Integer;
  Dirs: TStringList;

  function Need(const ADir: string): Boolean;
  begin
    Result := ForceDirectories(ADir);
    if not Result then
      AError := Format(LangStr('Messages', 'CouldNotCreateDir',
        'Could not create folder "%s".'), [ADir]);
  end;

begin
  Result := False;
  AError := '';
  SrcRoot := FindProgramDir;
  DestRoot := IncludeTrailingPathDelimiter(ADestDir);
  if not Need(DestRoot) then Exit;
  if not Need(DestRoot + 'Settings' + PathDelim) then Exit;
  if not Need(DestRoot + 'Confs' + PathDelim) then Exit;
  if not Need(DestRoot + 'VirtualHD' + PathDelim) then Exit;
  if not Need(DestRoot + 'Capture' + PathDelim) then Exit;
  if not Need(DestRoot + 'GameData' + PathDelim) then Exit;

  { exe }
  if not TransferCopyFile(ParamStr(0),
      DestRoot + ExtractFileName(ParamStr(0)), AError) then Exit;

  { program folders as a whole }
  Dirs := TStringList.Create;
  try
    Dirs.Add('DOSBoxStaging');
    Dirs.Add('Lang');
    Dirs.Add('IconSets');
    Dirs.Add('IconLibrary');
    Dirs.Add('Templates');
    Dirs.Add('AutoSetup');
    Dirs.Add('Help');
    for i := 0 to Dirs.Count - 1 do
      if DirectoryExists(SrcRoot + Dirs[i]) then
        if not TransferCopyDirTree(SrcRoot + Dirs[i],
            DestRoot + Dirs[i], AError) then Exit;
  finally
    Dirs.Free;
  end;

  { Settings files }
  if FileExists(SrcRoot + 'Settings' + PathDelim + 'ConfOpt.dat') then
    if not TransferCopyFile(SrcRoot + 'Settings' + PathDelim + 'ConfOpt.dat',
        DestRoot + 'Settings' + PathDelim + 'ConfOpt.dat', AError) then Exit;
  if FileExists(SrcRoot + 'SearchLinks.txt') then
    if not TransferCopyFile(SrcRoot + 'SearchLinks.txt',
        DestRoot + 'Settings' + PathDelim + 'SearchLinks.txt', AError) then Exit;
  if FileExists(SrcRoot + 'Links.txt') then
    if not TransferCopyFile(SrcRoot + 'Links.txt',
        DestRoot + 'Settings' + PathDelim + 'Links.txt', AError) then Exit;

  { LazDFend.ini with redirected paths }
  DestIni := DestRoot + 'Settings' + PathDelim + 'LazDFend.ini';
  if FileExists(SrcRoot + 'LazDFend.ini') then
  begin
    if not TransferCopyFile(SrcRoot + 'LazDFend.ini', DestIni, AError) then
      Exit;
    NewSetup := TPrgSetup.Create(DestIni);
    try
      NewSetup.Load;
      NewSetup.BaseDir := DestRoot;
      NewSetup.GamesDir := DestRoot + 'VirtualHD' + PathDelim;
      NewSetup.DefaultDataDir := DestRoot + 'GameData' + PathDelim;
      NewSetup.CaptureDefaultPath := DestRoot + 'Capture' + PathDelim;
      if NewSetup.DOSBoxSettingsCount > 0 then
        NewSetup.DOSBoxSettings[0].Location := '';
      NewSetup.Save;
    finally
      NewSetup.Free;
    end;
  end;

  { Portable marker (oracle OperationModeConfig) }
  Marker := TStringList.Create;
  try
    Marker.Add('PORTABLEMODE');
    try
      Marker.SaveToFile(DestRoot +
        ChangeFileExt(ExtractFileName(ParamStr(0)), '.dat'));
    except
      AError := Format(LangStr('Messages', 'CouldNotSaveFile',
        'Could not save file %s.'), [DestRoot]);
      Exit;
    end;
  finally
    Marker.Free;
  end;

  Result := True;
end;

end.
