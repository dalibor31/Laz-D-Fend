unit LanguageSetupUnit;

{ User interface language (Phase H) - counterpart of oracle
  LanguageSetupUnit: strings from Lang/<language>.ini in oracle
  format ([Section] Key=Value). Lookup uses the key
  section.key; a missing translation falls back to English.ini, then
  to the caller's hardcoded default.
  Language files may be UTF-8 (with or without BOM) or use the
  legacy fixed code pages (CP1250/CP1251/CP1252/CP1254/CP936/CP949/CP950);
  loading converts them to UTF-8 so that labels with diacritics are accurate. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Contnrs;

function LangDir: string;
procedure LoadLanguage;
function LangStr(const ASection, AKey, ADefault: string): string;
function LangListFiles: TStringList;
function LangDisplayName(const AFileName: string): string;
function LangNSISID(const AFileName: string): Integer;
function LangCurrentFile: string;
{ Best matching language file for the current system locale (currently maps
  Serbian locales to Serbian.ini when that file exists; English otherwise). }
function LangDetectSystemFile: string;

implementation

uses
  PrgSetupUnit, LConvEncoding;

var
  { Hash tables (key -> value): TStringList.Values[...] is linear
    so loading ~2200 strings took ~2.4 s per language (and that twice
    at startup); a hash table loads in a few ms. }
  GLang: TFPStringHashTable = nil;
  GEnglish: TFPStringHashTable = nil;
  GLoadedIsEnglish: Boolean = False;
  GLoadedFile: string = '';

function LangDir: string;
begin
  Result := FindProgramDir + 'Lang' + PathDelim;
end;

function LegacyCP1252ToUTF8(const S: string): string;
var
  i: Integer;
  B: Byte;
  CP: LongWord;
  Special: array[128..159] of LongWord = (
    $20AC, $0081, $201A, $0192, $201E, $2026, $2020, $2021,
    $02C6, $2030, $0160, $2039, $0152, $008D, $017D, $008F,
    $0090, $2018, $2019, $201C, $201D, $2022, $2013, $2014,
    $02DC, $2122, $0161, $203A, $0153, $009D, $017E, $0178);

  procedure AppendCP(CP: LongWord);
  begin
    if CP < $80 then
      Result := Result + Chr(CP)
    else if CP < $800 then
      Result := Result + Chr($C0 or (CP shr 6)) + Chr($80 or (CP and $3F))
    else
      Result := Result + Chr($E0 or (CP shr 12)) +
        Chr($80 or ((CP shr 6) and $3F)) + Chr($80 or (CP and $3F));
  end;

begin
  Result := '';
  for i := 1 to Length(S) do
  begin
    B := Ord(S[i]);
    if B < $80 then
      AppendCP(B)
    else if B < $A0 then
      AppendCP(Special[B])
    else
      AppendCP(B);
  end;
end;

{ Validates a strict UTF-8 byte sequence (rejects overlongs, surrogates and
  code points above U+10FFFF). Used to auto-detect UTF-8 language files:
  old D-Fend translations use legacy code pages, new ones (e.g. Serbian) are UTF-8. }
function IsValidUTF8Bytes(const S: string): Boolean;
var
  i, need, n: Integer;
  B: Byte;
  CP, MinCP: LongWord;
begin
  Result := False;
  i := 1;
  n := Length(S);
  while i <= n do
  begin
    B := Ord(S[i]);
    if B < $80 then
    begin
      Inc(i);
      Continue;
    end
    else if (B and $E0) = $C0 then
    begin
      need := 1;
      CP := B and $1F;
      MinCP := $80;
    end
    else if (B and $F0) = $E0 then
    begin
      need := 2;
      CP := B and $0F;
      MinCP := $800;
    end
    else if (B and $F8) = $F0 then
    begin
      need := 3;
      CP := B and $07;
      MinCP := $10000;
    end
    else
      Exit;
    Inc(i);
    while need > 0 do
    begin
      if i > n then Exit;
      B := Ord(S[i]);
      if (B and $C0) <> $80 then Exit;
      CP := (CP shl 6) or (B and $3F);
      Inc(i);
      Dec(need);
    end;
    if (CP < MinCP) or (CP > $10FFFF) or
       ((CP >= $D800) and (CP <= $DFFF)) then Exit;
  end;
  Result := True;
end;

function DecodeLegacyLangText(const AFile, Raw: string): string;
var
  Name: string;
begin
  Name := LowerCase(ExtractFileName(AFile));
  if (Name = 'czech.ini') or (Name = 'polish.ini') then
    Result := CP1250ToUTF8(Raw)
  else if Name = 'russian.ini' then
    Result := CP1251ToUTF8(Raw)
  else if Name = 'turkish.ini' then
    Result := CP1254ToUTF8(Raw)
  else if Name = 'korean.ini' then
    Result := CP949ToUTF8(Raw)
  else if Name = 'simplified chinese.ini' then
    Result := CP936ToUTF8(Raw)
  else if Name = 'traditional chinese.ini' then
    Result := CP950ToUTF8(Raw)
  else
    Result := LegacyCP1252ToUTF8(Raw);
end;

function ReadLangFileText(const AFile: string): string;
var
  FS: TFileStream;
  Raw: string;
begin
  Result := '';
  if not FileExists(AFile) then Exit;
  try
    FS := TFileStream.Create(AFile, fmOpenRead or fmShareDenyNone);
    try
      SetLength(Raw, FS.Size);
      if FS.Size > 0 then
        FS.ReadBuffer(Raw[1], FS.Size);
    finally
      FS.Free;
    end;
  except
    Exit;
  end;
  { UTF-8 BOM -> UTF-8; valid UTF-8 -> keep; otherwise decode legacy code page. }
  if Copy(Raw, 1, 3) = #$EF#$BB#$BF then
    Result := Copy(Raw, 4, MaxInt)
  else if IsValidUTF8Bytes(Raw) then
    Result := Raw
  else
    Result := DecodeLegacyLangText(AFile, Raw);
end;

procedure LoadLangFileInto(const AFile: string; AValues: TFPStringHashTable);
var
  Lines: TStringList;
  i: Integer;
  Line, Section, Rest, Text: string;
  Eq: Integer;
begin
  AValues.Clear;
  if (AFile = '') or (not FileExists(AFile)) then Exit;
  Text := ReadLangFileText(AFile);
  Lines := TStringList.Create;
  try
    Lines.Text := Text;
    Section := '';
    for i := 0 to Lines.Count - 1 do
    begin
      Line := Trim(Lines[i]);
      if Line = '' then Continue;
      if (Line[1] = '[') and (Pos(']', Line) > 0) then
      begin
        Section := LowerCase(Trim(Copy(Line, 2, Pos(']', Line) - 2)));
        Continue;
      end;
      if Section = '' then Continue;
      Eq := Pos('=', Line);
      if Eq <= 1 then Continue;
      Rest := Trim(Copy(Line, Eq + 1, MaxInt));
      AValues.Items[Section + '.' +
        LowerCase(Trim(Copy(Line, 1, Eq - 1)))] := Rest;
    end;
  finally
    Lines.Free;
  end;
end;

function LangCurrentFile: string;
begin
  Result := '';
  if PrgSetup <> nil then
    Result := Trim(PrgSetup.LanguageFile);
  if Result = '' then
    Result := 'English.ini';
end;

function LangDetectSystemFile: string;
var
  Loc: string;
begin
  Loc := LowerCase(Trim(GetEnvironmentVariable('LC_ALL')));
  if Loc = '' then
    Loc := LowerCase(Trim(GetEnvironmentVariable('LC_MESSAGES')));
  if Loc = '' then
    Loc := LowerCase(Trim(GetEnvironmentVariable('LANG')));
  Result := 'English.ini';
  if (Copy(Loc, 1, 2) = 'sr') and
     FileExists(LangDir + 'Serbian.ini') then
    Result := 'Serbian.ini';
end;

procedure LoadLanguage;
var
  Cur: string;
begin
  if GLang = nil then GLang := TFPStringHashTable.Create;
  if GEnglish = nil then GEnglish := TFPStringHashTable.Create;
  Cur := LangCurrentFile;
  LoadLangFileInto(LangDir + 'English.ini', GEnglish);
  GLoadedIsEnglish := SameText(Cur, 'English.ini');
  if not GLoadedIsEnglish then
    LoadLangFileInto(LangDir + Cur, GLang)
  else
    GLang.Clear;
  GLoadedFile := Cur;
end;

function DecodeLangString(const S: string): string;
begin
  Result := StringReplace(S, '[13]', #13, [rfReplaceAll]);
  Result := StringReplace(Result, '[10]', #10, [rfReplaceAll]);
end;

function LangStr(const ASection, AKey, ADefault: string): string;
var
  FullKey: string;
begin
  if (GLang = nil) or (not SameText(GLoadedFile, LangCurrentFile)) then
    LoadLanguage;
  FullKey := LowerCase(ASection + '.' + AKey);
  if GLoadedIsEnglish then
    Result := GEnglish.Items[FullKey]
  else
  begin
    Result := GLang.Items[FullKey];
    if Result = '' then
      Result := GEnglish.Items[FullKey];
  end;
  if Result = '' then
    Result := ADefault;
  Result := DecodeLangString(Result);
end;

function LangListFiles: TStringList;
var
  Rec: TSearchRec;
  Dir: string;
begin
  Result := TStringList.Create;
  Dir := LangDir;
  if FindFirst(Dir + '*.ini', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Attr and faDirectory) = 0 then
        Result.Add(Rec.Name);
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
  Result.Sort;
end;

function LangDisplayName(const AFileName: string): string;
var
  Lines: TStringList;
  i, Eq: Integer;
  Line, Section: string;
begin
  Result := ChangeFileExt(AFileName, '');
  Lines := TStringList.Create;
  try
    try
      Lines.Text := ReadLangFileText(LangDir + AFileName);
    except
      Exit;
    end;
    { Searches only for [LanguageFileInfo] LocalLanguageName (near the start
      of the file) and stops as soon as it is found - a full parse of the whole file for
      each language (16x) is too slow. }
    Section := '';
    for i := 0 to Lines.Count - 1 do
    begin
      Line := Trim(Lines[i]);
      if Line = '' then Continue;
      if (Line[1] = '[') and (Pos(']', Line) > 0) then
      begin
        Section := LowerCase(Trim(Copy(Line, 2, Pos(']', Line) - 2)));
        Continue;
      end;
      if Section <> 'languagefileinfo' then Continue;
      Eq := Pos('=', Line);
      if Eq <= 1 then Continue;
      if SameText(Trim(Copy(Line, 1, Eq - 1)), 'LocalLanguageName') then
      begin
        Result := Trim(Copy(Line, Eq + 1, MaxInt));
        Break;
      end;
    end;
  finally
    Lines.Free;
  end;
end;

{ NSIS language code from [LanguageFileInfo] NSISLanguageID in the language
  file (oracle GetLanguageInfo); -1 when missing/invalid }
function LangNSISID(const AFileName: string): Integer;
var
  Lines: TStringList;
  i, Eq: Integer;
  Line, Section: string;
begin
  Result := -1;
  Lines := TStringList.Create;
  try
    try
      Lines.Text := ReadLangFileText(LangDir + AFileName);
    except
      Exit;
    end;
    Section := '';
    for i := 0 to Lines.Count - 1 do
    begin
      Line := Trim(Lines[i]);
      if Line = '' then Continue;
      if (Line[1] = '[') and (Pos(']', Line) > 0) then
      begin
        Section := LowerCase(Trim(Copy(Line, 2, Pos(']', Line) - 2)));
        Continue;
      end;
      if Section <> 'languagefileinfo' then Continue;
      Eq := Pos('=', Line);
      if Eq <= 1 then Continue;
      if SameText(Trim(Copy(Line, 1, Eq - 1)), 'NSISLanguageID') then
      begin
        Result := StrToIntDef(Trim(Copy(Line, Eq + 1, MaxInt)), -1);
        Break;
      end;
    end;
  finally
    Lines.Free;
  end;
end;

end.
