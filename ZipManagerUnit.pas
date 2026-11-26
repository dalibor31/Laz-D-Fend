unit ZipManagerUnit;

{ ZIP paketi (G6) - pandan oracle ZipManagerUnit/ZipPackageUnit
  nad FPC paszlib (zipper/unzip) jedinicama: isti rezultat na
  Linuxu i Windowsu, bez vanjskih zip programa. Paket je .zip sa
  .prof u korijenu i BaseDir-relativnim putanjama fajlova igre
  (npr. VirtualHD/<igra>/...), kao oracle DFR paketi.
  ZIP programs podesavanja (Packer sekcije) ostaju za buduce
  .7z pakete; G6 paketi su iskljucivo .zip. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

{ Pravi zip od liste punih putanja; arc imena su relativne u
  odnosu na ABaseDir ('/' separatori). Fajlovi van baze idu pod
  svojim imenom. }
function ZipCreate(const AZipPath: string; AFiles: TStringList;
  const ABaseDir: string): Boolean;
{ Raspakuje ceo zip u ADestDir (arc putanje ocuvane) }
function ZipExtractAll(const AZipPath, ADestDir: string): Boolean;
{ Lista arc imena u zipu (redoslijed kao u arhivi) }
function ZipListEntries(const AZipPath: string;
  ANames: TStringList): Boolean;
{ Ekstrahuje jednu stavku u tacan fajl }
function ZipExtractEntryToFile(const AZipPath, AEntry,
  ADestFile: string): Boolean;
{ Relativna arc putanja fajla u odnosu na bazu ('/' separatori) }
function ZipArcNameFor(const AFile, ABaseDir: string): string;

implementation

uses
  zipper, zstream, PrgSetupUnit;

function NormSlashes(const S: string): string;
begin
  Result := StringReplace(S, '\', '/', [rfReplaceAll]);
end;

function ZipArcNameFor(const AFile, ABaseDir: string): string;
var
  F, B: string;
begin
  F := NormSlashes(AFile);
  B := NormSlashes(ABaseDir);
  if B <> '' then
  begin
    if B[Length(B)] <> '/' then B := B + '/';
    if SameText(Copy(F, 1, Length(B)), B) then
    begin
      Result := Copy(F, Length(B) + 1, MaxInt);
      Exit;
    end;
  end;
  Result := ExtractFileName(F);
end;

function ZipCreate(const AZipPath: string; AFiles: TStringList;
  const ABaseDir: string): Boolean;
var
  Z: TZipper;
  E: TZipFileEntry;
  i: Integer;
begin
  Result := False;
  if (AZipPath = '') or (AFiles = nil) then Exit;
  ForceDirectories(ExtractFilePath(AZipPath));
  Z := TZipper.Create;
  try
    Z.FileName := AZipPath;
    for i := 0 to AFiles.Count - 1 do
    begin
      E := TZipFileEntry(Z.Entries.Add);
      E.ArchiveFileName := ZipArcNameFor(AFiles[i], ABaseDir);
      E.DiskFileName := AFiles[i];
      if PrgSetup <> nil then
        case PrgSetup.CompressionLevel of
          0: E.CompressionLevel := clNone;
          1: E.CompressionLevel := clFastest;
          4: E.CompressionLevel := clMax;
        else
          E.CompressionLevel := clDefault;
        end;
    end;
    try
      Z.ZipAllFiles;
      Result := FileExists(AZipPath);
    except
      Result := False;
    end;
  finally
    Z.Free;
  end;
end;

function CheckArcSafe(const AArcName: string): Boolean;
var
  S: string;
begin
  { Odbij apsolutne putanje i '..' komponente (zip-slip zastita) }
  Result := False;
  S := NormSlashes(AArcName);
  if (S = '') or (S[1] = '/') then Exit;
  if (Length(S) > 1) and (S[2] = ':') then Exit;
  if Pos('/../', '/' + S + '/') > 0 then Exit;
  Result := True;
end;

function ZipExtractAll(const AZipPath, ADestDir: string): Boolean;
var
  U: TUnZipper;
  i: Integer;
begin
  Result := False;
  if (AZipPath = '') or (ADestDir = '') then Exit;
  ForceDirectories(ADestDir);
  U := TUnZipper.Create;
  try
    U.FileName := AZipPath;
    U.OutputPath := IncludeTrailingPathDelimiter(ADestDir);
    try
      U.Examine;
    except
      Exit;
    end;
    for i := 0 to U.Entries.Count - 1 do
      if not CheckArcSafe(U.Entries[i].ArchiveFileName) then
        Exit;
    try
      U.UnZipAllFiles;
      Result := True;
    except
      Result := False;
    end;
  finally
    U.Free;
  end;
end;

function ZipListEntries(const AZipPath: string;
  ANames: TStringList): Boolean;
var
  U: TUnZipper;
  i: Integer;
begin
  Result := False;
  if (AZipPath = '') or (ANames = nil) then Exit;
  ANames.Clear;
  U := TUnZipper.Create;
  try
    U.FileName := AZipPath;
    try
      U.Examine;
    except
      Exit;
    end;
    for i := 0 to U.Entries.Count - 1 do
      ANames.Add(U.Entries[i].ArchiveFileName);
    Result := True;
  finally
    U.Free;
  end;
end;

function ZipExtractEntryToFile(const AZipPath, AEntry,
  ADestFile: string): Boolean;
var
  TmpDir: string;
  U: TUnZipper;
  Src: string;
  MS: TMemoryStream;
begin
  Result := False;
  if (AZipPath = '') or (AEntry = '') or (ADestFile = '') then Exit;
  if not CheckArcSafe(AEntry) then Exit;
  TmpDir := GetTempDir + 'lazdfend-zip-' + IntToStr(GetTickCount64) + PathDelim;
  ForceDirectories(TmpDir);
  U := TUnZipper.Create;
  try
    U.FileName := AZipPath;
    U.OutputPath := TmpDir;
    try
      U.UnZipFile(AEntry);
    except
      Exit;
    end;
  finally
    U.Free;
  end;
  Src := TmpDir + NormSlashes(AEntry);
  { NormSlashes na Linuxu nisu separatori; putanja na disku koristi
    PathDelim - zamjena je vec uradjena pri raspakivanju }
  Src := StringReplace(Src, '/', PathDelim, [rfReplaceAll]);
  if not FileExists(Src) then Exit;
  ForceDirectories(ExtractFilePath(ADestFile));
  MS := TMemoryStream.Create;
  try
    try
      MS.LoadFromFile(Src);
      MS.SaveToFile(ADestFile);
      Result := True;
    except
      Result := False;
    end;
  finally
    MS.Free;
  end;
end;

end.
