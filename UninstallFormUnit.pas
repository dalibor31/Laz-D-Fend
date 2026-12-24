unit UninstallFormUnit;

{ Profile uninstall - oracle UninstallFormUnit.pas +
  UninstallSelectFormUnit.pas counterpart (DeinstallGame/DeinstallSelectGame
  language sections):
  - UninstallProfile: dialog (Delete record only / Uninstall
    with checklist of components: program folder, capture folder,
    data folder, icon, extra files/dirs, mount files/folders
    not shared by another profile)
  - UninstallMultipleProfiles: profile selection + actions
    (record only / + program folder / + all / ask per profile)
  Deletion goes through the recycle bin according to DeleteToRecycleBin bits
  (ftProfile=bit3, ftUninstall=bit4 in the oracle enum) with
  DeleteOnlyInBaseDir protection. Forms are built in code. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, CheckLst, GameProfileUnit;

{ Returns True when the profile record has been deleted (the caller should
  remove it from the profile list). For Windows-mode profiles it always
  only deletes the record (oracle 4006 branch). }
function UninstallProfile(AOwner: TComponent; AProfiles: TList;
  AProfile: TGameProfile): Boolean;
{ Multiple dialog; modifies the AProfiles list itself (removes the
  deleted profiles from it). Returns True when any profile was deleted. }
function TrashPathExternal(const APath: string): Boolean;
function UninstallMultipleProfiles(AOwner: TComponent;
  AProfiles: TList): Boolean;

implementation

uses
  PrgSetupUnit, LanguageSetupUnit, DialogIconsUnit, LclIntf, Process
{$IFDEF WINDOWS}
  , Windows, ShellAPI
{$ENDIF}
  ;

type
  TUninstallKind = (ukRecord, ukProgramDir, ukFile, ukFolder);

  { One checklist item }
  TUninstallItem = class
    Caption: string;
    Path: string;
    Kind: TUninstallKind;
  end;

{ --- shared helpers --- }

function Up(const S: string): string;
begin
  Result := UpperCase(S);
end;

function DirOf(const APath: string): string;
var
  Abs: string;
begin
  Result := '';
  if Trim(APath) = '' then Exit;
  if PrgSetup <> nil then
    Abs := MakeAbsPath(APath, PrgSetup.BaseDir)
  else
    Abs := APath;
  if DirectoryExists(Abs) then
    Result := ExtractFilePath(IncludeTrailingPathDelimiter(Abs))
  else
    Result := ExtractFilePath(Abs);
end;

function IsUnderDir(const APath, ADir: string): Boolean;
var
  P, D: string;
begin
  P := Up(IncludeTrailingPathDelimiter(ExpandFileName(APath)));
  D := Up(IncludeTrailingPathDelimiter(ExpandFileName(ADir)));
  Result := Copy(P, 1, Length(D)) = D;
end;

function SameDir(const A, B: string): Boolean;
begin
  Result := (Trim(A) <> '') and (Trim(B) <> '') and
    (Up(IncludeTrailingPathDelimiter(ExpandFileName(A))) =
     Up(IncludeTrailingPathDelimiter(ExpandFileName(B))));
end;

function ValList(const S: string): TStringList;
var
  P: Integer;
  Rest, Tok: string;
begin
  Result := TStringList.Create;
  Rest := S;
  while Rest <> '' do
  begin
    P := Pos(';', Rest);
    if P = 0 then
    begin
      Tok := Trim(Rest);
      Rest := '';
    end
    else
    begin
      Tok := Trim(Copy(Rest, 1, P - 1));
      Rest := Copy(Rest, P + 1, MaxInt);
    end;
    Tok := StringReplace(Tok, '<semicolon>', ';', [rfReplaceAll]);
    if Tok <> '' then Result.Add(Tok);
  end;
end;

procedure MountPathOf(const AMount: string; out APath: string;
  out AIsFile: Boolean; AProfile: TGameProfile);
var
  P: Integer;
  Raw: string;
begin
  APath := '';
  AIsFile := False;
  P := Pos(';', AMount);
  if P > 0 then
    Raw := Trim(Copy(AMount, 1, P - 1))
  else
    Raw := Trim(AMount);
  if Raw = '' then Exit;
  APath := AProfile.ResolvePath(Raw);
end;

{ Oracle UsedByOtherGame (simplified to our typed
  profiles): True when the folder is used by another profile, or it is
  the games folder itself / FreeDOS folder (never offered). }
function DirUsedByOther(AProfiles: TList; ASubject: TGameProfile;
  const ADir: string): Boolean;
var
  i, j: Integer;
  Other: TGameProfile;
  St: TStringList;
  MPath: string;
  MIsFile: Boolean;
begin
  Result := True;
  if Trim(ADir) = '' then Exit;
  if PrgSetup <> nil then
  begin
    if Trim(PrgSetup.GamesDir) <> '' then
      if SameDir(ADir, DirOf(PrgSetup.GamesDir)) then Exit;
    if Trim(PrgSetup.PathToFREEDOS) <> '' then
      if SameDir(ADir, PrgSetup.PathToFREEDOS) then Exit;
  end;
  for i := 0 to AProfiles.Count - 1 do
  begin
    Other := TGameProfile(AProfiles[i]);
    if Other = ASubject then Continue;
    if SameDir(DirOf(Other.GameExe), ADir) then Exit;
    if SameDir(DirOf(Other.SetupExe), ADir) then Exit;
    if SameDir(DirOf(Other.CaptureDir), ADir) then Exit;
    if SameDir(DirOf(Other.DataDir), ADir) then Exit;
    if SameText(Trim(Other.ProfileMode), 'ScummVM') then
    begin
      if SameDir(DirOf(Other.ScummVMGamePath), ADir) then Exit;
      if SameDir(DirOf(Other.ScummVMSavePath), ADir) then Exit;
    end
    else
      for j := 0 to Other.Mounts.Count - 1 do
      begin
        MountPathOf(Other.Mounts[j], MPath, MIsFile, Other);
        if (MPath <> '') and DirectoryExists(MPath) and
           SameDir(MPath, ADir) then Exit;
      end;
    St := ValList(Other.IniReadString('Extra', 'ExtraDirs', ''));
    try
      for j := 0 to St.Count - 1 do
        if SameDir(DirOf(St[j]), ADir) then Exit;
    finally
      St.Free;
    end;
  end;
  Result := False;
end;

function FileUsedByOther(AProfiles: TList; ASubject: TGameProfile;
  const APath: string): Boolean;
var
  i, j: Integer;
  Other: TGameProfile;
  St: TStringList;
  MPath: string;
  MIsFile: Boolean;
  Target: string;
begin
  Result := False;
  if Trim(APath) = '' then Exit;
  Target := Up(ExpandFileName(APath));
  for i := 0 to AProfiles.Count - 1 do
  begin
    Other := TGameProfile(AProfiles[i]);
    if Other = ASubject then Continue;
    St := ValList(Other.IniReadString('Extra', 'ExtraFiles', ''));
    try
      for j := 0 to St.Count - 1 do
        if Up(ExpandFileName(Other.ResolvePath(St[j]))) = Target then Exit(True);
    finally
      St.Free;
    end;
    if SameText(Trim(Other.ProfileMode), 'ScummVM') then
    begin
      if (Trim(Other.ScummVMGameZipFile) <> '') and
         (Up(ExpandFileName(Other.ResolvePath(Other.ScummVMGameZipFile))) = Target) then
        Exit(True);
    end
    else
      for j := 0 to Other.Mounts.Count - 1 do
      begin
        MountPathOf(Other.Mounts[j], MPath, MIsFile, Other);
        if (MPath <> '') and FileExists(MPath) and
           (Up(ExpandFileName(MPath)) = Target) then Exit(True);
      end;
  end;
end;

function IconUsedByOther(AProfiles: TList; ASubject: TGameProfile;
  const AIconPath: string): Boolean;
var
  i: Integer;
  Other: TGameProfile;
begin
  Result := False;
  for i := 0 to AProfiles.Count - 1 do
  begin
    Other := TGameProfile(AProfiles[i]);
    if Other = ASubject then Continue;
    if (Trim(Other.Icon) <> '') and
       (Up(ExpandFileName(Other.ResolvePath(Other.Icon))) =
        Up(ExpandFileName(AIconPath))) then Exit(True);
  end;
end;

function RecycleBit(ABitPos: Integer): Boolean;
var
  S: string;
begin
  S := '';
  if PrgSetup <> nil then
    S := Copy(PrgSetup.DeleteToRecycleBin, 1, 7);
  S := S + Copy('1011110', Length(S) + 1, MaxInt);
  Result := (ABitPos >= 1) and (ABitPos <= Length(S)) and (S[ABitPos] = '1');
end;

function DeleteFolderRecursive(const ADir: string): Boolean;
var
  Rec: TSearchRec;
  Full: string;
begin
  Result := False;
  if not DirectoryExists(ADir) then
  begin
    Result := True;
    Exit;
  end;
  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Name = '.') or (Rec.Name = '..') then Continue;
      Full := IncludeTrailingPathDelimiter(ADir) + Rec.Name;
      if (Rec.Attr and faDirectory) <> 0 then
        DeleteFolderRecursive(Full)
      else
        SysUtils.DeleteFile(Full);
    until FindNext(Rec) <> 0;
  finally
    SysUtils.FindClose(Rec);
  end;
  Result := RemoveDir(ADir);
