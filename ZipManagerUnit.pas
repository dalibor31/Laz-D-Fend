unit ZipManagerUnit;

{ ZIP packages (G6) - counterpart of oracle ZipManagerUnit/ZipPackageUnit
  on top of FPC paszlib (zipper/unzip) units: same result on
  Linux and Windows, without external zip programs. A package is a .zip with
  a .prof at the root and BaseDir-relative paths of game files
  (e.g. VirtualHD/<game>/...), like oracle DFR packages.
  ZIP programs settings (Packer sections) remain for future
  .7z packages; G6 packages are exclusively .zip. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

{ Creates a zip from a list of full paths; arc names are relative to
  ABaseDir ('/' separators). Files outside the base go under
  their own name. }
function ZipCreate(const AZipPath: string; AFiles: TStringList;
  const ABaseDir: string): Boolean;
{ Extracts the whole zip into ADestDir (arc paths preserved) }
function ZipExtractAll(const AZipPath, ADestDir: string): Boolean;
{ List of arc names in the zip (order as in the archive) }
function ZipListEntries(const AZipPath: string;
  ANames: TStringList): Boolean;
{ Extracts a single entry to an exact file }
function ZipExtractEntryToFile(const AZipPath, AEntry,
  ADestFile: string): Boolean;
{ Relative arc path of a file with respect to the base ('/' separators) }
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
  { Reject absolute paths and '..' components (zip-slip protection) }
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
  { NormSlashes are not separators on Linux; the disk path uses
    PathDelim - the replacement has already been done during extraction }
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
