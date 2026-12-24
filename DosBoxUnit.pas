unit DosBoxUnit;

{ DOSBox Staging as the default (bundled) emulator.
  Like the original D-Fend Reloaded, we keep the emulator in the program folder:
    DOSBoxStaging/dosbox          (Linux)
    DOSBoxStaging/dosbox.exe      (Windows, once a portable build is added)
  If the bundled one is not found, we look in order for dosbox-staging / dosbox-x /
  dosbox in PATH.

  .conf generation follows the original DosBoxUnit.pas (BuildConfFile /
  BuildAutoexec / BuildMountData / BuildRunCommands), with adjustments:
   - paths: MakeAbsPath(path, BaseDir) - relative to the profile's BaseDir;
     Windows separators are converted to host separators
   - mount lines: path;TYPE;Letter;IO;Label;FreeSpace
     (DRIVE, FLOPPY, CDROM, FLOPPYIMAGE, CDROMIMAGE, IMAGE)
   - run: longest overlapping DRIVE/CDROM/FLOPPY mount for the exe folder,
     then "<L>:", "cd\", "cd \<inside>", exe + parameters
   - user interpreter/QBasic: the exe file extension selects the interpreter
     (temp mount of the folder if it is not already under a profile mount)
   - omitted for now: AutoMountCDs (Windows),
     ShortName/UnmapDrive (Win32)
   - option names per DOSBox Staging 0.83 (window_size, cpu_cycles,
     keyboard_layout, sbmixer...); classic prof values are mapped }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, IniFiles, GameProfileUnit, PrgSetupUnit;

const
  BundledDOSBoxVersion = '0.83.1';

function BundledDOSBoxPath: string;
function FindDOSBox: string;
function WriteProfileConf(AProfile: TGameProfile; const AConfPath: string): Boolean;
{ Like WriteProfileConf, but with explicit exe/parameters (e.g. setup). }
function WriteProfileConfEx(AProfile: TGameProfile; const AConfPath: string;
  const AExe, AParams: string; AAddExit: Boolean): Boolean;
function LaunchProfile(AProfile: TGameProfile; out AError: string): Boolean;
{ Launches DOSBox without a profile (Run menu): empty call, -startmapper, -c intro... }
function LaunchDOSBoxPlain(const AParams: array of string; out AError: string): Boolean;
{ Last started DOSBox process (for MinimizeOnDosBoxStart /
  RestoreWhenDOSBoxCloses in the main form) }