end;

function CopyTree(const ASrc, ADest: string): Boolean;
var
  Rec: TSearchRec;
  SrcF, DstF: TFileStream;
  Buf: array[0..8191] of Byte;
  N: Integer;
begin
  Result := False;
  if not DirectoryExists(ASrc) then Exit;
  if not ForceDirectories(ADest) then Exit;
  if FindFirst(IncludeTrailingPathDelimiter(ASrc) + '*', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Name = '.') or (Rec.Name = '..') then Continue;
      if (Rec.Attr and faDirectory) <> 0 then
      begin
        if not CopyTree(IncludeTrailingPathDelimiter(ASrc) + Rec.Name,
            IncludeTrailingPathDelimiter(ADest) + Rec.Name) then Exit;
      end
      else
      begin
        try
          SrcF := TFileStream.Create(
            IncludeTrailingPathDelimiter(ASrc) + Rec.Name, fmOpenRead);
          try
            DstF := TFileStream.Create(
              IncludeTrailingPathDelimiter(ADest) + Rec.Name, fmCreate);
            try
              repeat
                N := SrcF.Read(Buf, SizeOf(Buf));
                if N > 0 then DstF.Write(Buf, N);
              until N < SizeOf(Buf);
            finally
              DstF.Free;
            end;
          finally
            SrcF.Free;
          end;
        except
          Exit;
        end;
      end;
    until FindNext(Rec) <> 0;
  finally
    SysUtils.FindClose(Rec);
  end;
  Result := True;
