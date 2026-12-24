unit DOSBoxLangTools;

{ Loading/saving DOSBox .lng language files (oracle
  DOSBoxLangTools.pas) adapted to Lazarus/Linux:
  - CP437 <-> UTF8 via LConvEncoding (instead of Windows CharToOEM)
  - special symbols <ESC>, <UL>, <->, <|>, <UR>, <LL>, <LR>
    are converted to CP437 box/escape bytes and back
  - format is preserved (:KEY then text lines, CRLF on write). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

function LoadDOSBoxLangFile(const FileName: string;
  LangIDStrings, LangValueStrings: TStringList): Boolean;
function SaveDOSBoxLangFile(const FileName: string;
  LangIDStrings, LangValueStrings: TStringList): Boolean;
procedure GetDOSBoxLangNamesAndFiles(const DOSBoxPath: string;
  Names, Files: TStrings; WithDefaultEnglish: Boolean);
function GetDOSBoxLangNames(const DOSBoxPath: string;
  WithDefaultEnglish: Boolean): TStringList;
{ For classic DOSBox it generated English.lng via CONFIG -writelang;
  DOSBox Staging does not have that, so there is no synthetic English template either. }
function GetTempDOSBoxEnglishLangFile: string;

implementation

uses
  LConvEncoding, PrgSetupUnit, DosBoxUnit;

const
  SpecialUnicode: array[0..6] of string = (
    #27, '╔', '═', '║', '╗', '╚', '╝');
  SpecialSymbols: array[0..6] of string = (
    '<ESC>', '<UL>', '<->', '<|>', '<UR>', '<LL>', '<LR>');

function ReplaceAll(const S, FromStr, ToStr: string): string;
begin
  if FromStr = '' then
  begin
    Result := S;
    Exit;
  end;
  Result := StringReplace(S, FromStr, ToStr, [rfReplaceAll]);
end;

function DOSBoxValueToDisplay(const RawValue: string): string;
var
  i: Integer;
begin
  // CP437 -> UTF8; #13 line separators are kept as a control byte
  Result := CP437ToUTF8(RawValue);
  for i := Low(SpecialUnicode) to High(SpecialUnicode) do
    Result := ReplaceAll(Result, SpecialUnicode[i], SpecialSymbols[i]);
end;

function DisplayToDOSBoxValue(const Value: string): string;
var
  i: Integer;
begin
  Result := Value;
  for i := Low(SpecialSymbols) to High(SpecialSymbols) do
    Result := ReplaceAll(Result, SpecialSymbols[i], SpecialUnicode[i]);
  Result := UTF8ToCP437(Result);
end;

procedure ReadRawLines(const AFile: string; ALines: TStrings);
var
  FS: TFileStream;
  Raw: string;
  P, L: Integer;
begin
  ALines.Clear;
  FS := TFileStream.Create(AFile, fmOpenRead or fmShareDenyNone);
  try
    SetLength(Raw, FS.Size);
    if FS.Size > 0 then
      FS.ReadBuffer(Raw[1], FS.Size);
  finally
    FS.Free;
  end;
  P := 1;
  while P <= Length(Raw) do
  begin
    L := P;
    while (L <= Length(Raw)) and (Raw[L] <> #10) and (Raw[L] <> #13) do Inc(L);
    ALines.Add(Copy(Raw, P, L - P));
    if (L <= Length(Raw)) and (Raw[L] = #13) and
       (L < Length(Raw)) and (Raw[L + 1] = #10) then
      Inc(L, 2)
    else if L <= Length(Raw) then
      Inc(L);
    P := L;
  end;
end;

procedure WriteRawLinesCRLF(const AFile: string; ALines: TStrings);
var
  S: string;
  i: Integer;
  FS: TFileStream;
begin
  S := '';
  for i := 0 to ALines.Count - 1 do
    S := S + ALines[i] + #13#10;
  ForceDirectories(ExtractFileDir(AFile));
  FS := TFileStream.Create(AFile, fmCreate);
  try
    if S <> '' then
      FS.WriteBuffer(S[1], Length(S));
  finally
    FS.Free;
  end;
end;

procedure SplitValueLines(const V: string; ALines: TStrings);
var
  i: Integer;
  Cur: string;
begin
  ALines.Clear;
  if V = '' then Exit;
  Cur := '';
  i := 1;
  while i <= Length(V) do
  begin
    if V[i] = #13 then
    begin
      if (i < Length(V)) and (V[i + 1] = #10) then Inc(i);
      ALines.Add(Cur);
      Cur := '';
    end
    else if V[i] = #10 then
    begin
      ALines.Add(Cur);
      Cur := '';
    end
    else
      Cur := Cur + V[i];
    Inc(i);
  end;
  ALines.Add(Cur);
end;

function LoadDOSBoxLangFile(const FileName: string;
  LangIDStrings, LangValueStrings: TStringList): Boolean;
var
  St: TStringList;
  i: Integer;
  TempID, TempValue, S, Line: string;
begin
  Result := False;
  LangIDStrings.Clear;
  LangValueStrings.Clear;
  if not FileExists(FileName) then Exit;
  St := TStringList.Create;
  try
    try
      ReadRawLines(FileName, St);
    except
      Exit;
    end;
    TempID := '';
    TempValue := '';
    for i := 0 to St.Count - 1 do
    begin
      Line := St[i];
      S := Trim(Line);
      if (S <> '') and (S[1] = ':') then
      begin
        if Trim(TempID) <> '' then
        begin
          LangIDStrings.Add(TempID);
          LangValueStrings.Add(TempValue);
        end;
        TempID := Copy(S, 2, MaxInt);
        TempValue := '';
      end
      else
      begin
        if TempValue <> '' then
        begin
          if TempValue = ' ' then TempValue := #13
          else TempValue := TempValue + #13;
        end;
        if (Line = '') and (TempValue = '') then TempValue := ' '
        else TempValue := TempValue + Line;
      end;
    end;
    if TempID <> '' then
    begin
      LangIDStrings.Add(TempID);
      LangValueStrings.Add(TempValue);
    end;
    for i := 0 to LangValueStrings.Count - 1 do
      LangValueStrings[i] := DOSBoxValueToDisplay(LangValueStrings[i]);
    Result := True;
  finally
    St.Free;
  end;
end;

function SaveDOSBoxLangFile(const FileName: string;
  LangIDStrings, LangValueStrings: TStringList): Boolean;
var
  St, Split: TStringList;
  i, n: Integer;
  V: string;
begin
  Result := False;
  St := TStringList.Create;
  Split := TStringList.Create;
  try
    n := LangIDStrings.Count;
    if LangValueStrings.Count < n then n := LangValueStrings.Count;
    for i := 0 to n - 1 do
    begin
      St.Add(':' + LangIDStrings[i]);
      V := DisplayToDOSBoxValue(LangValueStrings[i]);
      SplitValueLines(V, Split);
      while (Split.Count > 0) and (Trim(Split[Split.Count - 1]) = '') do
        Split.Delete(Split.Count - 1);
      St.AddStrings(Split);
    end;
    try
      WriteRawLinesCRLF(FileName, St);
      Result := True;
    except
      Result := False;
    end;
  finally
    Split.Free;
    St.Free;
  end;
end;

procedure AddLngFilesInDir(const Dir: string; Names, Files: TStrings);
var
  Rec: TSearchRec;
  i: Integer;
  Name, Full: string;
  Mode: Integer;
begin
  if (Dir = '') or (not DirectoryExists(Dir)) then Exit;
  for Mode := 0 to 1 do
  begin
    if Mode = 0 then
    begin
      if FindFirst(IncludeTrailingPathDelimiter(Dir) + '*.lng',
        faAnyFile, Rec) <> 0 then Continue;
    end
    else
    begin
      if FindFirst(IncludeTrailingPathDelimiter(Dir) + '*.LNG',
        faAnyFile, Rec) <> 0 then Continue;
    end;
    try
      repeat
        if (Rec.Attr and faDirectory) <> 0 then Continue;
        Name := ChangeFileExt(Rec.Name, '');
        Full := IncludeTrailingPathDelimiter(Dir) + Rec.Name;
        i := 0;
        while (i < Names.Count) and (not SameText(Names[i], Name)) do
          Inc(i);
        if i >= Names.Count then
        begin
          Names.Add(Name);
          Files.Add(Full);
        end;
      until FindNext(Rec) <> 0;
    finally
      FindClose(Rec);
    end;
  end;
end;

procedure GetDOSBoxLangNamesAndFiles(const DOSBoxPath: string;
  Names, Files: TStrings; WithDefaultEnglish: Boolean);
var
  Dirs: TStringList;
  k: Integer;

  procedure AddDir(const D: string);
  var
    P: string;
  begin
    P := D;
    if (P <> '') and FileExists(P) then
      P := ExtractFilePath(P);
    if (P <> '') and DirectoryExists(P) then
      if Dirs.IndexOf(P) < 0 then
        Dirs.Add(P);
  end;

begin
  Names.Clear;
  Files.Clear;
  Dirs := TStringList.Create;
  try
    if WithDefaultEnglish then
    begin
      Names.Add('English');
      Files.Add('');
    end;
    AddDir(PrgSetup.BaseDir);
    AddDir(FindProgramDir + 'DOSBoxLang');
    if Trim(DOSBoxPath) <> '' then
    begin
      AddDir(MakeAbsPath(Trim(DOSBoxPath), PrgSetup.BaseDir));
      AddDir(ExtractFilePath(BundledDOSBoxPath));
    end;
    AddDir(ExtractFilePath(BundledDOSBoxPath));
    for k := 0 to Dirs.Count - 1 do
      AddLngFilesInDir(Dirs[k], Names, Files);
  finally
    Dirs.Free;
  end;
end;

function GetDOSBoxLangNames(const DOSBoxPath: string;
  WithDefaultEnglish: Boolean): TStringList;
var
  Files: TStringList;
begin
  Result := TStringList.Create;
  Files := TStringList.Create;
  try
    GetDOSBoxLangNamesAndFiles(DOSBoxPath, Result, Files, WithDefaultEnglish);
  finally
    Files.Free;
  end;
end;

function GetTempDOSBoxEnglishLangFile: string;
begin
  Result := '';
end;

end.
