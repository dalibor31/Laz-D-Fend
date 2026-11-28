unit CreateImageToolsUnit;

{ Disk image kreiranje - pandan oracle CreateImageToolsUnit.pas
  (samo DiskImageCreator dio; bootable/FreeDOS upgrade putanja
  nije portovana - treba FreeDOS fajlove i DOSBox temp mount
  komande, vidi TODO):
  - Plain: rijedak (sparse) fajl tacne velicine
  - FAT formatiranje: nas BPB/FAT16/12 formatter
    (DiskImageCreatorFATFloppy/FATHD, HD = MBR particija od
    sektora 63) + vlastiti FAT upis/citanje (TFatFS,
    FatWriteFiles/FatExtractFiles) za ImageFromFolder i
    ekstrakciju tipova 0/1 - deterministicki, bez DOSBox-a.
    (DOSBox COPY putanja je ostala samo za ISO/CD ekstrakciju,
    tip 2, preko ParseDosDirList.)
  NTFS kompresija (oracle CompressImage) je Windows-only i
  ovdje se ignorise. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

function DiskImageCreatorFATAvailable: Boolean;
function DiskImageCreatorPlainSecCount(ASecCount: Integer;
  const AFileName: string): Boolean;
function DiskImageCreatorFloppy(Cylinders, Heads, SPT: Integer;
  const AFileName: string; AFAT: Boolean): Boolean;
function DiskImageCreatorHD(ASizeMB: Integer;
  const AFileName: string; AFAT: Boolean): Boolean;
{ Oracle GetGemoetryFromMB prikaz: '512,63,16,<MB*2>' }
function HDGeometryText(ASizeMB: Integer): string;
function HDSectorCount(ASizeMB: Integer): Integer;
{ FAT formatiranje (BPB + FAT tabele); vraca False kad
  mkfs.vfat nije dostupan i AFATFallbackPlain nije tacno }
function DiskImageCreatorFATFloppy(Cylinders, Heads, SPT: Integer;
  const AFileName: string): Boolean;
function DiskImageCreatorFATHD(ASizeMB: Integer;
  const AFileName: string): Boolean;
function FatWriteFiles(const AImageFile, AFolder: string): Boolean;
function FatExtractFiles(const AImageFile, ADestDir: string): Boolean;
{ Parsira DOSBox `dir /s` izlaz: ADirs (rel. putanje sa '\'),
  AFiles (rel. putanje fajlova). }
procedure ParseDosDirList(ALines, ADirs, AFiles: TStringList);
{ Kopira stablo foldera u FAT sliku preko DOSBox-a (bez FreeDOS-a:
  DOSBox COPY/MD komande po folderima). }
function ImageFromFolder(const AFold, AImageFile: string;
  AIsHD: Boolean; AFreeMB: Integer; out AError: string): Boolean;
{ Vadi sadrzaj slike u folder (tip: 0 floppy, 1 hd, 2 iso/cd). }
function ExtractImageToFolder(const AImageFile, ADestDir: string;
  AImageType: Integer; out AError: string): Boolean;

implementation

uses
  Process, GameProfileUnit, DosBoxUnit;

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
  if AFAT and DiskImageCreatorFATAvailable then
  begin
    if (SPT = 36) and (Heads = 2) and (Cylinders = 80) then
      Spc := 2
    else
      Spc := 1;
    Result := RunMkfsVfat(AFileName, 12, Spc);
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
  if AFAT and DiskImageCreatorFATAvailable then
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
    Result := RunMkfsVfat(AFileName, 16, Spc);
  end;
end;


{ --- FAT formatter (deterministicki, bez eksternih alata) --- }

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

{ Racuna velicinu FAT tabele (sektori) za zadate parametre }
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
  if Clusters < 10 then Exit;

  { plain fajl tacne velicine }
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
  { HD: MBR particija od sektora 63 (DOSBox imgmount ne prima
    superfloppy HD slike pouzdano) }
  Result := FormatFATImage(AFileName, HDSectorCount(ASizeMB), Spc,
    512, 16, $F8, 16, 63, 63);
end;


{ --- DOSBox copy putanje (FromFolder / Extract) --- }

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
        { 'A:\SUB\DIR' -> 'SUB\DIR'; korijen -> '' }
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
      { stroga pravila: dir -> token2='<DIR>'; fajl -> token2 je
        ekstenzija (<=3 znaka) ili velicina (broj), token3 velicina
        (broj), token4 datum sa '/' - odbacuje Volume/summary linije }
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
  { DOSBox moze jos drzati sliku otvorenu poslije naseg polling-a
    (npr. hideconsole shell grana); cekaj dok je ne pusti }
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
    AError := 'DOSBox did not finish in time.';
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

{ --- FAT upis/citanje (deterministicki, bez DOSBox-a) --- }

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
    { MBR? particija tipa FAT (01/04/06/0B/0E) na offsetu iz unosa 0 }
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

{ Nalazi offset slobodnog slota (0x00) u direktorijumu; za root
  podrucje je linearno, za subdir se prati lanac klastera. }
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
        { Rec.Time je DOS-datum/vrijeme (FileDateToDateTime oblik) }
        Times.AddObject(Rec.Name, TObject(PtrInt(Rec.Time)));
      until FindNext(Rec) <> 0;
    finally
      SysUtils.FindClose(Rec);
    end;
    Entries.Sort;
    { Times ostaje nesortiran; vrijeme se trazi po imenu (IndexOf) }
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
        { '.' i '..' unosi }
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
          { DateW/TimeW su izracunati iz Rec.Time iznad }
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
      AError := Format('Could not create the image file "%s".', [AImageFile]);
      Exit;
    end;
  end
  else
  begin
    if Total > 1400000 then
    begin
      AError := Format(
        'The selected folder is too large for a floppy image (%d KB needed, 1425 KB available).',
        [Integer(Total div 1024)]);
      Exit;
    end;
    if not DiskImageCreatorFATFloppy(80, 2, 18, AImageFile) then
    begin
      AError := Format('Could not create the image file "%s".', [AImageFile]);
      Exit;
    end;
  end;
  Result := FatWriteFiles(AImageFile, AFold);
  if not Result then
    AError := 'Could not write the folder contents into the image.';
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
      AError := 'Could not extract the image contents.';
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

  { Faza 1: listaj sadrzaj slike u LIST.TXT na destinaciji }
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
    AError := 'Could not list the image contents.';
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

  { Faza 2: md + copy po fajlu u jednoj rundi, pa verifikacija
    i retry nedostajucih (vidi ImageFromFolder) }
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
      AError := 'Some files could not be extracted: ' + Files[i];
      Result := False;
      Exit;
    end;
  Dirs.Free;
  Files.Free;
end;

end.