end;

function TrashPathExternal(const APath: string): Boolean;
{$IFDEF UNIX}
var
  TrashRoot, FilesDir, InfoDir, BaseName, Dest, InfoFile: string;
  n: Integer;
  F: TextFile;
  Proc: TProcess;
  SrcS, DstS: TFileStream;
begin
  Result := False;
  if (not FileExists(APath)) and (not DirectoryExists(APath)) then
  begin
    Result := True;
    Exit;
  end;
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
  BaseName := ExtractFileName(ExcludeTrailingPathDelimiter(APath));
  if BaseName = '' then Exit;
  Dest := FilesDir + PathDelim + BaseName;
  n := 1;
  while FileExists(Dest) or DirectoryExists(Dest) do
  begin
    Dest := FilesDir + PathDelim + BaseName + '.' + IntToStr(n);
    Inc(n);
  end;
  InfoFile := InfoDir + PathDelim + ExtractFileName(Dest) + '.trashinfo';
  AssignFile(F, InfoFile);
  try
    Rewrite(F);
    WriteLn(F, '[Trash Info]');
    WriteLn(F, 'Path=' + ExpandFileName(APath));
    WriteLn(F, 'DeletionDate=' + FormatDateTime('yyyy-mm-dd', Now) +
      'T' + FormatDateTime('hh:nn:ss', Now));
    CloseFile(F);
  except
    Exit;
  end;
  if RenameFile(ExcludeTrailingPathDelimiter(APath), Dest) then
  begin
    Result := True;
    Exit;
  end;
  if FileExists(APath) then
  begin
    { rename across filesystems failed: copy then delete the source }
    try
      SrcS := TFileStream.Create(APath, fmOpenRead);
      try
        DstS := TFileStream.Create(Dest, fmCreate);
        try
          DstS.CopyFrom(SrcS, SrcS.Size);
        finally
          DstS.Free;
        end;
      finally
        SrcS.Free;
      end;
      Result := SysUtils.DeleteFile(APath);
      Exit;
    except
      SysUtils.DeleteFile(InfoFile);
    end;
  end;
  if DirectoryExists(APath) then
  begin
    { rename/gio failed (e.g. another filesystem): copy
      the tree to trash then delete the source }
    if CopyTree(APath, Dest) then
      Result := DeleteFolderRecursive(APath);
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
      Result := (not FileExists(APath)) and (not DirectoryExists(APath));
    except
      Result := False;
    end;
  finally
    Proc.Free;
  end;
end;
{$ELSE}
var
  Op: SHFILEOPSTRUCTW;
  FromW: UnicodeString;
begin
  Result := False;
  if (not FileExists(APath)) and (not DirectoryExists(APath)) then
  begin
    Result := True;
    Exit;
  end;
  FromW := UnicodeString(ExcludeTrailingPathDelimiter(APath)) + #0 + #0;
  FillChar(Op, SizeOf(Op), 0);
  Op.wFunc := FO_DELETE;
  Op.pFrom := PWideChar(FromW);
  Op.fFlags := FOF_ALLOWUNDO or FOF_NOCONFIRMATION or FOF_SILENT or FOF_NOERRORUI;
  if SHFileOperationW(@Op) <> 0 then Exit;
  Result := (not FileExists(APath)) and (not DirectoryExists(APath));
end;
{$ENDIF}

{ oracle ExtDeleteFile/ExtDeleteFolder: bit per FileType
  (ftProfile=3rd position, ftUninstall=4th) }
function DeletePathFT(const APath: string; AIsFile: Boolean;
  ABitPos: Integer): Boolean;
