unit CreateImageToolsUnit;

{ Disk image kreiranje - pandan oracle CreateImageToolsUnit.pas
  (samo DiskImageCreator dio; bootable/FreeDOS upgrade putanja
  nije portovana - treba FreeDOS fajlove i DOSBox temp mount
  komande, vidi TODO):
  - Plain: rijedak (sparse) fajl tacne velicine
  - FAT: mkfs.vfat/mkdosfs ako je dostupan u PATH-u (prvo se
    napravi plain fajl tacne velicine, pa se formatira);
    inace fallback na plain kao oracle kad mkdosfs fali.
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

implementation

uses
  Process;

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

end.
