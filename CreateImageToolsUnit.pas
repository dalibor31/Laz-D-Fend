unit CreateImageToolsUnit;

{ Disk image creation - counterpart of oracle CreateImageToolsUnit.pas:
  - Plain: sparse file of exact size
  - FAT formatting: our BPB/FAT16/12 formatter
    (DiskImageCreatorFATFloppy/FATHD, HD = MBR partition starting at
    sector 63) + our own FAT write/read (TFatFS,
    FatWriteFiles/FatExtractFiles) for ImageFromFolder and
    extraction of types 0/1 - deterministic, without DOSBox.
    mkfs.vfat is used if present, otherwise our formatter.
  - Bootable/FreeDOS upgrades: FreeDOS boot sector, copying
    FreeDOS tools and ctmouse/keyb/config.sys/autoexec.bat via
    DOSBox temp profiles. Floppy: WriteFloppyBootSector + DOSBox copy.
    HD: sys.com in the DOSBox shell writes the partition VBR, while we write
    our own small MBR (int 13h CHS) directly (without the boot floppy/fdisk
    /reboot loop which restarts the process in DOSBox Staging). Copying
    folders (CopyFolders) and AutoexecAdd use the same path.
    (The DOSBox COPY path has also remained for ISO/CD extraction,
    type 2, via ParseDosDirList.)
  NTFS compression (oracle CompressImage) is Windows-only and
  is ignored here. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, GameProfileUnit;

type
  TDiskImageCreatorUpgrade = (dicuMakeBootable, dicuKeyboardDriver,
    dicuMouseDriver, dicuMemoryManager, dicuDiskTools, dicuEditor,
    dicuDoszip, dicuAutoexecAddLines, dicuCopyFolder,
    dicuSwapMouseButtons, dicuForce2ButtonMouseMode, dicuUseFD11Tools);
  TDiskImageCreatorUpgrades = set of TDiskImageCreatorUpgrade;

function DiskImageCreatorFATAvailable: Boolean;
function DiskImageCreatorPlainSecCount(ASecCount: Integer;
  const AFileName: string): Boolean;
function DiskImageCreatorFloppy(Cylinders, Heads, SPT: Integer;
  const AFileName: string; AFAT: Boolean): Boolean;
function DiskImageCreatorHD(ASizeMB: Integer;
  const AFileName: string; AFAT: Boolean): Boolean;
{ Oracle GetGemoetryFromMB calculation: '512,63,16,<MB*2>' }
function HDGeometryText(ASizeMB: Integer): string;
function HDSectorCount(ASizeMB: Integer): Integer;
{ FAT formatting (BPB + FAT tables); returns False when
  mkfs.vfat is unavailable and AFATFallbackPlain is not true }
function DiskImageCreatorFATFloppy(Cylinders, Heads, SPT: Integer;
  const AFileName: string): Boolean;
function DiskImageCreatorFATHD(ASizeMB: Integer;
  const AFileName: string): Boolean;
function FatWriteFiles(const AImageFile, AFolder: string): Boolean;
function FatExtractFiles(const AImageFile, ADestDir: string): Boolean;
{ Parses DOSBox `dir /s` output: ADirs (relative paths with '\'),
  AFiles (relative paths of files). }
procedure ParseDosDirList(ALines, ADirs, AFiles: TStringList);
{ Copies the folder tree into the FAT image via DOSBox (without FreeDOS:
  DOSBox COPY/MD commands folder by folder). }
function ImageFromFolder(const AFold, AImageFile: string;
  AIsHD: Boolean; AFreeMB: Integer; out AError: string): Boolean;
{ Extracts image contents into a folder (type: 0 floppy, 1 hd, 2 iso/cd). }
function ExtractImageToFolder(const AImageFile, ADestDir: string;
  AImageType: Integer; out AError: string): Boolean;
{ Oracle ImageTools.GetGeometryFromFile: CHS geometry based on image size }
function GetGeometryFromFile(const AFileName: string): string;
{ Bootable/FreeDOS image upgrades (oracle CreateImageToolsUnit) }
function DiskImageCreatorUpgrade(const ImageFileName: string;
  IsHDImage: Boolean; Upgrades: TDiskImageCreatorUpgrades;
  CopyFolders: TStringList = nil; CopyFoldersDest: TStringList = nil;
  AutoexecAdd: TStringList = nil; Game: TGameProfile = nil;
  FloppyCylinders: Integer = 80; FloppyHeads: Integer = 2;
  FloppySPT: Integer = 18): Boolean;
function DiskImageCreatorUpgradeSize(IsHDImage: Boolean;
  Upgrades: TDiskImageCreatorUpgrades; CopyFolders: TStringList = nil;
  AddMB: Integer = 0): Integer;
function FD11ToolsAvailable: Boolean;
function DosZipAvailable: Boolean;
{ Oracle CreateImageUnit.CreateProfile: new profile for a boot image
  (floppy -> BootImage, HD -> mount IMAGE;2 + BootImage='2') and
  capture folder with IgnoreDirectoryCollisions protection. }
function CreateProfileForImage(const AImageFile, AName,
  AProfileBaseDir: string; AIsHD: Boolean): TGameProfile;
{ Capture folder for the new profile (CaptureDefaultPath + SFN name, with
  IgnoreDirectoryCollisions suffix); returns a path relative to BaseDir. }
function MakeProfileCaptureDir(const AName, AProfileBaseDir: string): string;

implementation

uses
  Process, DosBoxUnit, PrgSetupUnit, LanguageSetupUnit, Math;

function FindExeInPath(const AName: string): string;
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

function MkfsVfatPath: string;
begin
  Result := FindExeInPath('mkfs.vfat');
  if Result = '' then Result := FindExeInPath('mkdosfs');
end;

function DiskImageCreatorFATAvailable: Boolean;
begin
  Result := MkfsVfatPath <> '';
end;

function DiskImageCreatorPlainSecCount(ASecCount: Integer;
  const AFileName: string): Boolean;
var
  F: TFileStream;
  ZeroBuf: array[0..511] of Byte;
begin
  Result := False;
  if (ASecCount <= 0) or (AFileName = '') then Exit;
  FillChar(ZeroBuf, SizeOf(ZeroBuf), 0);
  try
    ForceDirectories(ExtractFilePath(AFileName));
    F := TFileStream.Create(AFileName, fmCreate);
    try
      F.WriteBuffer(ZeroBuf, SizeOf(ZeroBuf));
      F.Position := Int64(ASecCount - 1) * 512;
      F.WriteBuffer(ZeroBuf, SizeOf(ZeroBuf));
      Result := F.Size = Int64(ASecCount) * 512;
    finally
      F.Free;
    end;
  except
    Result := False;
  end;
end;

function RunMkfsVfat(const AFileName: string; AFatBits, ASecPerClus: Integer): Boolean;
var
  Proc: TProcess;
  Exe: string;
begin
  Result := False;
  Exe := MkfsVfatPath;
  if Exe = '' then Exit;
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := Exe;
    Proc.Parameters.Add('-F');
    Proc.Parameters.Add(IntToStr(AFatBits));
    Proc.Parameters.Add('-s');
    Proc.Parameters.Add(IntToStr(ASecPerClus));
    Proc.Parameters.Add('-S');
    Proc.Parameters.Add('512');
    Proc.Parameters.Add('-f');
    Proc.Parameters.Add('2');
    Proc.Parameters.Add(AFileName);
    Proc.Options := [poWaitOnExit];
    try
      Proc.Execute;
      Result := (Proc.ExitCode = 0) and FileExists(AFileName);
    except
      Result := False;
    end;
  finally
    Proc.Free;
  end;
end;

function DiskImageCreatorFloppy(Cylinders, Heads, SPT: Integer;
  const AFileName: string; AFAT: Boolean): Boolean;
var
  SecCount, Spc: Integer;
begin
  Result := False;
  if (Cylinders <= 0) or (Heads <= 0) or (SPT <= 0) then Exit;
  SecCount := Cylinders * Heads * SPT;
  Result := DiskImageCreatorPlainSecCount(SecCount, AFileName);
  if not Result then Exit;
  if AFAT then
  begin
    if (SPT = 36) and (Heads = 2) and (Cylinders = 80) then
      Spc := 2
    else
      Spc := 1;
    Result := DiskImageCreatorFATAvailable and
      RunMkfsVfat(AFileName, 12, Spc);
    if not Result then
      Result := DiskImageCreatorFATFloppy(Cylinders, Heads, SPT, AFileName);
  end;
end;

function HDSectorCount(ASizeMB: Integer): Integer;
var
  Cyl: Integer;
begin
  { oracle: I:=MB*128 div 63 cylinders; sectors = I*16*63 }
  Cyl := ASizeMB * 128 div 63;
  Result := Cyl * 16 * 63;
end;

function HDGeometryText(ASizeMB: Integer): string;
begin
  Result := '512,63,16,' + IntToStr(ASizeMB * 2);
end;

function DiskImageCreatorHD(ASizeMB: Integer;
  const AFileName: string; AFAT: Boolean): Boolean;
var
  I, Spc: Integer;
begin
  Result := False;
  if (ASizeMB <= 0) or (ASizeMB > 1000) then Exit;
  Result := DiskImageCreatorPlainSecCount(HDSectorCount(ASizeMB), AFileName);
  if not Result then Exit;
  if AFAT then
  begin
    I := (ASizeMB * 1024) div 1000;
    case I of
      1..32: Spc := 1;
      33..64: Spc := 2;
      65..128: Spc := 4;
      129..256: Spc := 8;
      257..512: Spc := 16;
    else
      Spc := 32;
    end;
    Result := DiskImageCreatorFATAvailable and
      RunMkfsVfat(AFileName, 16, Spc);
    if not Result then
      Result := DiskImageCreatorFATHD(ASizeMB, AFileName);
  end;
end;


{ --- FAT formatter (deterministic, without external tools) --- }

procedure PutWord(var Buf: array of Byte; AOff: Integer; AVal: Word);
begin
  Buf[AOff] := Byte(AVal and $FF);
  Buf[AOff + 1] := Byte((AVal shr 8) and $FF);
end;

procedure PutDWord(var Buf: array of Byte; AOff: Integer; AVal: LongWord);
begin
  Buf[AOff] := Byte(AVal and $FF);
  Buf[AOff + 1] := Byte((AVal shr 8) and $FF);
  Buf[AOff + 2] := Byte((AVal shr 16) and $FF);
  Buf[AOff + 3] := Byte((AVal shr 24) and $FF);
end;

function FatEntriesX(const ADataSec, ASecPerClus, AIs16: Integer): Integer;
begin
  Result := ADataSec div ASecPerClus;
end;

{ Calculates FAT table size (sectors) for the given parameters }
function CalcFatSize(ATotalSec, ASecPerClus, ARootEntries, AIs16: Integer): Integer;
var
  RootSecs, DataSec, Clusters, FatBytes, Sz, Prev: Integer;
begin
  RootSecs := (ARootEntries * 32) div 512;
  Sz := 1;
  repeat
    Prev := Sz;
    DataSec := ATotalSec - 1 - 2 * Sz - RootSecs;
    Clusters := DataSec div ASecPerClus;
    if AIs16 <> 0 then
      FatBytes := (Clusters + 2) * 2
    else
      FatBytes := ((Clusters + 2) * 3) div 2;
    Sz := (FatBytes + 511) div 512;
    if Sz < 1 then Sz := 1;
  until Sz = Prev;
  Result := Sz;
end;

function FormatFATImage(const AFileName: string; ATotalSec, ASecPerClus: Integer;
  ARootEntries, AFatBits: Integer; AMedia: Byte;
  AHeads, ASPT: Integer; APartitionOffsetSec: Integer = 0): Boolean;
var
  F: TFileStream;
  Boot, Boot2: array[0..511] of Byte;
  Fat: array of Byte;
  FatSize, RootSecs, i: Integer;
  Clusters: Integer;
begin
  Result := False;
  if (ATotalSec <= 0) or (ASecPerClus <= 0) or (AFatBits < 12) then Exit;
  FatSize := CalcFatSize(ATotalSec, ASecPerClus, ARootEntries,
    Ord(AFatBits = 16));
  RootSecs := (ARootEntries * 32) div 512;
  Clusters := (ATotalSec - 1 - 2 * FatSize - RootSecs) div ASecPerClus;
  { DOSBox (as well as our TFatFS.Load) determines FAT12/16 by the number
    of clusters, not by the label in the BPB: a small HD (e.g. 3 MB) with a
    FAT16 table would be read as FAT12 and corrupt files. Therefore switch
    to FAT12 when clusters <= 4084 and recalculate the FAT size. }
  if (AFatBits >= 16) and (Clusters <= 4084) then
  begin
    AFatBits := 12;
    FatSize := CalcFatSize(ATotalSec, ASecPerClus, ARootEntries, 0);
    Clusters := (ATotalSec - 1 - 2 * FatSize - RootSecs) div ASecPerClus;
  end;
  if Clusters < 10 then Exit;

  { plain file of exact size }
  if not DiskImageCreatorPlainSecCount(ATotalSec, AFileName) then Exit;
  Dec(ATotalSec, APartitionOffsetSec);

  try
    F := TFileStream.Create(AFileName, fmOpenReadWrite);
    try
      FillChar(Boot, SizeOf(Boot), 0);
      Boot[0] := $EB;
      Boot[1] := $3C;
      Boot[2] := $90;
      Move('DOSBOX  '[1], Boot[3], 8);
      PutWord(Boot, 11, 512);
      Boot[13] := Byte(ASecPerClus);
      PutWord(Boot, 14, 1);
      Boot[16] := 2;
      PutWord(Boot, 17, Word(ARootEntries));
      if ATotalSec < 65536 then
        PutWord(Boot, 19, Word(ATotalSec))
      else
      begin
        PutWord(Boot, 19, 0);
        PutDWord(Boot, 32, LongWord(ATotalSec));
      end;
      Boot[21] := AMedia;
      PutWord(Boot, 22, Word(FatSize));
      PutWord(Boot, 24, Word(ASPT));
      PutWord(Boot, 26, Word(AHeads));
      PutDWord(Boot, 28, LongWord(APartitionOffsetSec));
      if AFatBits = 12 then
      begin
        Boot[36] := 0;
        Boot[37] := 0;
        Boot[38] := $29;
        PutDWord(Boot, 39, $444F5321);
        Move('NO NAME    '[1], Boot[43], 11);
        Move('FAT12   '[1], Boot[54], 8);
      end
      else
      begin
        Boot[36] := 0;
        Boot[37] := 0;
        Boot[38] := $29;
        PutDWord(Boot, 39, $444F5321);
        Move('NO NAME    '[1], Boot[43], 11);
        Move('FAT16   '[1], Boot[54], 8);
      end;
      Boot[510] := $55;
      Boot[511] := $AA;
      if APartitionOffsetSec > 0 then
      begin
        FillChar(Boot2, SizeOf(Boot2), 0);
        Boot2[446] := $00;
        Boot2[447] := 1;
        Boot2[448] := 1;
        Boot2[449] := 0;
        Boot2[450] := $06;
        Boot2[451] := $FE;
        Boot2[452] := $FF;
        Boot2[453] := $FF;
        PutDWord(Boot2, 454, LongWord(APartitionOffsetSec));
        PutDWord(Boot2, 458, LongWord(ATotalSec));
        Boot2[510] := $55;
        Boot2[511] := $AA;
        F.Position := 0;
        F.WriteBuffer(Boot2, SizeOf(Boot2));
      end;
      F.Position := Int64(APartitionOffsetSec) * 512;
      F.WriteBuffer(Boot, SizeOf(Boot));

      SetLength(Fat, FatSize * 512);
      FillChar(Fat[0], Length(Fat), 0);
      Fat[0] := AMedia;
      Fat[1] := $FF;
      Fat[2] := $FF;
      if AFatBits <> 12 then
        Fat[3] := $FF;
      for i := 0 to 1 do
      begin
        F.Position := (APartitionOffsetSec + 1 + i * FatSize) * 512;
        F.WriteBuffer(Fat[0], Length(Fat));
      end;
      Result := True;
    finally
      F.Free;
    end;
  except
    Result := False;
  end;
end;

function DiskImageCreatorFATFloppy(Cylinders, Heads, SPT: Integer;
  const AFileName: string): Boolean;
var
  Spc, RootEntries: Integer;
begin
  Result := False;
  if (Cylinders <= 0) or (Heads <= 0) or (SPT <= 0) then Exit;
  if (SPT = 36) and (Heads = 2) and (Cylinders = 80) then
    Spc := 2
  else
    Spc := 1;
  if Cylinders * Heads * SPT >= 2880 then
    RootEntries := 240
  else if Cylinders * Heads * SPT >= 1440 then
    RootEntries := 224
  else
    RootEntries := 112;
  Result := FormatFATImage(AFileName, Cylinders * Heads * SPT, Spc,
    RootEntries, 12, $F0, Heads, SPT);
end;

function DiskImageCreatorFATHD(ASizeMB: Integer;
  const AFileName: string): Boolean;
var
  I, Spc: Integer;
begin
  Result := False;
  if (ASizeMB <= 0) or (ASizeMB > 1000) then Exit;
  I := (ASizeMB * 1024) div 1000;
  case I of
    1..32: Spc := 1;
    33..64: Spc := 2;
    65..128: Spc := 4;
    129..256: Spc := 8;
    257..512: Spc := 16;
  else
    Spc := 32;
  end;
  { HD: MBR partition starting at sector 63 (DOSBox imgmount does not
    accept superfloppy HD images reliably) }
  Result := FormatFATImage(AFileName, HDSectorCount(ASizeMB), Spc,
    512, 16, $F8, 16, 63, 63);
end;


{ --- DOSBox copy paths (FromFolder / Extract) --- }

procedure ParseDosDirList(ALines, ADirs, AFiles: TStringList);
var
  i, P: Integer;
  Line, Cur, NamePart, Tok2: string;
  St: TStringList;
begin
  ADirs.Clear;
  AFiles.Clear;
  Cur := '';
  St := TStringList.Create;
  try
    for i := 0 to ALines.Count - 1 do
    begin
      Line := Trim(ALines[i]);
      if Copy(Line, 1, 13) = 'Directory of ' then
      begin
        Cur := Trim(Copy(Line, 14, MaxInt));
        { 'A:\SUB\DIR' -> 'SUB\DIR'; root -> '' }
        if (Length(Cur) >= 2) and (Cur[2] = ':') then
          Cur := Copy(Cur, 4, MaxInt);
        while (Length(Cur) > 0) and (Cur[1] = '\') do
          Cur := Copy(Cur, 2, MaxInt);
        Continue;
      end;
      St.Clear;
      St.Delimiter := ' ';
      St.StrictDelimiter := False;
      St.DelimitedText := Line;
      if St.Count < 4 then Continue;
      Tok2 := St[1];
      { strict rules: dir -> token2='<DIR>'; file -> token2 is
        extension (<=3 chars) or size (number), token3 size
        (number), token4 date with '/' - rejects Volume/summary lines }
      if Tok2 = '<DIR>' then
      begin
        if Cur = '' then
          ADirs.Add(St[0])
        else
          ADirs.Add(Cur + '\' + St[0]);
        Continue;
      end;
      if Pos('/', St[3]) = 0 then Continue;
      if (Tok2 <> '') and (Tok2[1] in ['0'..'9']) then
        NamePart := St[0]
      else if (Length(Tok2) <= 3) and (St[2] <> '') and
              (St[2][1] in ['0'..'9']) then
        NamePart := St[0] + '.' + Tok2
      else
        Continue;
      if Cur = '' then
        AFiles.Add(NamePart)
      else
        AFiles.Add(Cur + '\' + NamePart);
    end;
  finally
    St.Free;
  end;
  P := ADirs.IndexOf('');
  if P >= 0 then ADirs.Delete(P);
end;

function FolderTreeSize(const ADir: string): Int64;
var
  Rec: TSearchRec;
  Sub: string;
begin
  Result := 0;
  if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Name = '.') or (Rec.Name = '..') then Continue;
      if (Rec.Attr and faDirectory) <> 0 then
      begin
        Sub := IncludeTrailingPathDelimiter(ADir) + Rec.Name;
        Inc(Result, FolderTreeSize(Sub));
      end
      else
        Inc(Result, Rec.Size);
    until FindNext(Rec) <> 0;
  finally
    SysUtils.FindClose(Rec);
  end;
end;



procedure WaitFileFree(const AFileName: string);
var
  FS: TFileStream;
  Tries: Integer;
begin
  { DOSBox may still keep the image open after our polling
    (e.g. hideconsole shell branch); wait until it releases it }
  for Tries := 0 to 50 do
  begin
    FS := nil;
    try
      FS := TFileStream.Create(AFileName, fmOpenReadWrite);
      FS.Free;
      Exit;
    except
      FS.Free;
      Sleep(200);
    end;
  end;
end;

function RunTempDOSBox(AProfile: TGameProfile; ATimeoutMs: Integer;
  out AError: string): Boolean;
var
  Waited: Integer;
  Err: string;
begin
  Result := False;
  AError := '';
  if not LaunchProfile(AProfile, Err) then
  begin
    AError := Err;
    Exit;
  end;
  Waited := 0;
  while DOSBoxProcessActive and (Waited < ATimeoutMs) do
  begin
    Sleep(100);
    Inc(Waited, 100);
  end;
  if DOSBoxProcessActive then
  begin
    TerminateLastDOSBoxProcess;
    AError := LangStr('LazDFend', 'CreateImageDOSBoxTimeout',
      'DOSBox did not finish in time.');
    Exit;
  end;
  Result := True;
end;

function BaseProfile(const ABase: string): TGameProfile;
begin
  Result := TGameProfile.Create;
  Result.BaseDir := ABase;
  Result.Cycles := 'max';
end;

function DosNamePart(const AName: string): string;
var
  Base, Ext: string;
  i: Integer;

  function CleanPart(const S: string; AMaxLen: Integer): string;
  var
    j: Integer;
  begin
    Result := '';
    for j := 1 to Length(S) do
    begin
      if S[j] in ['A'..'Z', 'a'..'z', '0'..'9', '$', '%', '''', '-', '_',
                  '@', '~', '`', '!', '(', ')', '{', '}', '^', '#', '&'] then
        Result := Result + UpperCase(S[j])
      else
        Result := Result + '_';
      if Length(Result) >= AMaxLen then Break;
    end;
    if Result = '' then Result := '_';
  end;

begin
  Base := AName;
  Ext := '';
  i := Length(AName);
  while i >= 1 do
  begin
    if AName[i] = '.' then
    begin
      Base := Copy(AName, 1, i - 1);
      Ext := Copy(AName, i + 1, MaxInt);
      Break;
    end;
    Dec(i);
  end;
  Result := CleanPart(Base, 8);
  if Ext <> '' then
    Result := Result + '.' + CleanPart(Ext, 3);
end;

function DosRelPath(const ARel: string): string;
var
  P: Integer;
  Rest, Tok: string;
begin
  Result := '';
  Rest := ARel;
  while Rest <> '' do
  begin
    P := Pos('\', Rest);
    if P = 0 then
    begin
      Tok := Rest;
      Rest := '';
    end
    else
    begin
      Tok := Copy(Rest, 1, P - 1);
      Rest := Copy(Rest, P + 1, MaxInt);
    end;
    if Result <> '' then Result := Result + '\';
    Result := Result + DosNamePart(Tok);
  end;
end;



function ListImageFiles(const AImgMount, AImgLetter,
  ATempDir: string; ADirs, AFiles: TStringList): Boolean;
var
  P: TGameProfile;
  Err: string;
  Lines: TStringList;
  ListFile: string;
begin
  Result := False;
  ADirs.Clear;
  AFiles.Clear;
  ForceDirectories(ATempDir);
  ListFile := IncludeTrailingPathDelimiter(ATempDir) + 'LIST.TXT';
  SysUtils.DeleteFile(ListFile);
  P := BaseProfile(ATempDir);
  try
    P.Mounts.Add(AImgMount);
    P.Mounts.Add(IncludeTrailingPathDelimiter(ATempDir) +
      ';Drive;C;false');
    P.Autoexec := 'dir ' + AImgLetter + ':\\ /s > C:\\LIST.TXT' +
      LineEnding + 'exit';
    if not RunTempDOSBox(P, 60000, Err) then Exit;
  finally
    P.Free;
  end;
  if not FileExists(ListFile) then Exit;
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(ListFile);
    ParseDosDirList(Lines, ADirs, AFiles);
  finally
    Lines.Free;
  end;
  SysUtils.DeleteFile(ListFile);
  Result := True;
end;

{ --- FAT write/read (deterministic, without DOSBox) --- }

type
  TFatFS = class
    F: TFileStream;
    FatBits: Integer;
    BytesPerSec: Integer;
    SecPerClus: Integer;
    ReservedSec: Integer;
    Fats: Integer;
    RootEntries: Integer;
    FatSize: Integer;
    TotalSec: Integer;
    RootDirOff: Int64;
    DataOff: Int64;
    MaxClus: Integer;
    FPartOff: Int64;
    Fat: array of Byte;
    NextFree: Integer;
    function EOCVal: Integer;
    function ClusOff(AClus: Integer): Int64;
    function GetEntry(AClus: Integer): Integer;
    procedure SetEntry(AClus, AVal: Integer);
    function AllocChain(ANeedBytes: Int64): Integer;
    procedure WriteData(AFirstClus: Integer; AData: Pointer; ACount: Integer);
    function ReadData(AFirstClus: Integer; ADest: TStream; AMaxBytes: Int64): Boolean;
    function Load(const AFileName: string): Boolean;
    procedure FlushFat;
    function WriteDirTree(ADirOff: Int64; const AHostDir: string): Boolean;
    function ExtractDir(ADirOff: Int64; const ADestDir: string): Boolean;
    function FindDirEnd(ADirOff: Int64; AIsRoot: Boolean): Int64;
  end;

function TFatFS.EOCVal: Integer;
begin
  if FatBits = 12 then
    Result := $FFF
  else
    Result := $FFFF;
end;

function TFatFS.ClusOff(AClus: Integer): Int64;
begin
  Result := DataOff + Int64(AClus - 2) * SecPerClus * BytesPerSec;
end;

function TFatFS.GetEntry(AClus: Integer): Integer;
var
  Off: Integer;
  W: Word;
begin
  Result := 0;
  if FatBits = 12 then
  begin
    Off := (AClus * 3) div 2;
    if Off + 1 >= Length(Fat) then Exit;
    W := Fat[Off] or (Fat[Off + 1] shl 8);
    if AClus and 1 = 0 then
      Result := W and $FFF
    else
      Result := W shr 4;
  end
  else
  begin
    Off := AClus * 2;
    if Off + 1 >= Length(Fat) then Exit;
    Result := Fat[Off] or (Fat[Off + 1] shl 8);
  end;
end;

procedure TFatFS.SetEntry(AClus, AVal: Integer);
var
  Off: Integer;
  W: Word;
begin
  if FatBits = 12 then
  begin
    Off := (AClus * 3) div 2;
    if Off + 1 >= Length(Fat) then Exit;
    W := Fat[Off] or (Fat[Off + 1] shl 8);
    if AClus and 1 = 0 then
      W := (W and $F000) or (AVal and $0FFF)
    else
      W := (W and $000F) or ((AVal and $0FFF) shl 4);
    Fat[Off] := Byte(W and $FF);
    Fat[Off + 1] := Byte((W shr 8) and $FF);
  end
  else
  begin
    Off := AClus * 2;
    if Off + 1 >= Length(Fat) then Exit;
    Fat[Off] := Byte(AVal and $FF);
    Fat[Off + 1] := Byte((AVal shr 8) and $FF);
  end;
end;

function TFatFS.AllocChain(ANeedBytes: Int64): Integer;
var
  ClusBytes, Count, i, C, Scanned: Integer;
  Chain: array of Integer;
  EOC: Integer;
begin
  Result := 0;
  ClusBytes := SecPerClus * BytesPerSec;
  Count := Integer((ANeedBytes + ClusBytes - 1) div ClusBytes);
  if Count < 1 then Count := 1;
  EOC := EOCVal;
  SetLength(Chain, Count);
  C := NextFree;
  if C < 2 then C := 2;
  i := 0;
  Scanned := 0;
  while (i < Count) and (Scanned <= MaxClus) do
  begin
    if GetEntry(C) = 0 then
    begin
      Chain[i] := C;
      Inc(i);
    end;
    Inc(C);
    Inc(Scanned);
    if C > MaxClus then C := 2;
  end;
  if i < Count then Exit;
  for i := 0 to Count - 1 do
  begin
    if i < Count - 1 then
      SetEntry(Chain[i], Chain[i + 1])
    else
      SetEntry(Chain[i], EOC);
  end;
  NextFree := Chain[Count - 1] + 1;
  if NextFree > MaxClus then NextFree := 2;
  Result := Chain[0];
end;

procedure TFatFS.WriteData(AFirstClus: Integer; AData: Pointer;
  ACount: Integer);
var
  ClusBytes, Remain, Chunk, Cur: Integer;
  P: PByte;
begin
  ClusBytes := SecPerClus * BytesPerSec;
  Remain := ACount;
  Cur := AFirstClus;
  P := AData;
  while (Remain > 0) and (Cur >= 2) do
  begin
    Chunk := Remain;
    if Chunk > ClusBytes then Chunk := ClusBytes;
    F.Position := ClusOff(Cur);
    F.WriteBuffer(P^, Chunk);
    Inc(P, Chunk);
    Dec(Remain, Chunk);
    if Remain <= 0 then Break;
    Cur := GetEntry(Cur);
    if Cur >= EOCVal - $F then Break;
  end;
end;

function TFatFS.ReadData(AFirstClus: Integer; ADest: TStream;
  AMaxBytes: Int64): Boolean;
var
  ClusBytes, Cur: Integer;
  Buf: array of Byte;
  ToRead: Int64;
  ThisChunk: Integer;
begin
  Result := False;
  if AFirstClus < 2 then
  begin
    Result := AMaxBytes = 0;
    Exit;
  end;
  ClusBytes := SecPerClus * BytesPerSec;
  SetLength(Buf, ClusBytes);
  Cur := AFirstClus;
  ToRead := AMaxBytes;
  while Cur >= 2 do
  begin
    if ToRead < ClusBytes then
      ThisChunk := Integer(ToRead)
    else
      ThisChunk := ClusBytes;
    F.Position := ClusOff(Cur);
    F.ReadBuffer(Buf[0], ThisChunk);
    ADest.WriteBuffer(Buf[0], ThisChunk);
    Dec(ToRead, ThisChunk);
    if ToRead <= 0 then Break;
    Cur := GetEntry(Cur);
    if Cur >= EOCVal - $F then Break;
  end;
  Result := True;
end;

procedure TFatFS.FlushFat;
var
  i: Integer;
begin
  for i := 0 to Fats - 1 do
  begin
    F.Position := (FPartOff + Int64(ReservedSec + i * FatSize)) * BytesPerSec;
    F.WriteBuffer(Fat[0], Length(Fat));
  end;
end;

function TFatFS.Load(const AFileName: string): Boolean;
var
  Boot: array[0..511] of Byte;
  Tot16: Word;
  Tot32: LongWord;
  DataSec: Integer;
  PartOff: Int64;
begin
  Result := False;
  PartOff := 0;
  try
    F := TFileStream.Create(AFileName, fmOpenReadWrite);
  except
    F := nil;
    Exit;
  end;
  try
    if F.Size < 512 then Exit;
    F.Position := 0;
    F.ReadBuffer(Boot, SizeOf(Boot));
    { MBR? FAT-type partition (01/04/06/0B/0E) at the offset from entry 0 }
    if (Boot[510] = $55) and (Boot[511] = $AA) and
       (Boot[450] in [$01, $04, $06, $0B, $0E]) then
    begin
      PartOff := Boot[454] + (Boot[455] shl 8) +
        (Boot[456] shl 16) + (Int64(Boot[457]) shl 24);
      if PartOff > 0 then
      begin
        F.Position := PartOff * 512;
        F.ReadBuffer(Boot, SizeOf(Boot));
      end;
    end;
    BytesPerSec := Boot[11] or (Boot[12] shl 8);
    SecPerClus := Boot[13];
    ReservedSec := Boot[14] or (Boot[15] shl 8);
    Fats := Boot[16];
    RootEntries := Boot[17] or (Boot[18] shl 8);
    Tot16 := Boot[19] or (Boot[20] shl 8);
    FatSize := Boot[22] or (Boot[23] shl 8);
    Tot32 := LongWord(Boot[32]) or (LongWord(Boot[33]) shl 8) or
      (LongWord(Boot[34]) shl 16) or (LongWord(Boot[35]) shl 24);
    if Tot16 <> 0 then
      TotalSec := Tot16
    else
      TotalSec := Integer(Tot32);
    if (BytesPerSec <> 512) or (SecPerClus <= 0) or
       (ReservedSec <= 0) or (Fats <= 0) then Exit;
    RootDirOff := (PartOff + Int64(ReservedSec) +
      Int64(Fats) * FatSize) * BytesPerSec;
    DataOff := RootDirOff + Int64(RootEntries) * 32;
    DataSec := TotalSec - ReservedSec - Fats * FatSize -
      (RootEntries * 32 div BytesPerSec);
    FatBits := 12;
    if (DataSec div SecPerClus) > 4084 then
      FatBits := 16;
    if FatSize <= 0 then Exit;
    FPartOff := PartOff;
    MaxClus := (DataSec div SecPerClus) + 1;
    SetLength(Fat, FatSize * BytesPerSec);
    F.Position := (PartOff + Int64(ReservedSec)) * BytesPerSec;
    F.ReadBuffer(Fat[0], Length(Fat));
    NextFree := 2;
    Result := True;
  finally
    if not Result then
    begin
      F.Free;
      F := nil;
    end;
  end;
end;

procedure DosDateTime(AFileTime: Int64; out ADateW, ATimeW: Word);
var
  DT: TDateTime;
  Y, Mo, D, Hh, Mi, Ss, Ms: Word;
begin
  ADateW := 0;
  ATimeW := 0;
  if AFileTime <= 0 then Exit;
  DT := FileDateToDateTime(AFileTime);
  DecodeDate(DT, Y, Mo, D);
  DecodeTime(DT, Hh, Mi, Ss, Ms);
  if Y < 1980 then Y := 1980;
  if Y > 2107 then Y := 2107;
  ADateW := Word(((Y - 1980) shl 9) or (Mo shl 5) or D);
  ATimeW := Word((Hh shl 11) or (Mi shl 5) or (Ss div 2));
end;

{ Finds the offset of a free slot (0x00) in a directory; for the root
  area it is linear, for a subdir it follows the cluster chain. }
function TFatFS.FindDirEnd(ADirOff: Int64; AIsRoot: Boolean): Int64;
var
  Entry: array[0..31] of Byte;
  Cur: Integer;
  ClusBytes, PerClus: Integer;
  i: Integer;
  Limit: Int64;
begin
  Result := -1;
  ClusBytes := SecPerClus * BytesPerSec;
  PerClus := ClusBytes div 32;
  if AIsRoot then
  begin
    Limit := RootEntries;
    F.Position := ADirOff;
    for i := 0 to Limit - 1 do
    begin
      F.ReadBuffer(Entry, 32);
      if Entry[0] = 0 then
      begin
        Result := ADirOff + i * 32;
        Exit;
      end;
    end;
    Result := ADirOff + Limit * 32;
  end
  else
  begin
    Cur := Integer((ADirOff - DataOff) div ClusBytes) + 2;
    while Cur >= 2 do
    begin
      F.Position := ClusOff(Cur);
      for i := 0 to PerClus - 1 do
      begin
        F.ReadBuffer(Entry, 32);
        if Entry[0] = 0 then
        begin
          Result := ClusOff(Cur) + i * 32;
          Exit;
        end;
      end;
      Cur := GetEntry(Cur);
      if Cur >= EOCVal - $F then Break;
    end;
    Result := -1;
  end;
end;

function TFatFS.WriteDirTree(ADirOff: Int64;
  const AHostDir: string): Boolean;
var
  Rec: TSearchRec;
  Entries, Times: TStringList;
  i: Integer;
  DateW, TimeW: Word;
  FirstClus: Integer;
  ClusBytes: Integer;
  Data: array of Byte;
  FIn: TFileStream;
  SlotOff: Int64;
  Entry: array[0..31] of Byte;
  Nm, BaseP, ExtP: string;
  DotPos, j: Integer;
  IsRoot: Boolean;
  FileTime: Int64;
  EntryFileSize: Integer;
begin
  Result := False;
  IsRoot := (ADirOff = RootDirOff);
  Entries := TStringList.Create;
  Times := TStringList.Create;
  try
    if FindFirst(IncludeTrailingPathDelimiter(AHostDir) + '*',
        faAnyFile, Rec) = 0 then
    try
      repeat
        if (Rec.Name = '.') or (Rec.Name = '..') then Continue;
        Entries.AddObject(Rec.Name, TObject(PtrInt(Rec.Attr)));
        { Rec.Time is DOS date/time (FileDateToDateTime form) }
        Times.AddObject(Rec.Name, TObject(PtrInt(Rec.Time)));
      until FindNext(Rec) <> 0;
    finally
      SysUtils.FindClose(Rec);
    end;
    Entries.Sort;
    { Times stays unsorted; the time is looked up by name (IndexOf) }
    ClusBytes := SecPerClus * BytesPerSec;

    SlotOff := FindDirEnd(ADirOff, IsRoot);
    if SlotOff < 0 then Exit;

    for i := 0 to Entries.Count - 1 do
    begin
      Nm := DosNamePart(Entries[i]);
      DotPos := Pos('.', Nm);
      if DotPos > 0 then
      begin
        BaseP := Copy(Nm, 1, DotPos - 1);
        ExtP := Copy(Nm, DotPos + 1, MaxInt);
      end
      else
      begin
        BaseP := Nm;
        ExtP := '';
      end;
      FillChar(Entry, SizeOf(Entry), 0);
      for j := 0 to 10 do
        Entry[j] := Ord(' ');
      for j := 1 to Length(BaseP) do
        Entry[j - 1] := Byte(BaseP[j]);
      for j := 1 to Length(ExtP) do
        Entry[8 + j - 1] := Byte(ExtP[j]);

      DateW := 0;
      TimeW := 0;
      j := Times.IndexOf(Entries[i]);
      if j >= 0 then
      begin
        FileTime := Int64(PtrInt(Times.Objects[j]));
        DosDateTime(FileTime, DateW, TimeW);
      end;

      if (PtrInt(Entries.Objects[i]) and faDirectory) <> 0 then
      begin
        Entry[11] := $10;
        PutWord(Entry, 14, TimeW);
        PutWord(Entry, 16, DateW);
        PutWord(Entry, 18, DateW);
        PutWord(Entry, 22, TimeW);
        PutWord(Entry, 24, DateW);
        FirstClus := AllocChain(ClusBytes);
        if FirstClus <= 0 then Exit;
        PutWord(Entry, 26, Word(FirstClus));
        if FatBits = 16 then
          PutWord(Entry, 20, Word(FirstClus shr 16));
        F.Position := SlotOff;
        F.WriteBuffer(Entry, SizeOf(Entry));
        Inc(SlotOff, 32);
        { '.' and '..' entries }
        FillChar(Entry, SizeOf(Entry), 0);
        for j := 0 to 10 do
          Entry[j] := Ord(' ');
        Entry[0] := Ord('.');
        Entry[11] := $10;
        PutWord(Entry, 26, Word(FirstClus));
        if FatBits = 16 then
          PutWord(Entry, 20, Word(FirstClus shr 16));
        F.Position := ClusOff(FirstClus);
        F.WriteBuffer(Entry, SizeOf(Entry));
        FillChar(Entry, SizeOf(Entry), 0);
        for j := 0 to 10 do
          Entry[j] := Ord(' ');
        Entry[0] := Ord('.');
        Entry[1] := Ord('.');
        Entry[11] := $10;
        if IsRoot then
          PutWord(Entry, 26, 0)
        else
          PutWord(Entry, 26,
            Word((ADirOff - DataOff) div ClusBytes + 2));
        F.Position := ClusOff(FirstClus) + 32;
        F.WriteBuffer(Entry, SizeOf(Entry));
        if not WriteDirTree(ClusOff(FirstClus),
            IncludeTrailingPathDelimiter(AHostDir) + Entries[i]) then
          Exit;
      end
      else
      begin
        Entry[11] := $20;
        FIn := TFileStream.Create(
          IncludeTrailingPathDelimiter(AHostDir) + Entries[i],
          fmOpenRead);
        try
          { DateW/TimeW are calculated from Rec.Time above }
          EntryFileSize := Integer(FIn.Size);
          if EntryFileSize > 0 then
          begin
            FirstClus := AllocChain(EntryFileSize);
            if FirstClus <= 0 then Exit;
            SetLength(Data, EntryFileSize);
            FIn.Position := 0;
            FIn.ReadBuffer(Data[0], EntryFileSize);
            WriteData(FirstClus, @Data[0], EntryFileSize);
            SetLength(Data, 0);
          end
          else
            FirstClus := 0;
        finally
          FIn.Free;
        end;
        if FirstClus < 0 then Exit;
        PutWord(Entry, 14, TimeW);
        PutWord(Entry, 16, DateW);
        PutWord(Entry, 18, DateW);
        PutWord(Entry, 22, TimeW);
        PutWord(Entry, 24, DateW);
        PutWord(Entry, 26, Word(FirstClus));
        if FatBits = 16 then
          PutWord(Entry, 20, Word(FirstClus shr 16));
        PutDWord(Entry, 28, LongWord(EntryFileSize));
        F.Position := SlotOff;
        F.WriteBuffer(Entry, SizeOf(Entry));
        Inc(SlotOff, 32);
      end;
    end;
    Result := True;
  finally
    Entries.Free;
    Times.Free;
  end;
end;



function TFatFS.ExtractDir(ADirOff: Int64; const ADestDir: string): Boolean;
var
  AllEntries: array of Byte;
  i, Clus, NextClus, ClusBytes: Integer;
  Nm, BaseP, ExtP, HostPath: string;
  j: Integer;
  Entry: array[0..31] of Byte;
  FOut: TFileStream;
  IsRoot: Boolean;
  FileSize: Integer;
begin
  Result := False;
  ForceDirectories(ADestDir);
  IsRoot := (ADirOff = RootDirOff);
  ClusBytes := SecPerClus * BytesPerSec;
  if IsRoot then
  begin
    SetLength(AllEntries, RootEntries * 32);
    F.Position := RootDirOff;
    F.ReadBuffer(AllEntries[0], Length(AllEntries));
  end
  else
  begin
    Clus := Integer((ADirOff - DataOff) div ClusBytes) + 2;
    i := 0;
    SetLength(AllEntries, ClusBytes);
    while Clus >= 2 do
    begin
      if i * ClusBytes >= Length(AllEntries) then
        SetLength(AllEntries, Length(AllEntries) + ClusBytes);
      F.Position := ClusOff(Clus);
      F.ReadBuffer(AllEntries[i * ClusBytes], ClusBytes);
      Inc(i);
      NextClus := GetEntry(Clus);
      if NextClus >= EOCVal - $F then Break;
      Clus := NextClus;
    end;
    SetLength(AllEntries, i * ClusBytes);
  end;

  for i := 0 to (Length(AllEntries) div 32) - 1 do
  begin
    Move(AllEntries[i * 32], Entry, 32);
    if Entry[0] = $00 then Break;
    if Entry[0] = $E5 then Continue;
    BaseP := '';
    for j := 0 to 7 do
      if Entry[j] <> Ord(' ') then BaseP := BaseP + Chr(Entry[j]);
    ExtP := '';
    for j := 8 to 10 do
      if Entry[j] <> Ord(' ') then ExtP := ExtP + Chr(Entry[j]);
    Nm := Trim(BaseP);
    if ExtP <> '' then Nm := Nm + '.' + Trim(ExtP);
    if (Nm = '') or (Nm = '.') or (Nm = '..') then Continue;
    Clus := Entry[26] or (Entry[27] shl 8);
    if FatBits = 16 then
      Clus := Clus + ((Entry[20] or (Entry[21] shl 8)) shl 16);
    HostPath := IncludeTrailingPathDelimiter(ADestDir) + Nm;
    if (Entry[11] and $10) <> 0 then
    begin
      if Clus < 2 then Continue;
      if not ExtractDir(ClusOff(Clus), HostPath) then Exit;
    end
    else
    begin
      FileSize := Entry[28] or (Entry[29] shl 8) or
        (Entry[30] shl 16) or (Entry[31] shl 24);
      FOut := TFileStream.Create(HostPath, fmCreate);
      try
        if Clus >= 2 then
          ReadData(Clus, FOut, FileSize);
      finally
        FOut.Free;
      end;
    end;
  end;
  Result := True;
end;

function FatWriteFiles(const AImageFile, AFolder: string): Boolean;
var
  FS: TFatFS;
begin
  Result := False;
  FS := TFatFS.Create;
  try
    if not FS.Load(AImageFile) then Exit;
    try
      if not FS.WriteDirTree(FS.RootDirOff, AFolder) then Exit;
      FS.FlushFat;
      Result := True;
    finally
      FS.F.Free;
    end;
  finally
    FS.Free;
  end;
end;

function FatExtractFiles(const AImageFile, ADestDir: string): Boolean;
var
  FS: TFatFS;
begin
  Result := False;
  FS := TFatFS.Create;
  try
    if not FS.Load(AImageFile) then Exit;
    try
      Result := FS.ExtractDir(FS.RootDirOff, ADestDir);
    finally
      FS.F.Free;
    end;
  finally
    FS.Free;
  end;
end;

function ImageFromFolder(const AFold, AImageFile: string;
  AIsHD: Boolean; AFreeMB: Integer; out AError: string): Boolean;
var
  Total: Int64;
  SizeMB: Integer;
begin
  Result := False;
  AError := '';
  Total := FolderTreeSize(AFold);
  if AIsHD then
  begin
    SizeMB := Integer(Total div 1048576) + 1 + AFreeMB;
    if SizeMB > 1000 then SizeMB := 1000;
    if not DiskImageCreatorFATHD(SizeMB, AImageFile) then
    begin
      AError := Format(LangStr('LazDFend', 'CreateImageCouldNotCreateImageNamed',
        'Could not create the image file "%s".'), [AImageFile]);
      Exit;
    end;
  end
  else
  begin
    if Total > 1400000 then
    begin
      AError := Format(LangStr('LazDFend', 'CreateImageFolderTooLargeForFloppy',
        'The selected folder is too large for a floppy image (%d KB needed, 1425 KB available).'),
        [Integer(Total div 1024)]);
      Exit;
    end;
    if not DiskImageCreatorFATFloppy(80, 2, 18, AImageFile) then
    begin
      AError := Format(LangStr('LazDFend', 'CreateImageCouldNotCreateImageNamed',
        'Could not create the image file "%s".'), [AImageFile]);
      Exit;
    end;
  end;
  Result := FatWriteFiles(AImageFile, AFold);
  if not Result then
    AError := LangStr('LazDFend', 'CreateImageCouldNotWriteContents',
      'Could not write the folder contents into the image.');
end;

function ExtractImageToFolder(const AImageFile, ADestDir: string;
  AImageType: Integer; out AError: string): Boolean;
var
  P: TGameProfile;
  ImgMount, ImgLetter, ListFile, Line: string;
  Lines, Dirs, Files: TStringList;
  i, Phase: Integer;

  function GeometryOf(const APath: string): string;
  var
    Sz: Int64;
    Cyl: Integer;
  begin
    Sz := 0;
    with TFileStream.Create(APath, fmOpenRead) do
    try
      Sz := Size;
    finally
      Free;
    end;
    Cyl := Integer(Sz div (512 * 63 * 16));
    if Cyl < 1 then Cyl := 1;
    Result := '512,63,16,' + IntToStr(Cyl);
  end;

begin
  Result := False;
  AError := '';
  ForceDirectories(ADestDir);
  if AImageType <> 2 then
  begin
    Result := FatExtractFiles(AImageFile, ADestDir);
    if not Result then
      AError := LangStr('LazDFend', 'CreateImageCouldNotExtractContents',
        'Could not extract the image contents.');
    Exit;
  end;
  ListFile := '';
  if AImageType = 2 then
  begin
    ImgLetter := 'A';
    ImgMount := AImageFile + ';CDROMIMAGE;A;;;';
  end
  else if AImageType = 1 then
  begin
    ImgLetter := 'D';
    ImgMount := AImageFile + ';IMAGE;D;;;' + GeometryOf(AImageFile);
  end
  else
  begin
    ImgLetter := 'A';
    ImgMount := AImageFile + ';FLOPPYIMAGE;A;;;';
  end;

  { Phase 1: list the image contents into LIST.TXT at the destination }
  P := BaseProfile(ADestDir);
  try
    P.Mounts.Add(ImgMount);
    P.Mounts.Add(IncludeTrailingPathDelimiter(ADestDir) + ';Drive;C;false');
    P.Autoexec := 'dir ' + ImgLetter + ':\ /s > C:\LIST.TXT' +
      LineEnding + 'exit';
    if not RunTempDOSBox(P, 60000, AError) then Exit;
  finally
    P.Free;
  end;
  WaitFileFree(AImageFile);
  ListFile := IncludeTrailingPathDelimiter(ADestDir) + 'LIST.TXT';
  if not FileExists(ListFile) then
  begin
    AError := LangStr('LazDFend', 'CreateImageCouldNotListContents',
      'Could not list the image contents.');
    Exit;
  end;

  Dirs := TStringList.Create;
  Files := TStringList.Create;
  Lines := TStringList.Create;
  try
    Lines.LoadFromFile(ListFile);
    ParseDosDirList(Lines, Dirs, Files);
  finally
    Lines.Free;
  end;
  SysUtils.DeleteFile(ListFile);

  { Phase 2: md + copy per file in one round, then verification
    and retry for missing ones (see ImageFromFolder) }
  Result := False;
  for Phase := 0 to 1 do
  begin
    P := BaseProfile(ADestDir);
    try
      P.Mounts.Add(ImgMount);
      P.Mounts.Add(IncludeTrailingPathDelimiter(ADestDir) +
        ';Drive;C;false');
      Lines := TStringList.Create;
      try
        if Phase = 0 then
        begin
          for i := 0 to Dirs.Count - 1 do
            Lines.Add('md C:\\' + Dirs[i]);
          for i := 0 to Files.Count - 1 do
            Lines.Add('copy ' + ImgLetter + ':\\' + Files[i] +
              ' C:\\' + Files[i]);
        end
        else
        begin
          for i := 0 to Files.Count - 1 do
            if not FileExists(IncludeTrailingPathDelimiter(ADestDir) +
                StringReplace(Files[i], '\', '/', [rfReplaceAll])) then
            begin
              Lines.Add('md C:\\' + ExtractFilePath(Files[i]));
              Lines.Add('copy ' + ImgLetter + ':\\' + Files[i] +
                ' C:\\' + Files[i]);
            end;
          if Lines.Count = 0 then
          begin
            Result := True;
            Exit;
          end;
        end;
        Lines.Add('exit');
        P.Autoexec := Lines.Text;
      finally
        Lines.Free;
      end;
      Result := RunTempDOSBox(P, 120000, AError);
      if not Result then Exit;
    finally
      P.Free;
    end;
    WaitFileFree(AImageFile);
  end;
  for i := 0 to Files.Count - 1 do
    if not FileExists(IncludeTrailingPathDelimiter(ADestDir) +
        StringReplace(Files[i], '\', '/', [rfReplaceAll])) then
    begin
      AError := Format(LangStr('LazDFend', 'CreateImageSomeFilesNotExtracted',
        'Some files could not be extracted: %s'), [Files[i]]);
      Result := False;
      Exit;
    end;
  Dirs.Free;
  Files.Free;
end;


{ --- I5 batch 21: bootable/FreeDOS image upgrades --- }

function GetGeometryFromFile(const AFileName: string): string;
var
  F: TFileStream;
  Cyl: Int64;
begin
  Result := '';
  if (AFileName = '') or (not FileExists(AFileName)) then Exit;
  try
    F := TFileStream.Create(AFileName, fmOpenRead or fmShareDenyNone);
    try
      Cyl := F.Size div 512 div 63 div 16;
    finally
      F.Free;
    end;
    Result := '512,63,16,' + IntToStr(Cyl);
  except
    Result := '';
  end;
end;

const
  FreeDOSBootSec: array[0..511] of Byte = (
    $EB, $3C, $90, $46, $52, $44, $4F, $53, $34, $2E, $31, $00, $02, $01, $01, $00, $02, $E0, $00, $40, $0B, $F0, $09, $00,
    $12, $00, $02, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $00, $29, $0B, $60, $F5, $37, $46, $52, $45, $45, $44,
    $4F, $53, $32, $30, $30, $30, $46, $41, $54, $31, $32, $20, $20, $20, $FA, $FC, $31, $C0, $8E, $D8, $BD, $00, $7C, $B8,
    $E0, $1F, $8E, $C0, $89, $EE, $89, $EF, $B9, $00, $01, $F3, $A5, $EA, $5E, $7C, $E0, $1F, $00, $00, $60, $00, $8E, $D8,
    $8E, $D0, $8D, $66, $A0, $FB, $80, $7E, $24, $FF, $75, $03, $88, $56, $24, $C7, $46, $C0, $10, $00, $C7, $46, $C2, $01,
    $00, $8C, $5E, $C6, $C7, $46, $C4, $A0, $63, $8B, $76, $1C, $8B, $7E, $1E, $03, $76, $0E, $83, $D7, $00, $89, $76, $D2,
    $89, $7E, $D4, $8A, $46, $10, $98, $F7, $66, $16, $01, $C6, $11, $D7, $89, $76, $D6, $89, $7E, $D8, $8B, $5E, $0B, $B1,
    $05, $D3, $EB, $8B, $46, $11, $31, $D2, $F7, $F3, $50, $01, $C6, $83, $D7, $00, $89, $76, $DA, $89, $7E, $DC, $8B, $46,
    $D6, $8B, $56, $D8, $5F, $C4, $5E, $5A, $E8, $98, $00, $C4, $7E, $5A, $B9, $0B, $00, $BE, $F1, $7D, $57, $F3, $A6, $5F,
    $26, $8B, $45, $1A, $74, $0B, $83, $C7, $20, $26, $80, $3D, $00, $75, $E7, $72, $68, $50, $C4, $5E, $5A, $8B, $7E, $16,
    $8B, $46, $D2, $8B, $56, $D4, $E8, $6A, $00, $58, $1E, $07, $8E, $5E, $5C, $BF, $00, $20, $AB, $89, $C6, $01, $F6, $01,
    $C6, $D1, $EE, $AD, $73, $04, $B1, $04, $D3, $E8, $80, $E4, $0F, $3D, $F8, $0F, $72, $E8, $31, $C0, $AB, $0E, $1F, $C4,
    $5E, $5A, $BE, $00, $20, $AD, $09, $C0, $75, $05, $88, $D3, $FF, $6E, $5A, $48, $48, $8B, $7E, $0D, $81, $E7, $FF, $00,
    $F7, $E7, $03, $46, $DA, $13, $56, $DC, $E8, $20, $00, $EB, $E0, $5E, $AC, $56, $B4, $0E, $CD, $10, $3C, $2E, $75, $F5,
    $C3, $E8, $F1, $FF, $45, $72, $72, $6F, $72, $21, $2E, $30, $E4, $CD, $13, $CD, $16, $CD, $19, $56, $89, $46, $C8, $89,
    $56, $CA, $8C, $86, $9E, $E7, $89, $9E, $9C, $E7, $E8, $D0, $FF, $2E, $B4, $41, $BB, $AA, $55, $8A, $56, $24, $84, $D2,
    $74, $19, $CD, $13, $72, $15, $D1, $E9, $81, $DB, $54, $AA, $75, $0D, $8D, $76, $C0, $89, $5E, $CC, $89, $5E, $CE, $B4,
    $42, $EB, $26, $8B, $4E, $C8, $8B, $56, $CA, $8A, $46, $18, $F6, $66, $1A, $91, $F7, $F1, $92, $F6, $76, $18, $89, $D1,
    $88, $C6, $86, $E9, $D0, $C9, $D0, $C9, $08, $E1, $41, $C4, $5E, $C4, $B8, $01, $02, $8A, $56, $24, $CD, $13, $72, $89,
    $8B, $46, $0B, $57, $BE, $A0, $63, $C4, $BE, $9C, $E7, $89, $C1, $F3, $A4, $5F, $B1, $04, $D3, $E8, $01, $86, $9E, $E7,
    $83, $46, $C8, $01, $83, $56, $CA, $00, $4F, $75, $8B, $C4, $9E, $9C, $E7, $5E, $C3, $4B, $45, $52, $4E, $45, $4C, $20,
    $20, $53, $59, $53, $00, $00, $55, $AA
  );

procedure WriteFloppyBootSector(const Cylinders, Heads, SPT: Integer;
  const ImageFile: string);
var
  MSt: TMemoryStream;
  B: Byte;
begin
  MSt := TMemoryStream.Create;
  try
    MSt.LoadFromFile(ImageFile);
    if MSt.Size < 512 then Exit;
    MSt.Position := 62;
    MSt.WriteBuffer(FreeDOSBootSec[62], 512 - 62);

    { media type }
    B := $F0;
    if (Heads = 2) and ((SPT = 9) or (SPT = 15)) and (Cylinders = 80) then B := $F9;
    if (Heads = 2) and (SPT = 9) and (Cylinders = 40) then B := $FD;
    if (Heads = 2) and (SPT = 8) and (Cylinders = 40) then B := $FF;
    if (Heads = 1) and (SPT = 9) and (Cylinders = 40) then B := $FC;
    if (Heads = 1) and (SPT = 8) and (Cylinders = 40) then B := $FE;
    MSt.Position := $15; MSt.WriteBuffer(B, 1);
    MSt.Position := 1 * 512; MSt.WriteBuffer(B, 1);
    MSt.Position := 10 * 512; MSt.WriteBuffer(B, 1);

    { FAT start }
    MSt.Position := 1 * 512 + 2; B := $FF; MSt.WriteBuffer(B, 1);
    MSt.Position := 1 * 512 + 4; B := $00; MSt.WriteBuffer(B, 1);
    MSt.Position := 1 * 512 + 5; B := $00; MSt.WriteBuffer(B, 1);
    MSt.Position := 10 * 512 + 2; B := $FF; MSt.WriteBuffer(B, 1);
    MSt.Position := 10 * 512 + 4; B := $00; MSt.WriteBuffer(B, 1);
    MSt.Position := 10 * 512 + 5; B := $00; MSt.WriteBuffer(B, 1);

    MSt.SaveToFile(ImageFile);
  finally
    MSt.Free;
  end;
end;

function GetCPIFileName: string;
const
  EGA: array[1..6] of Integer = (437, 850, 858, 852, 853, 857);
  EGA2: array[1..6] of Integer = (859, 775, 1116, 1117, 1118, 1119);
  EGA3: array[1..6] of Integer = (771, 772, 855, 872, 866, 808);
  EGA4: array[1..6] of Integer = (61282, 30010, 1125, 848, 1131, 849);
  EGA5: array[1..6] of Integer = (737, 851, 869, 858, 113, 852);
  EGA6: array[1..6] of Integer = (59829, 60853, 30008, 899, 60258, 58210);
  EGA7: array[1..6] of Integer = (30011, 30013, 30014, 30017, 30018, 30019);
  EGA8: array[1..6] of Integer = (770, 773, 774, 775, 777, 778);
  EGA9: array[1..6] of Integer = (858, 860, 861, 863, 865, 867);
  EGA10: array[1..6] of Integer = (667, 668, 790, 991, 852, 57781);
  EGA11: array[1..6] of Integer = (858, 30000, 30001, 30004, 30007, 30009);
  EGA12: array[1..6] of Integer = (858, 852, 58335, 30003, 30029, 30030);
  EGA13: array[1..6] of Integer = (852, 895, 58152, 59234, 62306, 30002);
  EGA14: array[1..6] of Integer = (30006, 30012, 30015, 30016, 30020, 30021);
  EGA15: array[1..6] of Integer = (30023, 30024, 30025, 30026, 30027, 30028);
  EGA16: array[1..3] of Integer = (858, 30005, 30022);
var
  VName: string;
  CP: Integer;

  function InList(AValues: array of Integer): Boolean;
  var
    k: Integer;
  begin
    Result := True;
    for k := Low(AValues) to High(AValues) do
      if CP = AValues[k] then Exit;
    Result := False;
  end;

begin
  Result := 'EGA';
  if not TryStrToInt(Trim(LangStr('GameSetup', 'Codepage.Default', '437')), CP) then Exit;
  if InList(EGA) then VName := '' else
  if InList(EGA2) then VName := '2' else
  if InList(EGA3) then VName := '3' else
  if InList(EGA4) then VName := '4' else
  if InList(EGA5) then VName := '5' else
  if InList(EGA6) then VName := '6' else
  if InList(EGA7) then VName := '7' else
  if InList(EGA8) then VName := '8' else
  if InList(EGA9) then VName := '9' else
  if InList(EGA10) then VName := '10' else
  if InList(EGA11) then VName := '11' else
  if InList(EGA12) then VName := '12' else
  if InList(EGA13) then VName := '13' else
  if InList(EGA14) then VName := '14' else
  if InList(EGA15) then VName := '15' else
  if InList(EGA16) then VName := '16'
  else
    VName := '';
  if VName = '' then Result := 'EGA' else Result := 'EGA' + VName;
end;

function GetKeyboardLayoutCode: string;
var
  S: string;
begin
  Result := LangStr('GameSetup', 'KeyboardLayout.Default', 'US (US)');
  if Pos('(', Result) > 0 then
  begin
    S := Copy(Result, Pos('(', Result) + 1, MaxInt);
    if Pos(')', S) > 0 then
    begin
      S := Trim(Copy(S, 1, Pos(')', S) - 1));
      if S <> '' then Result := S;
    end;
  end;
  if SameText(Result, 'NONE') then Result := 'us';
end;

function GetCodepageValue: string;
begin
  Result := LangStr('GameSetup', 'Codepage.Default', '437');
end;

function GetFreeDOSDir: string;
begin
  Result := '';
  if (PrgSetup = nil) then Exit;
  Result := Trim(PrgSetup.PathToFREEDOS);
  if Result = '' then Exit;
  Result := IncludeTrailingPathDelimiter(MakeAbsPath(Result, PrgSetup.BaseDir));
  if not DirectoryExists(Result) then Result := '';
end;

function GetDoszipDir: string;
begin
  Result := '';
  if PrgSetup = nil then Exit;
  Result := IncludeTrailingPathDelimiter(
    MakeAbsPath('.\VirtualHD\Doszip\', PrgSetup.BaseDir));
  if (not DirectoryExists(Result)) or (not FileExists(Result + 'dz.exe')) then
    Result := '';
end;

function FD11ToolsAvailable: Boolean;
var
  Dir: string;
begin
  Result := False;
  Dir := GetFreeDOSDir;
  if Dir = '' then Exit;
  Result := FileExists(Dir + 'jemmex.exe');
end;

function DosZipAvailable: Boolean;
begin
  Result := GetDoszipDir <> '';
end;

procedure AddSoundConfig(const St: TStringList; const Pre, Add: string;
  const Game: TGameProfile);
var
  G: TGameProfile;
  Owned: Boolean;
begin
  Owned := Game = nil;
  if Owned then
    G := TGameProfile.Create
  else
    G := Game;
  try
    if G.IniReadBool('mixer', 'nosound', False) then Exit;
    St.Add(Pre + 'SET BLASTER=A' +
      G.IniReadString('sblaster', 'sbbase', '220') +
      ' I' + IntToStr(G.IniReadInteger('sblaster', 'irq', 7)) +
      ' D' + IntToStr(G.IniReadInteger('sblaster', 'dma', 1)) +
      ' H' + IntToStr(G.IniReadInteger('sblaster', 'hdma', 5)) +
      ' P330 T6' + Add);
    if G.IniReadBool('gus', 'gus', False) then
      St.Add(Pre + 'SET ULTRASND=' +
        G.IniReadString('gus', 'gusbase', '240') + ',' +
        IntToStr(G.IniReadInteger('gus', 'dma1', 1)) + ',' +
        IntToStr(G.IniReadInteger('gus', 'dma1', 1)) + ',' +
        IntToStr(G.IniReadInteger('gus', 'irq1', 5)) + ',' +
        IntToStr(G.IniReadInteger('gus', 'irq1', 5)) + Add);
  finally
    if Owned then G.Free;
  end;
end;

function DiskImageCreatorRunDOSBoxCommandsOnFloppyImage(
  const ImageFileName: string; Autoexec, AdditionalFolders: TStringList): Boolean;
var
  FreeDOSDir, DoszipDir, Err: string;
  P: TGameProfile;
  i, Add: Integer;
begin
  Result := False;
  FreeDOSDir := GetFreeDOSDir;
  if FreeDOSDir = '' then Exit;
  DoszipDir := GetDoszipDir;
  P := BaseProfile(PrgSetup.BaseDir);
  try
    P.Mounts.Add(FreeDOSDir + ';DRIVE;C;False;;250');
    P.Mounts.Add(ImageFileName + ';FLOPPYIMAGE;A;;;');
    if DoszipDir <> '' then
      P.Mounts.Add(DoszipDir + ';DRIVE;D;False;;250');
    if DoszipDir <> '' then Add := 1 else Add := 0;
    if AdditionalFolders <> nil then
      for i := 0 to AdditionalFolders.Count - 1 do
        P.Mounts.Add(AdditionalFolders[i] + ';DRIVE;' +
          Chr(Ord('D') + i + Add) + ';False;;1000');
    if Autoexec <> nil then
      P.Autoexec := Autoexec.Text;
    P.Cycles := 'max';
    Result := RunTempDOSBox(P, 120000, Err);
  finally
    P.Free;
  end;
end;

function DiskImageCreatorRunDOSBoxCommandsOnHDImage(
  const ImageFileName: string; Autoexec, AdditionalFolders: TStringList): Boolean;
var
  FreeDOSDir, DoszipDir, Err: string;
  P: TGameProfile;
  i, Add: Integer;
begin
  Result := False;
  FreeDOSDir := GetFreeDOSDir;
  if FreeDOSDir = '' then Exit;
  DoszipDir := GetDoszipDir;
  P := BaseProfile(PrgSetup.BaseDir);
  try
    P.Mounts.Add(FreeDOSDir + ';DRIVE;C;False;;250');
    P.Mounts.Add(ImageFileName + ';IMAGE;D;;;' +
      GetGeometryFromFile(ImageFileName));
    if DoszipDir <> '' then
      P.Mounts.Add(DoszipDir + ';DRIVE;E;False;;250');
    if DoszipDir <> '' then Add := 1 else Add := 0;
    if AdditionalFolders <> nil then
      for i := 0 to AdditionalFolders.Count - 1 do
        P.Mounts.Add(AdditionalFolders[i] + ';DRIVE;' +
          Chr(Ord('E') + i + Add) + ';False;;1000');
    if Autoexec <> nil then
      P.Autoexec := 'C:' + LineEnding + Autoexec.Text;
    P.Cycles := 'max';
    Result := RunTempDOSBox(P, 120000, Err);
  finally
    P.Free;
  end;
end;

function DiskImageCreatorUpgradeFloppy(const Cylinders, Heads, SPT: Integer;
  const ImageFileName: string; const Upgrades: TDiskImageCreatorUpgrades;
  const CopyFolders, CopyFoldersDest: TStringList;
  const AutoexecAdd: TStringList; const Game: TGameProfile): Boolean;
var
  St: TStringList;
  lh, CtMouseParameters: string;
  i: Integer;
  C: Char;
begin
  Result := False;
  if dicuMakeBootable in Upgrades then
  begin
    try
      WriteFloppyBootSector(Cylinders, Heads, SPT, ImageFileName);
    except
      Exit;
    end;
  end;
  St := TStringList.Create;
  try
    if (dicuCopyFolder in Upgrades) and (CopyFolders <> nil) then
      for i := 0 to CopyFolders.Count - 1 do
      begin
        C := Chr(Ord('D') + i);
        if (CopyFoldersDest <> nil) and (CopyFoldersDest.Count > i) then
        begin
          St.Add('mkdir A:\' + CopyFoldersDest[i]);
          St.Add('C:\4DOS.COM /C COPY ' + C + ':\*.* A:\' +
            CopyFoldersDest[i] + '\ /S');
        end
        else
          St.Add('C:\4DOS.COM /C COPY ' + C + ':\*.* A:\ /S');
      end;
    if dicuMakeBootable in Upgrades then
    begin
      St.Add('copy C:\kernel.sys A:\');
      St.Add('copy C:\command.com A:\');
      St.Add('echo LASTDRIVE=Z > A:\config.sys');
      AddSoundConfig(St, 'echo ', ' >> A:\config.sys', Game);
      St.Add('echo BUFFERS=20 >> A:\config.sys');
      St.Add('echo FILES=40 >> A:\config.sys');
      St.Add('echo country=' +
        LangStr('GameSetup', 'Country.Default', '001') + ' >> A:\config.sys');
      St.Add('echo set COMSPEC=C:\COMMAND.COM > A:\autoexec.bat');
      St.Add('echo set temp=A:\ >> A:\autoexec.bat');
      St.Add('echo set tmp=A:\ >> A:\autoexec.bat');
      St.Add('echo set dircmd=/ogn >> A:\autoexec.bat');
      if dicuMemoryManager in Upgrades then
      begin
        if dicuUseFD11Tools in Upgrades then
          St.Add('copy C:\jemmex.exe A:\')
        else
        begin
          St.Add('copy C:\himem.exe A:\');
          St.Add('copy C:\emm386.exe A:\');
        end;
        St.Add('copy C:\mem.exe A:\');
        St.Add('echo dos=high,umb >> A:\config.sys');
        St.Add('echo DOSDATA=UMB >> A:\config.sys');
        if dicuUseFD11Tools in Upgrades then
          St.Add('echo devicehigh=jemmex.exe I=c800-dfff >> A:\config.sys')
        else
        begin
          St.Add('echo device=himem.exe >> A:\config.sys');
          St.Add('echo devicehigh=emm386.exe >> A:\config.sys');
        end;
        St.Add('echo SHELLHIGH=A:\COMMAND.COM /E:256 /P >> A:\config.sys');
        lh := 'lh ';
      end
      else
      begin
        lh := '';
        St.Add('echo. > A:\config.sys');
      end;
      if dicuKeyboardDriver in Upgrades then
      begin
        St.Add('copy C:\display.exe A:\');
        St.Add('copy C:\mode.com A:\');
        St.Add('copy C:\CPI\' + GetCPIFileName + '.CPX A:\');
        St.Add('echo ' + lh + 'display CON=(EGA,' + GetCodepageValue +
          ',1) >> A:\Autoexec.bat');
        St.Add('echo mode CON CP PREP=((' + GetCodepageValue + ') ' +
          GetCPIFileName + '.CPX) >> A:\Autoexec.bat');
        St.Add('echo ' + lh + 'mode CON CP SEL=' + GetCodepageValue +
          ' >> A:\Autoexec.bat');
        St.Add('echo ' + lh + 'keyb ' + GetKeyboardLayoutCode + ',' +
          GetCodepageValue + ' >> A:\Autoexec.bat');
        St.Add('copy C:\keyb.exe A:\');
        St.Add('copy C:\keyboard.sys A:\');
        St.Add('copy C:\keybrd2.sys A:\');
        St.Add('copy C:\keybrd3.sys A:\');
      end;
      if dicuMouseDriver in Upgrades then
      begin
        CtMouseParameters := '';
        if dicuSwapMouseButtons in Upgrades then
          CtMouseParameters := CtMouseParameters + ' /L';
        if dicuForce2ButtonMouseMode in Upgrades then
          CtMouseParameters := CtMouseParameters + ' /Y';
        St.Add('echo ' + lh + 'ctmouse.exe' + CtMouseParameters +
          ' >> A:\Autoexec.bat');
        St.Add('copy C:\ctmouse.exe A:\');
      end;
    end;
    if dicuDiskTools in Upgrades then
    begin
      St.Add('copy C:\chkdsk.exe A:\');
      St.Add('copy C:\fdisk.exe A:\');
      St.Add('copy C:\format.exe A:\');
      St.Add('copy C:\sys.com A:\');
      St.Add('copy C:\bootlace.com A:\');
      St.Add('copy C:\grldr A:\');
      St.Add('copy C:\bootfix.com A:\');
    end;
    if (dicuAutoexecAddLines in Upgrades) and (AutoexecAdd <> nil) then
      for i := 0 to AutoexecAdd.Count - 1 do
        St.Add('echo ' + AutoexecAdd[i] + ' >> A:\Autoexec.bat');
    if dicuEditor in Upgrades then
      St.Add('copy C:\edit.* A:\');
    if dicuDoszip in Upgrades then
    begin
      St.Add('copy D:\dz.exe A:\');
      St.Add('copy D:\dz.dll A:\');
      St.Add('copy D:\doszip.txt A:\');
    end;
    St.Add('exit');
    Result := DiskImageCreatorRunDOSBoxCommandsOnFloppyImage(
      ImageFileName, St, CopyFolders);
  finally
    St.Free;
  end;
end;

{ Minimal MBR that loads the VBR of the active partition via CHS read
  (BIOS int 13h AH=02h) and jumps to 0000:7C00. It does not depend on GRLDR/bootlace
  (in the FreeDOS folder on Linux bootlace.com can be an ELF, not a DOS COM) and
  avoids the DOSBox Staging restart loop on fdisk /reboot. }
const
  HDMBRCode: array[0..90] of Byte = (
    $FA, $31, $C0, $8E, $D8, $8E, $C0, $8E, $D0, $BC, $00, $7B, $FB, $A0, $BF, $7D,
    $A2, $00, $05, $A0, $C0, $7D, $A2, $01, $05, $A0, $C1, $7D, $A2, $02, $05, $BE,
    $00, $7C, $BF, $00, $06, $B9, $00, $01, $FC, $F3, $A5, $EA, $30, $06, $00, $00,
    $8A, $36, $00, $05, $8A, $0E, $01, $05, $8A, $2E, $02, $05, $B2, $80, $BB, $00,
    $7C, $B8, $01, $02, $CD, $13, $72, $0F, $81, $3E, $FE, $7D, $55, $AA, $75, $07,
    $B2, $80, $EA, $00, $7C, $00, $00, $FA, $F4, $EB, $FC
  );

function InstallHDMBR(const AImageFile: string): Boolean;
var
  F: TFileStream;
  B: Byte;
begin
  Result := False;
  try
    F := TFileStream.Create(AImageFile, fmOpenReadWrite);
    try
      if F.Size < 512 then Exit;
      F.Position := 0;
      F.WriteBuffer(HDMBRCode[0], Length(HDMBRCode));
      { active partition 0 (standard MBR/BIOS tools) }
      B := $80;
      F.Position := 446;
      F.WriteBuffer(B, 1);
      Result := True;
    finally
      F.Free;
    end;
  except
    Result := False;
  end;
end;

function DiskImageCreatorUpgradeHD(const ImageFileName: string;
  const Upgrades: TDiskImageCreatorUpgrades;
  const CopyFolders, CopyFoldersDest: TStringList;
  const AutoexecAdd: TStringList; const Game: TGameProfile): Boolean;
var
  St, St2: TStringList;
  lh, CtMouseParameters: string;
  i, j, Add: Integer;
  C: Char;
begin
  Result := False;
  St := TStringList.Create;
  try
    if dicuMakeBootable in Upgrades then
    begin
      { FreeDOS VBR + system files onto the partition. We no longer use Staging's restart
        on reboot (fdisk /reboot): sys.com in the DOSBox
        shell writes the boot sector, and we write the MBR directly below. }
      St.Add('C:\sys.com D:');
      St.Add('copy C:\kernel.sys D:\');
      St.Add('copy C:\command.com D:\');
      St.Add('echo LASTDRIVE=Z > D:\config.sys');
      AddSoundConfig(St, 'echo ', ' >> D:\config.sys', Game);
      St.Add('echo BUFFERS=20 >> D:\config.sys');
      St.Add('echo FILES=40 >> D:\config.sys');
      St.Add('echo country=' +
        LangStr('GameSetup', 'Country.Default', '001') + ' >> D:\config.sys');
      St.Add('echo set COMSPEC=C:\COMMAND.COM > D:\autoexec.bat');
      St.Add('echo set temp=C:\ >> D:\autoexec.bat');
      St.Add('echo set tmp=C:\ >> D:\autoexec.bat');
      St.Add('echo set dircmd=/ogn >> D:\autoexec.bat');
      if dicuMemoryManager in Upgrades then
      begin
        if dicuUseFD11Tools in Upgrades then
          St.Add('copy C:\jemmex.exe D:\')
        else
        begin
          St.Add('copy C:\himem.exe D:\');
          St.Add('copy C:\emm386.exe D:\');
        end;
        St.Add('copy C:\mem.exe D:\');
        St.Add('echo dos=high,umb >> D:\config.sys');
        St.Add('echo DOSDATA=UMB >> D:\config.sys');
        if dicuUseFD11Tools in Upgrades then
          St.Add('echo devicehigh=jemmex.exe I=c800-dfff >> D:\config.sys')
        else
        begin
          St.Add('echo device=himem.exe >> D:\config.sys');
          St.Add('echo devicehigh=emm386.exe >> D:\config.sys');
        end;
        St.Add('echo SHELLHIGH=C:\COMMAND.COM /E:256 /P >> D:\config.sys');
        lh := 'lh ';
      end
      else
        lh := '';
      if dicuKeyboardDriver in Upgrades then
      begin
        St.Add('copy C:\display.exe D:\');
        St.Add('copy C:\mode.com D:\');
        St.Add('copy C:\CPI\' + GetCPIFileName + '.CPX D:\');
        St.Add('echo ' + lh + 'display CON=(EGA,' + GetCodepageValue +
          ',1) >> D:\Autoexec.bat');
        St.Add('echo mode CON CP PREP=((' + GetCodepageValue + ') ' +
          GetCPIFileName + '.CPX) >> D:\Autoexec.bat');
        St.Add('echo ' + lh + 'mode CON CP SEL=' + GetCodepageValue +
          ' >> D:\Autoexec.bat');
        St.Add('echo ' + lh + 'keyb ' + GetKeyboardLayoutCode + ',' +
          GetCodepageValue + ' >> D:\Autoexec.bat');
        St.Add('copy C:\keyb.exe D:\');
        St.Add('copy C:\keyboard.sys D:\');
        St.Add('copy C:\keybrd2.sys D:\');
        St.Add('copy C:\keybrd3.sys D:\');
      end;
      if dicuMouseDriver in Upgrades then
      begin
        CtMouseParameters := '';
        if dicuSwapMouseButtons in Upgrades then
          CtMouseParameters := CtMouseParameters + ' /L';
        if dicuForce2ButtonMouseMode in Upgrades then
          CtMouseParameters := CtMouseParameters + ' /Y';
        St.Add('echo ' + lh + 'ctmouse.exe' + CtMouseParameters +
          ' >> D:\Autoexec.bat');
        St.Add('copy C:\ctmouse.exe D:\');
      end;
    end;
    if (dicuAutoexecAddLines in Upgrades) and (AutoexecAdd <> nil) then
      for i := 0 to AutoexecAdd.Count - 1 do
        St.Add('echo ' + AutoexecAdd[i] + ' >> D:\Autoexec.bat');
    if dicuDiskTools in Upgrades then
    begin
      St.Add('copy C:\chkdsk.exe D:\');
      St.Add('copy C:\fdisk.exe D:\');
      St.Add('copy C:\format.exe D:\');
      St.Add('copy C:\sys.com D:\');
      St.Add('copy C:\bootlace.com D:\');
      St.Add('copy C:\grldr D:\');
      St.Add('copy C:\bootfix.com D:\');
    end;
    if dicuEditor in Upgrades then
      St.Add('copy C:\edit.* D:\');
    if dicuDoszip in Upgrades then
    begin
      St.Add('copy E:\dz.exe D:\');
      St.Add('copy E:\dz.dll D:\');
      St.Add('copy E:\doszip.txt D:\');
    end;
    St2 := TStringList.Create;
    try
      if GetDoszipDir <> '' then Add := 1 else Add := 0;
      if (dicuCopyFolder in Upgrades) and (CopyFolders <> nil) and
         (CopyFoldersDest <> nil) then
      begin
        for i := 0 to Min(7, CopyFolders.Count - 1) do
        begin
          C := Chr(Ord('E') + i + Add);
          St2.Add(CopyFolders[i]);
          if CopyFoldersDest.Count > i then
          begin
            St.Add('mkdir D:\' + CopyFoldersDest[i]);
            St.Add('C:\4DOS.COM /C COPY ' + C + ':\*.* D:\' +
              CopyFoldersDest[i] + '\ /S');
          end
          else
            St.Add('C:\4DOS.COM /C COPY ' + C + ':\*.* D:\ /S');
        end;
      end;
      if St.Count > 0 then
      begin
        St.Add('exit');
        if not DiskImageCreatorRunDOSBoxCommandsOnHDImage(
          ImageFileName, St, St2) then Exit;
      end;
      if (CopyFolders <> nil) and (CopyFoldersDest <> nil) then
      begin
        j := 8;
        while CopyFolders.Count > j do
        begin
          St.Clear;
          St2.Clear;
          for i := j to Min(7 + j, CopyFolders.Count - 1) do
          begin
            C := Chr(Ord('E') + i - j + Add);
            St2.Add(CopyFolders[i]);
            if CopyFoldersDest.Count > i then
            begin
              St.Add('mkdir D:\' + CopyFoldersDest[i]);
              St.Add('C:\4DOS.COM /C COPY ' + C + ':\*.* D:\' +
                CopyFoldersDest[i] + '\ /S');
            end
            else
              St.Add('C:\4DOS.COM /C COPY ' + C + ':\*.* D:\ /S');
          end;
          St.Add('exit');
          if not DiskImageCreatorRunDOSBoxCommandsOnHDImage(
            ImageFileName, St, St2) then Exit;
          Inc(j, 8);
        end;
      end;
    finally
      St2.Free;
    end;
  finally
    St.Free;
  end;
  if dicuMakeBootable in Upgrades then
    if not InstallHDMBR(ImageFileName) then Exit;
  Result := True;
end;

function DiskImageCreatorUpgrade(const ImageFileName: string;
  IsHDImage: Boolean; Upgrades: TDiskImageCreatorUpgrades;
  CopyFolders: TStringList; CopyFoldersDest: TStringList;
  AutoexecAdd: TStringList; Game: TGameProfile;
  FloppyCylinders: Integer; FloppyHeads: Integer;
  FloppySPT: Integer): Boolean;
begin
  if IsHDImage then
    Result := DiskImageCreatorUpgradeHD(ImageFileName, Upgrades,
      CopyFolders, CopyFoldersDest, AutoexecAdd, Game)
  else
    Result := DiskImageCreatorUpgradeFloppy(FloppyCylinders, FloppyHeads,
      FloppySPT, ImageFileName, Upgrades, CopyFolders, CopyFoldersDest,
      AutoexecAdd, Game);
end;

function CalcSektorByteSize(const Dir: string; const Files: array of string;
  ClusterSize: Integer): Integer;
var
  i: Integer;
  Rec: TSearchRec;
  J: Integer;
begin
  Result := 0;
  for i := Low(Files) to High(Files) do
  begin
    J := FindFirst(IncludeTrailingPathDelimiter(Dir) + Files[i],
      faAnyFile, Rec);
    try
      if J = 0 then
      begin
        Inc(Result, (Rec.Size div ClusterSize) * ClusterSize);
        if Rec.Size mod ClusterSize <> 0 then Inc(Result, ClusterSize);
      end;
    finally
      FindClose(Rec);
    end;
  end;
end;

function FolderSizeClustered(const Folder: string;
  ClusterSize: Integer): Integer;
var
  Rec: TSearchRec;
  I: Integer;
begin
  Result := 0;
  I := FindFirst(IncludeTrailingPathDelimiter(Folder) + '*.*',
    faAnyFile, Rec);
  try
    while I = 0 do
    begin
      if (Rec.Attr and faDirectory) <> 0 then
      begin
        if (Rec.Name <> '') and (Rec.Name <> '.') and (Rec.Name <> '..') then
          Inc(Result, FolderSizeClustered(
            IncludeTrailingPathDelimiter(Folder) + Rec.Name, ClusterSize));
      end
      else
      begin
        Inc(Result, (Rec.Size div ClusterSize) * ClusterSize);
        if Rec.Size mod ClusterSize <> 0 then Inc(Result, ClusterSize);
      end;
      I := FindNext(Rec);
    end;
  finally
    FindClose(Rec);
  end;
end;

function GetClusterSizeForSize(Size: Integer): Integer;
begin
  case Size div 1024 div 1024 of
    1..32: Result := 1;
    33..64: Result := 2;
    65..128: Result := 4;
    129..256: Result := 8;
    257..512: Result := 16;
  else
    Result := 32;
  end;
  Result := Result * 512;
end;

function DiskImageCreatorUpgradeSizeInt(IsHDImage: Boolean;
  Upgrades: TDiskImageCreatorUpgrades; CopyFolders: TStringList;
  ClusterSize: Integer): Integer;
var
  FreeDOS, Doszip: string;
  i: Integer;
begin
  Result := 0;
  FreeDOS := '';
  if PrgSetup <> nil then
    FreeDOS := Trim(PrgSetup.PathToFREEDOS);
  if FreeDOS <> '' then
    FreeDOS := IncludeTrailingPathDelimiter(
      MakeAbsPath(FreeDOS, PrgSetup.BaseDir));
  if (FreeDOS <> '') and DirectoryExists(FreeDOS) then
  begin
    if dicuMakeBootable in Upgrades then
    begin
      Inc(Result, CalcSektorByteSize(FreeDOS,
        ['kernel.sys', 'command.com'], ClusterSize));
      if IsHDImage then
        Inc(Result, CalcSektorByteSize(FreeDOS, ['grldr'], ClusterSize) +
          ClusterSize);
      Inc(Result, ClusterSize);
      if dicuUseFD11Tools in Upgrades then
      begin
        if dicuMemoryManager in Upgrades then
          Inc(Result, CalcSektorByteSize(FreeDOS,
            ['jemmex.exe', 'mem.exe'], ClusterSize));
      end
      else if dicuMemoryManager in Upgrades then
        Inc(Result, CalcSektorByteSize(FreeDOS,
          ['himem.exe', 'emm386.exe', 'mem.exe'], ClusterSize));
      if dicuKeyboardDriver in Upgrades then
        Inc(Result, CalcSektorByteSize(FreeDOS,
          ['keyb.exe', 'keyboard.sys', 'keybrd2.sys', 'keybrd3.sys',
           'mode.com', 'display.exe',
           'CPI/' + GetCPIFileName + '.CPX'], ClusterSize));
      if dicuMouseDriver in Upgrades then
        Inc(Result, CalcSektorByteSize(FreeDOS,
          ['ctmouse.exe'], ClusterSize));
      if (dicuKeyboardDriver in Upgrades) or (dicuMouseDriver in Upgrades) then
        Inc(Result, ClusterSize);
    end;
    if dicuDiskTools in Upgrades then
    begin
      Inc(Result, CalcSektorByteSize(FreeDOS,
        ['chkdsk.exe', 'fdisk.exe', 'format.exe', 'sys.com',
         'bootlace.com', 'bootfix.com'], ClusterSize));
      if (not IsHDImage) or (not (dicuMakeBootable in Upgrades)) then
        Inc(Result, CalcSektorByteSize(FreeDOS, ['grldr'], ClusterSize));
    end;
    if dicuEditor in Upgrades then
      Inc(Result, CalcSektorByteSize(FreeDOS,
        ['edit.exe', 'edit.hlp', 'edit.cfg'], ClusterSize));
  end;

  Doszip := '';
  if PrgSetup <> nil then
    Doszip := Trim('.\VirtualHD\Doszip\');
  if Doszip <> '' then
    Doszip := IncludeTrailingPathDelimiter(
      MakeAbsPath(Doszip, PrgSetup.BaseDir));
  if (Doszip <> '') and DirectoryExists(Doszip) then
  begin
    if dicuDoszip in Upgrades then
      Inc(Result, CalcSektorByteSize(Doszip,
        ['doszip.txt', 'dz.dll', 'dz.exe'], ClusterSize));
  end;

  if (dicuCopyFolder in Upgrades) and (CopyFolders <> nil) then
    for i := 0 to CopyFolders.Count - 1 do
      Inc(Result, FolderSizeClustered(
        MakeAbsPath(CopyFolders[i], PrgSetup.BaseDir), ClusterSize));
end;

function DiskImageCreatorUpgradeSize(IsHDImage: Boolean;
  Upgrades: TDiskImageCreatorUpgrades; CopyFolders: TStringList;
  AddMB: Integer): Integer;
var
  ClusterSize: Integer;
begin
  ClusterSize := 512;
  Result := DiskImageCreatorUpgradeSizeInt(IsHDImage, Upgrades,
    CopyFolders, ClusterSize) + AddMB * 1024 * 1024;
  if not IsHDImage then Exit;
  while ClusterSize < GetClusterSizeForSize(Result) do
  begin
    ClusterSize := GetClusterSizeForSize(Result);
    Result := DiskImageCreatorUpgradeSizeInt(IsHDImage, Upgrades,
      CopyFolders, ClusterSize) + AddMB * 1024 * 1024;
  end;
end;


function MakeProfileCaptureDir(const AName, AProfileBaseDir: string): string;
var
  CaptureBase, CS: string;
  i: Integer;
begin
  CaptureBase := '';
  if PrgSetup <> nil then
    CaptureBase := MakeAbsPath(PrgSetup.CaptureDefaultPath, PrgSetup.BaseDir);
  if CaptureBase = '' then
    CaptureBase := IncludeTrailingPathDelimiter(AProfileBaseDir) +
      'Capture' + PathDelim;
  CS := IncludeTrailingPathDelimiter(CaptureBase) +
    MakeFileSysOKFolderName(AName) + PathDelim;
  i := 0;
  while ((PrgSetup = nil) or (not PrgSetup.IgnoreDirectoryCollisions)) and
        DirectoryExists(MakeAbsPath(CS, AProfileBaseDir)) do
  begin
    Inc(i);
    CS := IncludeTrailingPathDelimiter(CaptureBase) +
      MakeFileSysOKFolderName(AName) + IntToStr(i) + PathDelim;
  end;
  Result := MakeRelPath(CS, AProfileBaseDir);
end;

function CreateProfileForImage(const AImageFile, AName,
  AProfileBaseDir: string; AIsHD: Boolean): TGameProfile;
begin
  Result := TGameProfile.Create;
  Result.Name := AName;
  Result.BaseDir := AProfileBaseDir;
  if not AIsHD then
    Result.AutoexecBootImage := MakeRelPath(AImageFile, AProfileBaseDir)
  else
  begin
    Result.Mounts.Add(MakeRelPath(AImageFile, AProfileBaseDir) +
      ';IMAGE;2;;;' + GetGeometryFromFile(AImageFile));
    Result.AutoexecBootImage := '2';
  end;
  Result.CaptureDir := MakeProfileCaptureDir(AName, AProfileBaseDir);
end;

end.
