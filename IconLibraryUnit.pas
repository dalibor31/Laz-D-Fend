unit IconLibraryUnit;

{ IconLibrary folder helpers - counterpart of oracle IconManagerFormUnit
  ScanFolderForIcons/AddIconFromFolder/RenameIcons and IconLoaderUnit
  GetIconsList. Pure file operations (without GUI). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

const
  IconFileExts: array[0..5] of string =
    ('ico', 'png', 'jpeg', 'jpg', 'gif', 'bmp');

{ <program root>/IconLibrary/ (oracle PrgDataDir+IconsSubDir) }
function IconLibraryDir: string;
{ Fills the paths of icon files in the folder (filtered extensions,
  sorted by name) }
function ListIconFiles(const ADir: string): TStringList;
{ Content equality (size + MD5) }
function IconFilesIdentical(const A, B: string): Boolean;
{ Recursive copying of *.ico from a folder to the library (oracle
  ScanFolderForIcons/AddIconFromFolder): skips identical ones,
  different files with the same name go as name1.ico, name2.ico...
  Returns the number of copied files. }
function CopyIconsFromFolder(const AFolder, ADestDir: string): Integer;
{ Renaming of icon file extensions to uppercase/lowercase (oracle
  RenameIcons for IconFileExts). Returns the number of renamed files. }
function RenameIconExtensions(const ADir: string; AUpper: Boolean): Integer;

implementation

uses
  PrgSetupUnit, DosBoxUnit;

function IconLibraryDir: string;
begin
  Result := FindProgramDir + 'IconLibrary' + PathDelim;
end;

function IsIconExt(const AName: string): Boolean;
var
  Ext: string;
  i: Integer;
begin
  Result := False;
  Ext := LowerCase(ExtractFileExt(AName));
  for i := 0 to High(IconFileExts) do
    if Ext = '.' + IconFileExts[i] then
    begin
      Result := True;
      Exit;
    end;
end;

function ListIconFiles(const ADir: string): TStringList;
var
  Rec: TSearchRec;
  Base: string;
begin
  Result := TStringList.Create;
  if ADir = '' then Exit;
  Base := IncludeTrailingPathDelimiter(ADir);
  if FindFirst(Base + '*.*', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Attr and faDirectory) = 0 then
        if IsIconExt(Rec.Name) then
          Result.Add(Base + Rec.Name);
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
  Result.Sort;
end;

function IconFilesIdentical(const A, B: string): Boolean;
var
  SA, SB: Int64;
  InfoA, InfoB: TSearchRec;
begin
  Result := False;
  if FindFirst(A, faAnyFile, InfoA) <> 0 then Exit;
  try
    SA := InfoA.Size;
  finally
    FindClose(InfoA);
  end;
  if FindFirst(B, faAnyFile, InfoB) <> 0 then Exit;
  try
    SB := InfoB.Size;
  finally
    FindClose(InfoB);
  end;
  if SA <> SB then Exit;
  Result := SameText(FileMD5Hex(A), FileMD5Hex(B));
end;

procedure CopyOneIco(const AFile, ADestDir: string; var ACopied: Integer);
var
  DestFile: string;
  i: Integer;
  MS: TMemoryStream;
begin
  DestFile := IncludeTrailingPathDelimiter(ADestDir) + ExtractFileName(AFile);
  if not FileExists(DestFile) then
  begin
    MS := TMemoryStream.Create;
    try
      MS.LoadFromFile(AFile);
      MS.SaveToFile(DestFile);
      Inc(ACopied);
    finally
      MS.Free;
    end;
    Exit;
  end;
  if IconFilesIdentical(AFile, DestFile) then Exit;
  i := 1;
  while FileExists(ChangeFileExt(DestFile, IntToStr(i) + '.ico')) do
  begin
    if IconFilesIdentical(AFile, ChangeFileExt(DestFile, IntToStr(i) + '.ico')) then
      Exit;
    Inc(i);
  end;
  MS := TMemoryStream.Create;
  try
    MS.LoadFromFile(AFile);
    MS.SaveToFile(ChangeFileExt(DestFile, IntToStr(i) + '.ico'));
    Inc(ACopied);
  finally
    MS.Free;
  end;
end;

procedure ScanFolderRec(const AFolder, ADestDir: string; var ACopied: Integer);
var
  Rec: TSearchRec;
  Base: string;
begin
  Base := IncludeTrailingPathDelimiter(AFolder);
  if FindFirst(Base + '*.ico', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Attr and faDirectory) = 0 then
        CopyOneIco(Base + Rec.Name, ADestDir, ACopied);
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
  if FindFirst(Base + '*', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Attr and faDirectory) <> 0 then
        if (Rec.Name <> '.') and (Rec.Name <> '..') then
          ScanFolderRec(Base + Rec.Name, ADestDir, ACopied);
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
end;

function CopyIconsFromFolder(const AFolder, ADestDir: string): Integer;
begin
  Result := 0;
  if (AFolder = '') or (ADestDir = '') then Exit;
  ForceDirectories(ADestDir);
  ScanFolderRec(AFolder, ADestDir, Result);
end;

function RenameIconExtensions(const ADir: string; AUpper: Boolean): Integer;
var
  Files: TStringList;
  i: Integer;
  NewName, NewPath: string;
begin
  Result := 0;
  Files := ListIconFiles(ADir);
  try
    for i := 0 to Files.Count - 1 do
    begin
      if AUpper then
        NewName := UpperCase(ExtractFileExt(Files[i]))
      else
        NewName := LowerCase(ExtractFileExt(Files[i]));
      NewPath := ChangeFileExt(Files[i], NewName);
      if NewPath <> Files[i] then
      begin
        if RenameFile(Files[i], NewPath) then
          Inc(Result);
      end;
    end;
  finally
    Files.Free;
  end;
end;

end.