begin
  Result := False;
  if AIsFile then
  begin
    if not FileExists(APath) then
    begin
      Result := True;
      Exit;
    end;
    if RecycleBit(ABitPos) then
      Result := TrashPathExternal(APath)
    else
      Result := SysUtils.DeleteFile(APath);
  end
  else
  begin
    if not DirectoryExists(APath) then
    begin
      Result := True;
      Exit;
    end;
    if RecycleBit(ABitPos) then
      Result := TrashPathExternal(APath)
    else
      Result := DeleteFolderRecursive(APath);
  end;
end;

function BaseDirCheck(const ADir: string): Boolean;
begin
  Result := True;
  if (PrgSetup = nil) or (not PrgSetup.DeleteOnlyInBaseDir) then Exit;
  if not DirectoryExists(ADir) then Exit;
  Result := IsUnderDir(ADir, PrgSetup.BaseDir);
  if not Result then
    ShowMessage(Format(LangStr('Messages', 'DeleteError.Protection',
      'Error while deleting: Could not delete the folder "%s". Deletion was aborted because this folder is outside the allowed directory structure.'),
      [IncludeTrailingPathDelimiter(ADir)]));
end;

{ Deleting only the profile record (oracle GameDB.Delete equivalent):
  .prof file to recycle per ftProfile bit, DeleteOnlyInBaseDir
  protection as in DeleteClick. }
procedure DeleteProfileRecordOnly(AProfile: TGameProfile);
var
  ProfFile: string;
begin
  ProfFile := AProfile.ProfileFile;
  if (ProfFile = '') or not FileExists(ProfFile) then Exit;
  if (PrgSetup <> nil) and PrgSetup.DeleteOnlyInBaseDir and
     (AProfile.BaseDir <> '') and
     (not IsUnderDir(ProfFile, AProfile.BaseDir)) then
  begin
    ShowMessage(Format(LangStr('LazDFend', 'TheProfileFileIsOutsideTheBase', 'The profile file is outside the base folder and will be kept on disk:[13][10]%s'), [ProfFile]));
    Exit;
  end;
  if not DeletePathFT(ProfFile, True, 3) then
    ShowMessage(Format(LangStr('LazDFend', 'CouldNotDeleteTheProfileFile', 'Could not delete the profile file:[13][10]%s'), [ProfFile]));
end;

procedure AddItem(AItems: TList; const ACaption, APath: string;
  AKind: TUninstallKind);
var
  It: TUninstallItem;
  i: Integer;
begin
  for i := 0 to AItems.Count - 1 do
    if (TUninstallItem(AItems[i]).Kind = AKind) and
       SameText(IncludeTrailingPathDelimiter(TUninstallItem(AItems[i]).Path),
         IncludeTrailingPathDelimiter(APath)) then Exit;
  It := TUninstallItem.Create;
  It.Caption := ACaption;
  It.Path := APath;
  It.Kind := AKind;
  AItems.Add(It);
end;

procedure FreeItems(AItems: TList);
var
  i: Integer;
begin
  for i := 0 to AItems.Count - 1 do
    TUninstallItem(AItems[i]).Free;
  AItems.Clear;
end;

function IsScummVMProfile(AProfile: TGameProfile): Boolean;
begin
  Result := SameText(Trim(AProfile.ProfileMode), 'ScummVM');
end;

function IsWindowsProfile(AProfile: TGameProfile): Boolean;
begin
  Result := SameText(Trim(AProfile.ProfileMode), 'Windows');
end;

{ Builds the component list like oracle UninstallForm.FormShow }
procedure BuildItemList(AProfiles: TList; AProfile: TGameProfile;
  AItems: TList);
var
  S, Dir: string;
  St: TStringList;
  i: Integer;
  MPath: string;
  MIsFile: Boolean;

  function L(const AKey, ADef: string): string;
  begin
    Result := LangStr('DeinstallGame', AKey, ADef);
  end;

