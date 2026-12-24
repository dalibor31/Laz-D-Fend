unit ConfOptUnit;

{ ConfOpt lists - counterpart of oracle GameDBUnit TConfOpt (Settings/ConfOpt.dat):
  editable combo lists for the profile editor (suggested values per
  field) and the Default values setup page. The file stores a section per key
  (oracle section names) with 'value' = comma-separated list; a missing
  section falls back to the oracle DefaultValues* constants.
  Path: Settings/ConfOpt.dat next to the program (like oracle
  PrgDataDir+SettingsFolder+ConfOptFile). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, IniFiles;

const
  ConfOptCount = 53;

type
  TConfOpt = class
  private
    FIni: TMemIniFile;
    FFileName: string;
  public
    function IndexOfSection(const ASection: string): Integer;
    constructor Create(const AFileName: string);
    destructor Destroy; override;
    procedure Load;
    procedure Save;
    { List for a section; if the section does not exist in the file, oracle default }
    function GetList(const ASection: string): string;
    procedure SetList(const ASection, AValue: string);
    procedure ResetList(const ASection: string);
    procedure ResetAll;
    property FileName: string read FFileName;
  end;

var
  ConfOpt: TConfOpt;

procedure EnsureConfOpt;
function ConfOptFilePath: string;
{ Oracle section order (0..52) and their default lists -
  used by the Default values page }
function ConfOptSectionName(AIndex: Integer): string;
function ConfOptDefaultList(AIndex: Integer): string;

implementation

uses
  PrgSetupUnit;

const
  DefaultValuesResolutionFullscreen = 'original,320x200,320x240,640x432,640x480,720x480,800x600,1024x768,1152x864,1280x720,1280x768,1280x960,'+
    '1280x1024,1366x760,1366x768,1600x1200,1680x1050,1920x1080,1920x1200,0x0';
  DefaultValuesResolutionWindow = 'original,320x200,320x240,640x432,640x480,720x480,800x600,1024x768,1152x864,1280x720,1280x768,1280x960,'+
    '1280x1024,1366x760,1366x768,1600x1200,1920x1080,1920x1200';
  DefaultValuesJoysticks = 'none,auto,2axis,4axis,4axis_2,fcs,ch';
  DefaultValuesScale = 'No Scaling (none),Nearest neighbor upscaling with factor 2 (normal2x),'+
    'Nearest neighbor upscaling with factor 3 (normal3x),Advanced upscaling with factor 2 (advmame2x),'+
    'Advanced upscaling with factor 3 (advmame3x),high quality with factor 2 (hq2x),'+
    ' high quality with factor 3 (hq3x),2xsai (2xsai), super2xsai (super2xsai), supereagle (supereagle),'+
    'Advanced interpoling with factor 2 (advinterp2x),Advanced interpoling with factor 3 (advinterp3x),'+
    'Advanced upscaling with sharpening with factor 2 (tv2x),Advanced upscaling with sharpening with factor 3 (tv3x'+
    '),Simulates the phopsphors on a dot trio CRT with factor 2 (rgb2x),'+
    'Simulates the phopsphors on a dot trio CRT with factor 3 (rgb3x),'+
    'Nearest neighbor with black lines with factor 2 (scan2x),Nearest neighbor with black lines with factor 3 (scan'+
    '3x)';
  DefaultValueRender = 'opengl,texture,texturenb';
  DefaultValueCycles = 'auto,max,500,1000,1500,2000,2500,3000,3500,4000,4500,5000,6000,7000,8000,9000,10000,11000,12000,12000,13000,'+
    '14000,15000,16000,17000,18000,19000,20000';
  DefaultValuesVideo = 'hercules (Hercules Graphics Card),cga (Color Graphics Adapter),tandy (Tandy),pcjr (IBM PCjr),'+
    'ega (Enhanced Graphics Adapter),vgaonly (Video Graphics Array),'+
    ' svga_s3 (VESA 2.0 compatible S3 SuperVGA card), svga_et3000 (Tseng ET3000 SuperVGA card),'+
    'svga_et4000 (Tseng ET4000 SuperVGA card),svga_paradise (Paradise PVGA1A SuperVGA card),'+
    'vesa_nolfb (VESA 2.0 compatible S3 SuperVGA card),vesa_oldvbe (VESA 1.2 compatible S3 SuperVGA card)';
  DefaultValuesMemory = '1,2,4,8,16,32,63';
  DefaultValuesFrameSkip = '0,1,2,3,4,5,6,7,8,9,10';
  DefaultValuesCore = 'auto,normal,dynamic,simple';
  DefaultValuesSBlaster = 'none,sb1,sb2,sbpro1,sbpro2,sb16,gb';
  DefaultValuesOPLModes = 'auto,cms,opl2,dualopl2,opl3,none';
  DefaultValuesKeyboardLayout = 'default,none,Albania (SQ),Albania (SQ448),Argentina (LA),Armenia (HY),Australia (US),Austria (DE),'+
    'Austria (DE453),Azerbaijan (AZ),Belarus (BY),Belgium (BE),Bosnia & Herzegovina (BA),Brazil (BR),'+
    'Brazil (BR274),Bulgaria (BG),Bulgaria (BG241),Canada (CA),Canada (CA445),Canada (CF501),Chile (LA),'+
    'Colombia (LA),Croatia (HR),Czech Republic (CZ),Czech Republic (CZ243),Denmark (DK),Ecuador (LA),Estonia (EE),'+
    'Faeroe Islands (FO),Finland (FI),France (FR),France (FR120),Georgia (KA),Germany (DE),Germany (DE453),'+
    'Greece (GK),Greece (GK220),Greece (GK459),Hungary (HU),Hungary (HU208),Iceland (IS),Iceland (IS161),'+
    'Ireland (UK),Ireland (UK168),Italy (IT),Italy (IT142),Kazakhstan (KK),Kyrgyzstan (KY),'+
    'Latin-American-Spanish (LA),Latvia (LV),Latvia (LV455),Lithuania (LT),Lithuania (LT210),Lithuania (LT211),'+
    'Lithuania (LT221),Lithuania (LT456),Macedonia (MK),Malta (MT),Malta (MT47),Mexico (LA),Mongolia (MN),'+
    'Netherlands (NL),New Zealand (US),Norway (NO),Philippines (PH),Poland (PL),Poland (PL214),Portugal (PO),'+
    'Romania (RO),Romania (RO446),Russia (RU),Russia (RU443),Serbia & Montenegro (SR),Serbia & Montenegro (SR450),'+
    'Slovakia (SK),Slovenia (SI),South Africa (US),Spain (ES),Sweden (SV),Switzerland - French (SF),'+
    'Switzerland - German (SD),Turkmenistan (TM),Turkey (TR),Turkey (TR440),Ukraine (UA),Ukraine (UA465),'+
    'United Kingdom (UK),United Kingdom (UK168),US (US),US International (UX),US Dvorak (DV),'+
    'US Left-Hand Dvorak (LH),US Right-Hand Dvorak (RH),Uzbekistan (UZ),Venezuela (LA),Yugoslavia (YU)';
  DefaultValuesCodepage = 'default,113 (Yugoslavian),437 (United States),667 (Polish),668 (Polish),737 (Greek-2),770 (Baltic),'+
    '771 (Lithuanian and Russian KBL),772 (Lithuanian and Russian),773 (Latin-7 Baltic - old standard),'+
    '774 (Lithuanian),775 (Latin-7 Baltic),777 (Accented Lithuanian),778 (Accented Lithuanian),'+
    '790 (Polish Mazovia),808 (Cyrillic-2 with Euro),848 (Cyrillic Ukrainian with Euro),'+
    '849 (Cyrillic Belarusian with Euro),850 (Latin-1),851 (Greek),852 (Latin-2 Eastern European),'+
    '853 (Latin-3 Southern European),855 (Cyrillic-1),857 (Latin-5 Turkish),858 (Latin-1 with Euro),859 (Latin-9';
  DefaultValuesReportedDOSVersion = 'default,6.22,6.2,6.0,5.0,4.0,3.3';
  DefaultValuesMIDIDevice = 'default,alsa,oss,win32,coreaudio,none';
  DefaultValuesBlocksize = '512,1024,2048,3072,4096,8192';
  DefaultValuesCyclesDown = '20,50,100,500,1000,2000,5000,10000';
  DefaultValuesCyclesUp = '20,50,100,500,1000,2000,5000,10000';
  DefaultValuesDMA = '0,1,3,5,6,7';
  DefaultValuesDMA1 = '0,1,3,5,6,7';
  DefaultValuesGUSBase = '220,240,260,280,2a0,2c0,2e0,300';
  DefaultValuesGUSRate = '8000,11025,22050,32000,44100,48000,49716';
  DefaultValuesHDMA = '0,1,3,5,6,7';
  DefaultValuesIRQ = '3,5,7,10,11';
  DefaultValuesIRQ1 = '3,5,7,10,11';
  DefaultValuesMPU401 = 'none,intelligent,uart';
  DefaultValuesOPLRate = '8000,11025,22050,32000,44100,48000,49716';
  DefaultValuesPCRate = '8000,11025,22050,32000,44100,48000,49716';
  DefaultValuesRate = '8000,11025,22050,32000,44100,48000,49716';
  DefaultValuesSBBase = '220,240,260,280,2a0,2c0,2e0,300';
  DefaultValuesMouseSensitivity = '10,20,30,40,50,60,70,80,90,100,125,150,175,200,250,300,350,400,450,500,550,600,700,800,900,1000';
  DefaultValuesTandyRate = '8000,11025,16000,22050,32000,44100,48000,49716';
  DefaultValuesScummVMFilter = 'No filtering. no scaling. Fastest (1x),No filtering. factor 2x. default for non 640x480 games (2x),'+
    'No filtering. factor 3x (3x),2xSAI filter. factor 2x (2xsai),Enhanced 2xSAI filtering. factor 2x (super2xsai),'+
    'Less blurry than 2xSAI but slower. Factor 2x (supereagle),Doesn''t rely on blurring like 2xSAI. fast. Factor 2x'+
    ' (advmame2x),Doesn''t rely on blurring like 2xSAI. fast. Factor 3x (advmame3x),'+
    'Very nice high quality filter but slow. Factor 2x (hq2x),Very nice high quality filter but slow. Factor 3x (hq'+
    '3x),Interlace filter. Tries to emulate a TV. Factor 2x (tv2x),Dot matrix effect. Factor 2x (dotmatrix)';
  DefaultValuesScummVMMusicDriver = 'No music (null),Automatic (auto),Adlib emulation (adlib),FluidSynth MIDI emulation (fluidsynth),'+
    'MT-32 emulation (mt32),PCjr emulation (only usable in SCUMM games) (pcjr),PC Speaker emulation (pcspk),'+
    'FM-TOWNS YM2612 emulation (only usable in SCUMM FM-TOWNS games) (towns),Windows MIDI (windows)';
  DefaultValuesVGAChipsets = 's3,et4000,et4000new,et3000,pvga1a,none';
  DefaultValuesVGAVideoRAM = '512,1024,2048,4096,8192';
  DefaultValuesScummVMRenderMode = 'default,CGA,EGA,Hercules green (hercGreen),Hercules amber (hercAmber),Amiga';
  DefaultValuesScummVMPlatform = 'auto,2gs,3do,acorn,amiga,atari,c64,fmtowns,mac,nes,pc,pce,segacd,windows';
  DefaultValuesScummVMLanguages = 'maniac:en-de-fr-it-es,zak:en-de-fr-it-es,dig_jp-zh-kr,comi:en-de-fr-it-pt-es-jp-zh-kr,'+
    'sky:gb-en-de-fr-it-pt-es-se,sword1:en-de-fr-it-es-pt-cz,simon1:en-de-fr-it-es-hb-pl-ru,'+
    'simon2:en-de-fr-it-es-hb-pl-ru';
  DefaultValuesCPUType = 'auto,386,386_slow,486_slow,pentium_slow,386_prefetch';
  DefaultValuesOplEmu = 'default,compat,fast,old';
  DefaultValuesGlideEmulation = 'false,true,emu';
  DefaultValuesGlideEmulationPort = '400,500,600';
  DefaultValuesGlideEmulationLFB = 'full,read,write,none';
  DefaultValuesInnovaEmulationSampleRate = '44100,48000,32000,22050,16000,11025,8000,49716';
  DefaultValuesInnovaEmulationBaseAddress = '240,220,260,280,2a0,2c0,2e0,300';
  DefaultValuesInnovaEmulationQuality = '0,1,2,3';
  DefaultValuesNE2000EmulationBaseAddress = '300,400,500';
  DefaultValuesNE2000EmulationInterrupt = '3,5,7,10,11';
  DefaultValuesMT32ReverbMode = '0,1,2,3,auto';
  DefaultValuesMT32ReverbTime = '0,1,2,3,4,5,6,7';
  DefaultValuesMT32ReverbLevel = '0,1,2,3,4,5,6,7';
  ConfOptSections: array[0..52] of string = (
    'resolution',
    'resolutionWindow',
    'joysticks',
    'scale',
    'render',
    'cycles',
    'video',
    'memory',
    'frameskip',
    'core',
    'sblaster',
    'oplmode',
    'keyboardlayout',
    'codepage',
    'ReportedDOSVersion',
    'MIDIDevice',
    'Blocksize',
    'CyclesDown',
    'CyclesUp',
    'DMA',
    'DMA1',
    'GUSBase',
    'GUSRate',
    'HDMA',
    'IRQ',
    'IRQ1',
    'MPU401',
    'OPLRate',
    'PCRate',
    'Rate',
    'SBBase',
    'MouseSensitivity',
    'TandyRate',
    'ScummVMFilter',
    'ScummVMMusicDriver',
    'VGAChipsets',
    'VGAVideoRAM',
    'ScummVMRenderMode',
    'ScummVMPlatform',
    'ScummVMLanguages',
    'CPUType',
    'SBOplEmu',
    'GlideEmulation',
    'GlideEmulationPort',
    'GlideEmulationLFB',
    'InnovaEmulationSampleRate',
    'InnovaEmulationBaseAddress',
    'InnovaEmulationQuality',
    'NE2000EmulationBaseAddress',
    'NE2000EmulationInterrupt',
    'MT32ReverbMode',
    'MT32ReverbTime',
    'MT32ReverbLevel'
  );

function ConfOptSectionName(AIndex: Integer): string;
begin
  if (AIndex >= 0) and (AIndex <= 52) then
    Result := ConfOptSections[AIndex]
  else
    Result := '';
end;

function ConfOptDefaultList(AIndex: Integer): string;
begin
  case AIndex of
    0: Result := DefaultValuesResolutionFullscreen;
    1: Result := DefaultValuesResolutionWindow;
    2: Result := DefaultValuesJoysticks;
    3: Result := DefaultValuesScale;
    4: Result := DefaultValueRender;
    5: Result := DefaultValueCycles;
    6: Result := DefaultValuesVideo;
    7: Result := DefaultValuesMemory;
    8: Result := DefaultValuesFrameSkip;
    9: Result := DefaultValuesCore;
    10: Result := DefaultValuesSBlaster;
    11: Result := DefaultValuesOPLModes;
    12: Result := DefaultValuesKeyboardLayout;
    13: Result := DefaultValuesCodepage;
    14: Result := DefaultValuesReportedDOSVersion;
    15: Result := DefaultValuesMIDIDevice;
    16: Result := DefaultValuesBlocksize;
    17: Result := DefaultValuesCyclesDown;
    18: Result := DefaultValuesCyclesUp;
    19: Result := DefaultValuesDMA;
    20: Result := DefaultValuesDMA1;
    21: Result := DefaultValuesGUSBase;
    22: Result := DefaultValuesGUSRate;
    23: Result := DefaultValuesHDMA;
    24: Result := DefaultValuesIRQ;
    25: Result := DefaultValuesIRQ1;
    26: Result := DefaultValuesMPU401;
    27: Result := DefaultValuesOPLRate;
    28: Result := DefaultValuesPCRate;
    29: Result := DefaultValuesRate;
    30: Result := DefaultValuesSBBase;
    31: Result := DefaultValuesMouseSensitivity;
    32: Result := DefaultValuesTandyRate;
    33: Result := DefaultValuesScummVMFilter;
    34: Result := DefaultValuesScummVMMusicDriver;
    35: Result := DefaultValuesVGAChipsets;
    36: Result := DefaultValuesVGAVideoRAM;
    37: Result := DefaultValuesScummVMRenderMode;
    38: Result := DefaultValuesScummVMPlatform;
    39: Result := DefaultValuesScummVMLanguages;
    40: Result := DefaultValuesCPUType;
    41: Result := DefaultValuesOplEmu;
    42: Result := DefaultValuesGlideEmulation;
    43: Result := DefaultValuesGlideEmulationPort;
    44: Result := DefaultValuesGlideEmulationLFB;
    45: Result := DefaultValuesInnovaEmulationSampleRate;
    46: Result := DefaultValuesInnovaEmulationBaseAddress;
    47: Result := DefaultValuesInnovaEmulationQuality;
    48: Result := DefaultValuesNE2000EmulationBaseAddress;
    49: Result := DefaultValuesNE2000EmulationInterrupt;
    50: Result := DefaultValuesMT32ReverbMode;
    51: Result := DefaultValuesMT32ReverbTime;
    52: Result := DefaultValuesMT32ReverbLevel;
  else
    Result := '';
  end;
end;

function ConfOptFilePath: string;
begin
  Result := FindProgramDir + 'Settings' + PathDelim + 'ConfOpt.dat';
end;

procedure EnsureConfOpt;
begin
  if ConfOpt = nil then
  begin
    ConfOpt := TConfOpt.Create(ConfOptFilePath);
    ConfOpt.Load;
  end;
end;

constructor TConfOpt.Create(const AFileName: string);
begin
  inherited Create;
  FFileName := AFileName;
  FIni := TMemIniFile.Create(AFileName);
end;

destructor TConfOpt.Destroy;
begin
  FIni.Free;
  inherited Destroy;
end;

function TConfOpt.IndexOfSection(const ASection: string): Integer;
var
  i: Integer;
begin
  Result := -1;
  for i := 0 to 52 do
    if SameText(ConfOptSections[i], ASection) then
    begin
      Result := i;
      Exit;
    end;
end;

procedure TConfOpt.Load;
var
  i: Integer;
  S: string;
begin
  { Fill in missing sections with oracle defaults (like oracle
    CacheAllStrings with AddStringRec defaults) }
  for i := 0 to 52 do
  begin
    S := FIni.ReadString(ConfOptSections[i], 'value', '');
    if S = '' then
      FIni.WriteString(ConfOptSections[i], 'value', ConfOptDefaultList(i));
  end;
end;

procedure TConfOpt.Save;
begin
  ForceDirectories(ExtractFilePath(FFileName));
  FIni.UpdateFile;
end;

function TConfOpt.GetList(const ASection: string): string;
var
  Idx: Integer;
begin
  Result := FIni.ReadString(ASection, 'value', '');
  if Result = '' then
  begin
    Idx := IndexOfSection(ASection);
    if Idx >= 0 then
      Result := ConfOptDefaultList(Idx);
  end;
end;

procedure TConfOpt.SetList(const ASection, AValue: string);
begin
  FIni.WriteString(ASection, 'value', AValue);
end;

procedure TConfOpt.ResetList(const ASection: string);
var
  Idx: Integer;
begin
  Idx := IndexOfSection(ASection);
  if Idx >= 0 then
    SetList(ASection, ConfOptDefaultList(Idx));
end;

procedure TConfOpt.ResetAll;
var
  i: Integer;
begin
  for i := 0 to 52 do
    SetList(ConfOptSections[i], ConfOptDefaultList(i));
end;

end.

