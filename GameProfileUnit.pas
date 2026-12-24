unit GameProfileUnit;

{ Game profile model + .prof persistence compatible with the original
  D-Fend Reloaded.
  The original .prof is an INI file (see GameDBUnit.pas, NR_* indices and
  AddStringRec/AddBooleanRec/AddIntegerRec mappings):
    [ExtraInfo] Name, Genre, Developer, Publisher, Year, Favorite,
                Notes, Language
    [Extra]     Exe, Setup, GameParameters, SetupParameters, DataDir,
                autoexec, NrOfMounts, 0..9 (mount lines)
    [sdl]       fullscreen, windowresolution, fullresolution, output
    [dosbox]    memsize, captures
    [cpu]       core, cycles
    [sblaster]  sbtype
  Multiline strings (Notes, autoexec) are encoded as in the original:
  characters < #32 become [ord] (e.g. [13][10] for a newline).
  Unknown sections/keys from a loaded file are preserved (TMemIniFile)
  and written back, so round-trip does not lose e.g. [ScummVM] or [glide]. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, IniFiles;

{ Lists from oracle GameDBUnit (DefaultValuesKeyboardLayout/Codepage),
  populated into combo boxes as in oracle SetupFrameDOSBoxFormUnit. }
const
  DefaultValuesKeyboardLayout =
    'default,none,Albania (SQ),Albania (SQ448),Argentina (LA),Armenia (HY),Australia (US),Austria (DE),Austria (DE453),Azerbaijan (AZ),' +
    'Belarus (BY),Belgium (BE),Bosnia & Herzegovina (BA),Brazil (BR),Brazil (BR274),Bulgaria (BG),Bulgaria (BG241),' +
    'Canada (CA),Canada (CA445),Canada (CF501),Chile (LA),Colombia (LA),Croatia (HR),Czech Republic (CZ),Czech Republic (CZ243),' +
    'Denmark (DK),Ecuador (LA),Estonia (EE),Faeroe Islands (FO),Finland (FI),France (FR),France (FR120),Georgia (KA),Germany (DE),Germany (DE453),' +
    'Greece (GK),Greece (GK220),Greece (GK459),Hungary (HU),Hungary (HU208),Iceland (IS),Iceland (IS161),Ireland (UK),Ireland (UK168),' +
    'Italy (IT),Italy (IT142),Kazakhstan (KK),Kyrgyzstan (KY),Latin-American-Spanish (LA),Latvia (LV),Latvia (LV455),' +
    'Lithuania (LT),Lithuania (LT210),Lithuania (LT211),Lithuania (LT221),Lithuania (LT456),Macedonia (MK),Malta (MT),Malta (MT47),Mexico (LA),' +
    'Mongolia (MN),Netherlands (NL),New Zealand (US),Norway (NO),Philippines (PH),Poland (PL),Poland (PL214),Portugal (PO),Romania (RO),Romania (RO446),' +
    'Russia (RU),Russia (RU443),Serbia & Montenegro (SR),Serbia & Montenegro (SR450),Slovakia (SK),Slovenia (SI),South Africa (US),Spain (ES),' +
    'Sweden (SV),Switzerland - French (SF),Switzerland - German (SD),Turkmenistan (TM),Turkey (TR),Turkey (TR440),Ukraine (UA),Ukraine (UA465),' +
    'United Kingdom (UK),United Kingdom (UK168),US (US),US International (UX),US Dvorak (DV),US Left-Hand Dvorak (LH),US Right-Hand Dvorak (RH),' +
    'Uzbekistan (UZ),Venezuela (LA),Yugoslavia (YU)';
  DefaultValuesCodepage =
    'default,113 (Yugoslavian),437 (United States),667 (Polish),668 (Polish),737 (Greek-2),770 (Baltic),771 (Lithuanian and Russian KBL),' +
    '772 (Lithuanian and Russian),773 (Latin-7 Baltic - old standard),774 (Lithuanian),775 (Latin-7 Baltic),777 (Accented Lithuanian),' +
    '778 (Accented Lithuanian),790 (Polish Mazovia),808 (Cyrillic-2 with Euro),848 (Cyrillic Ukrainian with Euro),849 (Cyrillic Belarusian with Euro),' +
    '850 (Latin-1),851 (Greek),852 (Latin-2 Eastern European),853 (Latin-3 Southern European),855 (Cyrillic-1),857 (Latin-5 Turkish),' +
    '858 (Latin-1 with Euro),859 (Latin-9; 858 plus full french and estonian),860 (Portugal),861 (Icelandic),863 (Canadian French),' +
    '865 (Nordic),866 (Cyrillic-2 Russian),867 (Czech Kamenicky),869 (Greek),872 (Cyrillic-1 with Euro),899 (Armenian),991 (Polish Mazovia with Zloty sign),' +
    '1116 (Estonian),1117 (Latvian),1125 (Cyrillic Ukrainian),1131 (Cyrillic Belarusian),57781 (Hungarian),58152 (Cyrillic Kazakh with Euro),' +
    '58210 (Cyrillic Azeri Cyrillic),59234 (Cyrillic Tatar),59829 (Georgian),60258 (Cyrillic Azeri Latin),60853 (Georgian with capital letters),' +
    '61282 (Latvian and Russian "RusLat"),62306 (Cyrillic Uzbek)';
  { ScummVM combo lists (oracle GameDBUnit DefaultValuesScummVM*) }
  DefaultValuesScummVMFilter =
    'No filtering. no scaling. Fastest (1x),No filtering. factor 2x. default for non 640x480 games (2x),No filtering. factor 3x (3x),2xSAI filter. factor 2x (2xsai),Enhanced 2xSAI filtering. factor 2x (super2xsai),' +
    'Less blurry than 2xSAI but slower. Factor 2x (supereagle),Doesn''t rely on blurring like 2xSAI. fast. Factor 2x (advmame2x),Doesn''t rely on blurring like 2xSAI. fast. Factor 3x (advmame3x),Very nice high quality filter but slow. Factor 2x (hq2x),' +
    'Very nice high quality filter but slow. Factor 3x (hq3x),Interlace filter. Tries to emulate a TV. Factor 2x (tv2x),Dot matrix effect. Factor 2x (dotmatrix)';
  DefaultValuesScummVMMusicDriver =
    'No music (null),Automatic (auto),Adlib emulation (adlib),FluidSynth MIDI emulation (fluidsynth),MT-32 emulation (mt32),PCjr emulation (only usable in SCUMM games) (pcjr),PC Speaker emulation (pcspk),' +
    'FM-TOWNS YM2612 emulation (only usable in SCUMM FM-TOWNS games) (towns),Windows MIDI (windows)';
  DefaultValuesScummVMRenderMode = 'default,CGA,EGA,Hercules green (hercGreen),Hercules amber (hercAmber),Amiga';
  DefaultValuesScummVMPlatform = 'auto,2gs,3do,acorn,amiga,atari,c64,fmtowns,mac,nes,pc,pce,segacd,windows';

type
  TGameProfile = class
  private
    FIni: TMemIniFile;
  public
    Name: string;
    Icon: string; // [ExtraInfo] Icon (path or file name in IconLibrary)
    Genre: string;
    Developer: string;
    Publisher: string;
    Year: Integer;
    Favorite: Boolean;
    Notes: string;
    WWWNames: array[1..9] of string;  // [ExtraInfo] WWWName..WWW9Name
    WWWLinks: array[1..9] of string;  // [ExtraInfo] WWW..WWW9
    GameExe: string;
    GameParameters: string;
    GameExeMD5: string;
    SetupExe: string;
    SetupParameters: string;
    SetupExeMD5: string;
    DataDir: string;
    CaptureDir: string;
    Machine: string;
    GlideEnabled: Boolean;
    Language: string;
    CustomDOSBoxDir: string; // [dosbox] DOSBoxDirectory ('default' = global)
    // DOSBox-0 binding (oracle Game fields, GameDBUnit NR_*):
    KeyboardLayout: string;       // [dos] keyboardlayout ('default' = global)
    Codepage: string;             // [dos] codepage ('default' = global)
    CustomKeyMappingFile: string; // [sdl] mapperfile ('default' = global)
    CustomDOSBoxLanguage: string; // [sdl] DOSBoxlanguage ('default' = global)
    CustomSettings: string;       // [Extra] CustomSettings (multiline, decoded)
    LastOpenTab: Integer;         // [Extra] Tab (oracle NR_LastOpenTab, classic editor)
    ProfileMode: string;          // [Extra] ProfileMode (DOSBox/ScummVM/Windows)
    // [Extra] ExtraExe<N> = 'Name;Path', ExtraParameter<N> (oracle 0..49)
    ExtraPrgFile: array[0..49] of string;
    ExtraPrgFileParameter: array[0..49] of string;
    // ScummVM (oracle GameDBUnit [ScummVM] section; ScummVMUnit reads them
    // from FIni passthrough, these fields are a mirror for the editor)
    ScummVMGameName: string;
    ScummVMGamePath: string;
    ScummVMGameZipFile: string;
    ScummVMFilter: string;
    ScummVMRenderMode: string;
    ScummVMAutosave: Integer;
    ScummVMLanguage: string;
    ScummVMMusicVolume: Integer;
    ScummVMSpeechVolume: Integer;
    ScummVMSFXVolume: Integer;
    ScummVMMIDIGain: Integer;
    ScummVMSampleRate: Integer;
    ScummVMMusicDriver: string;
    ScummVMNativeMT32: Boolean;
    ScummVMEnableGS: Boolean;
    ScummVMMultiMIDI: Boolean;
    ScummVMTalkSpeed: Integer;
    ScummVMSpeechMute: Boolean;
    ScummVMSubtitles: Boolean;
    ScummVMSavePath: string;
    ScummVMConfirmExit: Boolean;
    ScummVMCDROM: Integer;
    ScummVMJoystickNum: Integer;
    ScummVMAltIntro: Boolean;
    ScummVMGFXDetails: Integer;
    ScummVMMusicMute: Boolean;
    ScummVMObjectLabels: Boolean;
    ScummVMReverseStereo: Boolean;
    ScummVMSFXMute: Boolean;
    ScummVMWalkspeed: Integer;
    ScummVMExtraPath: string;
    ScummVMPlatform: string;
    ScummVMParameters: string;
    // DOSBox extended sections (oracle GameDBUnit [vga]/[printer]/
    // [ne2000]/[Innova]/[render] TextModeLines)
    VGAChipset: string;
    VideoRam: Integer;
    PixelShader: string;
    TextModeLines: Integer;
    PrinterEnabled: Boolean;
    PrinterResolution: Integer;
    PaperWidth: Integer;
    PaperHeight: Integer;
    PrinterOutput: string;
    PrinterMultipage: Boolean;
    NE2000Enabled: Boolean;
    NE2000Base: string;
    NE2000IRQ: Integer;
    NE2000MAC: string;
    NE2000RealInterface: string;
    InnovaEnabled: Boolean;
    InnovaRate: Integer;
    InnovaBase: string;
    InnovaQuality: Integer;
    // DosBox / sound
    Fullscreen: Boolean;
    WindowResolution: string;
    FullscreenResolution: string;
    Output: string;
    Core: string;
    Cycles: string;
    Memory: string;
    SBType: string;
    Autoexec: string;
    // [Extra] BootImage / Finalization / Override* / ExtraDirs and [dos] mouse
    AutoexecBootImage: string;
    AutoexecFinalization: string;
    AutoexecOverridegamestart: Boolean;
    AutoexecOverrideMount: Boolean;
    ExtraDirs: string;
    SwapMouseButtons: Boolean;
    Force2ButtonMouseMode: Boolean;
    // Persistence
    ProfileFile: string;   // full path to .prof on disk ('' if new)
    BaseDir: string;       // folder relative to which relative paths are resolved
    Mounts: TStringList;   // raw mount lines from [Extra] 0..9
    constructor Create;
    destructor Destroy; override;
    function Clone: TGameProfile;
    function LoadFromFile(const AFileName: string): Boolean;
    function SaveToFile(const AFileName: string): Boolean;
    function ResolvePath(const APath: string): string;
    // Access to stored .prof values (for DosBoxUnit, like TGame fields in the original)
    function IniReadString(const Section, Key, ADefault: string): string;
    function IniReadInteger(const Section, Key: string; ADefault: Integer): Integer;
    function IniReadBool(const Section, Key: string; ADefault: Boolean): Boolean;
  end;

  function CreateDemoProfiles: TList;
  procedure FreeProfiles(AList: TList);
  { Loads all *.prof from the folder (sorted by file name), returns the count }
  function LoadProfilesFromFolder(const ADir: string; AList: TList): Integer;
  { ENCODE/DECODE as in the original (CommonTools StringListToString) }
  function EncodeMultiline(const S: string): string;
  function DecodeMultiline(const S: string): string;
  { Lists from oracle GameDBUnit (DefaultValues* constants above):
    split by comma; selection per oracle FormShow logic }
  procedure SplitCommaList(const S: string; Items: TStrings);
  { Mode 0 = keyboard layout (exact match or code in parentheses,
    e.g. 'US' -> 'US (US)'); Mode 1 = codepage (exact or prefix
    before the parenthesis, e.g. '852' -> '852 (Latin-2 ...)'). -1 if none. }
  function ComboIndexForValue(Items: TStrings; const Value: string;
    AMode: Integer): Integer;

implementation

function ParentDirOf(const D: string): string;
var
  S: string;
begin
  S := D;
  while (Length(S) > 1) and (S[Length(S)] = PathDelim) do
    SetLength(S, Length(S) - 1);
  Result := ExtractFilePath(S);
end;

{ Original .prof files are ANSI (CP1252); LCL/GTK expects UTF-8
  (otherwise Pango warnings and corrupted characters). If the string is not valid
  UTF-8, we convert it CP1252 -> UTF-8. }
function FixUTF8(const S: string): string;
var
  i, b, cp: Integer;
  Valid: Boolean;
  Cp1252High: array[$80..$9F] of Integer = (
    $20AC, $0081, $201A, $0192, $201E, $2026, $2020, $2021,
    $02C6, $2030, $0160, $2039, $0152, $008D, $017D, $008F,
    $0090, $2018, $2019, $201C, $201D, $2022, $2013, $2014,
    $02DC, $2122, $0161, $203A, $0153, $009D, $017E, $0178);

  procedure AppendCP(CP: Integer);
  begin
    if CP < $80 then
      Result := Result + Chr(CP)
    else if CP < $800 then
      Result := Result + Chr($C0 or (CP shr 6)) + Chr($80 or (CP and $3F))
    else
      Result := Result + Chr($E0 or (CP shr 12)) + Chr($80 or ((CP shr 6) and $3F)) +
        Chr($80 or (CP and $3F));
  end;

begin
  Valid := True;
  i := 1;
  while i <= Length(S) do
  begin
    b := Ord(S[i]);
    if b < $80 then
      Inc(i)
    else if (b >= $C2) and (b <= $DF) then
    begin
      if (i + 1 > Length(S)) or ((Ord(S[i + 1]) and $C0) <> $80) then Valid := False;
      Inc(i, 2);
    end
    else if (b >= $E0) and (b <= $EF) then
    begin
      if (i + 2 > Length(S)) or ((Ord(S[i + 1]) and $C0) <> $80) or
         ((Ord(S[i + 2]) and $C0) <> $80) then Valid := False;
      Inc(i, 3);
    end
    else if (b >= $F0) and (b <= $F4) then
    begin
      if i + 3 > Length(S) then Valid := False;
      Inc(i, 4);
    end
    else
    begin
      Valid := False;
      Break;
    end;
    if not Valid then Break;
  end;
  if Valid then
  begin
    Result := S;
    Exit;
  end;
  Result := '';
  for i := 1 to Length(S) do
  begin
    b := Ord(S[i]);
    if b < $80 then
      cp := b
    else if b <= $9F then
      cp := Cp1252High[b]
    else
      cp := b;
    AppendCP(cp);
  end;
end;

function EncodeMultiline(const S: string): string;
var
  i: Integer;
begin
  Result := '';
  for i := 1 to Length(S) do
    if S[i] < #32 then
      Result := Result + '[' + IntToStr(Ord(S[i])) + ']'
    else
      Result := Result + S[i];
end;

function DecodeMultiline(const S: string): string;
var
  T, Rest: string;
  I, J, Code: Integer;
begin
  T := '';
  Rest := S;
  while Rest <> '' do
  begin
    I := Pos('[', Rest);
    if I = 0 then
    begin
      T := T + Rest;
      Rest := '';
      Continue;
    end;
    T := T + Copy(Rest, 1, I - 1);
    Rest := Copy(Rest, I + 1, MaxInt);
    I := Pos(']', Rest);
    if I = 0 then
    begin
      T := T + '[' + Rest;
      Rest := '';
      Continue;
    end;
    if (not TryStrToInt(Copy(Rest, 1, I - 1), Code)) or (Code < 0) or (Code > 255) then
    begin
      T := T + '[';
      Continue;
    end;
    T := T + Chr(Code);
    Rest := Copy(Rest, I + 1, MaxInt);
  end;
  J := Length(T);
  while (J > 0) and (T[J] in [#10, #13]) do
  begin
    T := Copy(T, 1, J - 1);
    Dec(J);
  end;
  Result := T;
end;

procedure SplitCommaList(const S: string; Items: TStrings);
var
  i: Integer;
begin
  Items.Clear;
  Items.Delimiter := ',';
  Items.StrictDelimiter := True;
  Items.DelimitedText := S;
  for i := 0 to Items.Count - 1 do
    Items[i] := Trim(Items[i]);
end;

function ComboIndexForValue(Items: TStrings; const Value: string;
  AMode: Integer): Integer;
var
  i, P: Integer;
  T, V: string;
begin
  Result := -1;
  V := Trim(Value);
  for i := 0 to Items.Count - 1 do
  begin
    T := Items[i];
    if SameText(Trim(T), V) then
    begin
      Result := i;
      Exit;
    end;
    P := Pos('(', T);
    if P > 0 then
    begin
      if AMode = 0 then
      begin
        T := Copy(T, P + 1, MaxInt);
        P := Pos(')', T);
        if P > 0 then
          T := Trim(Copy(T, 1, P - 1));
        if SameText(Trim(T), V) then
        begin
          Result := i;
          Exit;
        end;
      end
      else if SameText(Trim(Copy(T, 1, P - 1)), V) then
      begin
        Result := i;
        Exit;
      end;
    end;
  end;
end;

constructor TGameProfile.Create;
begin
  inherited Create;
  Year := 0;
  Favorite := False;
  Fullscreen := True;
  WindowResolution := '640x480';
  FullscreenResolution := '640x480';
  Output := 'opengl';
  Core := 'auto';
  Cycles := 'auto';
  Memory := '16';
  SBType := 'sb16';
  Machine := 'svga_s3';
  GlideEnabled := True;
  CustomDOSBoxDir := 'default';
  KeyboardLayout := 'default';
  Codepage := 'default';
  CustomKeyMappingFile := 'default';
  CustomDOSBoxLanguage := 'default';
  CustomSettings := '';
  VGAChipset := '3s';
  VideoRam := 2048;
  PixelShader := 'none';
  TextModeLines := 25;
  PrinterResolution := 360;
  PaperWidth := 85;
  PaperHeight := 110;
  PrinterOutput := 'ps';
  NE2000Base := '300';
  NE2000IRQ := 3;
  NE2000MAC := 'AC:DE:48:88:99:AA';
  InnovaRate := 22050;
  InnovaBase := '280';
  ScummVMFilter := '2x';
  ScummVMAutosave := 300;
  ScummVMMusicVolume := 192;
  ScummVMSpeechVolume := 192;
  ScummVMSFXVolume := 192;
  ScummVMMIDIGain := 100;
  ScummVMSampleRate := 22050;
  ScummVMMusicDriver := 'auto';
  ScummVMTalkSpeed := 60;
  ScummVMSubtitles := True;
  ScummVMGFXDetails := 3;
  ScummVMWalkspeed := 2;
  AutoexecBootImage := '';
  AutoexecFinalization := '';
  AutoexecOverridegamestart := False;
  AutoexecOverrideMount := False;
  ExtraDirs := '';
  SwapMouseButtons := False;
  Force2ButtonMouseMode := False;
  Mounts := TStringList.Create;
  FIni := nil;
end;

destructor TGameProfile.Destroy;
begin
  Mounts.Free;
  if FIni <> nil then FIni.Free;
  inherited Destroy;
end;

function TGameProfile.Clone: TGameProfile;
var
  i: Integer;
begin
  Result := TGameProfile.Create;
  Result.Name := Name;
  Result.Icon := Icon;
  Result.Genre := Genre;
  Result.Developer := Developer;
  Result.Publisher := Publisher;
  Result.Year := Year;
  Result.Favorite := Favorite;
  Result.Notes := Notes;
  Result.WWWNames := WWWNames;
  Result.WWWLinks := WWWLinks;
  Result.GameExe := GameExe;
  Result.GameParameters := GameParameters;
  Result.GameExeMD5 := GameExeMD5;
  Result.SetupExe := SetupExe;
  Result.SetupExeMD5 := SetupExeMD5;
  Result.SetupParameters := SetupParameters;
  Result.DataDir := DataDir;
  Result.CaptureDir := CaptureDir;
  Result.Machine := Machine;
  Result.GlideEnabled := GlideEnabled;
  Result.Language := Language;
  Result.CustomDOSBoxDir := CustomDOSBoxDir;
  Result.KeyboardLayout := KeyboardLayout;
  Result.Codepage := Codepage;
  Result.CustomKeyMappingFile := CustomKeyMappingFile;
  Result.CustomDOSBoxLanguage := CustomDOSBoxLanguage;
  Result.CustomSettings := CustomSettings;
  Result.LastOpenTab := LastOpenTab;
  Result.ProfileMode := ProfileMode;
  for i := 0 to 49 do
  begin
    Result.ExtraPrgFile[i] := ExtraPrgFile[i];
    Result.ExtraPrgFileParameter[i] := ExtraPrgFileParameter[i];
  end;
  Result.VGAChipset := VGAChipset;
  Result.VideoRam := VideoRam;
  Result.PixelShader := PixelShader;
  Result.TextModeLines := TextModeLines;
  Result.PrinterEnabled := PrinterEnabled;
  Result.PrinterResolution := PrinterResolution;
  Result.PaperWidth := PaperWidth;
  Result.PaperHeight := PaperHeight;
  Result.PrinterOutput := PrinterOutput;
  Result.PrinterMultipage := PrinterMultipage;
  Result.NE2000Enabled := NE2000Enabled;
  Result.NE2000Base := NE2000Base;
  Result.NE2000IRQ := NE2000IRQ;
  Result.NE2000MAC := NE2000MAC;
  Result.NE2000RealInterface := NE2000RealInterface;
  Result.InnovaEnabled := InnovaEnabled;
  Result.InnovaRate := InnovaRate;
  Result.InnovaBase := InnovaBase;
  Result.InnovaQuality := InnovaQuality;
  Result.ScummVMGameName := ScummVMGameName;
  Result.ScummVMGamePath := ScummVMGamePath;
  Result.ScummVMGameZipFile := ScummVMGameZipFile;
  Result.ScummVMFilter := ScummVMFilter;
  Result.ScummVMRenderMode := ScummVMRenderMode;
  Result.ScummVMAutosave := ScummVMAutosave;
  Result.ScummVMLanguage := ScummVMLanguage;
  Result.ScummVMMusicVolume := ScummVMMusicVolume;
  Result.ScummVMSpeechVolume := ScummVMSpeechVolume;
  Result.ScummVMSFXVolume := ScummVMSFXVolume;
  Result.ScummVMMIDIGain := ScummVMMIDIGain;
  Result.ScummVMSampleRate := ScummVMSampleRate;
  Result.ScummVMMusicDriver := ScummVMMusicDriver;
  Result.ScummVMNativeMT32 := ScummVMNativeMT32;
  Result.ScummVMEnableGS := ScummVMEnableGS;
  Result.ScummVMMultiMIDI := ScummVMMultiMIDI;
  Result.ScummVMTalkSpeed := ScummVMTalkSpeed;
  Result.ScummVMSpeechMute := ScummVMSpeechMute;
  Result.ScummVMSubtitles := ScummVMSubtitles;
  Result.ScummVMSavePath := ScummVMSavePath;
  Result.ScummVMConfirmExit := ScummVMConfirmExit;
  Result.ScummVMCDROM := ScummVMCDROM;
  Result.ScummVMJoystickNum := ScummVMJoystickNum;
  Result.ScummVMAltIntro := ScummVMAltIntro;
  Result.ScummVMGFXDetails := ScummVMGFXDetails;
  Result.ScummVMMusicMute := ScummVMMusicMute;
  Result.ScummVMObjectLabels := ScummVMObjectLabels;
  Result.ScummVMReverseStereo := ScummVMReverseStereo;
  Result.ScummVMSFXMute := ScummVMSFXMute;
  Result.ScummVMWalkspeed := ScummVMWalkspeed;
  Result.ScummVMExtraPath := ScummVMExtraPath;
  Result.ScummVMPlatform := ScummVMPlatform;
  Result.ScummVMParameters := ScummVMParameters;
  Result.Fullscreen := Fullscreen;
  Result.WindowResolution := WindowResolution;
  Result.FullscreenResolution := FullscreenResolution;
  Result.Output := Output;
  Result.Core := Core;
  Result.Cycles := Cycles;
  Result.Memory := Memory;
  Result.SBType := SBType;
  Result.Autoexec := Autoexec;
  Result.AutoexecBootImage := AutoexecBootImage;
  Result.AutoexecFinalization := AutoexecFinalization;
  Result.AutoexecOverridegamestart := AutoexecOverridegamestart;
  Result.AutoexecOverrideMount := AutoexecOverrideMount;
  Result.ExtraDirs := ExtraDirs;
  Result.SwapMouseButtons := SwapMouseButtons;
  Result.Force2ButtonMouseMode := Force2ButtonMouseMode;
  Result.BaseDir := BaseDir;
  Result.Mounts.Assign(Mounts);
  // ProfileFile intentionally stays '' - a copy must get a new file
end;

function TGameProfile.IniReadString(const Section, Key, ADefault: string): string;
begin
  if FIni = nil then
    Result := ADefault
  else
    Result := FIni.ReadString(Section, Key, ADefault);
end;

function TGameProfile.IniReadInteger(const Section, Key: string; ADefault: Integer): Integer;
begin
  if FIni = nil then
    Result := ADefault
  else
    Result := FIni.ReadInteger(Section, Key, ADefault);
end;

function TGameProfile.IniReadBool(const Section, Key: string; ADefault: Boolean): Boolean;
begin
  if FIni = nil then
    Result := ADefault
  else
    Result := FIni.ReadBool(Section, Key, ADefault);
end;

{ On case-sensitive file systems (Linux) original Windows profiles may
  have incorrect upper/lower case. If the exact name does not exist, try to
  find the actual entry in the parent folder regardless of case.
  If nothing is found, return the path unchanged. }
function CaseInsensitivePath(const FullPath: string): string;
var
  Work, Root, Part, Found, Cur, Trail, ScanDir: string;
  p: Integer;
  IsAbs, Matched: Boolean;
  SR: TSearchRec;
begin
  Result := FullPath;
  if FullPath = '' then Exit;
  if FileExists(FullPath) or DirectoryExists(FullPath) then Exit;
  // Windows drive C:/... cannot be mapped to the host file system on Linux
  if (Length(FullPath) > 2) and (FullPath[2] = ':') then Exit;
  Trail := '';
  Work := FullPath;
  while (Work <> '') and (Work[Length(Work)] = '/') do
  begin
    Trail := Trail + '/';
    Work := Copy(Work, 1, Length(Work) - 1);
  end;
  if Work = '' then Exit;
  IsAbs := Work[1] = '/';
  if IsAbs then
  begin
    Root := '/';
    Work := Copy(Work, 2, MaxInt);
  end
  else
    Root := '';
  Cur := Root;
  while Work <> '' do
  begin
    p := Pos('/', Work);
    if p = 0 then
    begin
      Part := Work;
      Work := '';
    end
    else
    begin
      Part := Copy(Work, 1, p - 1);
      Work := Copy(Work, p + 1, MaxInt);
    end;
    if Part = '' then Continue;
    if Part = '.' then Continue;
    if Part = '..' then
    begin
      Cur := ExtractFilePath(ExcludeTrailingPathDelimiter(Cur));
      Continue;
    end;
    // parent folder must exist so we can scan entries
    if Cur = '' then ScanDir := '.' else ScanDir := Cur;
    if not DirectoryExists(ScanDir) then Exit;
    Matched := False;
    Found := Part;
    if FindFirst(IncludeTrailingPathDelimiter(ScanDir) + '*', faAnyFile, SR) = 0 then
    try
      repeat
        if (SR.Name <> '.') and (SR.Name <> '..') and SameText(SR.Name, Part) then
        begin
          Found := SR.Name;
          Matched := True;
          Break;
        end;
      until FindNext(SR) <> 0;
    finally
      FindClose(SR);
    end;
    if not Matched then Exit; // component does not exist -> return original
    if Cur = '' then
      Cur := Found
    else if Cur = '/' then
      Cur := '/' + Found
    else
      Cur := IncludeTrailingPathDelimiter(Cur) + Found;
  end;
  if Cur = '' then Exit;
  Result := Cur + Trail;
end;

function TGameProfile.ResolvePath(const APath: string): string;
var
  S, B: string;
begin
  Result := '';
  if APath = '' then Exit;
  S := StringReplace(APath, '\', '/', [rfReplaceAll]);
  if (Length(S) > 1) and (S[2] = ':') then
  begin
    // Windows absolute path (e.g. C:\ULTRASND) - makes no sense on Linux,
    // leave it as it is (but still try a case-insensitive match)
    Result := CaseInsensitivePath(S);
    Exit;
  end;
  if S[1] = '/' then
  begin
    Result := CaseInsensitivePath(S);
    Exit;
  end;
  B := StringReplace(BaseDir, '\', '/', [rfReplaceAll]);
  if (B <> '') and (B[Length(B)] <> '/') then B := B + '/';
  while Copy(S, 1, 2) = './' do S := Copy(S, 3, MaxInt);
  Result := CaseInsensitivePath(B + S);
end;

function TGameProfile.LoadFromFile(const AFileName: string): Boolean;
var
  Ini: TMemIniFile;
  i, N: Integer;
begin
  Result := False;
  if not FileExists(AFileName) then Exit;
  if FIni <> nil then FreeAndNil(FIni);
  Ini := TMemIniFile.Create(AFileName);
  FIni := Ini;
  ProfileFile := AFileName;
  // BaseDir: parent of the Confs folder (as in the original: program folder)
  BaseDir := ParentDirOf(ExtractFilePath(AFileName));

  Name := Ini.ReadString('ExtraInfo', 'Name', '');
  Icon := Ini.ReadString('ExtraInfo', 'Icon', '');
  Genre := Ini.ReadString('ExtraInfo', 'Genre', '');
  Developer := Ini.ReadString('ExtraInfo', 'Developer', '');
  Publisher := Ini.ReadString('ExtraInfo', 'Publisher', '');
  Year := Ini.ReadInteger('ExtraInfo', 'Year', 0);
  Favorite := Ini.ReadBool('ExtraInfo', 'Favorite', False);
  Notes := DecodeMultiline(Ini.ReadString('ExtraInfo', 'Notes', ''));
  for i := 1 to 9 do
  begin
    if i = 1 then
    begin
      WWWNames[i] := Ini.ReadString('ExtraInfo', 'WWWName', '');
      WWWLinks[i] := Ini.ReadString('ExtraInfo', 'WWW', '');
    end
    else
    begin
      WWWNames[i] := Ini.ReadString('ExtraInfo', 'WWW' + IntToStr(i) + 'Name', '');
      WWWLinks[i] := Ini.ReadString('ExtraInfo', 'WWW' + IntToStr(i), '');
    end;
  end;
  Language := Ini.ReadString('ExtraInfo', 'Language', '');

  GameExe := Ini.ReadString('Extra', 'Exe', '');
  GameExeMD5 := Ini.ReadString('Extra', 'ExeMD5', '');
  SetupExe := Ini.ReadString('Extra', 'Setup', '');
  SetupExeMD5 := Ini.ReadString('Extra', 'SetupMD5', '');
  GameParameters := Ini.ReadString('Extra', 'GameParameters', '');
  SetupParameters := Ini.ReadString('Extra', 'SetupParameters', '');
  DataDir := Ini.ReadString('Extra', 'DataDir', '');
  ProfileMode := Ini.ReadString('Extra', 'ProfileMode', 'DOSBox');
  for i := 0 to 49 do
  begin
    ExtraPrgFile[i] := Ini.ReadString('Extra', 'ExtraExe' + IntToStr(i), '');
    ExtraPrgFileParameter[i] :=
      Ini.ReadString('Extra', 'ExtraParameter' + IntToStr(i), '');
  end;
  Autoexec := DecodeMultiline(Ini.ReadString('Extra', 'autoexec', ''));
  AutoexecBootImage := Ini.ReadString('Extra', 'BootImage', '');
  AutoexecFinalization := DecodeMultiline(Ini.ReadString('Extra', 'Finalization', ''));
  AutoexecOverridegamestart := Ini.ReadBool('Extra', 'Overridegamestart', False);
  AutoexecOverrideMount := Ini.ReadBool('Extra', 'OverrideMount', False);
  ExtraDirs := Ini.ReadString('Extra', 'ExtraDirs', '');

  Mounts.Clear;
  N := Ini.ReadInteger('Extra', 'NrOfMounts', 0);
  for i := 0 to 9 do
  begin
    if i < N then
      Mounts.Add(Ini.ReadString('Extra', IntToStr(i), ''))
    else
    begin
      // we also keep unknown mounts above NrOfMounts if they exist
      if Ini.ReadString('Extra', IntToStr(i), '') <> '' then
        Mounts.Add(Ini.ReadString('Extra', IntToStr(i), ''));
    end;
  end;

  Fullscreen := Ini.ReadBool('sdl', 'fullscreen', Fullscreen);
  WindowResolution := Ini.ReadString('sdl', 'windowresolution', WindowResolution);
  FullscreenResolution := Ini.ReadString('sdl', 'fullresolution', FullscreenResolution);
  Output := Ini.ReadString('sdl', 'output', Output);

  CaptureDir := Ini.ReadString('dosbox', 'captures', CaptureDir);
  CustomDOSBoxDir := Ini.ReadString('dosbox', 'DOSBoxDirectory', 'default');
  Memory := IntToStr(Ini.ReadInteger('dosbox', 'memsize', StrToIntDef(Memory, 16)));
  Machine := Ini.ReadString('dosbox', 'machine', Machine);
  GlideEnabled := Ini.ReadBool('glide', 'glide', True);

  Core := Ini.ReadString('cpu', 'core', Core);
  Cycles := Ini.ReadString('cpu', 'cycles', Cycles);
  SBType := Ini.ReadString('sblaster', 'sbtype', SBType);

  KeyboardLayout := Ini.ReadString('dos', 'keyboardlayout', 'default');
  Codepage := Ini.ReadString('dos', 'codepage', 'default');
  SwapMouseButtons := Ini.ReadBool('dos', 'SwapMouseButtons', False);
  Force2ButtonMouseMode := Ini.ReadBool('dos', 'Force2ButtonMouseMode', False);
  CustomKeyMappingFile := Ini.ReadString('sdl', 'mapperfile', 'default');
  CustomDOSBoxLanguage := Ini.ReadString('sdl', 'DOSBoxlanguage', 'default');
  CustomSettings := DecodeMultiline(Ini.ReadString('Extra', 'CustomSettings', ''));
  LastOpenTab := Ini.ReadInteger('Extra', 'Tab', 0);

  VGAChipset := Ini.ReadString('vga', 'svgachipset', '3s');
  VideoRam := Ini.ReadInteger('vga', 'videoram', 2048);
  PixelShader := Ini.ReadString('vga', 'PixelShader', 'none');
  TextModeLines := Ini.ReadInteger('render', 'TextModeLines', 25);
  PrinterEnabled := Ini.ReadBool('printer', 'printer', False);
  PrinterResolution := Ini.ReadInteger('printer', 'dpi', 360);
  PaperWidth := Ini.ReadInteger('printer', 'width', 85);
  PaperHeight := Ini.ReadInteger('printer', 'height', 110);
  PrinterOutput := Ini.ReadString('printer', 'printoutput', 'ps');
  PrinterMultipage := Ini.ReadBool('printer', 'multipage', False);
  NE2000Enabled := Ini.ReadBool('ne2000', 'ne2000', False);
  NE2000Base := Ini.ReadString('ne2000', 'ne2000base', '300');
  NE2000IRQ := Ini.ReadInteger('ne2000', 'ne2000irq', 3);
  NE2000MAC := Ini.ReadString('ne2000', 'macaddress', 'AC:DE:48:88:99:AA');
  NE2000RealInterface := Ini.ReadString('ne2000', 'realinterface', '');
  InnovaEnabled := Ini.ReadBool('Innova', 'Innova', False);
  InnovaRate := Ini.ReadInteger('Innova', 'rate', 22050);
  InnovaBase := Ini.ReadString('Innova', 'base', '280');
  InnovaQuality := Ini.ReadInteger('Innova', 'quality', 0);

  ScummVMGameName := Ini.ReadString('ScummVM', 'GameName', '');
  ScummVMGamePath := Ini.ReadString('ScummVM', 'GamePath', '');
  ScummVMGameZipFile := Ini.ReadString('ScummVM', 'GameZipFile', '');
  ScummVMFilter := Ini.ReadString('ScummVM', 'Filter', '2x');
  ScummVMRenderMode := Ini.ReadString('ScummVM', 'RenderMode', '');
  ScummVMAutosave := Ini.ReadInteger('ScummVM', 'AutosavePeriod', 300);
  ScummVMLanguage := Ini.ReadString('ScummVM', 'Language', '');
  ScummVMMusicVolume := Ini.ReadInteger('ScummVM', 'MusicVolume', 192);
  ScummVMSpeechVolume := Ini.ReadInteger('ScummVM', 'SpeechVolume', 192);
  ScummVMSFXVolume := Ini.ReadInteger('ScummVM', 'SFXVolume', 192);
  ScummVMMIDIGain := Ini.ReadInteger('ScummVM', 'MIDIGain', 100);
  ScummVMSampleRate := Ini.ReadInteger('ScummVM', 'SampleRate', 22050);
  ScummVMMusicDriver := Ini.ReadString('ScummVM', 'MusicDriver', 'auto');
  ScummVMNativeMT32 := Ini.ReadBool('ScummVM', 'NativeMT32', False);
  ScummVMEnableGS := Ini.ReadBool('ScummVM', 'EnableGS', False);
  ScummVMMultiMIDI := Ini.ReadBool('ScummVM', 'MultiMIDI', False);
  ScummVMTalkSpeed := Ini.ReadInteger('ScummVM', 'TalkSpeed', 60);
  ScummVMSpeechMute := Ini.ReadBool('ScummVM', 'SpeechMute', False);
  ScummVMSubtitles := Ini.ReadBool('ScummVM', 'Subtitles', True);
  ScummVMSavePath := Ini.ReadString('ScummVM', 'Savepath', '');
  ScummVMConfirmExit := Ini.ReadBool('ScummVM', 'ConfirmExit', False);
  ScummVMCDROM := Ini.ReadInteger('ScummVM', 'CDROM', 0);
  ScummVMJoystickNum := Ini.ReadInteger('ScummVM', 'JoystickNum', 0);
  ScummVMAltIntro := Ini.ReadBool('ScummVM', 'AltIntro', False);
  ScummVMGFXDetails := Ini.ReadInteger('ScummVM', 'GFXDetails', 3);
  ScummVMMusicMute := Ini.ReadBool('ScummVM', 'MusicMute', False);
  ScummVMObjectLabels := Ini.ReadBool('ScummVM', 'ObjectLabels', False);
  ScummVMReverseStereo := Ini.ReadBool('ScummVM', 'ReverseStereo', False);
  ScummVMSFXMute := Ini.ReadBool('ScummVM', 'SFXMute', False);
  ScummVMWalkspeed := Ini.ReadInteger('ScummVM', 'Walkspeed', 2);
  ScummVMExtraPath := Ini.ReadString('ScummVM', 'ExtraPath', '');
  ScummVMPlatform := Ini.ReadString('ScummVM', 'Platform', '');
  ScummVMParameters := Ini.ReadString('ScummVM', 'AdditionalParameters', '');

  Name := FixUTF8(Name);
  Icon := FixUTF8(Icon);
  Genre := FixUTF8(Genre);
  Developer := FixUTF8(Developer);
  Publisher := FixUTF8(Publisher);
  Notes := FixUTF8(Notes);
  Language := FixUTF8(Language);
  GameExe := FixUTF8(GameExe);
  SetupExe := FixUTF8(SetupExe);
  DataDir := FixUTF8(DataDir);
  Autoexec := FixUTF8(Autoexec);
  AutoexecBootImage := FixUTF8(AutoexecBootImage);
  AutoexecFinalization := FixUTF8(AutoexecFinalization);
  ExtraDirs := FixUTF8(ExtraDirs);
  CaptureDir := FixUTF8(CaptureDir);
  for i := 0 to Mounts.Count - 1 do
    Mounts[i] := FixUTF8(Mounts[i]);

  if Name = '' then
    Name := ChangeFileExt(ExtractFileName(AFileName), '');
  Result := True;
end;

function TGameProfile.SaveToFile(const AFileName: string): Boolean;
var
  Ini: TMemIniFile;
  i: Integer;
  MountToWrite: TStringList;
begin
  Result := False;
  if FIni = nil then
    FIni := TMemIniFile.Create(AFileName);
  Ini := FIni;
  // FIni is already bound to the file (during loading, or creating a new one);

  Ini.WriteString('ExtraInfo', 'Name', Name);
  Ini.WriteString('ExtraInfo', 'Icon', Icon);
  Ini.WriteString('ExtraInfo', 'Genre', Genre);
  Ini.WriteString('ExtraInfo', 'Developer', Developer);
  Ini.WriteString('ExtraInfo', 'Publisher', Publisher);
  Ini.WriteInteger('ExtraInfo', 'Year', Year);
  Ini.WriteBool('ExtraInfo', 'Favorite', Favorite);
  Ini.WriteString('ExtraInfo', 'Notes', EncodeMultiline(Notes));
  for i := 1 to 9 do
  begin
    if (WWWNames[i] <> '') or (WWWLinks[i] <> '') then
    begin
      if i = 1 then
      begin
        Ini.WriteString('ExtraInfo', 'WWWName', WWWNames[i]);
        Ini.WriteString('ExtraInfo', 'WWW', WWWLinks[i]);
      end
      else
      begin
        Ini.WriteString('ExtraInfo', 'WWW' + IntToStr(i) + 'Name', WWWNames[i]);
        Ini.WriteString('ExtraInfo', 'WWW' + IntToStr(i), WWWLinks[i]);
      end;
    end;
  end;
  if Language <> '' then
    Ini.WriteString('ExtraInfo', 'Language', Language);

  Ini.WriteString('Extra', 'Exe', GameExe);
  if GameExeMD5 <> '' then
    Ini.WriteString('Extra', 'ExeMD5', GameExeMD5);
  Ini.WriteString('Extra', 'Setup', SetupExe);
  if SetupExeMD5 <> '' then
    Ini.WriteString('Extra', 'SetupMD5', SetupExeMD5);
  Ini.WriteString('Extra', 'GameParameters', GameParameters);
  Ini.WriteString('Extra', 'SetupParameters', SetupParameters);
  Ini.WriteString('Extra', 'DataDir', DataDir);
  if ProfileMode = '' then
    Ini.WriteString('Extra', 'ProfileMode', 'DOSBox')
  else
    Ini.WriteString('Extra', 'ProfileMode', ProfileMode);
  for i := 0 to 49 do
  begin
    if Trim(ExtraPrgFile[i]) <> '' then
      Ini.WriteString('Extra', 'ExtraExe' + IntToStr(i), ExtraPrgFile[i])
    else
      Ini.DeleteKey('Extra', 'ExtraExe' + IntToStr(i));
    if Trim(ExtraPrgFileParameter[i]) <> '' then
      Ini.WriteString('Extra', 'ExtraParameter' + IntToStr(i),
        ExtraPrgFileParameter[i])
    else
      Ini.DeleteKey('Extra', 'ExtraParameter' + IntToStr(i));
  end;
  Ini.WriteString('Extra', 'autoexec', EncodeMultiline(Autoexec));
  Ini.WriteString('Extra', 'BootImage', AutoexecBootImage);
  Ini.WriteString('Extra', 'Finalization', EncodeMultiline(AutoexecFinalization));
  Ini.WriteBool('Extra', 'Overridegamestart', AutoexecOverridegamestart);
  Ini.WriteBool('Extra', 'OverrideMount', AutoexecOverrideMount);
  Ini.WriteString('Extra', 'ExtraDirs', ExtraDirs);

  MountToWrite := TStringList.Create;
  try
    MountToWrite.Assign(Mounts);
    if (MountToWrite.Count = 0) and (DataDir <> '') then
      MountToWrite.Add(DataDir + ';Drive;C;false;');
    Ini.WriteInteger('Extra', 'NrOfMounts', MountToWrite.Count);
    for i := 0 to 9 do
    begin
      if i < MountToWrite.Count then
        Ini.WriteString('Extra', IntToStr(i), MountToWrite[i])
      else
        Ini.WriteString('Extra', IntToStr(i), '');
    end;
  finally
    MountToWrite.Free;
  end;

  Ini.WriteBool('sdl', 'fullscreen', Fullscreen);
  Ini.WriteString('sdl', 'windowresolution', WindowResolution);
  Ini.WriteString('sdl', 'fullresolution', FullscreenResolution);
  Ini.WriteString('sdl', 'output', Output);

  if CaptureDir <> '' then
    Ini.WriteString('dosbox', 'captures', CaptureDir);
  if (CustomDOSBoxDir <> '') and (CustomDOSBoxDir <> 'default') then
    Ini.WriteString('dosbox', 'DOSBoxDirectory', CustomDOSBoxDir)
  else
    Ini.DeleteKey('dosbox', 'DOSBoxDirectory');
  Ini.WriteInteger('dosbox', 'memsize', StrToIntDef(Memory, 16));
  Ini.WriteString('dosbox', 'machine', Machine);
  Ini.WriteBool('glide', 'glide', GlideEnabled);

  Ini.WriteString('cpu', 'core', Core);
  Ini.WriteString('cpu', 'cycles', Cycles);
  Ini.WriteString('sblaster', 'sbtype', SBType);

  if KeyboardLayout <> '' then
    Ini.WriteString('dos', 'keyboardlayout', KeyboardLayout)
  else
    Ini.DeleteKey('dos', 'keyboardlayout');
  if Codepage <> '' then
    Ini.WriteString('dos', 'codepage', Codepage)
  else
    Ini.DeleteKey('dos', 'codepage');
  Ini.WriteBool('dos', 'SwapMouseButtons', SwapMouseButtons);
  Ini.WriteBool('dos', 'Force2ButtonMouseMode', Force2ButtonMouseMode);
  if CustomKeyMappingFile <> '' then
    Ini.WriteString('sdl', 'mapperfile', CustomKeyMappingFile)
  else
    Ini.DeleteKey('sdl', 'mapperfile');
  if CustomDOSBoxLanguage <> '' then
    Ini.WriteString('sdl', 'DOSBoxlanguage', CustomDOSBoxLanguage)
  else
    Ini.DeleteKey('sdl', 'DOSBoxlanguage');
  Ini.WriteString('Extra', 'CustomSettings', EncodeMultiline(CustomSettings));
  Ini.WriteInteger('Extra', 'Tab', LastOpenTab);

  Ini.WriteString('vga', 'svgachipset', VGAChipset);
  Ini.WriteInteger('vga', 'videoram', VideoRam);
  Ini.WriteString('vga', 'PixelShader', PixelShader);
  Ini.WriteInteger('render', 'TextModeLines', TextModeLines);
  Ini.WriteBool('printer', 'printer', PrinterEnabled);
  Ini.WriteInteger('printer', 'dpi', PrinterResolution);
  Ini.WriteInteger('printer', 'width', PaperWidth);
  Ini.WriteInteger('printer', 'height', PaperHeight);
  Ini.WriteString('printer', 'printoutput', PrinterOutput);
  Ini.WriteBool('printer', 'multipage', PrinterMultipage);
  Ini.WriteBool('ne2000', 'ne2000', NE2000Enabled);
  Ini.WriteString('ne2000', 'ne2000base', NE2000Base);
  Ini.WriteInteger('ne2000', 'ne2000irq', NE2000IRQ);
  Ini.WriteString('ne2000', 'macaddress', NE2000MAC);
  Ini.WriteString('ne2000', 'realinterface', NE2000RealInterface);
  Ini.WriteBool('Innova', 'Innova', InnovaEnabled);
  Ini.WriteInteger('Innova', 'rate', InnovaRate);
  Ini.WriteString('Innova', 'base', InnovaBase);
  Ini.WriteInteger('Innova', 'quality', InnovaQuality);

  Ini.WriteString('ScummVM', 'GameName', ScummVMGameName);
  Ini.WriteString('ScummVM', 'GamePath', ScummVMGamePath);
  Ini.WriteString('ScummVM', 'GameZipFile', ScummVMGameZipFile);
  Ini.WriteString('ScummVM', 'Filter', ScummVMFilter);
  Ini.WriteString('ScummVM', 'RenderMode', ScummVMRenderMode);
  Ini.WriteInteger('ScummVM', 'AutosavePeriod', ScummVMAutosave);
  Ini.WriteString('ScummVM', 'Language', ScummVMLanguage);
  Ini.WriteInteger('ScummVM', 'MusicVolume', ScummVMMusicVolume);
  Ini.WriteInteger('ScummVM', 'SpeechVolume', ScummVMSpeechVolume);
  Ini.WriteInteger('ScummVM', 'SFXVolume', ScummVMSFXVolume);
  Ini.WriteInteger('ScummVM', 'MIDIGain', ScummVMMIDIGain);
  Ini.WriteInteger('ScummVM', 'SampleRate', ScummVMSampleRate);
  Ini.WriteString('ScummVM', 'MusicDriver', ScummVMMusicDriver);
  Ini.WriteBool('ScummVM', 'NativeMT32', ScummVMNativeMT32);
  Ini.WriteBool('ScummVM', 'EnableGS', ScummVMEnableGS);
  Ini.WriteBool('ScummVM', 'MultiMIDI', ScummVMMultiMIDI);
  Ini.WriteInteger('ScummVM', 'TalkSpeed', ScummVMTalkSpeed);
  Ini.WriteBool('ScummVM', 'SpeechMute', ScummVMSpeechMute);
  Ini.WriteBool('ScummVM', 'Subtitles', ScummVMSubtitles);
  Ini.WriteString('ScummVM', 'Savepath', ScummVMSavePath);
  Ini.WriteBool('ScummVM', 'ConfirmExit', ScummVMConfirmExit);
  Ini.WriteInteger('ScummVM', 'CDROM', ScummVMCDROM);
  Ini.WriteInteger('ScummVM', 'JoystickNum', ScummVMJoystickNum);
  Ini.WriteBool('ScummVM', 'AltIntro', ScummVMAltIntro);
  Ini.WriteInteger('ScummVM', 'GFXDetails', ScummVMGFXDetails);
  Ini.WriteBool('ScummVM', 'MusicMute', ScummVMMusicMute);
  Ini.WriteBool('ScummVM', 'ObjectLabels', ScummVMObjectLabels);
  Ini.WriteBool('ScummVM', 'ReverseStereo', ScummVMReverseStereo);
  Ini.WriteBool('ScummVM', 'SFXMute', ScummVMSFXMute);
  Ini.WriteInteger('ScummVM', 'Walkspeed', ScummVMWalkspeed);
  Ini.WriteString('ScummVM', 'ExtraPath', ScummVMExtraPath);
  Ini.WriteString('ScummVM', 'Platform', ScummVMPlatform);
  Ini.WriteString('ScummVM', 'AdditionalParameters', ScummVMParameters);

  try
    Ini.UpdateFile;
    ProfileFile := AFileName;
    if BaseDir = '' then
      BaseDir := ParentDirOf(ExtractFilePath(AFileName));
    Result := True;
  except
    Result := False;
  end;
end;

function CompareProfileNames(Item1, Item2: Pointer): Integer;
begin
  Result := CompareText(TGameProfile(Item1).Name, TGameProfile(Item2).Name);
end;

function LoadProfilesFromFolder(const ADir: string; AList: TList): Integer;
var
  SearchRec: TSearchRec;
  Files: TStringList;
  i: Integer;
  P: TGameProfile;
begin
  Result := 0;
  Files := TStringList.Create;
  try
    if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*.prof', faAnyFile, SearchRec) = 0 then
    begin
      repeat
        Files.Add(SearchRec.Name);
      until FindNext(SearchRec) <> 0;
      FindClose(SearchRec);
    end;
    Files.Sort;
    for i := 0 to Files.Count - 1 do
    begin
      P := TGameProfile.Create;
      if P.LoadFromFile(IncludeTrailingPathDelimiter(ADir) + Files[i]) then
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
  if AList.Count > 0 then
    AList.Sort(@CompareProfileNames);
end;

function MakeProfile(const AName, AGenre, ADeveloper, APublisher: string;
  AYear: Integer; AGameExe: string; AFavorite: Boolean): TGameProfile;
begin
  Result := TGameProfile.Create;
  Result.Name := AName;
  Result.Genre := AGenre;
  Result.Developer := ADeveloper;
  Result.Publisher := APublisher;
  Result.Year := AYear;
  Result.GameExe := AGameExe;
  Result.Favorite := AFavorite;
  Result.DataDir := 'C:\Games\' + AName;
end;

function CreateDemoProfiles: TList;
begin
  Result := TList.Create;
  // Demo data for the UI phase - will be replaced by loading .prof files
  Result.Add(MakeProfile('Prince of Persia', 'Action', 'Broderbund', 'Broderbund', 1989, 'PRINCE.EXE', True));
  Result.Add(MakeProfile('Monkey Island 2', 'Adventure', 'LucasArts', 'LucasArts', 1991, 'MONKEY2.EXE', True));
  Result.Add(MakeProfile('Dune II', 'Strategy', 'Westwood', 'Virgin Games', 1992, 'DUNE2.EXE', False));
  Result.Add(MakeProfile('Wolfenstein 3D', 'Shooter', 'id Software', 'Apogee', 1992, 'WOLF3D.EXE', True));
  Result.Add(MakeProfile('Ultima VII', 'RPG', 'Origin', 'Origin', 1992, 'ULTIMA7.EXE', False));
  Result.Add(MakeProfile('DOOM', 'Shooter', 'id Software', 'id Software', 1993, 'DOOM.EXE', True));
  Result.Add(MakeProfile('Warcraft', 'Strategy', 'Blizzard', 'Blizzard', 1994, 'WAR.EXE', False));
  Result.Add(MakeProfile('Duke Nukem 3D', 'Shooter', '3D Realms', 'GT Interactive', 1996, 'DUKE3D.EXE', False));
  Result.Add(MakeProfile('Indiana Jones and the Fate of Atlantis', 'Adventure', 'LucasArts', 'LucasArts', 1992, 'ATLANTIS.EXE', False));
  Result.Add(MakeProfile('Civilization', 'Strategy', 'MicroProse', 'MicroProse', 1991, 'CIV.EXE', False));
  TGameProfile(Result[0]).Notes := 'Jordan Mechner classic.';
  TGameProfile(Result[1]).Notes := 'ScummVM profile in original.';
end;

procedure FreeProfiles(AList: TList);
var
  i: Integer;
begin
  if AList = nil then Exit;
  for i := 0 to AList.Count - 1 do
    TGameProfile(AList[i]).Free;
  AList.Free;
end;

end.