begin
  AddItem(AItems,
    L('ProfileRecord', 'Profile list record') + ': "' + AProfile.Name +
      '" (' + AProfile.ProfileFile + ')', '', ukRecord);

  if IsScummVMProfile(AProfile) then
  begin
    S := Trim(AProfile.ScummVMGamePath);
    if (S <> '') and (not DirUsedByOther(AProfiles, AProfile, DirOf(S))) then
      AddItem(AItems, L('ProgramDir', 'Program folder') + ': ' + DirOf(S),
        DirOf(S), ukFolder);
    S := Trim(AProfile.ScummVMGameZipFile);
    if (S <> '') and (not FileUsedByOther(AProfiles, AProfile,
        AProfile.ResolvePath(S))) then
      AddItem(AItems, L('ExtraFile', 'Additional file') + ': ' +
        AProfile.ResolvePath(S), AProfile.ResolvePath(S), ukFile);
    S := Trim(AProfile.ScummVMSavePath);
    if (S <> '') and (not DirUsedByOther(AProfiles, AProfile, DirOf(S))) then
      AddItem(AItems, L('SaveDir', 'Saved games folder') + ': ' + DirOf(S),
        DirOf(S), ukFolder);
  end
  else
  begin
    S := Trim(AProfile.GameExe);
    if Copy(Up(S), 1, 7) = 'DOSBOX:' then S := '';
    if S = '' then
    begin
      S := Trim(AProfile.SetupExe);
      if Copy(Up(S), 1, 7) = 'DOSBOX:' then S := '';
    end;
    Dir := DirOf(S);
    if Dir <> '' then
    begin
      if not DirUsedByOther(AProfiles, AProfile, Dir) then
        AddItem(AItems, L('ProgramDir', 'Program folder') + ': ' + Dir,
          Dir, ukFolder)
      else
      begin
        { folder is shared: offer at least exe/setup files when they are
          directly in the games folder (oracle fallback) }
        if (PrgSetup <> nil) and (Trim(PrgSetup.GamesDir) <> '') then
        begin
          S := Trim(AProfile.GameExe);
          if (S <> '') and (Copy(Up(S), 1, 7) <> 'DOSBOX:') then
          begin
            Dir := DirOf(PrgSetup.GamesDir);
            if SameDir(DirOf(S), Dir) then
              AddItem(AItems, L('ExtraFile', 'Additional file') +
                ': ' + AProfile.ResolvePath(S),
                AProfile.ResolvePath(S), ukFile);
          end;
          S := Trim(AProfile.SetupExe);
          if (S <> '') and (Copy(Up(S), 1, 7) <> 'DOSBOX:') then
          begin
            Dir := DirOf(PrgSetup.GamesDir);
            if SameDir(DirOf(S), Dir) then
              AddItem(AItems, L('ExtraFile', 'Additional file') +
                ': ' + AProfile.ResolvePath(S),
                AProfile.ResolvePath(S), ukFile);
          end;
        end;
      end;
    end;
  end;

  S := Trim(AProfile.CaptureDir);
  if (S <> '') and (not DirUsedByOther(AProfiles, AProfile, DirOf(S))) then
    AddItem(AItems, L('CaptureFolder', 'Screenshot folder') + ': ' +
      DirOf(S), DirOf(S), ukFolder);

  S := '';
  if Trim(AProfile.Icon) <> '' then
    S := AProfile.ResolvePath(AProfile.Icon);
  if (S <> '') and FileExists(S) and
     (not IconUsedByOther(AProfiles, AProfile, S)) and
     (not IsUnderDir(S, FindProgramDir)) then
    AddItem(AItems, L('Icon', 'Icon file') + ': ' + S, S, ukFile);

  S := Trim(AProfile.DataDir);
  if (S <> '') and (not DirUsedByOther(AProfiles, AProfile, DirOf(S))) then
    AddItem(AItems, L('DataDir', 'Data folder') + ': ' + DirOf(S),
      DirOf(S), ukFolder);

  St := ValList(AProfile.IniReadString('Extra', 'ExtraFiles', ''));
  try
    for i := 0 to St.Count - 1 do
      if not FileUsedByOther(AProfiles, AProfile,
          AProfile.ResolvePath(St[i])) then
        AddItem(AItems, L('ExtraFile', 'Additional file') + ': ' +
          AProfile.ResolvePath(St[i]), AProfile.ResolvePath(St[i]),
          ukFile);
  finally
    St.Free;
  end;

  St := ValList(AProfile.IniReadString('Extra', 'ExtraDirs', ''));
  try
    for i := 0 to St.Count - 1 do
      if not DirUsedByOther(AProfiles, AProfile, DirOf(St[i])) then
        AddItem(AItems, L('ExtraDir', 'Additional folder') + ': ' +
          DirOf(St[i]), DirOf(St[i]), ukFolder);
  finally
    St.Free;
  end;

  { mount files/folders not used by another profile }
  for i := 0 to AProfile.Mounts.Count - 1 do
  begin
    MountPathOf(AProfile.Mounts[i], MPath, MIsFile, AProfile);
    if MPath = '' then Continue;
    if FileExists(MPath) then
    begin
      if not FileUsedByOther(AProfiles, AProfile, MPath) then
        AddItem(AItems, L('ExtraFile', 'Additional file') + ': ' + MPath,
          MPath, ukFile);
    end
    else if DirectoryExists(MPath) then
    begin
      if not DirUsedByOther(AProfiles, AProfile, MPath) then
        AddItem(AItems, L('ExtraDir', 'Additional folder') + ': ' + MPath,
          MPath, ukFolder);
    end;
  end;
end;

{ Executes checked items (except the record); False = aborted (dialog remains) }
function ExecuteItems(AItems: TList; AChecked: array of Boolean): Boolean;
var
  i: Integer;
  It: TUninstallItem;
