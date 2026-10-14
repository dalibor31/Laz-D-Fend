unit AutoSetupUnit;

{ AutoSetup templatei - pandan oracle ZipPackageUnit
  GetTemplateFromFolder (nivo 1: ime + MD5 exe fajla) i primjeni
  u wizardu/skenu. Template je .prof sa Exe=basename + ExeMD5
  (+ opcionalno Setup=basename + SetupMD5).
  Primjena: Clone templatea pa prepravljene identitetske putanje
  (ime, exe, data, capture) skeniranog foldera; mount templatea
  se cuva, a ako ne pokriva exe folder dodaje se mount skeniranog
  foldera na vrh liste. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, GameProfileUnit;

{ Folder templatea pored programa (kao oracle PrgDataDir\AutoSetup) }
function AutoSetupDir: string;
{ Ucitava sve *.prof iz foldera u listu (sortirano); dodaje u listu,
  ne cisti je. Vraca broj ucitanih. }
function LoadAutoSetupTemplates(const ADir: string; AList: TList): Integer;
{ Globalna kes-lista ucitana jednom iz AutoSetupDir (lenjo) }
function LoadedAutoSetupTemplates: TList;
{ Nivo 1 podudaranje: basename(ExeAbs) = basename(tpl.GameExe)
  (case-insensitive) i MD5 se poklapa; ako template ima SetupExe
  i fajl tog imena postoji pored exe fajla, mora se poklopiti i
  SetupMD5. Vraca prvi pogodak ili nil. }
function FindAutoSetupTemplate(AList: TList;
  const AExeAbs: string): TGameProfile;
{ Clone templatea sa identitetom skeniranog foldera. ABaseDir je
  baza za relativne mount putanje templatea. }
function ApplyAutoSetupTemplate(ATemplate: TGameProfile;
  const AName, AExeStored, AExeAbs, ADataDirStored, ACaptureDir,
  ABaseDir: string): TGameProfile;

implementation

uses
  PrgSetupUnit, DosBoxUnit;

var
  GTemplates: TList = nil;

function AutoSetupDir: string;
begin
  Result := FindProgramDir + 'AutoSetup' + PathDelim;
end;

function LoadAutoSetupTemplates(const ADir: string; AList: TList): Integer;
var
  Rec: TSearchRec;
  Files: TStringList;
  Base: string;
  i: Integer;
  P: TGameProfile;
begin
  Result := 0;
  if (ADir = '') or (AList = nil) then Exit;
  Base := IncludeTrailingPathDelimiter(ADir);
  Files := TStringList.Create;
  try
    if FindFirst(Base + '*.prof', faAnyFile, Rec) = 0 then
    try
      repeat
        if (Rec.Attr and faDirectory) = 0 then
          Files.Add(Base + Rec.Name);
      until FindNext(Rec) <> 0;
    finally
      FindClose(Rec);
    end;
    Files.Sort;
    for i := 0 to Files.Count - 1 do
    begin
      P := TGameProfile.Create;
      if P.LoadFromFile(Files[i]) then
      begin
        AList.Add(P);
        Inc(Result);
      end
      else
        P.Free;
    end;
  finally
    Files.Free;
  end;
end;

function LoadedAutoSetupTemplates: TList;
begin
  if GTemplates = nil then
  begin
    GTemplates := TList.Create;
    LoadAutoSetupTemplates(AutoSetupDir, GTemplates);
  end;
  Result := GTemplates;
end;

function SplitSemicolonLocal(const Value: string): TStringList;
var
  S: string;
  I, J: Integer;
begin
  Result := TStringList.Create;
  S := Trim(Value);
  while S <> '' do
  begin
    I := 0;
    for J := 1 to Length(S) do
      if S[J] = ';' then
      begin
        I := J;
        Break;
      end;
    if I > 0 then
    begin
      Result.Add(Trim(Copy(S, 1, I - 1)));
      S := Trim(Copy(S, I + 1, MaxInt));
    end
    else
    begin
      Result.Add(Trim(S));
      S := '';
    end;
  end;
end;

function FindAutoSetupTemplate(AList: TList;
  const AExeAbs: string): TGameProfile;
var
  i: Integer;
  Tpl: TGameProfile;
  ExeBase, ExeDir, Sum, SetupSum: string;
begin
  Result := nil;
  if (AList = nil) or (AExeAbs = '') or (not FileExists(AExeAbs)) then Exit;
  ExeBase := UpperCase(ExtractFileName(AExeAbs));
  ExeDir := IncludeTrailingPathDelimiter(ExtractFilePath(AExeAbs));
  Sum := FileMD5Hex(AExeAbs);
  if Sum = '' then Exit;
  for i := 0 to AList.Count - 1 do
  begin
    Tpl := TGameProfile(AList[i]);
    if (Tpl.GameExe = '') or (Tpl.GameExeMD5 = '') then Continue;
    if not SameText(ExtractFileName(Tpl.GameExe), ExeBase) then Continue;
    if not SameText(Tpl.GameExeMD5, Sum) then Continue;
    if (Tpl.SetupExe <> '') and (Tpl.SetupExeMD5 = '') then
    begin
      // template bez setup checksuma: setup provjera se preskace
    end
    else if (Tpl.SetupExe <> '') and (Tpl.SetupExeMD5 <> '') then
    begin
      if FileExists(ExeDir + ExtractFileName(Tpl.SetupExe)) then
      begin
        SetupSum := FileMD5Hex(ExeDir + ExtractFileName(Tpl.SetupExe));
        if not SameText(SetupSum, Tpl.SetupExeMD5) then Continue;
      end;
    end;
    Result := Tpl;
    Exit;
  end;
end;

function ApplyAutoSetupTemplate(ATemplate: TGameProfile;
  const AName, AExeStored, AExeAbs, ADataDirStored, ACaptureDir,
  ABaseDir: string): TGameProfile;
var
  ExeDir, Inside: string;
  Covered: Boolean;
  i: Integer;
  St: TStringList;
begin
  Result := ATemplate.Clone;
  Result.BaseDir := ABaseDir;
  Result.Name := AName;
  Result.GameExe := AExeStored;
  Result.DataDir := ADataDirStored;
  if ACaptureDir <> '' then
    Result.CaptureDir := ACaptureDir;
  Result.GameExeMD5 := FileMD5Hex(AExeAbs);

  { Da li mountovi templatea pokrivaju exe folder? }
  Covered := False;
  if AExeAbs <> '' then
  begin
    ExeDir := IncludeTrailingPathDelimiter(ExtractFilePath(AExeAbs));
    for i := 0 to Result.Mounts.Count - 1 do
    begin
      St := SplitSemicolonLocal(Result.Mounts[i]);
      try
        if St.Count = 0 then Continue;
        Inside := IncludeTrailingPathDelimiter(Result.ResolvePath(Trim(St[0])));
        if SameText(Copy(ExeDir, 1, Length(Inside)), Inside) then
        begin
          Covered := True;
          Break;
        end;
      finally
        St.Free;
      end;
    end;
  end;
  if (not Covered) and (ADataDirStored <> '') then
    Result.Mounts.Insert(0, ADataDirStored + ';Drive;C;false');
end;

end.
