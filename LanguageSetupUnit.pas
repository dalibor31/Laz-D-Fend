unit LanguageSetupUnit;

{ Jezik korisničkog interfejsa (Faza H) - pandan oracle
  LanguageSetupUnit: stringovi iz Lang/<jezik>.ini u oracle
  formatu ([Sekcija] Kljuc=Vrijednost). Pretraga ide ključem
  sekcija.ključ; nedostajući prevod pada na English.ini, pa
  na hardkodirani default pozivaoca.
  Fajlovi su Windows-1252 kodirani (kao oracleovi); učitavanje
  konvertuje u UTF-8 da bi natpisi sa dijakritikama bili tačni. }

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

implementation

uses
  PrgSetupUnit;

var
  { Hash tabele (kljuc -> vrijednost): TStringList.Values[...] je linearan
    pa je ucitavanje ~2200 stringova trajalo ~2.4 s po jeziku (i to dva
    puta na startu); hash tabela ucitava za par ms. }
  GLang: TFPStringHashTable = nil;
  GEnglish: TFPStringHashTable = nil;
  GLoadedIsEnglish: Boolean = False;
  GLoadedFile: string = '';

function LangDir: string;
begin
  Result := FindProgramDir + 'Lang' + PathDelim;
end;

function CP1252ToUTF8(const S: string): string;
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

procedure LoadLangFileInto(const AFile: string; AValues: TFPStringHashTable);
var
  Lines: TStringList;
  i: Integer;
  Line, Section, Rest: string;
  Eq: Integer;
begin
  AValues.Clear;
  if (AFile = '') or (not FileExists(AFile)) then Exit;
  Lines := TStringList.Create;
  try
    try
      Lines.LoadFromFile(AFile);
    except
      Exit;
    end;
    Section := '';
    for i := 0 to Lines.Count - 1 do
    begin
      Line := Trim(CP1252ToUTF8(Lines[i]));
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
      Lines.LoadFromFile(LangDir + AFileName);
    except
      Exit;
    end;
    { Trazi samo [LanguageFileInfo] LocalLanguageName (blizu pocetka
      fajla) i staje cim ga nadje - puni parse cijelog fajla po
      svakom jeziku (16x) je prespor. }
    Section := '';
    for i := 0 to Lines.Count - 1 do
    begin
      Line := Trim(CP1252ToUTF8(Lines[i]));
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

{ NSIS kod jezika iz [LanguageFileInfo] NSISLanguageID u jezičkom
  fajlu (oracle GetLanguageInfo); -1 kad fali/neispravan }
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
      Lines.LoadFromFile(LangDir + AFileName);
    except
      Exit;
    end;
    Section := '';
    for i := 0 to Lines.Count - 1 do
    begin
      Line := Trim(CP1252ToUTF8(Lines[i]));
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