begin
  Result := True;
  for i := 1 to AItems.Count - 1 do
  begin
    if not AChecked[i] then Continue;
    It := TUninstallItem(AItems[i]);
    if It.Kind = ukFile then
    begin
      if not BaseDirCheck(ExtractFilePath(It.Path)) then
      begin
        Result := False;
        Exit;
      end;
      if not DeletePathFT(It.Path, True, 4) then
      begin
        ShowMessage(Format(LangStr('LazDFend', 'CouldNotDeleteTheFile', 'Could not delete the file:[13][10]%s'), [It.Path]));
        Result := False;
        Exit;
      end;
    end
    else if It.Kind = ukFolder then
    begin
      if not BaseDirCheck(It.Path) then
      begin
        Result := False;
        Exit;
      end;
      if not DeletePathFT(It.Path, False, 4) then
      begin
        ShowMessage(Format(LangStr('LazDFend', 'CouldNotDeleteTheFolder', 'Could not delete the folder:[13][10]%s'), [It.Path]));
        Result := False;
        Exit;
      end;
    end;
  end;
end;

procedure OpenHelpPageLocal(const APageFile: string);
var
  LangBase, HelpFolder, IndexFile: string;
begin
  LangBase := ChangeFileExt(ExtractFileName(LangCurrentFile), '');
  if LangBase = 'German' then
    HelpFolder := 'German'
  else
    HelpFolder := 'English';
  IndexFile := FindProgramDir + 'Help' + PathDelim + HelpFolder +
    PathDelim + APageFile;
  if FileExists(IndexFile) then
  begin
    if OpenURL('file://' +
        StringReplace(IndexFile, ' ', '%20', [rfReplaceAll])) then
      Exit;
  end;
  ShowMessage(LangStr('LazDFend', 'HelpFilesCouldNotBeOpened', 'Help files could not be opened.'));
end;

{ --- single uninstall dialog --- }

type
  TUninstallForm = class(TForm)
  private
    FItems: TList;
    FChecks: array of Boolean;
    FLst: TCheckListBox;
    FRadDelete, FRadUninstall: TRadioButton;
    FInfo: TLabel;
    FBtnAll, FBtnNone: TButton;
    procedure RadioWork(Sender: TObject);
    procedure SelectClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure HelpClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent; AProfiles: TList;
      AProfile: TGameProfile);
    destructor Destroy; override;
  end;

constructor TUninstallForm.Create(AOwner: TComponent; AProfiles: TList;
  AProfile: TGameProfile);
