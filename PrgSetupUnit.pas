unit PrgSetupUnit;

{ Podešavanja programa - pandan originalnom PrgSetupUnit.pas.
  Cuvaju se u INI fajlu (kod nas LazDFend.ini u korijenu programa;
  original: DFend.ini prema operation mode-u) sa istim imenima
  sekcija/kljuceva kao u originalu:
    [ProgramSets] Location        - DOSBoxSettings[0].DosBoxDir
                                    (kod nas: exe ili folder emulatora;
                                     prazno = bundlovani DOSBox Staging)
    [ProgramSets] ScummVMPath
    [ProgramSets] DefGameLoc      - podrazumijevani folder igara
    [ProgramSets] DefDataLoc
    [ProgramSets] CaptureDefaultPath
    [ProgramSets] LanguageFile
    [ProgramSets] ShowFilterTree / ShowSearchBox / ShowThumbNails
    [ProgramSets] AskBeforeDelete
  Nepoznati kljucevi u fajlu se cuvaju (TMemIniFile). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, IniFiles;

type
  TPrgSetup = class
  private
    FIni: TMemIniFile;
    FFileName: string;
  public
    DOSBoxLocation: string;
    ScummVMPath: string;
    GamesDir: string;
    DefaultDataDir: string;
    CaptureDefaultPath: string;
    LanguageFile: string;
    ShowFilterTree: Boolean;
    ShowSearchBox: Boolean;
    ShowThumbNails: Boolean;
    AskBeforeDelete: Boolean;
    constructor Create(const AFileName: string);
    destructor Destroy; override;
    procedure Load;
    procedure Save;
    property FileName: string read FFileName;
  end;

var
  PrgSetup: TPrgSetup;

{ Pronalazi folder programa (korijen projekta sa DOSBoxStaging/),
  odnosno folderu exe-a ako ga nema }
function FindProgramDir: string;
procedure EnsurePrgSetup;

implementation

function FindProgramDir: string;
var
  Dir: string;
  i: Integer;
begin
  Result := '';
  Dir := ExtractFilePath(ParamStr(0));
  for i := 0 to 5 do
  begin
    if DirectoryExists(Dir + 'DOSBoxStaging') then
    begin
      Result := Dir;
      Exit;
    end;
    Dir := Dir + '..' + PathDelim;
  end;
  if DirectoryExists(GetCurrentDir + PathDelim + 'DOSBoxStaging') then
    Result := IncludeTrailingPathDelimiter(GetCurrentDir)
  else
    Result := ExtractFilePath(ParamStr(0));
end;

procedure EnsurePrgSetup;
begin
  if PrgSetup = nil then
  begin
    PrgSetup := TPrgSetup.Create(FindProgramDir + 'LazDFend.ini');
    // DOSBoxStaging pronadjen preko uspona: exe je u lib/<cpu>-<os>/,
    // pa je FindProgramDir vratio relativni ".." put; normalizuj preko cwd-a
    // (Create vec cita fajl po toj putanji, sto radi na svim platformama)
    PrgSetup.Load;
  end;
end;

constructor TPrgSetup.Create(const AFileName: string);
begin
  inherited Create;
  FFileName := AFileName;
  FIni := TMemIniFile.Create(AFileName);
  DOSBoxLocation := '';
  ScummVMPath := '';
  GamesDir := '';
  DefaultDataDir := '';
  CaptureDefaultPath := '.\Capture\';
  LanguageFile := 'English.ini';
  ShowFilterTree := True;
  ShowSearchBox := True;
  ShowThumbNails := True;
  AskBeforeDelete := True;
end;

destructor TPrgSetup.Destroy;
begin
  FIni.Free;
  inherited Destroy;
end;

procedure TPrgSetup.Load;
var
  HomeDir, BaseDir: string;
begin
  DOSBoxLocation := FIni.ReadString('ProgramSets', 'Location', '');
  ScummVMPath := FIni.ReadString('ProgramSets', 'ScummVMPath', '');
  GamesDir := FIni.ReadString('ProgramSets', 'DefGameLoc', '');
  if GamesDir = '' then
  begin
    HomeDir := GetEnvironmentVariable('HOME');
    if (HomeDir <> '') and DirectoryExists(HomeDir + PathDelim + 'DOS' + PathDelim + 'VirtualHD') then
      GamesDir := HomeDir + PathDelim + 'DOS' + PathDelim + 'VirtualHD' + PathDelim
    else
    begin
      BaseDir := ExtractFilePath(FFileName);
      GamesDir := BaseDir + 'VirtualHD' + PathDelim;
    end;
  end;
  DefaultDataDir := FIni.ReadString('ProgramSets', 'DefDataLoc', '');
  if DefaultDataDir = '' then
    DefaultDataDir := ExtractFilePath(FFileName) + 'GameData' + PathDelim;
  CaptureDefaultPath := FIni.ReadString('ProgramSets', 'CaptureDefaultPath', CaptureDefaultPath);
  LanguageFile := FIni.ReadString('ProgramSets', 'LanguageFile', LanguageFile);
  ShowFilterTree := FIni.ReadBool('ProgramSets', 'ShowFilterTree', True);
  ShowSearchBox := FIni.ReadBool('ProgramSets', 'ShowSearchBox', True);
  ShowThumbNails := FIni.ReadBool('ProgramSets', 'ShowThumbNails', True);
  AskBeforeDelete := FIni.ReadBool('ProgramSets', 'AskBeforeDelete', True);
end;

procedure TPrgSetup.Save;
begin
  FIni.WriteString('ProgramSets', 'Location', DOSBoxLocation);
  FIni.WriteString('ProgramSets', 'ScummVMPath', ScummVMPath);
  FIni.WriteString('ProgramSets', 'DefGameLoc', GamesDir);
  FIni.WriteString('ProgramSets', 'DefDataLoc', DefaultDataDir);
  FIni.WriteString('ProgramSets', 'CaptureDefaultPath', CaptureDefaultPath);
  FIni.WriteString('ProgramSets', 'LanguageFile', LanguageFile);
  FIni.WriteBool('ProgramSets', 'ShowFilterTree', ShowFilterTree);
  FIni.WriteBool('ProgramSets', 'ShowSearchBox', ShowSearchBox);
  FIni.WriteBool('ProgramSets', 'ShowThumbNails', ShowThumbNails);
  FIni.WriteBool('ProgramSets', 'AskBeforeDelete', AskBeforeDelete);
  FIni.UpdateFile;
end;

end.
