unit LangIniFileUnit;

{ Line-based reader/writer for oracle Lang/*.ini files.
  Unlike TMemIniFile it preserves the order, comments and all
  unmodified lines; legacy files are decoded from their fixed code
  page to UTF-8 for the UI and encoded back to the same code page on
  write (UTF-8 files stay UTF-8). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils;

type
  TLangIniFile = class
  private
    FLines: TStringList;
    FKeyIndex: TStringList; // sorted: lower(section)#1lower(key) -> line index
    FFileName: string;
    FNewline: string;
    FFinalNewline: Boolean;
    FIsUTF8: Boolean;
    FLegacyCodePage: Integer;
    procedure RebuildIndex;
    function IndexKey(const ASection, AKey: string): string;
    function FindLine(const ASection, AKey: string; out ALineIdx: Integer): Boolean;
    function FindSectionHeader(const ASection: string; out ALineIdx: Integer): Boolean;
    procedure ParseLine(const ALine: string; out AName, AKey, AValue: string;
      out AIsHeader: Boolean);
  public
    constructor Create;
    destructor Destroy; override;
    function LoadFromFile(const AFile: string): Boolean;
    function SaveToFile(const AFile: string): Boolean;
    procedure Clear;
    function HasKey(const ASection, AKey: string): Boolean;
    function ReadString(const ASection, AKey, ADefault: string): string;
    procedure WriteString(const ASection, AKey, AValue: string);
    procedure GetSections(AList: TStrings);
    procedure GetSectionKeys(const ASection: string; AKeys: TStrings);
    property FileName: string read FFileName;
  end;

implementation

uses
  LConvEncoding;

function LegacyCodePageForFile(const AFile: string): Integer;
var
  Name: string;
begin
  Name := LowerCase(ExtractFileName(AFile));
  if (Name = 'czech.ini') or (Name = 'polish.ini') then Result := 1250
  else if Name = 'russian.ini' then Result := 1251
  else if Name = 'turkish.ini' then Result := 1254
  else if Name = 'korean.ini' then Result := 949
  else if Name = 'simplified chinese.ini' then Result := 936
  else if Name = 'traditional chinese.ini' then Result := 950
  else Result := 1252;
end;

function DecodeLegacyText(const S: string; ACodePage: Integer): string;
begin
  case ACodePage of
    1250: Result := CP1250ToUTF8(S);
    1251: Result := CP1251ToUTF8(S);
    1254: Result := CP1254ToUTF8(S);
    949: Result := CP949ToUTF8(S);
    936: Result := CP936ToUTF8(S);
    950: Result := CP950ToUTF8(S);
  else
    Result := CP1252ToUTF8(S);
  end;
end;

function EncodeLegacyText(const S: string; ACodePage: Integer): string;
begin
  case ACodePage of
    1250: Result := UTF8ToCP1250(S);
    1251: Result := UTF8ToCP1251(S);
    1254: Result := UTF8ToCP1254(S);
    949: Result := UTF8ToCP949(S);
    936: Result := UTF8ToCP936(S);
    950: Result := UTF8ToCP950(S);
  else
    Result := UTF8ToCP1252(S);
  end;
end;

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

constructor TLangIniFile.Create;
begin
  inherited Create;
  FLines := TStringList.Create;
  FKeyIndex := TStringList.Create;
  FKeyIndex.Sorted := True;
  FKeyIndex.Duplicates := dupIgnore;
  FKeyIndex.CaseSensitive := False;
  FNewline := #13#10;
  FFinalNewline := True;
  FIsUTF8 := False;
  FLegacyCodePage := 1252;
end;

destructor TLangIniFile.Destroy;
begin
  FKeyIndex.Free;
  FLines.Free;
  inherited Destroy;
end;

procedure TLangIniFile.Clear;
begin
  FLines.Clear;
  FKeyIndex.Clear;
  FFileName := '';
  FNewline := #13#10;
  FFinalNewline := True;
  FIsUTF8 := False;
  FLegacyCodePage := 1252;
end;

function TLangIniFile.IndexKey(const ASection, AKey: string): string;
begin
  Result := LowerCase(Trim(ASection)) + #1 + LowerCase(Trim(AKey));
end;

procedure TLangIniFile.ParseLine(const ALine: string; out AName, AKey,
  AValue: string; out AIsHeader: Boolean);
var
  S: string;
  P: Integer;
begin
  AName := '';
  AKey := '';
  AValue := '';
  AIsHeader := False;
  S := Trim(ALine);
  if S = '' then Exit;
  if (S[1] = ';') or (S[1] = '#') then Exit;
  if (S[1] = '[') and (Pos(']', S) > 0) then
  begin
    AName := Trim(Copy(S, 2, Pos(']', S) - 2));
    AIsHeader := True;
    Exit;
  end;
  P := Pos('=', S);
  if P <= 1 then Exit;
  AKey := Trim(Copy(S, 1, P - 1));
  AValue := Trim(Copy(S, P + 1, MaxInt));
end;

procedure TLangIniFile.RebuildIndex;
var
  i: Integer;
  Name, Key, Val: string;
  IsHeader: Boolean;
  Sec: string;
begin
  FKeyIndex.Clear;
  Sec := '';
  for i := 0 to FLines.Count - 1 do
  begin
    ParseLine(FLines[i], Name, Key, Val, IsHeader);
    if IsHeader then
      Sec := Name
    else if (Sec <> '') and (Key <> '') then
      FKeyIndex.AddObject(IndexKey(Sec, Key), TObject(PtrInt(i)));
  end;
end;

function TLangIniFile.LoadFromFile(const AFile: string): Boolean;
var
  FS: TFileStream;
  Raw: string;
  P, L: Integer;
  Line: string;
begin
  Result := False;
  Clear;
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

  { Detect UTF-8 (with optional BOM) vs. a legacy language code page.
    Internally lines are always kept as UTF-8. }
  FLegacyCodePage := LegacyCodePageForFile(AFile);
  if Copy(Raw, 1, 3) = #$EF#$BB#$BF then
  begin
    Delete(Raw, 1, 3);
    FIsUTF8 := True;
  end
  else if IsValidUTF8Bytes(Raw) then
    FIsUTF8 := True
  else
  begin
    FIsUTF8 := False;
    Raw := DecodeLegacyText(Raw, FLegacyCodePage);
  end;

  if Pos(#13#10, Raw) > 0 then FNewline := #13#10
  else if Pos(#10, Raw) > 0 then FNewline := #10
  else if Pos(#13, Raw) > 0 then FNewline := #13
  else FNewline := #13#10;
  FFinalNewline := (Length(Raw) > 0) and (Raw[Length(Raw)] in [#10, #13]);

  P := 1;
  while P <= Length(Raw) do
  begin
    L := P;
    while (L <= Length(Raw)) and (Raw[L] <> #10) and (Raw[L] <> #13) do Inc(L);
    Line := Copy(Raw, P, L - P);
    FLines.Add(Line);
    if (L <= Length(Raw)) and (Raw[L] = #13) and
       (L < Length(Raw)) and (Raw[L + 1] = #10) then
      Inc(L, 2)
    else if L <= Length(Raw) then
      Inc(L);
    P := L;
  end;

  RebuildIndex;
  FFileName := AFile;
  Result := True;
end;

function TLangIniFile.SaveToFile(const AFile: string): Boolean;
var
  S: string;
  i: Integer;
  FS: TFileStream;
begin
  Result := False;
  S := '';
  for i := 0 to FLines.Count - 1 do
  begin
    S := S + FLines[i];
    if (i < FLines.Count - 1) or FFinalNewline then
      S := S + FNewline;
  end;
  if not FIsUTF8 then
    S := EncodeLegacyText(S, FLegacyCodePage);
  try
    ForceDirectories(ExtractFileDir(AFile));
    FS := TFileStream.Create(AFile, fmCreate);
    try
      if S <> '' then
        FS.WriteBuffer(S[1], Length(S));
    finally
      FS.Free;
    end;
    FFileName := AFile;
    Result := True;
  except
    Result := False;
  end;
end;

function TLangIniFile.FindLine(const ASection, AKey: string;
  out ALineIdx: Integer): Boolean;
var
  Idx: Integer;
begin
  ALineIdx := -1;
  Result := FKeyIndex.Find(IndexKey(ASection, AKey), Idx);
  if Result then
  begin
    ALineIdx := Integer(PtrInt(FKeyIndex.Objects[Idx]));
    Result := (ALineIdx >= 0) and (ALineIdx < FLines.Count);
  end;
end;

function TLangIniFile.HasKey(const ASection, AKey: string): Boolean;
var
  L: Integer;
begin
  Result := FindLine(ASection, AKey, L);
end;

function TLangIniFile.ReadString(const ASection, AKey, ADefault: string): string;
var
  L: Integer;
  Line, Raw: string;
  P: Integer;
begin
  Result := ADefault;
  if not FindLine(ASection, AKey, L) then Exit;
  Line := FLines[L];
  P := Pos('=', Line);
  if P <= 0 then Exit;
  Raw := Trim(Copy(Line, P + 1, MaxInt));
  Result := Raw;
end;

function TLangIniFile.FindSectionHeader(const ASection: string;
  out ALineIdx: Integer): Boolean;
var
  i: Integer;
  Name, Key, Val: string;
  IsHeader: Boolean;
begin
  ALineIdx := -1;
  for i := 0 to FLines.Count - 1 do
  begin
    ParseLine(FLines[i], Name, Key, Val, IsHeader);
    if IsHeader and SameText(Name, ASection) then
    begin
      ALineIdx := i;
      Exit(True);
    end;
  end;
  Result := False;
end;

procedure TLangIniFile.WriteString(const ASection, AKey, AValue: string);
var
  L, i, Ins, SecLine: Integer;
  Line, Encoded, KeyPart, Name, Key, Val: string;
  IsHeader: Boolean;
  P: Integer;
begin
  if FIsUTF8 then
    Encoded := AValue
  else
  begin
    Encoded := EncodeLegacyText(AValue, FLegacyCodePage);
    { Value contains characters not representable in the legacy code page
      (e.g. Serbian č/ć/đ in CP1252): upgrade the whole file to UTF-8
      instead of losing data. }
    if Encoded <> AValue then
    begin
      FIsUTF8 := True;
      Encoded := AValue;
    end;
  end;
  if FindLine(ASection, AKey, L) then
  begin
    Line := FLines[L];
    P := Pos('=', Line);
    if P > 0 then KeyPart := Copy(Line, 1, P - 1) else KeyPart := AKey;
    FLines[L] := KeyPart + '=' + Encoded;
  end else if FindSectionHeader(ASection, SecLine) then
  begin
    Ins := SecLine + 1;
    i := SecLine + 1;
    while i < FLines.Count do
    begin
      ParseLine(FLines[i], Name, Key, Val, IsHeader);
      if IsHeader then Break;
      if Trim(FLines[i]) <> '' then Ins := i + 1;
      Inc(i);
    end;
    FLines.Insert(Ins, AKey + '=' + Encoded);
  end else
  begin
    if (FLines.Count > 0) and (Trim(FLines[FLines.Count - 1]) <> '') then
      FLines.Add('');
    FLines.Add('[' + ASection + ']');
    FLines.Add(AKey + '=' + Encoded);
  end;
  RebuildIndex;
end;

function TextListHas(AList: TStrings; const S: string): Boolean;
var
  i: Integer;
begin
  Result := True;
  for i := 0 to AList.Count - 1 do
    if SameText(AList[i], S) then Exit;
  Result := False;
end;

procedure TLangIniFile.GetSections(AList: TStrings);
var
  i: Integer;
  Name, Key, Val: string;
  IsHeader: Boolean;
begin
  for i := 0 to FLines.Count - 1 do
  begin
    ParseLine(FLines[i], Name, Key, Val, IsHeader);
    if IsHeader and (Name <> '') and (not TextListHas(AList, Name)) then
      AList.Add(Name);
  end;
end;

procedure TLangIniFile.GetSectionKeys(const ASection: string; AKeys: TStrings);
var
  i: Integer;
  Name, Key, Val: string;
  IsHeader: Boolean;
  InSec: Boolean;
begin
  InSec := False;
  for i := 0 to FLines.Count - 1 do
  begin
    ParseLine(FLines[i], Name, Key, Val, IsHeader);
    if IsHeader then
    begin
      InSec := SameText(Name, ASection);
      Continue;
    end;
    if InSec and (Key <> '') and (not TextListHas(AKeys, Key)) then
      AKeys.Add(Key);
  end;
end;

end.