var
  Btn: TBitBtn;
  i: Integer;
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('DeinstallGame', 'Caption', 'Uninstall program');
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  Width := 620;
  Height := 450;
  FItems := TList.Create;
  BuildItemList(AProfiles, AProfile, FItems);

  FInfo := TLabel.Create(Self);
  FInfo.Parent := Self;
  FInfo.Left := 12;
  FInfo.Top := 10;
  FInfo.Width := 596;
  FInfo.Height := 36;
  FInfo.WordWrap := True;
  FInfo.Caption := LangStr('DeinstallGame', 'Info',
    'Please select the components to uninstall:');

  FRadDelete := TRadioButton.Create(Self);
  FRadDelete.Parent := Self;
  FRadDelete.Left := 12;
  FRadDelete.Top := 52;
  FRadDelete.Width := 500;
  FRadDelete.Height := 24;
  FRadDelete.Caption := LangStr('DeinstallGame', 'Option.Delete',
    'Only remove profile, keep game files');
  FRadDelete.OnChange := @RadioWork;

  FRadUninstall := TRadioButton.Create(Self);
  FRadUninstall.Parent := Self;
  FRadUninstall.Left := 12;
  FRadUninstall.Top := 80;
  FRadUninstall.Width := 500;
  FRadUninstall.Height := 24;
  FRadUninstall.Caption := LangStr('DeinstallGame', 'Option.Uninstall',
    'Uninstall selected components');
  FRadUninstall.OnChange := @RadioWork;

  FLst := TCheckListBox.Create(Self);
  FLst.Parent := Self;
  FLst.Left := 12;
  FLst.Top := 112;
  FLst.Width := 596;
  FLst.Height := 232;
  FLst.ItemHeight := 24;
  for i := 0 to FItems.Count - 1 do
  begin
    FLst.Items.Add(TUninstallItem(FItems[i]).Caption);
    FLst.Checked[i] := True;
  end;

  FBtnAll := TButton.Create(Self);
  FBtnAll.Parent := Self;
  FBtnAll.Left := 12;
  FBtnAll.Top := 352;
  FBtnAll.Width := 110;
  FBtnAll.Height := 30;
  FBtnAll.Caption := LangStr('Global', 'All', 'All');
  FBtnAll.Tag := 0;
  FBtnAll.OnClick := @SelectClick;

  FBtnNone := TButton.Create(Self);
  FBtnNone.Parent := Self;
  FBtnNone.Left := 130;
  FBtnNone.Top := 352;
  FBtnNone.Width := 110;
  FBtnNone.Height := 30;
  FBtnNone.Caption := LangStr('Global', 'None', 'None');
  FBtnNone.Tag := 1;
  FBtnNone.OnClick := @SelectClick;

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 12;
  Btn.Top := 390;
  Btn.Width := 90;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Help', 'Help');
  Btn.OnClick := @HelpClick;
  SetBtnGlyph(Btn, 'icon_info.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 404;
  Btn.Top := 390;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'OK', 'OK');
  Btn.OnClick := @OkClick;
  SetBtnGlyph(Btn, 'accept.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 512;
  Btn.Top := 390;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Cancel', 'Cancel');
  Btn.ModalResult := mrCancel;
  SetBtnGlyph(Btn, 'door_in.gif');

  if (PrgSetup <> nil) and PrgSetup.DefaultUninstall then
    FRadUninstall.Checked := True
  else
    FRadDelete.Checked := True;
  RadioWork(Self);
end;

destructor TUninstallForm.Destroy;
begin
  if PrgSetup <> nil then
    PrgSetup.DefaultUninstall := FRadUninstall.Checked;
  FreeItems(FItems);
  inherited Destroy;
end;

procedure TUninstallForm.RadioWork(Sender: TObject);
var
  i: Integer;
begin
  if FLst.Enabled <> FRadUninstall.Checked then
  begin
    if FRadUninstall.Checked then
    begin
      for i := 0 to FLst.Count - 1 do
        if i < Length(FChecks) then FLst.Checked[i] := FChecks[i];
    end
    else
    begin
      SetLength(FChecks, FLst.Count);
      for i := 0 to FLst.Count - 1 do
        FChecks[i] := FLst.Checked[i];
      for i := 0 to FLst.Count - 1 do
        FLst.Checked[i] := (i = 0);
    end;
  end;
  FLst.Enabled := FRadUninstall.Checked;
  FInfo.Enabled := FRadUninstall.Checked;
  FBtnAll.Enabled := FRadUninstall.Checked;
  FBtnNone.Enabled := FRadUninstall.Checked;
end;

procedure TUninstallForm.SelectClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to FLst.Count - 1 do
    FLst.Checked[i] := (TComponent(Sender).Tag = 0);
end;

procedure TUninstallForm.OkClick(Sender: TObject);
var
  Checks: array of Boolean;
  i: Integer;
  Prof: TGameProfile;
begin
  if FRadDelete.Checked then
  begin
    ModalResult := mrOk;
    Exit;
  end;
  SetLength(Checks, FLst.Count);
  for i := 0 to FLst.Count - 1 do
    Checks[i] := FLst.Checked[i];
  if not ExecuteItems(FItems, Checks) then Exit;
  ModalResult := mrOk;
end;

procedure TUninstallForm.HelpClick(Sender: TObject);
begin
  OpenHelpPageLocal('ProfileUninstall.html');
end;

function UninstallProfile(AOwner: TComponent; AProfiles: TList;
  AProfile: TGameProfile): Boolean;
var
  F: TUninstallForm;
begin
  Result := False;
  if AProfile = nil then Exit;
  if IsWindowsProfile(AProfile) then
  begin
    DeleteProfileRecordOnly(AProfile);
    Result := True;
    Exit;
  end;
  F := TUninstallForm.Create(AOwner, AProfiles, AProfile);
  try
    if F.ShowModal = mrOk then
    begin
      if F.FRadDelete.Checked then
        DeleteProfileRecordOnly(AProfile)
      else if (F.FLst.Count > 0) and F.FLst.Checked[0] then
        DeleteProfileRecordOnly(AProfile);
      Result := True;
    end;
  finally
    F.Free;
  end;
end;

{ --- multiple uninstall --- }

type
  TUninstallSelectForm = class(TForm)
  private
    FProfiles: TList;
    FLst: TCheckListBox;
    FRadio: TRadioGroup;
    FBtnAll, FBtnNone: TButton;
    procedure SelectClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure HelpClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent; AProfiles: TList);
  end;

constructor TUninstallSelectForm.Create(AOwner: TComponent; AProfiles: TList);
var
  Btn: TBitBtn;
  i: Integer;