function DOSBoxProcessActive: Boolean;
function TerminateLastDOSBoxProcess: Boolean;
{ Launches the profile's setup exe (original: Run setup). }
function LaunchExtraFileProfile(AProfile: TGameProfile; const AExe,
  AParams: string; out AError: string): Boolean;
function LaunchSetupProfile(AProfile: TGameProfile; out AError: string): Boolean;
{ Imports a DOSBox .conf file into a profile (oracle ImportConfFileData +
  MakeMountsFromAutoexec): sections -> fields, mount lines from
  [autoexec] -> Mounts, rest of autoexec -> Autoexec. }
function ImportConfFileToProfile(const AConfFile: string;
  AProfile: TGameProfile): Boolean;
{ Checksum check like oracle RunCheck/ProfileEditorOpenCheck:
  True if the checksum is OK or is not checked. }
{ Splits command line parameters respecting quotes }
procedure AddCommandLineParams(Params: TStrings; const S: string);
{ ValueToList from the original: split on ';', trim, <semicolon> -> ';' }
function ValueToList(const Value: string): TStringList;
function FileMD5Hex(const AFileName: string): string;
{ Oracle DosBoxUnit.IsDOSExe: True for DOS .EXE (MZ header without PE signature).
  Used as a warning on direct Windows launch. }
function IsDOSExe(const FileName: string): Boolean;
{ S5 (oracle CommonTools): if a file (.bat/.txt/.nfo/.diz/.1st/.ini/
  .prof/.conf) has LF without CR, rewrites it with CRLF line endings. }
procedure TestAndFixLineWrap(const FileName: string);
{ S5 (oracle CommonTools.OpenFileInEditor): AutoFixLineWrap then
  opening in the text editor (custom from settings, otherwise
  the system default). Returns False when the file is missing or the editor fails to start. }
function OpenFileInTextEditor(const FileName: string): Boolean;
{ S2: oracle CommonTools.RenameAllFiles - renaming media
  (screenshot/sound/video) in the capture folder by an expression with
  %P (profile name), %N (sequence number, zero-padded) and %E (extension).
  Err is returned for placeholder error / "no files" message. }
type TRenameFiles = (rfScreenshots, rfSounds, rfVideos);
function RenameAllFiles(const Folder, Expression, GameName: string;
  RenameFiles: TRenameFiles; ShowNoFilesInfo: Boolean;
  out Err: string): Boolean;
function ProfileChecksumMismatch(AProfile: TGameProfile; ASetup: Boolean;
  out AStored, AActual: string): Boolean;
function MakeFileSysOKFolderName(const AName: string): string;

implementation

uses md5, LanguageSetupUnit, HistoryUnit
{$IFDEF WINDOWS}
  , Windows, ShellAPI
{$ENDIF}
  ;

function DecodeToList(const S: string): TStringList; forward;

function DOSBoxExeName: string;
begin
{$IFDEF WINDOWS}
  Result := 'dosbox.exe';
{$ELSE}
  Result := 'dosbox';
{$ENDIF}
end;

function BundledDOSBoxPath: string;
var
  Dir, Candidate: string;
  i: Integer;
begin
  Result := '';
  Dir := ExtractFilePath(ParamStr(0));
  // Lazarus build binaries live in lib/x86_64-linux/, so we also go up a few
  // levels toward the project root, as well as the working folder.
  // (FileExists with ".." in the path works fine on all platforms.)
  for i := 0 to 4 do
  begin
    Candidate := Dir + 'DOSBoxStaging' + PathDelim + DOSBoxExeName;
    if FileExists(Candidate) then
    begin
      Result := Candidate;
      Exit;
    end;
{$IFDEF WINDOWS}
    Candidate := Dir + 'DOSBoxStaging' + PathDelim + 'dosbox-staging.exe';
    if FileExists(Candidate) then
    begin
      Result := Candidate;
      Exit;
    end;
{$ENDIF}
    Dir := Dir + '..' + PathDelim;
  end;
  Candidate := GetCurrentDir + PathDelim + 'DOSBoxStaging' + PathDelim + DOSBoxExeName;
  if FileExists(Candidate) then Result := Candidate;
end;

function FindInPath(const AName: string): string;
var
  PathEnv, Dir: string;
  i, Len: Integer;
  Sep: Char;
begin
  Result := '';
{$IFDEF WINDOWS}
  Sep := ';';
{$ELSE}
  Sep := ':';
{$ENDIF}
  PathEnv := SysUtils.GetEnvironmentVariable('PATH');
  i := 1;
  while i <= Length(PathEnv) do
  begin
    Len := Pos(Sep, Copy(PathEnv, i, Length(PathEnv)));
    if Len = 0 then Len := Length(PathEnv) - i + 2;
    Dir := Copy(PathEnv, i, Len - 1);
    if Dir <> '' then
    begin
      if FileExists(Dir + PathDelim + AName) then
      begin
        Result := Dir + PathDelim + AName;
        Exit;
      end;
    end;
    i := i + Len;
  end;
end;

{ Location from the settings: path to the exe or folder with the emulator
  (original: DOSBoxSettings[0].DosBoxDir, DOSBOX.EXE in that folder) }
function ResolveEmulatorLocation(Loc: string): string;
var
  Names: array[0..3] of string;
  i: Integer;
  Candidate, L: string;
begin
  Result := '';
  if Loc = '' then Exit;
  L := Loc;
  if not FileExists(L) and not DirectoryExists(L) then
  begin
    // relative path with respect to the program folder (like the original)
    Candidate := StringReplace(L, '\', '/', [rfReplaceAll]);
    while Copy(Candidate, 1, 2) = './' do Candidate := Copy(Candidate, 3, MaxInt);
    L := FindProgramDir + Candidate;
  end;
  if FileExists(L) then
  begin
    Result := L;
    Exit;
  end;
  Loc := L;
  if DirectoryExists(Loc) then
  begin
    Names[0] := 'dosbox-staging.exe';
    Names[1] := 'dosbox.exe';
    Names[2] := 'dosbox-staging';
    Names[3] := 'dosbox';
    for i := 0 to 3 do
    begin
      Candidate := IncludeTrailingPathDelimiter(Loc) + Names[i];
      if FileExists(Candidate) then
      begin
        Result := Candidate;
        Exit;
      end;
    end;
  end;
end;

function FindDOSBoxForProfile(AProfile: TGameProfile): string; forward;

function FindDOSBox: string;
begin
  if PrgSetup <> nil then
  begin
    Result := ResolveEmulatorLocation(PrgSetup.DOSBoxLocation);
    if Result <> '' then Exit;
  end;
  Result := BundledDOSBoxPath;
  if Result <> '' then Exit;
  Result := FindInPath('dosbox-staging');
  if Result <> '' then Exit;
{$IFDEF WINDOWS}
  Result := FindInPath('dosbox-staging.exe');
  if Result <> '' then Exit;
{$ENDIF}
  Result := FindInPath('dosbox-x');
  if Result <> '' then Exit;
  Result := FindInPath('dosbox');
end;

function FindDOSBoxForProfile(AProfile: TGameProfile): string;
var
  S: string;
  i: Integer;
begin
  Result := '';
  S := Trim(AProfile.CustomDOSBoxDir);
  if (S <> '') and (not SameText(S, 'default')) and (PrgSetup <> nil) then
    for i := 1 to PrgSetup.DOSBoxSettingsCount - 1 do
      if SameText(Trim(PrgSetup.DOSBoxSettings[i].Name), S) then
      begin
        // DOSBoxDirectory is the installation name (oracle GetDOSBoxNr)
        Result := ResolveEmulatorLocation(PrgSetup.DOSBoxSettings[i].Location);
        if Result <> '' then Exit;
        Break;
      end;
  // Profile DOSBoxDirectory (path) takes precedence over the global setting
  Result := ResolveEmulatorLocation(AProfile.CustomDOSBoxDir);
  if Result <> '' then Exit;
  Result := FindDOSBox;
end;

function BoolStr(B: Boolean): string;
begin
  if B then Result := 'true' else Result := 'false';
end;

{ ValueToList from the original: split on ';', trim, <semicolon> -> ';' }
function ValueToList(const Value: string): TStringList;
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
  for I := 0 to Result.Count - 1 do
    Result[I] := StringReplace(Result[I], '<semicolon>', ';', [rfReplaceAll, rfIgnoreCase]);
end;

function Tok(St: TStringList; I: Integer): string;
begin
  if (I >= 0) and (I < St.Count) then Result := St[I] else Result := '';
end;

{ BuildMountData (original DosBoxUnit.pas), without ShortName/UnmapDrive }
function BuildMountData(const ProfString: string; AProfile: TGameProfile): string;
var
  St, St2: TStringList;
  S, T, U: string;
  I: Integer;
  Paths: TStringList;

  function AbsPath(const P: string): string;
  begin
    Result := Trim(AProfile.ResolvePath(Trim(P)));
  end;

begin
  Result := '';
  St := ValueToList(ProfString);
  St2 := TStringList.Create;
  Paths := TStringList.Create;
  try
    if St.Count < 3 then Exit;
    S := Trim(St[0]);
    T := Trim(UpperCase(St[1]));
    // multiple paths separated by '$' (disk images)
    I := Pos('$', S);
    while I > 0 do
    begin
      Paths.Add(Trim(Copy(S, 1, I - 1)));
      S := Trim(Copy(S, I + 1, MaxInt));
      I := Pos('$', S);
    end;
    Paths.Add(S);
    for I := 0 to Paths.Count - 1 do
      Paths[I] := AbsPath(Paths[I]);
    S := Tok(Paths, 0);
    while St.Count < 6 do St.Add('');

    if T = 'DRIVE' then
    begin
      U := S;
      Result := 'mount ' + St[2] + ' "' + U + '"';
      if St[5] <> '' then Result := Result + ' -freesize ' + St[5];
    end
    else if T = 'FLOPPY' then
    begin
      Result := 'mount ' + St[2] + ' "' + S + '" -t floppy';
    end
    else if T = 'CDROM' then
    begin
      if (UpperCase(S) = 'ASK') or (Copy(UpperCase(S), 1, 7) = 'NUMBER:') or
         (Copy(UpperCase(S), 1, 6) = 'LABEL:') or (Copy(UpperCase(S), 1, 5) = 'FILE:') or
         (Copy(UpperCase(S), 1, 7) = 'FOLDER:') then
      begin
        St2.Add('rem CDROM mount needs user selection, skipped: ' + ProfString);
        Result := St2.Text;
        Exit;
      end;
      Result := 'mount ' + St[2] + ' "' + S + '" -t cdrom';
      if Trim(UpperCase(St[3])) = 'TRUE' then Result := Result + ' -IOCTL';
      if Trim(UpperCase(St[3])) = 'NOIOCTL' then Result := Result + ' -NOIOCTL';
      if Trim(UpperCase(St[3])) = 'DX' then Result := Result + ' -IOCTL_DX';
      if Trim(UpperCase(St[3])) = 'DIO' then Result := Result + ' -IOCTL_DIO';
      if Trim(UpperCase(St[3])) = 'MCI' then Result := Result + ' -IOCTL_MCI';
      if St[4] <> '' then Result := Result + ' -label ' + St[4];
    end
    else if T = 'FLOPPYIMAGE' then
    begin
      if (Trim(St[2]) = '0') or (Trim(St[2]) = '1') then U := 'none' else U := 'fat';
      Result := 'imgmount ' + St[2];
      for I := 0 to Paths.Count - 1 do
        Result := Result + ' "' + Paths[I] + '"';
      Result := Result + ' -t floppy -fs ' + U;
    end
    else if T = 'CDROMIMAGE' then
    begin
      Result := 'imgmount ' + St[2];
      for I := 0 to Paths.Count - 1 do
        Result := Result + ' "' + Paths[I] + '"';
      Result := Result + ' -t cdrom';
    end
    else if T = 'IMAGE' then
    begin
      if (Trim(St[2]) = '2') or (Trim(St[2]) = '3') then U := 'none' else U := 'fat';
      Result := 'imgmount ' + St[2] + ' "' + S + '" -t hdd -fs ' + U + ' -size ' + St[5];
    end
    else if (T = 'PHYSFS') or (T = 'ZIP') then
    begin
      // Staging has no physfs/zip mount like the original DOSBox - skip
      Result := 'rem unsupported mount type skipped: ' + ProfString;
    end;
  finally
    St.Free;
    St2.Free;
    Paths.Free;
  end;
end;

procedure AddVolume(St: TStringList; AProfile: TGameProfile; const Channel, ProfPrefix: string);
var
  L, R: Integer;
begin
  L := AProfile.IniReadInteger('mixer', 'Volume' + ProfPrefix + 'Left', 100);
  R := AProfile.IniReadInteger('mixer', 'Volume' + ProfPrefix + 'Right', 100);
  if (L <> 100) or (R <> 100) then
    St.Add('mixer ' + Channel + ' ' + IntToStr(L) + ':' + IntToStr(R) + ' /NOSHOW');
end;

{ Original D-Fend: Exe can have an emulator prefix ("DOSBox:", "ScummVM:",
  "Windows:", "QBasic:", "FreeDOS:"). For DOSBox, remove at least "DOSBox:" . }
function CleanGameExe(const S: string): string;
begin
  Result := Trim(S);
  if (Length(Result) >= 7) and SameText(Copy(Result, 1, 7), 'DOSBox:') then
    Result := Copy(Result, 8, MaxInt);
end;

{ DOS absolute path with a drive letter (C:\..., d:\...) is NOT a host path. }
function IsDriveLetterPath(const S: string): Boolean;
begin
  Result := (Length(S) > 1) and (S[2] = ':') and
    (S[1] in ['A'..'Z', 'a'..'z']);
end;

function WriteProfileConf(AProfile: TGameProfile; const AConfPath: string): Boolean;
begin
  Result := WriteProfileConfEx(AProfile, AConfPath, AProfile.GameExe,
    AProfile.GameParameters,
    AProfile.IniReadBool('Extra', 'CloseOnExit', False) and (AProfile.GameExe <> ''));
end;

{ --- DOSBox shortname: port of oracle D-Fend algorithm 3 ("real DOSBox") ---
  Source: D-Fend/DOSBoxShortNameUnit.pas + D-Fend/FileNameConvertor.pas
  (TFileNameConvertor is a port of DOSBox's own SFN generation).
  Linux adaptations: FindFirst '*.*' -> '*' (on Linux '*.*' doesn't match names
  without a dot), LinuxMode=True (CompareStr), WinExpandLongPathName ->
  case-insensitive scan of entries, MessageDlg warnings omitted. }

type
  TFnInfo = record
    ShortName: String;
    LongName: String;
    IsDir: Boolean;
    ShortNumber: Integer;
  end;
  PFnInfo = ^TFnInfo;
  TLongNameRec = record
    FnInfo: PFnInfo;
    LongName: string;
  end;
  PLongNameRec = ^TLongNameRec;

  TFileNameConvertor = class(TObject)
  private
    ItemList: TList;
    LongNameList: TList;
    function GetItem(Index: Integer): TFnInfo;
    procedure NewItem(LongName: String; IsDir: Boolean);
    procedure SortItems;
    function AddItemSorted(List: TList; Item: Pointer; SCompare: TListSortCompare): Integer;
    function GetItemsCount: Integer;
    procedure CreateShortName(var Item: TFnInfo);
    function CreateShortNameNumber(ShortName: String): Integer;
    function CompareShortName(const ComparedName, ListedName: String): Integer;
    function RemoveSpaces(var S: String): Boolean;
    procedure RemoveTrailingDot(Name: String);
  public
    constructor Create(ParentDir: String);
    destructor Destroy; override;
    procedure Clear;
    procedure ReadDir(ParentDir: String);
    property ItemsCount: Integer read GetItemsCount;
    property Items[Index: Integer]: TFnInfo read GetItem;
    function IndexofShortName(ShortName: String): Integer;
    function IndexofLongName(LongName: String): Integer;
    function FindLongName(ShortName: String): String;
    function FindShortName(LongName: String): String;
  end;

function CompareFnItems(Item1, Item2: Pointer): Integer;
begin
  if Item1 = nil then
  begin
    if Item2 = nil then Result := 0 else Result := -1;
  end
  else if Item2 = nil then
    Result := -1
  else
    Result := CompareStr(PFnInfo(Item1)^.ShortName, PFnInfo(Item2)^.ShortName);
end;

function CompareFnLongItems(Item1, Item2: Pointer): Integer;
begin
  if Item1 = nil then
  begin
    if Item2 = nil then Result := 0 else Result := -1;
  end
  else if Item2 = nil then
    Result := -1
  else
    Result := CompareStr(PLongNameRec(Item1)^.LongName, PLongNameRec(Item2)^.LongName);
end;

constructor TFileNameConvertor.Create(ParentDir: String);
begin
  inherited Create;
  ItemList := TList.Create;
  LongNameList := TList.Create;
  ReadDir(ParentDir);
end;

destructor TFileNameConvertor.Destroy;
begin
  Clear;
  ItemList.Free;
  LongNameList.Free;
  inherited Destroy;
end;

procedure TFileNameConvertor.Clear;
var
  I: Integer;
begin
  if ItemList <> nil then
  begin
    for I := 0 to ItemList.Count - 1 do
      if ItemList[I] <> nil then
        Dispose(PFnInfo(ItemList[I]));
    ItemList.Clear;
  end;
  if LongNameList <> nil then
  begin
    for I := 0 to LongNameList.Count - 1 do
      if LongNameList[I] <> nil then
        Dispose(PLongNameRec(LongNameList[I]));
    LongNameList.Clear;
  end;
end;

procedure TFileNameConvertor.ReadDir(ParentDir: String);
var
  Rec: TSearchRec;
  I: Integer;
begin
  ParentDir := IncludeTrailingPathDelimiter(ParentDir);
  if not DirectoryExists(ParentDir) then Exit;
  I := FindFirst(ParentDir + '*', faAnyFile, Rec);
  try
    while I = 0 do
    begin
      if (Rec.Name <> '.') and (Rec.Name <> '..') then
        NewItem(Rec.Name, (Rec.Attr and faDirectory) > 0);
      I := FindNext(Rec);
    end;
  finally
    SysUtils.FindClose(Rec);
  end;
end;

procedure TFileNameConvertor.SortItems;
begin
  ItemList.Sort(@CompareFnItems);
  LongNameList.Sort(@CompareFnLongItems);
end;

function TFileNameConvertor.AddItemSorted(List: TList; Item: Pointer; SCompare: TListSortCompare): Integer;
var
  InsertIndex: Integer;
  I: Integer;
begin
  InsertIndex := -1;
  if (List.Count > 0) and (SCompare(Item, List.Last) < 0) then
    for I := 0 to List.Count - 1 do
      if SCompare(Item, List[I]) < 0 then
      begin
        InsertIndex := I;
        Break;
      end;
  if InsertIndex >= 0 then
  begin
    List.Insert(InsertIndex, Item);
    Result := InsertIndex;
  end
  else
    Result := List.Add(Item);
end;

function TFileNameConvertor.GetItemsCount: Integer;
begin
  Result := ItemList.Count;
end;

function TFileNameConvertor.GetItem(Index: Integer): TFnInfo;
begin
  Result := PFnInfo(ItemList[Index])^;
end;

procedure TFileNameConvertor.RemoveTrailingDot(Name: String);
begin
  { like in the oracle source: parameter by value, no effect }
  if (Length(Name) > 0) and (Name <> '.') and (Name <> '..') and (Name[Length(Name)] = '.') then
    Delete(Name, Length(Name), 1);
end;

function TFileNameConvertor.FindLongName(ShortName: String): String;
var
  I: Integer;
begin
  I := IndexofShortName(ShortName);
  if (I >= 0) and (I < ItemList.Count) then
    Result := PFnInfo(ItemList[I])^.LongName
  else
    Result := '';
end;

function TFileNameConvertor.FindShortName(LongName: String): String;
var
  I: Integer;
begin
  I := IndexofLongName(LongName);
  if (I >= 0) and (I < ItemList.Count) then
    Result := PFnInfo(ItemList[I])^.ShortName
  else
    Result := '';
end;

function TFileNameConvertor.IndexofShortName(ShortName: String): Integer;
var
  low, high, mid, res: Integer;
begin
  Result := -1;
  RemoveTrailingDot(ShortName);
  low := 0;
  high := ItemList.Count - 1;
  while low <= high do
  begin
    mid := (low + high) div 2;
    res := CompareStr(ShortName, PFnInfo(ItemList[mid])^.ShortName);
    if res > 0 then low := mid + 1
    else if res < 0 then high := mid - 1
    else
    begin
      Result := mid;
      Exit;
    end;
  end;
end;

function TFileNameConvertor.IndexofLongName(LongName: String): Integer;
var
  low, high, mid, res: Integer;
begin
  Result := -1;
  low := 0;
  high := LongNameList.Count - 1;
  while low <= high do
  begin
    mid := (low + high) div 2;
    res := CompareStr(LongName, PLongNameRec(LongNameList[mid])^.LongName);
    if res > 0 then low := mid + 1
    else if res < 0 then high := mid - 1
    else
    begin
      Result := IndexOfShortName(PLongNameRec(LongNameList[mid])^.FnInfo^.ShortName);
      Exit;
    end;
  end;
end;

procedure TFileNameConvertor.NewItem(LongName: String; IsDir: Boolean);
var
  Item: TFnInfo;
  PItem: PFnInfo;
  PLongN: PLongNameRec;
begin
  Item.LongName := LongName;
  Item.ShortName := '';
  Item.IsDir := IsDir;
  Item.ShortNumber := 0;
  CreateShortName(Item);
  New(PItem);
  PItem^ := Item;
  AddItemSorted(ItemList, PItem, @CompareFnItems);
  New(PLongN);
  PLongN^.LongName := LongName;
  PLongN^.FnInfo := PItem;
  AddItemSorted(LongNameList, PLongN, @CompareFnLongItems);
end;

function TFileNameConvertor.RemoveSpaces(var S: String): Boolean;
var
  I: Integer;
  S1: String;
begin
  S1 := '';
  for I := 1 to Length(S) do
    if S[I] <> ' ' then S1 := S1 + S[I];
  Result := S1 <> S;
  S := S1;
end;

function TFileNameConvertor.CompareShortName(const ComparedName, ListedName: String): Integer;
var
  cps, compareCount1, numberSize, compareCount2: Integer;
begin
  cps := Pos('~', ListedName);
  if cps > 0 then
  begin
    compareCount1 := cps - 1;
    numberSize := Pos('.', Copy(ListedName, cps, MaxInt)) - 1;
    if numberSize < 0 then numberSize := Length(ListedName) - cps + 1;
    compareCount2 := Pos('.', ComparedName) - 1;
    if compareCount2 < 0 then compareCount2 := Length(ComparedName);
    if compareCount2 > 8 then compareCount2 := 8;
    if compareCount2 > (compareCount1 + numberSize) then
      compareCount1 := compareCount2 - numberSize;
    Result := CompareStr(Copy(ComparedName, 1, compareCount1), Copy(ListedName, 1, compareCount1));
  end
  else
    Result := CompareStr(ComparedName, ListedName);
end;

function TFileNameConvertor.CreateShortNameNumber(ShortName: String): Integer;
var
  low, high, mid, res: Integer;
begin
  Result := 0;
  low := 0;
  high := ItemList.Count - 1;
  while low <= high do
  begin
    mid := (low + high) div 2;
    res := CompareShortName(ShortName, PFnInfo(ItemList[mid])^.ShortName);
    if res > 0 then low := mid + 1
    else if res < 0 then high := mid - 1
    else
    begin
      while (mid < ItemList.Count) and (CompareShortName(ShortName, PFnInfo(ItemList[mid])^.ShortName) = 0) do
      begin
        Result := PFnInfo(ItemList[mid])^.ShortNumber;
        Inc(mid);
      end;
      Break;
    end;
  end;
  Inc(Result);
end;

procedure TFileNameConvertor.CreateShortName(var Item: TFnInfo);
var
  len, lenExt, ps: Integer;
  createShort: Boolean;
  tmpName, numStr: String;
begin
  tmpName := UpperCase(Item.LongName);
  createShort := RemoveSpaces(tmpName);
  ps := Pos('.', tmpName);
  if ps > 0 then
  begin
    lenExt := Length(tmpName) - ps;
    if lenExt > 3 then
    begin
      while (tmpName <> '') and (tmpName[1] = '.') do
        Delete(tmpName, 1, 1);
      createShort := true;
    end;
    ps := Pos('.', tmpName);
    if ps > 0 then len := ps - 1 else len := Length(tmpName);
  end
  else
    len := Length(tmpName);

  createShort := createShort or (len > 8);
  if not createShort then
    createShort := FindLongName(tmpName) <> '';

  if createShort then
  begin
    Item.ShortNumber := CreateShortNameNumber(tmpName);
    numStr := IntToStr(Item.ShortNumber);
    if (len + Length(numStr) + 1) > 8 then
      Item.ShortName := Copy(tmpName, 1, 8 - 1 - Length(numStr))
    else
      Item.ShortName := Copy(tmpName, 1, len);
    Item.ShortName := Item.ShortName + '~' + numStr;
    if ps > 0 then
    begin
      ps := LastDelimiter('.', tmpName);
      if ps > 0 then
        Item.ShortName := Item.ShortName + Copy(tmpName, ps, 4);
    end;
  end
  else
    Item.ShortName := tmpName;
  RemoveTrailingDot(Item.ShortName);
end;

function ExpandLongPiece(const ParentDir, Name: string): string;
var
  Rec: TSearchRec;
  PD: string;
begin
  Result := Name;
  PD := IncludeTrailingPathDelimiter(ParentDir);
  if FindFirst(PD + '*', faAnyFile, Rec) = 0 then
  try
    repeat
      if SameText(Rec.Name, Name) then
      begin
        Result := Rec.Name;
        Exit;
      end;
    until FindNext(Rec) <> 0;
  finally
    SysUtils.FindClose(Rec);
  end;
end;

function IsOnlyDotsStr(const FileName: string): Boolean;
var
  I: Integer;
begin
  Result := False;
  if FileName = '' then Exit;
  Result := True;
  for I := 1 to Length(FileName) do
    if FileName[I] <> '.' then Result := False;
end;

{ RealDOSBoxShortName / ConvertLongFileNameToShort (LinuxMode), without
  MessageDlg warnings: on error returns LongName, like the oracle. }
function RealDOSBoxShortName(const RootPath, LongName: string): string;
var
  PD, RealLong, S: string;
  Conv: TFileNameConvertor;
begin
  Result := LongName;
  PD := IncludeTrailingPathDelimiter(RootPath);
  if (PD = '') or not DirectoryExists(PD) then Exit;
  if (Pos('\', LongName) > 0) or (Pos('/', LongName) > 0) or (Pos(':', LongName) > 0) then Exit;
  RealLong := ExpandLongPiece(PD, LongName);
  if not FileExists(PD + RealLong) and not DirectoryExists(PD + RealLong) then Exit;
  if IsOnlyDotsStr(LongName) then Exit;
  Conv := TFileNameConvertor.Create(PD);
  try
    S := Conv.FindShortName(RealLong);
    if S <> '' then Result := S;
  finally
    Conv.Free;
  end;
end;


{ --- DOSBoxShortFileNameAlgorithm 1/2 (oracle DOSBoxShortNameUnit) --- }

function SFNAllowedByte(B: Byte): Boolean;
begin
  Result := (B >= 128) or (Chr(B) in ['A'..'Z', 'a'..'z', '0'..'9',
    '-', '_', '=', '.', ',', ';', '!', '(', ')', '$', '#', '@',
    '{', '}', '&', '''', '`', '~']);
end;

function SFNRemoveIllegal(const S: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(S) do
    if SFNAllowedByte(Ord(S[i])) then Result := Result + S[i];
end;

function SFNPathNameOK(const AName: string): Boolean;
var
  Name, Ext, Sub: string;
  i, Dot: Integer;
begin
  Result := False;
  Sub := AName;
  { only the last component (oracle: after the last '\') }
  for i := Length(Sub) downto 1 do
    if (Sub[i] = '\') or (Sub[i] = '/') then
    begin
      Sub := Copy(Sub, i + 1, MaxInt);
      Break;
    end;
  Dot := Pos('.', Sub);
  if Dot > 0 then
  begin
    Name := Copy(Sub, 1, Dot - 1);
    Ext := Copy(Sub, Dot + 1, MaxInt);
  end
  else
  begin
    Name := Sub;
    Ext := '';
  end;
  if (Length(Name) > 8) or (Length(Ext) > 3) then Exit;
  for i := 1 to Length(Name) do
    if not SFNAllowedByte(Ord(Name[i])) then Exit;
  for i := 1 to Length(Ext) do
    if not SFNAllowedByte(Ord(Ext[i])) then Exit;
  Result := True;
end;

procedure SFNGetShortParts(const AName: string;
  var Name, Ext: string);
var
  Dot: Integer;
begin
  Dot := Pos('.', AName);
  if Dot > 0 then
  begin
    Name := Copy(AName, 1, Dot - 1);
    Ext := Copy(AName, Dot + 1, MaxInt);
  end
  else
  begin
    Name := AName;
    Ext := '';
  end;
  Name := SFNRemoveIllegal(Name);
  if Name <> '' then Name := UpperCase(Name);
  Ext := SFNRemoveIllegal(Ext);
  if Ext <> '' then Ext := UpperCase(Ext);
  if Length(Name) > 8 then Name := Copy(Name, 1, 8);
  if Length(Ext) > 3 then Ext := Copy(Ext, 1, 3);
end;

function SFNFilesWithSameShortName(const AParentDir, AName,
  AExt: string; ADigits: Integer): TStringList;
var
  Rec: TSearchRec;
  Base, Name2, Ext2: string;
  TruncName: string;
begin
  Result := TStringList.Create;
  Base := IncludeTrailingPathDelimiter(AParentDir);
  TruncName := Copy(AName, 1, 8 - 1 - ADigits);
  if FindFirst(Base + '*', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Name <> '.') and (Rec.Name <> '..') then
      begin
        if not SFNPathNameOK(Rec.Name) then
        begin
          SFNGetShortParts(Rec.Name, Name2, Ext2);
          Name2 := Copy(Name2, 1, 8 - 1 - ADigits);
          if (Name2 = TruncName) and (Ext2 = AExt) then
            Result.Add(Rec.Name);
        end;
      end;
    until FindNext(Rec) <> 0;
  finally
    SysUtils.FindClose(Rec);
  end;
end;

function NewDOSBoxShortName(const RootPath, LongName: string): string;
var
  PDir, Name, Ext, NumStr: string;
  i, Digits, Limit: Integer;
  St: TStringList;
begin
  Result := '';
  if PrgSetup <> nil then
    PDir := IncludeTrailingPathDelimiter(
      MakeAbsPath(RootPath, PrgSetup.BaseDir))
  else
    PDir := IncludeTrailingPathDelimiter(RootPath);
  if (not DirectoryExists(PDir + LongName)) and
     (not FileExists(PDir + LongName)) then Exit;
  if SFNPathNameOK(LongName) then
  begin
    Result := UpperCase(LongName);
    Exit;
  end;
  SFNGetShortParts(LongName, Name, Ext);
  Digits := 0;
  St := nil;
  try
    repeat
      Inc(Digits);
      St.Free;
      St := SFNFilesWithSameShortName(PDir, Name, Ext, Digits);
      Limit := 1;
      for i := 1 to Digits do Limit := Limit * 10;
    until St.Count < Limit;
    St.Sort;
    for i := 0 to St.Count - 1 do
      if SameText(St[i], LongName) then
      begin
        NumStr := IntToStr(i + 1);
        Result := Copy(Name, 1, 8 - 1 - Length(NumStr)) + '~' + NumStr;
        { oracle does not append the extension here; our caller
          uses the result as a file name, so we append it }
        if Ext <> '' then Result := Result + '.' + Ext;
        Break;
      end;
  finally
    St.Free;
  end;
end;

{ Algorithm 1 (old): the oracle uses Windows GetShortPathName as the
  "system short name" and from it counts ~n per sorted group of
  same prefixes. On Linux there is no system 8.3 alias, so as the
  source we use our RealDOSBox algorithm (FindShortName), and we obtain the
  reference by stripping '~'+digits from the base - the same intended
  result without the oracle's minus-2 quirk that breaks extensions. }
function OldDOSBoxShortName(const RootPath, LongName: string): string;
var
  PD, RealLong, SysShort, RefBase, ExtPart, CandBase, CandShort: string;
  Conv: TFileNameConvertor;
  St: TStringList;
  Rec: TSearchRec;
  i, Num: Integer;

  function StripTildeSuffix(const Base: string): string;
  var
    k: Integer;
  begin
    Result := Base;
    k := Length(Result);
    while (k > 0) and (Result[k] in ['0'..'9']) do Dec(k);
    if (k > 0) and (k < Length(Result)) and (Result[k] = '~') then
      Result := Copy(Result, 1, k - 1);
  end;

  function BaseOf(const ShortName: string): string;
  var
    D: Integer;
  begin
    D := Pos('.', ShortName);
    if D > 0 then
      Result := StripTildeSuffix(Copy(ShortName, 1, D - 1))
    else
      Result := StripTildeSuffix(ShortName);
  end;

begin
  Result := LongName;
  PD := IncludeTrailingPathDelimiter(RootPath);
  if (PD = '') or not DirectoryExists(PD) then Exit;
  if (Pos('\', LongName) > 0) or (Pos('/', LongName) > 0) or
     (Pos(':', LongName) > 0) then Exit;
  RealLong := ExpandLongPiece(PD, LongName);
  if not FileExists(PD + RealLong) and not DirectoryExists(PD + RealLong) then Exit;
  if IsOnlyDotsStr(LongName) then Exit;

  Conv := TFileNameConvertor.Create(PD);
  St := TStringList.Create;
  try
    SysShort := Conv.FindShortName(RealLong);
    if SysShort = '' then Exit;
    if SameText(SysShort, LongName) then
    begin
      Result := UpperCase(LongName);
      Exit;
    end;
    RefBase := UpperCase(BaseOf(SysShort));
    if Pos('.', LongName) > 0 then
      ExtPart := UpperCase(Copy(LongName, Pos('.', LongName) + 1, MaxInt))
    else
      ExtPart := '';
    if FindFirst(PD + '*', faAnyFile, Rec) = 0 then
    try
      repeat
        if (Rec.Attr and faDirectory) = 0 then
        begin
          CandShort := Conv.FindShortName(Rec.Name);
          if CandShort = '' then Continue;
          CandBase := UpperCase(BaseOf(CandShort));
          if CandBase = RefBase then St.Add(Rec.Name);
        end;
      until FindNext(Rec) <> 0;
    finally
      SysUtils.FindClose(Rec);
    end;
    St.Sort;
    Num := 1;
    for i := 0 to St.Count - 1 do
      if SameText(St[i], LongName) then
      begin
        Num := i + 1;
        Break;
      end;
    Result := Copy(RefBase, 1, 8 - 1 - Length(IntToStr(Num))) +
      '~' + IntToStr(Num);
    if ExtPart <> '' then Result := Result + '.' + ExtPart;
  finally
    St.Free;
    Conv.Free;
  end;
end;

function DOSBoxShortNameOracle(const RootPath, LongName: string): string;
var
  Algo: Integer;
begin
  Algo := 3;
  if PrgSetup <> nil then
    Algo := PrgSetup.DOSBoxShortFileNameAlgorithm;
  case Algo of
    1: Result := OldDOSBoxShortName(RootPath, LongName);
    2:
      begin
        Result := NewDOSBoxShortName(RootPath, LongName);
        if Result = '' then
          Result := OldDOSBoxShortName(RootPath, LongName);
      end;
  else
    Result := RealDOSBoxShortName(RootPath, LongName);
  end;
end;

function Short83DirName(const ParentDir, CompName: string): string;
begin
  Result := DOSBoxShortNameOracle(ParentDir, CompName);
end;

function Short83FileName(const ParentDir, FileName: string): string;
begin
  Result := DOSBoxShortNameOracle(ParentDir, FileName);
end;

procedure RunLog(const Msg: string); forward;

{ --- DOSBox-0 binding (oracle DosBoxUnit BuildConfFile/BuildAutoexec) ---
  Resolution order: profile -> global DOSBox-0 setting ->
  hardcoded default ('US (US)' / '437', in oracle from LanguageSetup).
  Layout values are of the form 'US (US)', codepage '437 (United States)'
  (GameDBUnit DefaultValuesKeyboardLayout/Codepage lists): for layout
  the content of the parentheses is extracted, for codepage the part before the parentheses. }

{ Oracle GetDOSBoxNr (GameDBTools): the profile selects the installation by name
  from [dosbox] DOSBoxDirectory; 'default'/empty -> 0 }
function DOSBoxNrForProfile(AProfile: TGameProfile): Integer;
var
  S: string;
  i: Integer;
begin
  Result := 0;
  if (AProfile = nil) or (PrgSetup = nil) then Exit;
  S := Trim(AProfile.CustomDOSBoxDir);
  if (S = '') or SameText(S, 'default') then Exit;
  for i := 1 to PrgSetup.DOSBoxSettingsCount - 1 do
    if SameText(Trim(PrgSetup.DOSBoxSettings[i].Name), S) then
    begin
      Result := i;
      Exit;
    end;
end;

function EffectiveDOSBoxSetting(AProfile: TGameProfile): TDOSBoxSetting;
begin
  if PrgSetup = nil then
    Result := nil
  else
    Result := PrgSetup.DOSBoxSettings[DOSBoxNrForProfile(AProfile)];
end;

function HostBaseName(const P: string): string;
begin
  Result := ExtractFileName(StringReplace(P, '\', '/', [rfReplaceAll]));
end;

procedure ResolveKeyboard(AProfile: TGameProfile; ADBS: TDOSBoxSetting;
  out LayoutCode, CodepageNum: string);

  function IsUnset(const S: string): Boolean;
  var
    T: string;
  begin
    T := Trim(S);
    Result := (T = '') or SameText(T, 'default') or SameText(T, 'auto');
  end;

  function FromParens(const S: string): string;
  var
    P1, P2: Integer;
    Inner: string;
  begin
    Result := Trim(S);
    P1 := Pos('(', Result);
    if P1 > 0 then
    begin
      P2 := Pos(')', Copy(Result, P1 + 1, MaxInt));
      if P2 > 0 then
      begin
        Inner := Trim(Copy(Result, P1 + 1, P2 - 1));
        if Inner <> '' then Result := Inner;
      end;
    end;
  end;

  function BeforeParens(const S: string): string;
  var
    P1: Integer;
  begin
    Result := Trim(S);
    P1 := Pos('(', Result);
    if P1 > 0 then Result := Trim(Copy(Result, 1, P1 - 1));
  end;

var
  Raw: string;
begin
  Raw := AProfile.KeyboardLayout;
  if IsUnset(Raw) and (ADBS <> nil) then Raw := ADBS.KeyboardLayout;
  if IsUnset(Raw) then Raw := 'US (US)';
  LayoutCode := LowerCase(FromParens(Raw));

  Raw := AProfile.Codepage;
  if IsUnset(Raw) and (ADBS <> nil) then Raw := ADBS.Codepage;
  if IsUnset(Raw) then Raw := '437';
  CodepageNum := BeforeParens(Raw);
end;

{ Oracle [sdl] mapperfile: profile CustomKeyMappingFile ('default' ->
  global DOSBoxMapperFile/LocationMap), made absolute. Unlike the
  original, we write the line only if the file exists (otherwise Staging
  warns "Failed loading mapperfile" on every launch and uses the default). }
function LazDFendMapperName(AProfile: TGameProfile): string; forward;

function ResolveMapperPath(AProfile: TGameProfile;
  ADBS: TDOSBoxSetting): string;
var
  Raw, Res: string;
begin
  Result := '';
  Raw := Trim(AProfile.CustomKeyMappingFile);
  if (Raw = '') or SameText(Raw, 'default') then
  begin
    if ADBS <> nil then Raw := Trim(ADBS.MapperFile) else Raw := '';
  end;
  if Raw = '' then
  begin
    Result := LazDFendMapperName(AProfile);
    Exit;
  end;
  Res := AProfile.ResolvePath(Raw);
  if FileExists(Res) then
  begin
    Result := Res;
    Exit;
  end;
  Res := MakeAbsPath(Raw, FindProgramDir);
  if FileExists(Res) then
    Result := Res
  else
    Result := LazDFendMapperName(AProfile);
end;

{ LazDFend mapper (resources/mapperfiles/lazdfend.map): Ctrl+F10
  capture changes to Ctrl+Alt+F10 so it doesn't interfere with the Linux system
  shortcut; the rest is Staging default (xenon2 base). Applies only
  when the effective emulator is the bundled Staging - for external
  DOSBox-X etc. we write nothing (format/name differ). }
function LazDFendMapperName(AProfile: TGameProfile): string;
var
  Bundled, Effective: string;
begin
  Result := '';
  Bundled := BundledDOSBoxPath;
  if Bundled = '' then Exit;
  Effective := FindDOSBoxForProfile(AProfile);
  if SameText(ExpandFileName(Effective), ExpandFileName(Bundled)) then
  begin
    if FileExists(FindProgramDir + 'DOSBoxStaging' + PathDelim +
        'resources' + PathDelim + 'mapperfiles' + PathDelim +
        'lazdfend.map') then
      Result := 'lazdfend.map';
  end;
end;

{ Oracle [dosbox] language=: profile CustomDOSBoxLanguage ('ENGLISH' =
  no line; ''/'default' -> global DosBoxLanguageFile), then basename
  check in the program's DOSBoxLang subfolder; line only if the file exists. }
function ResolveDosBoxLanguage(AProfile: TGameProfile;
  ADBS: TDOSBoxSetting): string;
var
  Dirs: TStringList;
  Raw, S, T, Exe: string;

  procedure AddDir(const D: string);
  begin
    if (D <> '') and (Dirs.IndexOf(D) < 0) then Dirs.Add(D);
  end;

  procedure AddLocationDir(const Loc: string);
  var
    Resolved: string;
  begin
    Resolved := ResolveEmulatorLocation(Loc);
    if Resolved <> '' then
      AddDir(IncludeTrailingPathDelimiter(ExtractFilePath(Resolved)));
  end;

  function FindInDirs(const BaseName: string): string;
  var
    J: Integer;
    Cand: string;
  begin
    Result := '';
    for J := 0 to Dirs.Count - 1 do
    begin
      Cand := Dirs[J] + BaseName;
      if FileExists(Cand) then
      begin
        Result := Cand;
        Exit;
      end;
    end;
  end;

begin
  Result := '';
  if SameText(Trim(AProfile.CustomDOSBoxLanguage), 'ENGLISH') then Exit;
  Dirs := TStringList.Create;
  try
    AddLocationDir(AProfile.CustomDOSBoxDir);
    if ADBS <> nil then AddLocationDir(ADBS.Location)
    else if PrgSetup <> nil then AddLocationDir(PrgSetup.DOSBoxLocation);
    Exe := BundledDOSBoxPath;
    if Exe <> '' then AddDir(IncludeTrailingPathDelimiter(ExtractFilePath(Exe)));

    S := '';
    Raw := Trim(AProfile.CustomDOSBoxLanguage);
    if (Raw <> '') and not SameText(Raw, 'default') then
    begin
      T := AProfile.ResolvePath(Raw);
      if FileExists(T) then
        S := T
      else
        S := FindInDirs(HostBaseName(Raw));
    end;
    if S = '' then
    begin
      if ADBS <> nil then Raw := Trim(ADBS.LanguageFile) else Raw := '';
      if Raw <> '' then
      begin
        T := MakeAbsPath(Raw, FindProgramDir);
        if FileExists(T) then
          S := T
        else
          S := FindInDirs(HostBaseName(Raw));
      end;
    end;
    if S = '' then Exit;
    T := FindProgramDir + 'DOSBoxLang' + PathDelim + HostBaseName(S);
    if FileExists(T) then S := T;
    if FileExists(S) then Result := S;
  finally
    Dirs.Free;
  end;
end;

{ Oracle RunDosBox: SDLVideodriver is NOT written to conf, but as env var
  SDL_VIDEODRIVER for the DOSBox process (oracle: 'windib'/'directx' in
  lowercase). On Linux Windows values make no sense (SDL2 doesn't
  recognize them, DOSBox would be left without video) so we skip them; an explicitly
  requested SDL2 driver (x11, wayland, ...) is passed through as is. }
function SDLVideoDriverEnvValue(AProfile: TGameProfile): string;
var
  V: string;
  i: Integer;
  ADBS: TDOSBoxSetting;
begin
  Result := '';
  ADBS := EffectiveDOSBoxSetting(AProfile);
  if ADBS = nil then Exit;
  V := LowerCase(Trim(ADBS.SDLVideodriver));
  if (V = '') or (V = 'default') or (V = 'auto') then Exit;
  for i := 1 to Length(V) do
    if not (V[i] in ['a'..'z', '0'..'9', '-', '_']) then Exit;
{$IFDEF WINDOWS}
  Result := V;
{$ELSE}
  if (V = 'directx') or (V = 'windib') then Exit;
  Result := V;
{$ENDIF}
end;

{ Staging [sdl] output normalization (same set on Linux+Windows):
  DOSBox Staging 0.83 accepts only opengl/texture/texturenb;
  legacy oracle values (surface/overlay/openglnb/ddraw)
  would otherwise fall back to opengl with an error log. Profiles are not touched -
  mapping is only during conf emission.
    opengl/openglnb/overlay/ddraw (and unknown) -> opengl
    surface -> texturenb (no OpenGL requirement, nearest pixels)
    texture/texturenb -> unchanged }
function MapStagingOutput(const AValue: string): string;
var
  V: string;
begin
  V := LowerCase(Trim(AValue));
  if V = 'texture' then
    Result := 'texture'
  else if V = 'texturenb' then
    Result := 'texturenb'
  else if V = 'surface' then
    Result := 'texturenb'
  else
    Result := 'opengl';
end;

function WriteProfileConfEx(AProfile: TGameProfile; const AConfPath: string;
  const AExe, AParams: string; AAddExit: Boolean): Boolean;
var
  Lines: TStringList;
  i: Integer;
  KbLayout, KbCodepage, MapperPath, LangPath, PxShader, TmpS: string;
  VRam: Integer;
  ExeAbs, ExeDir, BestLetter, BestInside, MidiDevice: string;
  GusDma, SbDmaC, SbHdmaC: Integer;
  GusOn: Boolean;
  BestMountSrc, DosPath, CurHost, ExeFile83: string;
  FreeDOSPath, FreeDOSUseDir, FreeDOSMount, FreeDOSUnmount: string;
  UsedLetters: string;
  Use4DOS, UseDOS32A, UseLoadFix: Boolean;
  InterpNr, InterpJ, InterpK: Integer;
  InterpHostFile, InterpDosPath, InterpParams, InterpMountLine,
    InterpUnmountLine, RunCmd, ExtNoDot: string;
  BestLen: Integer;
  St: TStringList;
  MountLine, Inside: string;
  FreeDriveLetters, NumCommands, MouseCommands: string;
  Imgs: TStringList;
  BootDrive: Char;
  BootLine, ImgPath, ImgDir, ImgFile: string;
  SameDir: Boolean;

  function IniS(const Sec, Key, Def: string): string;
  begin
    Result := AProfile.IniReadString(Sec, Key, Def);
  end;
  function IniI(const Sec, Key: string; Def: Integer): Integer;
  begin
    Result := AProfile.IniReadInteger(Sec, Key, Def);
  end;
  function IniB(const Sec, Key: string; Def: Boolean): Boolean;
  begin
    Result := AProfile.IniReadBool(Sec, Key, Def);
  end;

  function ResolveBootImage(const P: string): string;
  begin
    Result := P;
    if P = '' then Exit;
    if AProfile.BaseDir <> '' then
      Result := AProfile.ResolvePath(P)
    else if PrgSetup <> nil then
      Result := MakeAbsPath(P, PrgSetup.BaseDir);
  end;

  { DOS path of a host file (interpreter/QBasic): if the folder is already under
    a profile mount, that letter+relative path is used, otherwise
    the folder is temp-mounted on the first free letter from Y down
    (oracle MountUserInterpreter/MountQBasic) }
  function DosPathForHostFile(const AHostFile, AExtraUsed: string;
    out AMountLine, AUnmountLine: string): string;
  var
    HDir, BestLetter2, BestRemain, LetterList, TmpL, InsideP, MountSrc: string;
    k: Integer;
    StL: TStringList;
  begin
    Result := ExtractFileName(AHostFile);
    AMountLine := '';
    AUnmountLine := '';
    HDir := IncludeTrailingPathDelimiter(ExtractFilePath(AHostFile));
    if HDir = '' then Exit;
    BestLetter2 := '';
    BestRemain := '';
    LetterList := AExtraUsed;
    for k := 0 to AProfile.Mounts.Count - 1 do
    begin
      StL := ValueToList(AProfile.Mounts[k]);
      try
        if StL.Count < 3 then Continue;
        LetterList := LetterList + UpperCase(Trim(StL[2]));
        if (UpperCase(Trim(StL[1])) <> 'DRIVE') and
           (UpperCase(Trim(StL[1])) <> 'CDROM') and
           (UpperCase(Trim(StL[1])) <> 'FLOPPY') then Continue;
        InsideP := IncludeTrailingPathDelimiter(
          AProfile.ResolvePath(Trim(StL[0])));
        if SameText(Copy(HDir, 1, Length(InsideP)), InsideP) then
        begin
          MountSrc := Copy(HDir, Length(InsideP) + 1, MaxInt);
          if (BestLetter2 = '') or (Length(MountSrc) < Length(BestRemain)) then
          begin
            BestLetter2 := Trim(StL[2]);
            BestRemain := MountSrc;
          end;
        end;
      finally
        StL.Free;
      end;
    end;
    if BestLetter2 <> '' then
    begin
      BestRemain := StringReplace(BestRemain, '/', '\', [rfReplaceAll]);
      if BestRemain <> '' then
        Result := BestLetter2 + ':' + Chr(92) + BestRemain + ExtractFileName(AHostFile)
      else
        Result := BestLetter2 + ':' + Chr(92) + ExtractFileName(AHostFile);

    end
    else
    begin
      TmpL := 'Y';
      for k := Ord('Y') downto Ord('C') do
        if Pos(Chr(k), LetterList) = 0 then
        begin
          TmpL := Chr(k);
          Break;
        end;
      AMountLine := 'mount ' + TmpL + ': "' + HDir + '"';
      AUnmountLine := 'mount -u ' + TmpL;
      Result := TmpL + ':' + Chr(92) + ExtractFileName(AHostFile);
    end;
  end;

begin
  Lines := TStringList.Create;
  try
    { [sdl] - original BuildConfFile }
    Lines.Add('[sdl]');
    Lines.Add('fullscreen=' + BoolStr(AProfile.Fullscreen));
    Lines.Add('fulldouble=' + BoolStr(IniB('sdl', 'fulldouble', False)));
    if (AProfile.FullscreenResolution <> 'original') and (AProfile.FullscreenResolution <> '0x0') then
      Lines.Add('fullresolution=' + AProfile.FullscreenResolution);
    { Without window_size, Staging auto-size is computed from the initial
      text mode (720x400), so CGA/EGA 320x200 content in
      windowed mode crosses the window edges and 'wraps' (Ace of
      Aces: split image). So for 'original'/empty we write
      fixed 1024x768 - content is letterboxed into the window in all modes. }
    if (Trim(AProfile.WindowResolution) = '') or
       SameText(Trim(AProfile.WindowResolution), 'original') or
       SameText(Trim(AProfile.WindowResolution), '0x0') then
      Lines.Add('window_size=1024x768')
    else
      Lines.Add('window_size=' + Trim(AProfile.WindowResolution));
    if Trim(AProfile.Output) <> '' then
      Lines.Add('output=' + MapStagingOutput(AProfile.Output));
    Lines.Add('autolock=' + BoolStr(IniB('sdl', 'autolock', True)));
    Lines.Add('sensitivity=' + IntToStr(IniI('sdl', 'sensitivity', 100)));
    Lines.Add('usescancodes=' +
      BoolStr(IniB('sdl', 'usescancodes', IniB('sdl', 'usecancodes', True))));
    Lines.Add('priority=' + IniS('sdl', 'priority', 'higher,normal'));
    MapperPath := ResolveMapperPath(AProfile, EffectiveDOSBoxSetting(AProfile));
    if MapperPath <> '' then
      Lines.Add('mapperfile=' + MapperPath);
    if (PrgSetup <> nil) and PrgSetup.AllowPixelShader then
    begin
      PxShader := Trim(AProfile.PixelShader);
      if SameText(PxShader, 'none') then PxShader := '';
      if PxShader <> '' then
      begin
        if (Length(PxShader) < 3) or
           (not SameText(Copy(PxShader, Length(PxShader) - 2, 3), '.fx')) then
          PxShader := PxShader + '.fx';
        Lines.Add('pixelshader=' + PxShader);
      end;
    end;
    Lines.Add('');

    Lines.Add('[dosbox]');
    if Trim(AProfile.Machine) <> '' then
      Lines.Add('machine=' + Trim(AProfile.Machine))
    else
      Lines.Add('machine=' + IniS('dosbox', 'machine', 'svga_s3'));
    { capture_dir is in the [capture] section in DOSBox Staging; added below }
    Lines.Add('memsize=' + AProfile.Memory);
    LangPath := ResolveDosBoxLanguage(AProfile, EffectiveDOSBoxSetting(AProfile));
    if LangPath <> '' then
      Lines.Add('language=' + LangPath);
    if (PrgSetup <> nil) and PrgSetup.AllowVGAChipsetSettings then
    begin
      VRam := AProfile.VideoRam;
      if (VRam mod 1024) <> 0 then
        VRam := (VRam div 1024) + 1
      else
        VRam := VRam div 1024;
      Lines.Add('vmemsize=' + IntToStr(VRam));
    end;
    Lines.Add('');

    Lines.Add('[render]');
    Lines.Add('frameskip=' + IntToStr(IniI('render', 'frameskip', 0)));
    Lines.Add('aspect=' + BoolStr(IniB('render', 'aspect', True)));
    Lines.Add('scaler=' + IniS('render', 'scaler', 'normal2x'));
    Lines.Add('shader=crt-auto');
    Lines.Add('');

    Lines.Add('[cpu]');
    Lines.Add('core=' + AProfile.Core);
    Lines.Add('cputype=' + IniS('cpu', 'type', 'auto'));
    { 'auto' is not valid on DOSBox Staging; omit the key so it uses
      the built-in default (3000). Pass an explicit numeric value. }
    if Trim(AProfile.Cycles) = '' then
      Lines.Add('cpu_cycles=max')
    else if not SameText(Trim(AProfile.Cycles), 'auto') then
      Lines.Add('cpu_cycles=' + Trim(AProfile.Cycles));
    { CPU hotkey regulation (Ctrl+F11/F12 in Staging): they are enabled
      only when the installation's CycleHotkeys setting is enabled
      (DOSBox setup page), otherwise cycleup/cycledown = 0 so hotkeys
      cannot clash with system shortcuts (Linux F10/F11/F12)
      nor accidentally change the speed from the profile. }
    if (EffectiveDOSBoxSetting(AProfile) <> nil) and
       EffectiveDOSBoxSetting(AProfile).CycleHotkeys then
    begin
      Lines.Add('cycleup=' + IntToStr(IniI('cpu', 'cyclesup', 10)));
      Lines.Add('cycledown=' + IntToStr(IniI('cpu', 'cyclesdown', 20)));
    end
    else
    begin
      Lines.Add('cycleup=0');
      Lines.Add('cycledown=0');
    end;
    Lines.Add('');

    Lines.Add('[mixer]');
    Lines.Add('nosound=' + BoolStr(IniB('mixer', 'nosound', False)));
    Lines.Add('rate=' + IntToStr(IniI('mixer', 'rate', 44100)));
    Lines.Add('blocksize=' + IntToStr(IniI('mixer', 'blocksize', 2048)));
    Lines.Add('prebuffer=' + IntToStr(IniI('mixer', 'prebuffer', 10)));
    Lines.Add('');

    Lines.Add('[midi]');
    Lines.Add('mpu401=' + IniS('midi', 'mpu401', 'intelligent'));
    { 'default' in the oracle = no separate MIDI synth; mapping to
      'port' on Linux opens ALSA FluidSynth so music plays twice
      (MIDI synth + GUS/OPL) and the tone mixes - so the default is 'none'.
      Explicit values (alsa/fluidsynth/port/...) pass through. }
    MidiDevice := IniS('midi', 'device', 'none');
    if (MidiDevice = '') or SameText(MidiDevice, 'default') then MidiDevice := 'none';
    Lines.Add('mididevice=' + MidiDevice);
    TmpS := Trim(IniS('midi', 'config', ''));
    if TmpS <> '' then
      Lines.Add('midiconfig=' + TmpS);
    Lines.Add('');

    if AProfile.CaptureDir <> '' then
    begin
      Lines.Add('[capture]');
      Lines.Add('capture_dir=' + AProfile.ResolvePath(AProfile.CaptureDir));
      Lines.Add('');
    end;

    Lines.Add('[sblaster]');
    Lines.Add('sbtype=' + AProfile.SBType);
    Lines.Add('sbbase=' + IniS('sblaster', 'sbbase', '220'));
    Lines.Add('irq=' + IntToStr(IniI('sblaster', 'irq', 7)));
    Lines.Add('dma=' + IntToStr(IniI('sblaster', 'dma', 1)));
    Lines.Add('hdma=' + IntToStr(IniI('sblaster', 'hdma', 5)));
    Lines.Add('sbmixer=' + BoolStr(IniB('sblaster', 'mixer', True)));
    Lines.Add('oplmode=' + IniS('sblaster', 'oplmode', 'auto'));
    Lines.Add('oplrate=' + IntToStr(IniI('sblaster', 'oplrate', 44100)));
    Lines.Add('oplemu=' + IniS('sblaster', 'oplemu', 'default'));
    Lines.Add('');

    Lines.Add('[voodoo]');
    if AProfile.GlideEnabled then
      Lines.Add('voodoo=on')
    else
      Lines.Add('voodoo=off');
    Lines.Add('');

    Lines.Add('[gus]');
    GusOn := IniB('gus', 'gus', False);
    Lines.Add('gus=' + BoolStr(GusOn));
    Lines.Add('gusrate=' + IntToStr(IniI('gus', 'gusrate', 44100)));
    Lines.Add('gusbase=' + IniS('gus', 'gusbase', '240'));
    Lines.Add('gusirq=' + IntToStr(IniI('gus', 'irq1', IniI('gus', 'gusirq', 5))));
    GusDma := IniI('gus', 'dma1', IniI('gus', 'gusdma', 3));
    { DOSBox-Staging adaptation: GUS on DMA channel 1 (or the same as SB)
      with active SB16 crashes with bad_function_call/SIGSEGV when a game uses
      GUS DMA (e.g. Airlift Rescue). Redirect to free DMA 3;
      the game reads the channel it creates from the ULTRASND env variable that DOSBox sets. }
    if GusOn and (Trim(AProfile.SBType) <> '') and
       not SameText(Trim(AProfile.SBType), 'none') then
    begin
      SbDmaC := IniI('sblaster', 'dma', 1);
      SbHdmaC := IniI('sblaster', 'hdma', 5);
      if ((GusDma = 1) or (GusDma = SbDmaC) or (GusDma = SbHdmaC)) and
         (SbDmaC <> 3) and (SbHdmaC <> 3) then
      begin
        RunLog('GUS DMA remap ' + IntToStr(GusDma) + ' -> 3 (SB conflict, Staging crash avoidance) profile=' + AProfile.Name);
        GusDma := 3;
      end;
    end;
    Lines.Add('gusdma=' + IntToStr(GusDma));
    Lines.Add('ultradir=' + IniS('gus', 'ultradir', 'C:\ULTRASND'));
    Lines.Add('');

    Lines.Add('[speaker]');
    if IniB('speaker', 'pcspeaker', True) then Lines.Add('pcspeaker=impulse') else Lines.Add('pcspeaker=none');
    Lines.Add('pcrate=' + IntToStr(IniI('speaker', 'pcrate', 44100)));
    Lines.Add('tandy=' + IniS('speaker', 'tandy', 'auto'));
    Lines.Add('tandyrate=' + IntToStr(IniI('speaker', 'tandyrate', 44100)));
    Lines.Add('disney=' + BoolStr(IniB('speaker', 'disney', True)));
    Lines.Add('');

    Lines.Add('[joystick]');
    Lines.Add('joysticktype=' + IniS('joystick', 'joysticktype', 'none'));
    Lines.Add('timed=' + BoolStr(IniB('joystick', 'timed', True)));
    Lines.Add('autofire=' + BoolStr(IniB('joystick', 'autofire', False)));
    Lines.Add('swap34=' + BoolStr(IniB('joystick', 'swap34', False)));
    Lines.Add('buttonwrap=' + BoolStr(IniB('joystick', 'buttonwrap', False)));
    Lines.Add('');

    Lines.Add('[serial]');
    Lines.Add('serial1=' + LowerCase(IniS('serial', 'serial1', 'dummy')));
    Lines.Add('serial2=' + LowerCase(IniS('serial', 'serial2', 'dummy')));
    Lines.Add('serial3=' + LowerCase(IniS('serial', 'serial3', 'disabled')));
    Lines.Add('serial4=' + LowerCase(IniS('serial', 'serial4', 'disabled')));
    Lines.Add('');

    if IniB('ipx', 'ipx', False) then
    begin
      Lines.Add('[ipx]');
      Lines.Add('ipx=true');
      Lines.Add('');
    end;

    { DOSBox extended sections (oracle BuildConfFile, behind the Allow* gate) }
    if (PrgSetup <> nil) and PrgSetup.AllowVGAChipsetSettings then
    begin
      Lines.Add('[vga]');
      Lines.Add('svgachipset=' + AProfile.VGAChipset);
      Lines.Add('videoram=' + IntToStr(AProfile.VideoRam));
      Lines.Add('');
    end;
    if (PrgSetup <> nil) and PrgSetup.AllowPrinterSettings then
    begin
      Lines.Add('[printer]');
      Lines.Add('printer=' + BoolStr(AProfile.PrinterEnabled));
      if Trim(AProfile.CaptureDir) <> '' then
        Lines.Add('docpath=' + AProfile.ResolvePath(AProfile.CaptureDir))
      else
        Lines.Add('docpath=');
      Lines.Add('dpi=' + IntToStr(AProfile.PrinterResolution));
      Lines.Add('width=' + IntToStr(AProfile.PaperWidth));
      Lines.Add('height=' + IntToStr(AProfile.PaperHeight));
      Lines.Add('printoutput=' + AProfile.PrinterOutput);
      Lines.Add('multipage=' + BoolStr(AProfile.PrinterMultipage));
      Lines.Add('');
    end;
    if (PrgSetup <> nil) and PrgSetup.AllowNe2000 then
    begin
      Lines.Add('[ne2000]');
      Lines.Add('ne2000=' + BoolStr(AProfile.NE2000Enabled));
      Lines.Add('nicbase=' + AProfile.NE2000Base);
      Lines.Add('nicirq=' + IntToStr(AProfile.NE2000IRQ));
      Lines.Add('macaddr=' + AProfile.NE2000MAC);
      Lines.Add('realnic=' + AProfile.NE2000RealInterface);
      Lines.Add('');
    end;
    if (PrgSetup <> nil) and PrgSetup.AllowInnova then
    begin
      Lines.Add('[innova]');
      Lines.Add('innova=' + BoolStr(AProfile.InnovaEnabled));
      Lines.Add('samplerate=' + IntToStr(AProfile.InnovaRate));
      Lines.Add('sidbase=' + AProfile.InnovaBase);
      Lines.Add('quality=' + IntToStr(AProfile.InnovaQuality));
      Lines.Add('');
    end;

    Lines.Add('[dos]');
    Lines.Add('xms=' + BoolStr(IniB('dos', 'xms', True)));
    Lines.Add('ems=' + BoolStr(IniB('dos', 'ems', True)));
    Lines.Add('umb=' + BoolStr(IniB('dos', 'umb', True)));
    ResolveKeyboard(AProfile, EffectiveDOSBoxSetting(AProfile), KbLayout, KbCodepage);
    { Staging syntax: keyboard_layout=<layout> <codepage>. Staging rejects
      'none' (warning + fallback 'us'), so we omit the line then;
      'keyb none ...' in autoexec still carries 'none'
      like the original (classic DOSBox understands it). }
    if KbLayout <> 'none' then
    begin
      if KbCodepage <> '' then
        Lines.Add('keyboard_layout=' + KbLayout + ' ' + KbCodepage)
      else
        Lines.Add('keyboard_layout=' + KbLayout);
    end;
    Lines.Add('');

    { [autoexec] - original BuildAutoexec }
    Lines.Add('[autoexec]');
    Lines.Add('@echo off');

    St := DecodeToList(IniS('Extra', 'Environment', ''));
    try
      for i := 0 to St.Count - 1 do
        if Trim(St[i]) <> '' then Lines.Add('SET ' + St[i]);
    finally
      St.Free;
    end;

    { keyb command (oracle BuildAutoexec always adds it; without '> nul' so an
      error is visible if layout and codepage don't go together) }
    if KbCodepage <> '' then
      Lines.Add('keyb ' + KbLayout + ' ' + KbCodepage)
    else
      Lines.Add('keyb ' + KbLayout);
    if (PrgSetup <> nil) and PrgSetup.AllowTextModeLineChange then
    begin
      VRam := AProfile.TextModeLines;
      if VRam = 28 then Lines.Add('Z:\28.COM');
      if VRam = 50 then Lines.Add('Z:\50.COM');
    end;
    { oracle BuildAutoexec: reported DOS version, IPX init }
    TmpS := Trim(IniS('dos', 'ReportedDOSVersion', 'default'));
    if (TmpS <> '') and (not SameText(TmpS, 'default')) and
       (not SameText(TmpS, 'auto')) then
    begin
      PxShader := '';
      if Pos('.', TmpS) > 0 then
      begin
        PxShader := Trim(Copy(TmpS, Pos('.', TmpS) + 1, MaxInt));
        TmpS := Trim(Copy(TmpS, 1, Pos('.', TmpS) - 1));
      end;
      Lines.Add('ver set ' + TmpS + ' ' + PxShader);
    end;
    TmpS := Trim(IniS('ipx', 'type', 'none'));
    if SameText(TmpS, 'client') then
      Lines.Add('IPXNET CONNECT ' + IniS('ipx', 'address', '') + ' ' +
        IniS('ipx', 'port', '213'))
    else if SameText(TmpS, 'server') then
      Lines.Add('IPXNET STARTSERVER ' + IniS('ipx', 'port', '213'));

    // Mounts (like the original, without AutoMountCDs/FreeDOS additions)
    { A,B,C are occupied (C = default mount), Y is reserved in DOSBox
      Staging (automount resources/drives/y.conf), Z is internal }
    FreeDriveLetters := '---DEFGHIJKLMNOPQRSTUVWX--';
    if not AProfile.AutoexecOverrideMount then
    begin
      if AProfile.Mounts.Count = 0 then
      begin
        // Our new profiles: mount DataDir (or exe folder) as C:
        if AProfile.DataDir <> '' then
        begin
          Lines.Add('mount C "' + AProfile.ResolvePath(AProfile.DataDir) + '"');
          FreeDriveLetters[Ord('C') - Ord('A') + 1] := '-';
        end
        else if AProfile.GameExe <> '' then
        begin
          Lines.Add('mount C "' + ExtractFilePath(AProfile.ResolvePath(AProfile.GameExe)) + '"');
          FreeDriveLetters[Ord('C') - Ord('A') + 1] := '-';
        end;
      end
      else
      begin
        for i := 0 to AProfile.Mounts.Count - 1 do
        begin
          St := ValueToList(AProfile.Mounts[i]);
          try
            if St.Count >= 3 then
            begin
              TmpS := UpperCase(Trim(St[2]));
              if (Length(TmpS) = 1) and (TmpS[1] >= 'A') and (TmpS[1] <= 'Z') then
                FreeDriveLetters[Ord(TmpS[1]) - Ord('A') + 1] := '-';
            end;
          finally
            St.Free;
          end;
          MountLine := BuildMountData(AProfile.Mounts[i], AProfile);
          if MountLine <> '' then
          begin
            St := TStringList.Create;
            try
              St.Text := MountLine;
              Lines.AddStrings(St);
            finally
              St.Free;
            end;
          end;
        end;
      end;
    end;

    { Channels per the original (BuildAutoexec SetVolume): }
    AddVolume(Lines, AProfile, 'MASTER', 'Master');
    AddVolume(Lines, AProfile, 'DISNEY', 'Disney');
    AddVolume(Lines, AProfile, 'SPKR', 'Speaker');
    AddVolume(Lines, AProfile, 'GUS', 'GUS');
    AddVolume(Lines, AProfile, 'SB', 'SB');
    AddVolume(Lines, AProfile, 'FM', 'FM');
    AddVolume(Lines, AProfile, 'CDAUDIO', 'CD');

    { Num/Caps/Scroll lock and mouse (oracle BuildAutoexec) }
    NumCommands := '';
    TmpS := UpperCase(Trim(IniS('dos', 'NumLockStatus', '')));
    if (TmpS = 'ON') or (TmpS = '1') or (TmpS = 'TRUE') then NumCommands := '/N1';
    if (TmpS = 'OFF') or (TmpS = '0') or (TmpS = 'FALSE') then NumCommands := '/N0';
    TmpS := UpperCase(Trim(IniS('dos', 'CapsLockStatus', '')));
    if (TmpS = 'ON') or (TmpS = '1') or (TmpS = 'TRUE') then
    begin
      if NumCommands <> '' then NumCommands := NumCommands + ' ';
      NumCommands := NumCommands + '/C1';
    end;
    if (TmpS = 'OFF') or (TmpS = '0') or (TmpS = 'FALSE') then
    begin
      if NumCommands <> '' then NumCommands := NumCommands + ' ';
      NumCommands := NumCommands + '/C0';
    end;
    TmpS := UpperCase(Trim(IniS('dos', 'ScrollLockStatus', '')));
    if (TmpS = 'ON') or (TmpS = '1') or (TmpS = 'TRUE') then
    begin
      if NumCommands <> '' then NumCommands := NumCommands + ' ';
      NumCommands := NumCommands + '/S1';
    end;
    if (TmpS = 'OFF') or (TmpS = '0') or (TmpS = 'FALSE') then
    begin
      if NumCommands <> '' then NumCommands := NumCommands + ' ';
      NumCommands := NumCommands + '/S0';
    end;
    MouseCommands := '';
    if AProfile.Force2ButtonMouseMode then MouseCommands := '/Y';
    if AProfile.SwapMouseButtons then
    begin
      if MouseCommands <> '' then MouseCommands := MouseCommands + ' ';
      MouseCommands := MouseCommands + '/L';
    end;

    { FreeDOS temp mount (oracle TempMountFreeDOSDir): if the FreeDOS
      folder is already under some mount, that path is used, otherwise
      it is mounted on a free letter (from Y down) }
    Use4DOS := IniB('dos', '4DOS', False);
    UseDOS32A := IniB('dos', 'DOS32A', False);
    UseLoadFix := IniB('Extra', 'Loadhigh', False);
    FreeDOSUseDir := '';
    FreeDOSMount := '';
    FreeDOSUnmount := '';
    if (Use4DOS or UseDOS32A or (NumCommands <> '') or (MouseCommands <> '')) and
       (PrgSetup <> nil) and (Trim(PrgSetup.PathToFREEDOS) <> '') then
    begin
      FreeDOSPath := IncludeTrailingPathDelimiter(
        MakeAbsPath(PrgSetup.PathToFREEDOS, PrgSetup.BaseDir));
      if DirectoryExists(FreeDOSPath) then
      begin
        for i := 0 to AProfile.Mounts.Count - 1 do
        begin
          St := ValueToList(AProfile.Mounts[i]);
          try
            if St.Count < 3 then Continue;
            Inside := IncludeTrailingPathDelimiter(
              AProfile.ResolvePath(Trim(St[0])));
            if SameText(Copy(FreeDOSPath, 1, Length(Inside)), Inside) then
            begin
              FreeDOSUseDir := Trim(St[2]) + ':\' +
                StringReplace(Copy(FreeDOSPath, Length(Inside) + 1, MaxInt),
                  '/', '\', [rfReplaceAll]);
              Break;
            end;
          finally
            St.Free;
          end;
        end;
        if FreeDOSUseDir = '' then
        begin
          TmpS := 'Y';
          for i := Length(FreeDriveLetters) downto 1 do
            if FreeDriveLetters[i] <> '-' then
            begin
              TmpS := Chr(Ord('A') + i - 1);
              Break;
            end;
          FreeDOSMount := 'mount ' + TmpS + ': "' + FreeDOSPath + '"';
          FreeDOSUseDir := TmpS + ':\';
          FreeDOSUnmount := 'mount -u ' + TmpS;
        end;
      end;
    end;
    if ((NumCommands <> '') or (MouseCommands <> '')) and (FreeDOSUseDir <> '') then
    begin
      if FreeDOSMount <> '' then Lines.Add(FreeDOSMount);
      if NumCommands <> '' then
        Lines.Add(FreeDOSUseDir + '4dos.com /C Keybd ' + NumCommands);
      if MouseCommands <> '' then
        Lines.Add(FreeDOSUseDir + 'ctmouse ' + MouseCommands);
      if FreeDOSUnmount <> '' then Lines.Add(FreeDOSUnmount);
    end;
    if (Use4DOS or UseDOS32A) and (FreeDOSMount <> '') then
      Lines.Add(FreeDOSMount);

    // User autoexec
    if Trim(AProfile.Autoexec) <> '' then
    begin
      Lines.Add('echo.');
      St := TStringList.Create;
      try
        St.Text := AProfile.Autoexec;
        Lines.AddStrings(St);
      finally
        St.Free;
      end;
    end;

    if Trim(AProfile.AutoexecBootImage) <> '' then
    begin
      TmpS := Trim(AProfile.AutoexecBootImage);
      if (TmpS = '2') or (TmpS = '3') then
      begin
        if TmpS = '2' then
          Lines.Add('boot -l C')
        else
          Lines.Add('boot -l D');
      end
      else
      begin
        Imgs := TStringList.Create;
        try
          while Pos('$', TmpS) > 0 do
          begin
            ImgPath := Trim(Copy(TmpS, 1, Pos('$', TmpS) - 1));
            TmpS := Trim(Copy(TmpS, Pos('$', TmpS) + 1, MaxInt));
            if ImgPath <> '' then
              Imgs.Add(ResolveBootImage(ImgPath));
          end;
          if Trim(TmpS) <> '' then
            Imgs.Add(ResolveBootImage(Trim(TmpS)));
          if Imgs.Count > 0 then
          begin
            SameDir := True;
            ImgDir := IncludeTrailingPathDelimiter(ExtractFilePath(Imgs[0]));
            for i := 1 to Imgs.Count - 1 do
              if not SameText(IncludeTrailingPathDelimiter(
                   ExtractFilePath(Imgs[i])), ImgDir) then
              begin
                SameDir := False;
                Break;
              end;
            if SameDir then
            begin
              BootDrive := 'Y';
              for i := Length(FreeDriveLetters) downto 1 do
                if FreeDriveLetters[i] <> '-' then
                begin
                  BootDrive := Chr(Ord('A') + i - 1);
                  Break;
                end;
              Lines.Add('mount ' + BootDrive + ' "' + ImgDir + '"');
              BootLine := '';
              for i := 0 to Imgs.Count - 1 do
              begin
                ImgFile := Short83FileName(ImgDir, ExtractFileName(Imgs[i]));
                if BootLine <> '' then BootLine := BootLine + ' ';
                BootLine := BootLine + '"' + BootDrive + ':\' + ImgFile + '"';
              end;
              Lines.Add('boot ' + BootLine);
            end
            else
            begin
              BootLine := '';
              for i := 0 to Imgs.Count - 1 do
              begin
                ImgDir := IncludeTrailingPathDelimiter(
                  ExtractFilePath(Imgs[i]));
                ImgFile := Short83FileName(ImgDir, ExtractFileName(Imgs[i]));
                if BootLine <> '' then BootLine := BootLine + ' ';
                BootLine := BootLine + '"' + ImgDir + ImgFile + '"';
              end;
              Lines.Add('boot ' + BootLine);
            end;
          end;
        finally
          Imgs.Free;
        end;
      end;
    end
    else
    begin
      if AProfile.AutoexecOverridegamestart then
      begin
        if IniB('Extra', 'SecureMode', True) then
          Lines.Add('Z:\config.com -securemode > nul');
      end
      else
      begin

    // Run commands (BuildRunCommands): longest overlapping mount
    ExeAbs := AProfile.ResolvePath(CleanGameExe(AExe));
    ExeDir := IncludeTrailingPathDelimiter(ExtractFilePath(ExeAbs));
    BestLetter := '';
    BestLen := 0;
    BestInside := '';
    for i := 0 to AProfile.Mounts.Count - 1 do
    begin
      St := ValueToList(AProfile.Mounts[i]);
      try
        if St.Count < 3 then Continue;
        if (UpperCase(Trim(St[1])) <> 'DRIVE') and (UpperCase(Trim(St[1])) <> 'CDROM') and
           (UpperCase(Trim(St[1])) <> 'FLOPPY') then Continue;
        Inside := IncludeTrailingPathDelimiter(AProfile.ResolvePath(Trim(St[0])));
        if Copy(ExeDir, 1, Length(Inside)) = Inside then
        begin
          if (BestLetter = '') or (Length(Inside) > BestLen) then
          begin
            BestLen := Length(Inside);
            BestLetter := Trim(St[2]);
            BestMountSrc := Inside;
            BestInside := Copy(ExeDir, BestLen + 1, MaxInt);
          end;
        end;
      finally
        St.Free;
      end;
    end;

    if BestLetter <> '' then
    begin
      Lines.Add(BestLetter + ':');
      Lines.Add('cd\');
      { DOSBox does not accept long/spaced 'cd' paths even in quotes;
        go component by component using their DOS 8.3 shortnames. }
      BestInside := StringReplace(BestInside, '/', '\', [rfReplaceAll]);
      DosPath := '';
      CurHost := IncludeTrailingPathDelimiter(
        AProfile.ResolvePath(BestMountSrc));
      St := TStringList.Create;
      try
        St.Delimiter := '\';
        St.StrictDelimiter := True;
        St.DelimitedText := Trim(BestInside);
        for i := 0 to St.Count - 1 do
        begin
          if Trim(St[i]) = '' then Continue;
          DosPath := DosPath + '\' + Short83DirName(CurHost, Trim(St[i]));
          CurHost := IncludeTrailingPathDelimiter(
            AProfile.ResolvePath(CurHost + Trim(St[i])));
        end;
      finally
        St.Free;
      end;
      if DosPath <> '' then
        Lines.Add('cd ' + DosPath);
    end
    else if ExeDir <> '' then
    begin
      // Fallback (our profiles without mounts): mount the exe folder as C:
      if AProfile.Mounts.Count = 0 then
      begin
        Lines.Add('C:');
        Lines.Add('cd\');
      end
      else
      begin
        Lines.Add('mount C "' + ExeDir + '"');
        Lines.Add('C:');
        Lines.Add('cd\');
      end;
    end;

    if ExtractFileName(ExeAbs) <> '' then
    begin
      ExeFile83 := Short83FileName(ExeDir, ExtractFileName(ExeAbs));
      { User interpreter / QBasic (oracle BuildRunCommands): the exe
        file extension selects the interpreter; .BAS without a match goes through
        QBasic. InterpNr=-2 is the QBasic marker. }
      InterpNr := -1;
      InterpHostFile := '';
      InterpParams := '';
      if PrgSetup <> nil then
      begin
        ExtNoDot := UpperCase(ExtractFileExt(ExeAbs));
        if (Length(ExtNoDot) > 0) and (ExtNoDot[1] = '.') then
          ExtNoDot := Copy(ExtNoDot, 2, MaxInt);
        for InterpJ := 0 to
            PrgSetup.DOSBoxBasedUserInterpretersExtensions.Count - 1 do
        begin
          St := ValueToList(
            PrgSetup.DOSBoxBasedUserInterpretersExtensions[InterpJ]);
          try
            for InterpK := 0 to St.Count - 1 do
              if SameText(Trim(St[InterpK]), ExtNoDot) then
              begin
                InterpNr := InterpJ;
                Break;
              end;
          finally
            St.Free;
          end;
          if InterpNr >= 0 then Break;
        end;
        if InterpNr >= 0 then
        begin
          if InterpNr < PrgSetup.DOSBoxBasedUserInterpretersPrograms.Count then
            InterpHostFile := MakeAbsPath(
              Trim(PrgSetup.DOSBoxBasedUserInterpretersPrograms[InterpNr]),
              PrgSetup.BaseDir);
          if InterpNr < PrgSetup.DOSBoxBasedUserInterpretersParameters.Count then
            InterpParams := Trim(
              PrgSetup.DOSBoxBasedUserInterpretersParameters[InterpNr]);
          if InterpParams = '' then InterpParams := '%s';
        end
        else if SameText(ExtractFileExt(ExeAbs), '.BAS') and
                (Trim(PrgSetup.QBasicPath) <> '') then
        begin
          InterpNr := -2;
          InterpHostFile := MakeAbsPath(
            Trim(PrgSetup.QBasicPath), PrgSetup.BaseDir);
          InterpParams := Trim(PrgSetup.QBasicParams);
          if InterpParams = '' then InterpParams := '/run %s';
        end;
      end;
      if IniB('Extra', 'SecureMode', True) then
        Lines.Add('Z:\config.com -securemode > nul');
      if (InterpNr >= 0) or (InterpNr = -2) then
      begin
        InterpMountLine := '';
        InterpUnmountLine := '';
        if (InterpHostFile <> '') and FileExists(InterpHostFile) then
          InterpDosPath := DosPathForHostFile(InterpHostFile,
            Copy(FreeDOSUseDir, 1, 1), InterpMountLine, InterpUnmountLine)
        else
          InterpDosPath := ExtractFileName(InterpHostFile);
        if InterpMountLine <> '' then Lines.Add(InterpMountLine);
        try
          InterpParams := Format(InterpParams, [ExeFile83]);
        except
          try
            InterpParams := Format('%s', [ExeFile83])
          except
            InterpParams := ExeFile83;
          end;
        end;
        RunCmd := InterpDosPath + ' ' + InterpParams;
        if UseLoadFix then
          RunCmd := 'loadfix -' +
            IntToStr(IniI('Extra', 'LoadFixVal', 64)) + ' ' + RunCmd;
        Lines.Add(RunCmd);
        if InterpUnmountLine <> '' then Lines.Add(InterpUnmountLine);
      end
      else if UseDOS32A and (FreeDOSUseDir <> '') then
      begin
        TmpS := FreeDOSUseDir + 'DOS32A.EXE ' + ExeFile83;
        if AParams <> '' then TmpS := TmpS + ' ' + AParams;
        Lines.Add(TmpS);
      end
      else if Use4DOS and (FreeDOSUseDir <> '') then
      begin
        TmpS := FreeDOSUseDir + '4DOS.COM /C ' + ExeFile83;
        if AParams <> '' then TmpS := TmpS + ' ' + AParams;
        Lines.Add(TmpS);
      end
      else
      begin
        if UseLoadFix then
          ExeFile83 := 'loadfix -' +
            IntToStr(IniI('Extra', 'LoadFixVal', 64)) + ' ' + ExeFile83
        else if SameText(ExtractFileExt(ExeAbs), '.BAT') then
          { oracle BuildRunCommands: .BAT is run with 'call' so that
            autoexec continues after the batch file }
          ExeFile83 := 'call ' + ExeFile83;
        if AParams <> '' then
          Lines.Add(ExeFile83 + ' ' + AParams)
        else
          Lines.Add(ExeFile83);
      end;
      if (Use4DOS or UseDOS32A) and (FreeDOSUnmount <> '') then
        Lines.Add(FreeDOSUnmount);
    end;
      end;
    end;

    // Finalization from the prof, then exit if CloseOnExit
    if AProfile.AutoexecFinalization <> '' then
    begin
      St := TStringList.Create;
      try
        St.Text := AProfile.AutoexecFinalization;
        Lines.AddStrings(St);
      finally
        St.Free;
      end;
    end
    else if IniS('Extra', 'Finalization', '') <> '' then
    begin
      St := DecodeToList(IniS('Extra', 'Finalization', ''));
      try
        Lines.AddStrings(St);
      finally
        St.Free;
      end;
    end;
    // WaitOnError: before closing, open DOS 'pause' if there is an error
    // (DOSBox Staging has no 'waitonerror' key; we emulate it with autoexec 'pause').
    if (EffectiveDOSBoxSetting(AProfile) = nil) or
       EffectiveDOSBoxSetting(AProfile).WaitOnError then
      Lines.Add('@if errorlevel 1 pause');
    if AAddExit and (Trim(AProfile.AutoexecBootImage) = '') and
       (not AProfile.AutoexecOverridegamestart) then
      Lines.Add('exit');

    { CustomSettings at the end of the conf (oracle BuildConfFile): first profile,
      then global DOSBox-0 additional lines }
    if Trim(AProfile.CustomSettings) <> '' then
    begin
      St := TStringList.Create;
      try
        St.Text := AProfile.CustomSettings;
        Lines.AddStrings(St);
      finally
        St.Free;
      end;
    end;
    if (EffectiveDOSBoxSetting(AProfile) <> nil) and
       (Trim(EffectiveDOSBoxSetting(AProfile).CustomSettings) <> '') then
    begin
      St := DecodeToList(EffectiveDOSBoxSetting(AProfile).CustomSettings);
      try
        Lines.AddStrings(St);
      finally
        St.Free;
      end;
    end;

    Lines.SaveToFile(AConfPath);
    Result := True;
  except
    Result := False;
    raise;
  end;
  Lines.Free;
end;

function DecodeToList(const S: string): TStringList;
begin
  Result := TStringList.Create;
  if Trim(S) = '' then Exit;
  Result.Text := DecodeMultiline(S);
  // TStringList.Text on Linux splits on #10; clean #13 at line ends
  // (DecodeMultiline already preserves [13][10] as CRLF; Text mixes this up,
  //  so we normalize: lines without #13 are already cleared of most here)
end;

{ Splits additional command line parameters like Windows
  command line does: quotes group an argument, spaces separate. }
procedure AddCommandLineParams(Params: TStrings; const S: string);
var
  i: Integer;
  Cur: string;
  InQuotes: Boolean;
  C: Char;
begin
  Cur := '';
  InQuotes := False;
  for i := 1 to Length(S) do
  begin
    C := S[i];
    if C = '"' then
      InQuotes := not InQuotes
    else if (C = ' ') and not InQuotes then
    begin
      if Cur <> '' then
      begin
        Params.Add(Cur);
        Cur := '';
      end;
    end
    else
      Cur := Cur + C;
  end;
  if Cur <> '' then
    Params.Add(Cur);
end;

procedure RunLog(const Msg: string);
var
  F: TextFile;
  FN: string;
begin
  FN := GetTempDir + 'lazdfend-run.log';
  try
    AssignFile(F, FN);
    if FileExists(FN) then Append(F) else Rewrite(F);
    try
      Writeln(F, FormatDateTime('yyyy-mm-dd hh:nn:ss.zzz', Now) + ' ' + Msg);
    finally
      CloseFile(F);
    end;
  except
    { diagnostics must not crash launch }
  end;
end;

function ValidateMounts(AProfile: TGameProfile; out AError: string): Boolean;
var
  i, p: Integer;
  St: TStringList;
  T, Src, Resolved, U: string;
begin
  Result := True;
  AError := '';
  if AProfile = nil then Exit;
  for i := 0 to AProfile.Mounts.Count - 1 do
  begin
    St := ValueToList(AProfile.Mounts[i]);
    try
      if St.Count < 3 then Continue;
      T := UpperCase(Trim(St[1]));
      if (T <> 'DRIVE') and (T <> 'CDROM') and (T <> 'FLOPPY') and
         (T <> 'CDROMIMAGE') and (T <> 'FLOPPYIMAGE') and (T <> 'IMAGE') then Continue;
      Src := Trim(St[0]);
      // CDROM specials that the emulator handles itself
      U := UpperCase(Src);
      if (T = 'CDROM') and ((U = 'ASK') or (Copy(U,1,7)='NUMBER:') or
         (Copy(U,1,6)='LABEL:') or (Copy(U,1,5)='FILE:') or (Copy(U,1,7)='FOLDER:')) then Continue;
      // multiple paths separated by '$' (disk images): check the first
      p := Pos('$', Src);
      if p > 0 then Src := Trim(Copy(Src, 1, p - 1));
      if Src = '' then Continue;
      Resolved := AProfile.ResolvePath(Src);
      if Resolved = '' then Continue;
      if IsDriveLetterPath(Resolved) then Continue;
      if not DirectoryExists(Resolved) and not FileExists(Resolved) then
      begin
        Result := False;
        AError := Format(LangStr('LazDFend', 'DOSBoxMountSourceNotFound',
          'Mount source not found:[13][10]%s[13][10]Profile mount[%s]: %s[13][10]Profile: %s'),
          [Resolved, IntToStr(i), AProfile.Mounts[i], AProfile.Name]);
        Exit;
      end;
    finally
      St.Free;
    end;
  end;
end;

{ Common path: build conf, check exe, start DOSBox. }
{ Port oracle GetFolderAndDriveLetter + MakeMountsFromAutoexec }
function ParseMountParams(var Params: string; out Letter, Folder: string): Boolean;
var
  J, K: Integer;
begin
  Result := False;
  Params := Trim(Params);
  J := Pos(' ', Params);
  if J = 0 then Exit;
  Letter := Trim(Copy(Params, 1, J - 1));
  Params := Trim(Copy(Params, J + 1, MaxInt));
  if Length(Letter) = 3 then
  begin
    if (Letter[2] <> ':') or (Letter[3] <> '\') then Exit;
    Letter := Letter[1];
  end;
  if Length(Letter) = 2 then
  begin
    if Letter[2] <> ':' then Exit;
    Letter := Letter[1];
  end;
  Letter := UpperCase(Letter);
  if (Letter < 'A') or (Letter > 'Z') then Exit;
  if (Params <> '') and (Params[1] = '"') then
  begin
    Params := Trim(Copy(Params, 2, MaxInt));
    K := Pos('"', Params);
    if K = 0 then
    begin
      Folder := '';
      Params := '"' + Params;
    end
    else
    begin
      Folder := Trim(Copy(Params, 1, K - 1));
      Params := Trim(Copy(Params, K + 1, MaxInt));
    end;
  end
  else
  begin
    J := Pos(' ', Params);
    if J > 0 then
    begin
      Folder := Trim(Copy(Params, 1, J - 1));
      Params := Trim(Copy(Params, J + 1, MaxInt));
    end
    else
    begin
      Folder := Params;
      Params := '';
    end;
  end;
  Result := True;
end;

function ImportConfFileToProfile(const AConfFile: string;
  AProfile: TGameProfile): Boolean;
var
  Ini: TMemIniFile;
  Lines, AutoLines: TStringList;
  i, J: Integer;
  S, U, Letter, Folder, Rest, RelFolder, MountType: string;
  LabelTok, FreeTok, IoctlTok: string;
  InAuto, InGeneral: Boolean;

  function IniBool(const Sec, Key: string; ADef: Boolean): Boolean;
  var
    V: string;
  begin
    V := Trim(Ini.ReadString(Sec, Key, ''));
    if V = '' then
      Result := ADef
    else
      Result := SameText(V, 'true') or (V = '1') or SameText(V, 'yes');
  end;

begin
  Result := False;
  if (AProfile = nil) or not FileExists(AConfFile) then Exit;
  Ini := TMemIniFile.Create(AConfFile);
  try
    AProfile.Name := ChangeFileExt(ExtractFileName(AConfFile), '');
    AProfile.Fullscreen := IniBool('sdl', 'fullscreen', False);
    AProfile.WindowResolution := Ini.ReadString('sdl', 'windowresolution', '');
    if AProfile.WindowResolution = '' then
      AProfile.WindowResolution := Ini.ReadString('sdl', 'window_size', '');
    AProfile.FullscreenResolution := Ini.ReadString('sdl', 'fullresolution', '');
    AProfile.Output := Ini.ReadString('sdl', 'output', AProfile.Output);
    AProfile.Memory := IntToStr(Ini.ReadInteger('dosbox', 'memsize', 16));
    AProfile.CaptureDir := Ini.ReadString('dosbox', 'captures', '');
    if AProfile.CaptureDir = '' then
      AProfile.CaptureDir := Ini.ReadString('capture', 'capture_dir', '');
    AProfile.Core := Ini.ReadString('cpu', 'core', 'auto');
    AProfile.Cycles := Ini.ReadString('cpu', 'cycles', '');
    if AProfile.Cycles = '' then
      AProfile.Cycles := Ini.ReadString('cpu', 'cpu_cycles', 'auto');
    AProfile.SBType := Ini.ReadString('sblaster', 'sbtype', 'sb16');
  finally
    Ini.Free;
  end;

  Lines := TStringList.Create;
  AutoLines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(AConfFile);
    except
      Exit;
    end;
    InAuto := False;
    InGeneral := False;
    for i := 0 to Lines.Count - 1 do
    begin
      S := Trim(Lines[i]);
      if (S <> '') and (S[1] = '[') and (Pos(']', S) > 0) then
      begin
        U := Trim(Copy(S, 2, Pos(']', S) - 2));
        InGeneral := SameText(U, 'general');
        InAuto := SameText(U, 'autoexec');
        Continue;
      end;
      if InGeneral then
      begin
        if (Length(S) > 1) and (S[1] = '#') and (Pos('=', S) > 0) then
        begin
          U := Trim(Copy(S, 2, MaxInt));
          if SameText(Copy(U, 1, Pos('=', U) - 1), 'snapshotimage') then
            AProfile.CaptureDir := Trim(Copy(U, Pos('=', U) + 1, MaxInt));
          if SameText(Copy(U, 1, Pos('=', U) - 1), 'manualfile') then
            AProfile.DataDir := ExtractFilePath(
              Trim(Copy(U, Pos('=', U) + 1, MaxInt)));
        end;
        Continue;
      end;
      if InAuto then
        AutoLines.Add(Lines[i]);
    end;

    { mount lines -> Mounts (like oracle MakeMountsFromAutoexec) }
    i := 0;
    while i < AutoLines.Count do
    begin
      if AProfile.Mounts.Count >= 10 then Break;
      S := Trim(AutoLines[i]);
      if (S <> '') and (S[1] = '@') then S := Trim(Copy(S, 2, MaxInt));
      U := UpperCase(S);
      if (S = '') or (Copy(U, 1, 4) = 'ECHO') or (Copy(U, 1, 3) = 'REM') or
         (Copy(U, 1, 4) = 'SET ') or (Copy(U, 1, 5) = 'KEYB ') then
      begin
        Inc(i);
        Continue;
      end;
      if Copy(U, 1, 6) = 'MOUNT ' then
      begin
        Rest := Trim(Copy(S, 7, MaxInt));
        if not ParseMountParams(Rest, Letter, Folder) then
        begin
          Inc(i);
          Continue;
        end;
        U := UpperCase(Rest);
        MountType := 'Drive';
        if Pos('-T CDROM', U) > 0 then MountType := 'CDROM'
        else if Pos('-T FLOPPY', U) > 0 then MountType := 'FLOPPY';
        { tokens: -label X (slot 4), -freesize N (slot 5), -ioctl* (slot 3) }
        LabelTok := '';
        FreeTok := '';
        IoctlTok := '';
        J := Pos('-LABEL', U);
        if J > 0 then
        begin
          LabelTok := Trim(Copy(Rest, J + 6, MaxInt));
          J := Pos(' ', LabelTok);
          if J > 0 then LabelTok := Copy(LabelTok, 1, J - 1);
        end;
        J := Pos('-FREESIZE', U);
        if J > 0 then
        begin
          FreeTok := Trim(Copy(Rest, J + 9, MaxInt));
          J := Pos(' ', FreeTok);
          if J > 0 then FreeTok := Copy(FreeTok, 1, J - 1);
        end;
        if Pos('-NOIOCTL', U) > 0 then IoctlTok := 'NOIOCTL'
        else if Pos('-IOCTL_DX', U) > 0 then IoctlTok := 'DX'
        else if Pos('-IOCTL', U) > 0 then IoctlTok := 'TRUE';
        RelFolder := Folder;
        if AProfile.BaseDir <> '' then
          RelFolder := MakeRelPath(Folder, AProfile.BaseDir);
        AProfile.Mounts.Add(RelFolder + ';' + MountType + ';' + Letter +
          ';' + IoctlTok + ';' + LabelTok + ';' + FreeTok);
        AutoLines.Delete(i);
        Continue;
      end;
      if Copy(U, 1, 9) = 'IMGMOUNT ' then
      begin
        Rest := Trim(Copy(S, 10, MaxInt));
        if not ParseMountParams(Rest, Letter, Folder) then
        begin
          Inc(i);
          Continue;
        end;
        U := UpperCase(Rest);
        if Pos('ISO', U) > 0 then MountType := 'CDROMIMAGE'
        else if Pos('FLOPPY', U) > 0 then MountType := 'FLOPPYIMAGE'
        else
        begin
          Inc(i);
          Continue;
        end;
        RelFolder := Folder;
        if AProfile.BaseDir <> '' then
          RelFolder := MakeRelPath(Folder, AProfile.BaseDir);
        AProfile.Mounts.Add(RelFolder + ';' + MountType + ';' + Letter + ';;;');
        AutoLines.Delete(i);
        Continue;
      end;
      Inc(i);
    end;

    while (AutoLines.Count > 0) and (Trim(AutoLines[0]) = '') do
      AutoLines.Delete(0);
    AProfile.Autoexec := AutoLines.Text;
  finally
    Lines.Free;
    AutoLines.Free;
  end;
  Result := True;
end;

function FileMD5Hex(const AFileName: string): string;
begin
  Result := '';
  if (AFileName = '') or not FileExists(AFileName) then Exit;
  try
    Result := MD5Print(MD5File(AFileName));
  except
    Result := '';
  end;
end;

function IsDOSExe(const FileName: string): Boolean;
var
  FSt: TFileStream;
  I: LongWord;
  C: array[0..3] of Char;
begin
  Result := False;
  if not FileExists(FileName) then Exit;
  if not SameText(Trim(ExtractFileExt(FileName)), '.EXE') then Exit;
  try
    FSt := TFileStream.Create(FileName, fmOpenRead or fmShareDenyNone);
  except
    Exit;
  end;
  try
    try
      if FSt.Size < 4 then Exit;
      FSt.Read(C, 4);
      if (C[0] <> 'M') or (C[1] <> 'Z') then Exit;
      if $3C > FSt.Size - 4 then Exit;
      FSt.Seek($3C, soBeginning);
      FSt.Read(I, 4);
      if (I > FSt.Size - 4) then
      begin
        Result := True;
        Exit;
      end;
      FSt.Seek(I, soBeginning);
      FSt.Read(C, 4);
      Result := not ((C[0] = 'P') and (C[1] = 'E') and (C[2] = #0) and (C[3] = #0));
    finally
      FSt.Free;
    end;
  except
    Result := False;
  end;
end;

function ProfileChecksumMismatch(AProfile: TGameProfile; ASetup: Boolean;
  out AStored, AActual: string): Boolean;
var
  ExeAbs: string;
begin
  Result := False;
  AStored := '';
  AActual := '';
  if AProfile = nil then Exit;
  if ASetup then
  begin
    AStored := Trim(AProfile.SetupExeMD5);
    if (AStored = '') or SameText(AStored, 'OFF') then Exit;
    if Trim(AProfile.SetupExe) = '' then Exit;
    ExeAbs := AProfile.ResolvePath(AProfile.SetupExe);
  end
  else
  begin
    AStored := Trim(AProfile.GameExeMD5);
    if (AStored = '') or SameText(AStored, 'OFF') then Exit;
    if Trim(AProfile.GameExe) = '' then Exit;
    ExeAbs := AProfile.ResolvePath(AProfile.GameExe);
  end;
  if (ExeAbs = '') or not FileExists(ExeAbs) then Exit;
  AActual := FileMD5Hex(ExeAbs);
  if AActual = '' then Exit;
  Result := not SameText(AActual, AStored);
end;

var
  LastDOSBoxProc: TProcess = nil;

function LaunchExeInternal(AProfile: TGameProfile; const AExe, AParams,
  AConfPrefix: string; AAddExit: Boolean; out AError: string): Boolean;
var
  Emulator, ConfPath, ExeAbs, DataDir, SafeName, CleanExe, LogFile, SDLDriver: string;
  EnvStr: string;
  HideConsole: Boolean;
  Proc: TProcess;
  Params: TStringList;
  i: Integer;
{$IFDEF WINDOWS}
  EnvBlock, P: PChar;
{$ENDIF}
begin
  Result := False;
  AError := '';
  if (AProfile = nil) then
  begin
    AError := LangStr('LazDFend', 'ErrNoProfileSelected', 'No profile selected.');
    RunLog('LaunchExeInternal: nil profile');
    Exit;
  end;
  CleanExe := CleanGameExe(AExe);
  RunLog('LaunchExeInternal profile=' + AProfile.Name + ' exe=' + CleanExe +
    ' params=' + AParams + ' confprefix=' + AConfPrefix + ' addexit=' + BoolStr(AAddExit));
  if Trim(CleanExe) = '' then
  begin
    { autoexec-only launch (e.g. DOSBox output test):
      without exe but with autoexec commands is allowed;
      a boot-image profile doesn't need to have autoexec (the boot line is enough) }
    if (Trim(AProfile.Autoexec) = '') and
       (Trim(AProfile.AutoexecBootImage) = '') then
    begin
      AError := Format(LangStr('LazDFend', 'DOSBoxNoExecutableSet',
        'No executable set for profile: %s'), [AProfile.Name]);
      RunLog('FAIL: ' + AError);
      Exit;
    end;
  end;
  Emulator := FindDOSBoxForProfile(AProfile);
  RunLog('emulator=' + Emulator);
  if Emulator = '' then
  begin
    AError := LangStr('LazDFend', 'DOSBoxStagingNotFound',
      'DOSBox Staging not found.[13][10]Expected bundled copy in DOSBoxStaging folder next to the program.');
    RunLog('FAIL: ' + AError);
    Exit;
  end;

  { Before launch, check mount sources (original profiles may point to
    non-existent folders/image files). }
  if not ValidateMounts(AProfile, AError) then
  begin
    RunLog('FAIL: ' + AError);
    Exit;
  end;

  { Before launch, check that the exe actually exists. Skip the check
    for DOSBox-internal paths with a drive letter (C:\..., d:\...) because
    the emulator sees them under mounted drives, not the host file system. }
  ExeAbs := AProfile.ResolvePath(CleanExe);
  RunLog('exeAbs=' + ExeAbs + ' driveLetter=' + BoolStr(IsDriveLetterPath(ExeAbs)) +
    ' exists=' + BoolStr(FileExists(ExeAbs)));
  if (CleanExe <> '') and (not IsDriveLetterPath(ExeAbs)) and
     (not FileExists(ExeAbs)) then
  begin
    AError := Format(LangStr('LazDFend', 'DOSBoxExecutableNotFound',
      'Executable not found:[13][10]%s[13][10]Profile: %s[13][10]Check the game folder, file name (case!) and mounts.'),
      [ExeAbs, AProfile.Name]);
    RunLog('FAIL: ' + AError);
    Exit;
  end;

  SafeName := AProfile.Name;
  for i := 1 to Length(SafeName) do
    if not (SafeName[i] in ['A'..'Z', 'a'..'z', '0'..'9', '-', '_']) then
      SafeName[i] := '_';
  ConfPath := GetTempDir + 'lazdfend-' + AConfPrefix + SafeName + '.conf';
  try
    if not WriteProfileConfEx(AProfile, ConfPath, CleanExe, AParams, AAddExit) then
    begin
      AError := LangStr('LazDFend', 'DOSBoxCouldNotWriteConf',
        'Could not write DOSBox configuration file.');
      Exit;
    end;
  except
    on E: Exception do
    begin
      AError := Format(LangStr('LazDFend', 'DOSBoxCouldNotWriteConfError',
        'Could not write DOSBox configuration: %s'), [E.Message]);
      Exit;
    end;
  end;

  Params := TStringList.Create;
  try
    Params.Add('--noprimaryconf');
    Params.Add('--conf');
    Params.Add(ConfPath);
    if PrgSetup <> nil then
      AddCommandLineParams(Params,
        EffectiveDOSBoxSetting(AProfile).CommandLineParameters);
  finally
    { Params is copied into Proc below; freeing after spawn is not here }
  end;
  Proc := TProcess.Create(nil);
  try
    DataDir := AProfile.ResolvePath(AProfile.DataDir);
    if (DataDir <> '') and DirectoryExists(DataDir) then
      Proc.CurrentDirectory := DataDir;
    SDLDriver := SDLVideoDriverEnvValue(AProfile);
    if SDLDriver <> '' then
      RunLog('SDL_VIDEODRIVER=' + SDLDriver);
    HideConsole := (EffectiveDOSBoxSetting(AProfile) <> nil) and
      EffectiveDOSBoxSetting(AProfile).HideConsole;
{$IFDEF UNIX}
    if HideConsole or (SDLDriver <> '') then
    begin
      { Hideconsole: DOSBox output from the terminal goes to a log file (the GUI window
        starts SDL anyway). On Unix the env var is most simply
        set with a shell prefix (TProcess.Environment would replace
        the whole environment); SDLDriver is already validated to simple names. }
      LogFile := GetTempDir + 'lazdfend-dosbox.log';
      Proc.Executable := '/bin/sh';
      Proc.Parameters.Add('-c');
      if SDLDriver <> '' then
        EnvStr := 'SDL_VIDEODRIVER=' + SDLDriver + ' '
      else
        EnvStr := '';
      EnvStr := EnvStr + 'exec "$@"';
      if HideConsole then
        EnvStr := EnvStr + ' >>"' + LogFile + '" 2>&1';
      Proc.Parameters.Add(EnvStr);
      Proc.Parameters.Add('lazdfend-dosbox');
      Proc.Parameters.Add(Emulator);
      for i := 0 to Params.Count - 1 do
        Proc.Parameters.Add(Params[i]);
      RunLog('spawn (shell hideconsole=' + BoolStr(HideConsole) + '): ' + Emulator +
        ' --noprimaryconf --conf ' + ConfPath + ' cwd=' + Proc.CurrentDirectory);
    end
    else
    begin
      Proc.Executable := Emulator;
      for i := 0 to Params.Count - 1 do
        Proc.Parameters.Add(Params[i]);
      RunLog('spawn: ' + Emulator + ' --noprimaryconf --conf ' + ConfPath +
        ' cwd=' + Proc.CurrentDirectory);
    end;
{$ELSE}
    Proc.Executable := Emulator;
    for i := 0 to Params.Count - 1 do
      Proc.Parameters.Add(Params[i]);
    if SDLDriver <> '' then
    begin
      { Oracle RunDosBox principle: parent environment + SDL_VIDEODRIVER }
      EnvBlock := GetEnvironmentStrings;
      Proc.Environment.Clear;
      P := EnvBlock;
      while (P^ <> #0) do
      begin
        EnvStr := P;
        if Copy(UpperCase(EnvStr), 1, 16) <> 'SDL_VIDEODRIVER=' then
          Proc.Environment.Add(EnvStr);
        Inc(P, Length(EnvStr) + 1);
      end;
      Proc.Environment.Add('SDL_VIDEODRIVER=' + SDLDriver);
      FreeEnvironmentStrings(EnvBlock);
    end;
    RunLog('spawn: ' + Emulator + ' --noprimaryconf --conf ' + ConfPath +
      ' cwd=' + Proc.CurrentDirectory);
{$ENDIF}
    Params.Free;
    Proc.Execute;
    Result := True;
    HistoryAdd(AProfile.Name);
    RunLog('TProcess.Execute OK (app NE potvrdjuje da je igra pokrenula)');
    { ownership of the process transfers to LastDOSBoxProc (tracking
      for restore-on-close); the previous object is freed }
    if LastDOSBoxProc <> nil then
      FreeAndNil(LastDOSBoxProc);
    LastDOSBoxProc := Proc;
    Proc := nil;
  except
    on E: Exception do
    begin
      AError := Format(LangStr('LazDFend', 'DOSBoxCouldNotStart',
        'Could not start DOSBox Staging (%s): %s'), [Emulator, E.Message]);
      Result := False;
      RunLog('FAIL spawn: ' + AError);
    end;
  end;
  if Proc <> nil then Proc.Free;
end;

function DOSBoxProcessActive: Boolean;
begin
  Result := (LastDOSBoxProc <> nil) and LastDOSBoxProc.Active;
end;

function TerminateLastDOSBoxProcess: Boolean;
begin
  Result := False;
  if (LastDOSBoxProc <> nil) and LastDOSBoxProc.Active then
  begin
    LastDOSBoxProc.Terminate(0);
    Result := True;
  end;
end;

{ --- S5: TestAndFixLineWrap / OpenFileInTextEditor (oracle CommonTools) --- }

procedure TestAndFixLineWrap(const FileName: string);
var
  Ext: string;
  FS: TFileStream;
  Data: string;
  i: Integer;
  NeedFix: Boolean;
  Lines: TStringList;
  OutStr: string;
begin
  Ext := UpperCase(ExtractFileExt(FileName));
  if (Ext <> '.BAT') and (Ext <> '.TXT') and (Ext <> '.NFO') and
     (Ext <> '.DIZ') and (Ext <> '.1ST') and (Ext <> '.INI') and
     (Ext <> '.PROF') and (Ext <> '.CONF') then Exit;
  NeedFix := False;
  try
    FS := TFileStream.Create(FileName, fmOpenRead);
    try
      SetLength(Data, FS.Size);
      if FS.Size > 0 then
        FS.ReadBuffer(Data[1], FS.Size);
    finally
      FS.Free;
    end;
  except
    Exit;
  end;
  for i := 2 to Length(Data) do
    if (Data[i] = #10) and (Data[i - 1] <> #13) then
    begin
      NeedFix := True;
      Break;
    end;
  if not NeedFix then Exit;
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(FileName);
    OutStr := '';
    for i := 0 to Lines.Count - 1 do
      OutStr := OutStr + Lines[i] + #13#10;
  finally
    Lines.Free;
  end;
  FS := TFileStream.Create(FileName, fmCreate);
  try
    if Length(OutStr) > 0 then
      FS.WriteBuffer(OutStr[1], Length(OutStr));
  finally
    FS.Free;
  end;
end;

function FindExeInPathSL(const AName: string): string;
var
  PathEnv, Dir: string;
  i, Len: Integer;
  Sep: Char;
begin
  Result := '';
{$IFDEF WINDOWS}
  Sep := ';';
{$ELSE}
  Sep := ':';
{$ENDIF}
  PathEnv := SysUtils.GetEnvironmentVariable('PATH');
  i := 1;
  while i <= Length(PathEnv) do
  begin
    Len := Pos(Sep, Copy(PathEnv, i, Length(PathEnv)));
    if Len = 0 then Len := Length(PathEnv) - i + 2;
    Dir := Copy(PathEnv, i, Len - 1);
    if Dir <> '' then
    begin
      if FileExists(Dir + PathDelim + AName) then
      begin
        Result := Dir + PathDelim + AName;
        Exit;
      end;
    end;
    i := i + Len;
  end;
end;

function OpenFileInTextEditor(const FileName: string): Boolean;
var
  Editor, S, Cmd: string;
  Proc: TProcess;
  P: Integer;
begin
  Result := False;
  if not FileExists(FileName) then Exit;
  if (PrgSetup <> nil) and PrgSetup.AutoFixLineWrap then
    TestAndFixLineWrap(FileName);

  Editor := '';
  if PrgSetup <> nil then
  begin
    S := Trim(UpperCase(PrgSetup.TextEditor));
    if (S <> '') and (S <> 'NOTEPAD') and (S <> 'NOTEPAD.EXE') then
    begin
      Editor := MakeAbsPath(PrgSetup.TextEditor, PrgSetup.BaseDir);
      if not FileExists(Editor) then Editor := '';
    end;
  end;

  if Editor = '' then
  begin
    { System default editor for the file type. On Windows
      ShellExecute uses the type association (which is also the oracle's
      GetDefaultEditor via the registry); on Linux xdg-open.
      FileTypeFallbackForEditor doesn't change the choice here because
      we have no type registry like the oracle - the flag is
      still stored and read (settings parity). }
{$IFDEF WINDOWS}
    Result := ShellExecute(0, 'open', PChar(FileName), nil,
      PChar(ExtractFilePath(FileName)), SW_SHOW) > 32;
    Exit;
{$ELSE}
    Editor := SysUtils.GetEnvironmentVariable('EDITOR');
    if (Editor = '') or not FileExists(Editor) then
      Editor := FindExeInPathSL('xdg-open');
    if Editor = '' then Exit;
{$ENDIF}
  end;

  P := Pos('%1', Editor);
  if P > 0 then
  begin
    Cmd := Copy(Editor, 1, P - 1) + '"' + FileName + '"' +
      Copy(Editor, P + 2, MaxInt);
{$IFDEF UNIX}
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := '/bin/sh';
      Proc.Parameters.Add('-c');
      Proc.Parameters.Add('nohup ' + Cmd + ' >/dev/null 2>&1 &');
      Proc.Execute;
      Result := True;
    except
      Result := False;
    end;
    Proc.Free;
{$ELSE}
    { Windows: Cmd is already the complete command with %1 substituted }
    Result := WinExec(PChar(Cmd), SW_SHOW) > 31;
{$ENDIF}
    Exit;
  end;

  Proc := TProcess.Create(nil);
  try
{$IFDEF UNIX}
    Proc.Executable := '/bin/sh';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add('nohup "$1" "$2" >/dev/null 2>&1 &');
    Proc.Parameters.Add('lazdfend-editor');
    Proc.Parameters.Add(Editor);
    Proc.Parameters.Add(FileName);
    Proc.Options := [poWaitOnExit];
{$ELSE}
    Proc.Executable := Editor;
    Proc.Parameters.Add(FileName);
{$ENDIF}
    Proc.Execute;
    Result := True;
  except
    Result := False;
  end;
  Proc.Free;
end;

{ --- S2: RenameAllFiles (oracle CommonTools) --- }

function MakeFileSysOKFolderName(const AName: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(AName) do
    if (AName[i] = ' ') or SFNAllowedByte(Ord(AName[i])) then
      Result := Result + AName[i];
  if Result = '' then Result := 'Game';
end;

procedure SFNGetMediaFileList(const Folder: string;
  const Exts: array of string; St: TStringList);
var
  Rec: TSearchRec;
  Dir, Ext: string;
  i: Integer;
begin
  Dir := IncludeTrailingPathDelimiter(Folder);
  St.Clear;
  if FindFirst(Dir + '*', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Name <> '.') and (Rec.Name <> '..') and
         ((Rec.Attr and faDirectory) = 0) then
      begin
        Ext := Copy(ExtractFileExt(Rec.Name), 2, MaxInt);
        for i := Low(Exts) to High(Exts) do
          if SameText(Ext, Exts[i]) then
          begin
            St.Add(Rec.Name);
            Break;
          end;
      end;
    until FindNext(Rec) <> 0;
  finally
    SysUtils.FindClose(Rec);
  end;
  St.Sort;
end;

function RenameAllFiles(const Folder, Expression, GameName: string;
  RenameFiles: TRenameFiles; ShowNoFilesInfo: Boolean;
  out Err: string): Boolean;
const
  RequiredPlaceholders: array[0..1] of string = ('%N', '%E');
  ScreenshotExts: array[0..4] of string = ('jpg', 'jpeg', 'png', 'gif', 'bmp');
  SoundsExts: array[0..4] of string = ('wav', 'mp3', 'ogg', 'mid', 'midi');
  VideosExts: array[0..4] of string = ('avi', 'mpeg', 'mpg', 'wmv', 'asf');
var
  i, j, NumWidth: Integer;
  St: TStringList;
  Template, NewName, Nr, Ext, Dir, S: string;
begin
  Result := False;
  Err := '';
  Dir := IncludeTrailingPathDelimiter(Folder);

  for i := Low(RequiredPlaceholders) to High(RequiredPlaceholders) do
    if Pos(RequiredPlaceholders[i], Expression) = 0 then
    begin
      Err := Format(LangStr('RenameAll', 'PlaceholderError',
        'There has to be the %s placeholder in the rename expression string.'),
        [RequiredPlaceholders[i]]);
      Exit;
    end;

  St := TStringList.Create;
  try
    case RenameFiles of
      rfScreenshots: SFNGetMediaFileList(Dir, ScreenshotExts, St);
      rfSounds: SFNGetMediaFileList(Dir, SoundsExts, St);
      rfVideos: SFNGetMediaFileList(Dir, VideosExts, St);
    else
      Exit;
    end;

    Result := True;
    if St.Count = 0 then
    begin
      if ShowNoFilesInfo then
        Err := Format(LangStr('RenameAll', 'NoFiles',
          'There are no files in the folder %s to be renamed.'),
          [Folder]);
      Exit;
    end;

    Template := Expression;
    i := Pos('%P', Template);
    if i > 0 then
      Template := Copy(Template, 1, i - 1) +
        MakeFileSysOKFolderName(GameName) + Copy(Template, i + 2, MaxInt);

    NumWidth := Length(IntToStr(St.Count));
    for i := 0 to St.Count - 1 do
    begin
      NewName := Template;
      Ext := ExtractFileExt(St[i]);
      if (Ext <> '') and (Ext[1] = '.') then Ext := Copy(Ext, 2, MaxInt);
      Nr := IntToStr(i + 1);
      while Length(Nr) < NumWidth do Nr := '0' + Nr;
      j := Pos('%N', NewName);
      if j > 0 then
        NewName := Copy(NewName, 1, j - 1) + Nr + Copy(NewName, j + 2, MaxInt);
      j := Pos('%E', NewName);
      if j > 0 then
        NewName := Copy(NewName, 1, j - 1) + Ext + Copy(NewName, j + 2, MaxInt);

      if St[i] = NewName then Continue;

      { The target name is already used by later files: move them first }
      for j := i + 1 to St.Count - 1 do
      begin
        if SameText(NewName, St[j]) then
        begin
          S := ExtractFileExt(St[j]);
          if S = '' then S := '.';
          S := Copy(St[j], 1, Length(St[j]) - Length(S)) + '_' +
            IntToStr(j + 1) + S;
          RenameFile(Dir + St[j], Dir + S);
          St[j] := S;
        end;
      end;

      RenameFile(Dir + St[i], Dir + NewName);
      St[i] := NewName;
    end;
  finally
    St.Free;
  end;
end;

function LaunchDOSBoxPlain(const AParams: array of string; out AError: string): Boolean;
var
  Proc: TProcess;
  Exe: string;
  i: Integer;
begin
  Result := False;
  AError := '';
  Exe := FindDOSBox;
  if Exe = '' then
  begin
    AError := LangStr('LazDFend', 'DOSBoxNotFoundCheckSettings',
      'DOSBox was not found. Please check the DOSBox settings.');
    Exit;
  end;
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := Exe;
    for i := Low(AParams) to High(AParams) do
      Proc.Parameters.Add(AParams[i]);
    Proc.CurrentDirectory := ExtractFilePath(Exe);
    try
      Proc.Execute;
      Result := True;
    except
      on E: Exception do AError := E.Message;
    end;
  finally
    Proc.Free;
  end;
end;

function LaunchProfile(AProfile: TGameProfile; out AError: string): Boolean;
var
  CloseOnExit: Boolean;
begin
  if AProfile = nil then
  begin
    Result := False;
    AError := LangStr('LazDFend', 'ErrNoProfileSelected', 'No profile selected.');
    Exit;
  end;
  CloseOnExit := AProfile.IniReadBool('Extra', 'CloseOnExit', False) and
    (AProfile.GameExe <> '');
  Result := LaunchExeInternal(AProfile, AProfile.GameExe, AProfile.GameParameters,
    '', CloseOnExit, AError);
end;

function LaunchSetupProfile(AProfile: TGameProfile; out AError: string): Boolean;
var
  CloseOnExit: Boolean;
begin
  Result := False;
  AError := '';
  if AProfile = nil then Exit;
  if Trim(CleanGameExe(AProfile.SetupExe)) = '' then
  begin
    AError := LangStr('LazDFend', 'DOSBoxNoSetupExecutable',
      'This profile has no setup executable.');
    Exit;
  end;
  CloseOnExit := AProfile.IniReadBool('Extra', 'CloseOnExit', False) and
    (AProfile.SetupExe <> '');
  Result := LaunchExeInternal(AProfile, AProfile.SetupExe, AProfile.SetupParameters,
    'setup-', CloseOnExit, AError);
end;

{ Oracle RunExtraFile: starts the profile's additional program
  (ExtraExe<I> from [Extra], path after the first ';') with its
  ExtraParameter<I> parameters. }
function LaunchExtraFileProfile(AProfile: TGameProfile; const AExe,
  AParams: string; out AError: string): Boolean;
var
  CloseOnExit: Boolean;
begin
  Result := False;
  AError := '';
  if AProfile = nil then Exit;
  if Trim(AExe) = '' then
  begin
    AError := LangStr('LazDFend', 'DOSBoxNoAdditionalProgram',
      'No additional program selected.');
    Exit;
  end;
  CloseOnExit := AProfile.IniReadBool('Extra', 'CloseOnExit', False);
  Result := LaunchExeInternal(AProfile, AExe, AParams,
    'extra-', CloseOnExit, AError);
end;

finalization
  FreeAndNil(LastDOSBoxProc);

end.