begin
  inherited CreateNew(AOwner);
  FProfiles := AProfiles;
  Caption := LangStr('DeinstallSelectGame', 'Caption', 'Uninstall programs');
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  Width := 580;
  Height := 430;

  with TLabel.Create(Self) do
  begin
    Parent := Self;
    Left := 12;
    Top := 10;
    Width := 556;
    Height := 20;
    Caption := LangStr('DeinstallSelectGame', 'Info',
      'Please select the programs to uninstall:');
  end;

  FLst := TCheckListBox.Create(Self);
  FLst.Parent := Self;
  FLst.Left := 12;
  FLst.Top := 36;
  FLst.Width := 556;
  FLst.Height := 190;
  FLst.ItemHeight := 24;
  for i := 0 to FProfiles.Count - 1 do
  begin
    FLst.Items.Add(TGameProfile(FProfiles[i]).Name);
    FLst.Checked[i] := True;
  end;

  FRadio := TRadioGroup.Create(Self);
  FRadio.Parent := Self;
  FRadio.Left := 12;
  FRadio.Top := 234;
  FRadio.Width := 556;
  FRadio.Height := 110;
  FRadio.Caption := LangStr('DeinstallSelectGame', 'Actions', 'Actions');
  FRadio.Items.Add(LangStr('DeinstallSelectGame', 'Actions.DeleteRecord',
    'Delete profile record only'));
  FRadio.Items.Add(LangStr('DeinstallSelectGame', 'Actions.DeleteProgramDir',
    'Delete profile record and program folder'));
  FRadio.Items.Add(LangStr('DeinstallSelectGame', 'Actions.DeleteAllData',
    'Delete profile record and all program folders'));
  FRadio.Items.Add(LangStr('DeinstallSelectGame', 'Actions.Ask',
    'Select components to delete for each program'));
  FRadio.ItemIndex := 2;

  FBtnAll := TButton.Create(Self);
  FBtnAll.Parent := Self;
  FBtnAll.Left := 12;
  FBtnAll.Top := 352;
  FBtnAll.Width := 110;
  FBtnAll.Height := 30;
  FBtnAll.Caption := LangStr('Global', 'All', 'All');
  FBtnAll.Tag := 0;
  FBtnAll.OnClick := @SelectClick;

  FBtnNone := TButton.Create(Self);
  FBtnNone.Parent := Self;
  FBtnNone.Left := 130;
  FBtnNone.Top := 352;
  FBtnNone.Width := 110;
  FBtnNone.Height := 30;
  FBtnNone.Caption := LangStr('Global', 'None', 'None');
  FBtnNone.Tag := 1;
  FBtnNone.OnClick := @SelectClick;

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 12;
  Btn.Top := 390;
  Btn.Width := 90;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Help', 'Help');
  Btn.OnClick := @HelpClick;
  SetBtnGlyph(Btn, 'icon_info.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 364;
  Btn.Top := 390;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'OK', 'OK');
  Btn.OnClick := @OkClick;
  SetBtnGlyph(Btn, 'accept.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 472;
  Btn.Top := 390;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Cancel', 'Cancel');
  Btn.ModalResult := mrCancel;
  SetBtnGlyph(Btn, 'door_in.gif');
end;

procedure TUninstallSelectForm.SelectClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to FLst.Count - 1 do
    FLst.Checked[i] := (TComponent(Sender).Tag = 0);
end;

procedure TUninstallSelectForm.HelpClick(Sender: TObject);
begin
  OpenHelpPageLocal('ExtrasUninstallMultipleGames.html');
end;

procedure TUninstallSelectForm.OkClick(Sender: TObject);
var
  i, j: Integer;
  P: TGameProfile;
  Items: TList;
  Checks: array of Boolean;
  It: TUninstallItem;
  Done: Boolean;
begin
  { process backwards so deleting from the list does not shift indices }
  for i := FProfiles.Count - 1 downto 0 do
  begin
    if (i >= FLst.Count) or not FLst.Checked[i] then Continue;
    P := TGameProfile(FProfiles[i]);
    if IsWindowsProfile(P) then
    begin
      DeleteProfileRecordOnly(P);
    end
    else if FRadio.ItemIndex = 3 then
    begin
      if not UninstallProfile(Self, FProfiles, P) then Exit;
    end
    else if FRadio.ItemIndex = 0 then
    begin
      DeleteProfileRecordOnly(P);
    end
    else
    begin
      Items := TList.Create;
      try
        BuildItemList(FProfiles, P, Items);
        SetLength(Checks, Items.Count);
        for j := 0 to Items.Count - 1 do
        begin
          It := TUninstallItem(Items[j]);
          if FRadio.ItemIndex = 1 then
            Checks[j] := (It.Kind = ukProgramDir)
          else
            Checks[j] := True;
          if j = 0 then Checks[j] := False;
        end;
        Done := ExecuteItems(Items, Checks);
      finally
        FreeItems(Items);
        Items.Free;
      end;
      if not Done then Exit;
      DeleteProfileRecordOnly(P);
    end;
    FProfiles.Remove(P);
    P.Free;
  end;
  ModalResult := mrOk;
end;

function UninstallMultipleProfiles(AOwner: TComponent;
  AProfiles: TList): Boolean;
var
  F: TUninstallSelectForm;
  Before: Integer;
begin
  Before := AProfiles.Count;
  F := TUninstallSelectForm.Create(AOwner, AProfiles);
  try
    Result := (F.ShowModal = mrOk);
  finally
    F.Free;
  end;
  Result := Result and (AProfiles.Count < Before);
end;

end.
