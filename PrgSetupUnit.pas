unit PrgSetupUnit;

{ Podesavanja programa - pandan originalnom PrgSetupUnit.pas.
  Cuvaju se u INI fajlu (kod nas LazDFend.ini u korijenu programa;
  original: DFend.ini prema operation mode-u) sa istim imenima
  sekcija/kljuceva kao u originalu:
    [ProgramSets] Location        - DOSBoxSettings[0].DosBoxDir
                                    (kod nas: exe ili folder emulatora;
                                     prazno = bundlovani DOSBox Staging)
    [ProgramSets] DefLoc          - osnovni folder (base dir)
    [ProgramSets] DefGameLoc      - podrazumijevani folder igara
    [ProgramSets] DefDataLoc      - folder dodatnih podataka
    [ProgramSets] CaptureDefaultPath
    [ProgramSets] ScummVMPath, ScummVMAdditionalCommandLine
    [ProgramSets] MinimizeToTray, StartWithWindows, SingleInstanceOnly
    [ProgramSets] DeleteOnlyInBaseDir, DeleteToRecycleBin,
                  UseCheckSumsForProfiles, OfferRunAsAdmin
    [ProgramSets] CommandLineParameters, Hideconsole, CenterDOSBoxWindow,
                  DisableScreensaver, WaitOnError
    [ProgramSets] MinimizeOnScummVMStart, CenterScummVMWindow,
                  HideScummVMConsole, RestoreWhenScummVMCloses
    [ProgramSets] LanguageFile, VideoPlayer/ImageViewer/SoundPlayer (''/Internal/Default/putanja), NonModalViewer
    [ProgramSets] ShowFilterTree / ShowSearchBox / ShowThumbNails
    [ProgramSets] ShowMainMenu, ShowToolbar, ShowToolbarButton*,
                  Favorites.Bold/Italic/Underline,
                  NonFavorites.Bold/Italic/Underline,
                  RestoreLastSelectedProfile, LastSelectedProfile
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
    BaseDir: string;
    GamesDir: string;
    DefaultDataDir: string;
    CaptureDefaultPath: string;
    LanguageFile: string;
    VideoPlayer: string;
    ImageViewer: string;
    SoundPlayer: string;
    NonModalViewer: Boolean;
    IconSet: string;
    TheGamesDBApiKey: string;
    ShowFilterTree: Boolean;
    ShowSearchBox: Boolean;
    ShowThumbNails: Boolean;
    ShowMainMenu: Boolean;
    ShowToolbar: Boolean;
    ShowToolbarButtonRun: Boolean;
    ShowToolbarButtonRunSetup: Boolean;
    ShowToolbarButtonAdd: Boolean;
    ShowToolbarButtonEdit: Boolean;
    ShowToolbarButtonDelete: Boolean;
    ShowToolbarButtonSetup: Boolean;
    ShowToolbarButtonHelp: Boolean;
    FavoritesBold: Boolean;
    FavoritesItalic: Boolean;
    FavoritesUnderline: Boolean;
    NonFavoritesBold: Boolean;
    NonFavoritesItalic: Boolean;
    NonFavoritesUnderline: Boolean;
    RestoreLastSelectedProfile: Boolean;
    LastSelectedProfile: string;
    AskBeforeDelete: Boolean;
    MinimizeToTray: Boolean;
    StartWithWindows: Boolean;
    SingleInstance: Boolean;
    DeleteOnlyInBaseDir: Boolean;
    UseChecksumsForProfiles: Boolean;
    DeleteToRecycleBin: string;
    OfferRunAsAdmin: Boolean;
    DOSBoxCommandLineParameters: string;
    HideDOSBoxConsole: Boolean;
    CenterDOSBoxWindow: Boolean;
    DisableScreensaver: Boolean;
    WaitOnError: Boolean;
    ScummVMAdditionalCommandLine: string;
    MinimizeOnScummVMStart: Boolean;
    CenterScummVMWindow: Boolean;
    HideScummVMConsole: Boolean;
    RestoreWhenScummVMCloses: Boolean;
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

{ Pretvara relativnu putanju (kao u originalnim INI fajlovima, npr.
  ".\Capture\") u apsolutnu u odnosu na ABaseDir i obrnuto. }
function MakeAbsPath(const APath, ABaseDir: string): string;
function MakeRelPath(const APath, ABaseDir: string): string;

implementation

function NormalizeSlashes(const S: string): string;
begin
  Result := StringReplace(S, '\', '/', [rfReplaceAll]);
end;

function IsAbsolutePath(const S: string): Boolean;
begin
  Result := (S <> '') and
    ((S[1] = '/') or ((Length(S) > 1) and (S[2] = ':')));
end;

function MakeAbsPath(const APath, ABaseDir: string): string;
var
  S: string;
begin
  Result := '';
  S := NormalizeSlashes(APath);
  if S = '' then Exit;
  if IsAbsolutePath(S) then
  begin
    Result := S;
    Exit;
  end;
  while Copy(S, 1, 2) = './' do S := Copy(S, 3, MaxInt);
  if ABaseDir = '' then
    Result := S
  else
    Result := IncludeTrailingPathDelimiter(NormalizeSlashes(ABaseDir)) + S;
end;

function MakeRelPath(const APath, ABaseDir: string): string;
var
  S, B: string;
begin
  Result := NormalizeSlashes(APath);
  if (Result = '') or (ABaseDir = '') then Exit;
  B := IncludeTrailingPathDelimiter(NormalizeSlashes(ABaseDir));
  S := Result;
  if Copy(S, 1, Length(B)) = B then
  begin
    Result := './' + Copy(S, Length(B) + 1, MaxInt);
    Result := StringReplace(Result, '/', '\', [rfReplaceAll]);
  end;
end;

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
  BaseDir := '';
  GamesDir := '';
  DefaultDataDir := '';
  CaptureDefaultPath := '.\Capture\';
  LanguageFile := 'English.ini';
  VideoPlayer := '';
  ImageViewer := '';
  SoundPlayer := '';
  NonModalViewer := False;
  IconSet := 'Modern';
  TheGamesDBApiKey := '';
  ShowFilterTree := True;
  ShowSearchBox := True;
  ShowThumbNails := True;
  ShowMainMenu := True;
  ShowToolbar := True;
  ShowToolbarButtonRun := True;
  ShowToolbarButtonRunSetup := False;
  ShowToolbarButtonAdd := True;
  ShowToolbarButtonEdit := True;
  ShowToolbarButtonDelete := True;
  ShowToolbarButtonSetup := True;
  ShowToolbarButtonHelp := True;
  FavoritesBold := True;
  FavoritesItalic := False;
  FavoritesUnderline := False;
  NonFavoritesBold := False;
  NonFavoritesItalic := False;
  NonFavoritesUnderline := False;
  RestoreLastSelectedProfile := False;
  LastSelectedProfile := '';
  AskBeforeDelete := True;
  MinimizeToTray := False;
  StartWithWindows := False;
  SingleInstance := True;
  DeleteOnlyInBaseDir := True;
  UseChecksumsForProfiles := True;
  DeleteToRecycleBin := '1011110';
  OfferRunAsAdmin := False;
  DOSBoxCommandLineParameters := '';
  HideDOSBoxConsole := True;
  CenterDOSBoxWindow := False;
  DisableScreensaver := False;
  WaitOnError := True;
  ScummVMAdditionalCommandLine := '';
  MinimizeOnScummVMStart := False;
  CenterScummVMWindow := False;
  HideScummVMConsole := True;
  RestoreWhenScummVMCloses := False;
end;

destructor TPrgSetup.Destroy;
begin
  FIni.Free;
  inherited Destroy;
end;

procedure TPrgSetup.Load;
var
  HomeDir: string;
begin
  BaseDir := FIni.ReadString('ProgramSets', 'DefLoc', '');
  if BaseDir = '' then
    BaseDir := ExtractFilePath(ExpandFileName(FFileName));

  DOSBoxLocation := FIni.ReadString('ProgramSets', 'Location', '');
  ScummVMPath := FIni.ReadString('ProgramSets', 'ScummVMPath', '');
  GamesDir := FIni.ReadString('ProgramSets', 'DefGameLoc', '');
  if GamesDir = '' then
  begin
    HomeDir := GetEnvironmentVariable('HOME');
    if (HomeDir <> '') and DirectoryExists(HomeDir + PathDelim + 'DOS' + PathDelim + 'VirtualHD') then
      GamesDir := HomeDir + PathDelim + 'DOS' + PathDelim + 'VirtualHD' + PathDelim
    else
      GamesDir := IncludeTrailingPathDelimiter(BaseDir) + 'VirtualHD' + PathDelim;
  end;
  DefaultDataDir := FIni.ReadString('ProgramSets', 'DefDataLoc', '');
  if DefaultDataDir = '' then
    DefaultDataDir := IncludeTrailingPathDelimiter(BaseDir) + 'GameData' + PathDelim;
  CaptureDefaultPath := FIni.ReadString('ProgramSets', 'CaptureDefaultPath', CaptureDefaultPath);
  LanguageFile := FIni.ReadString('ProgramSets', 'LanguageFile', LanguageFile);
  VideoPlayer := FIni.ReadString('ProgramSets', 'VideoPlayer', '');
  ImageViewer := FIni.ReadString('ProgramSets', 'ImageViewer', '');
  SoundPlayer := FIni.ReadString('ProgramSets', 'SoundPlayer', '');
  NonModalViewer := FIni.ReadBool('ProgramSets', 'NonModalViewer', False);
  IconSet := FIni.ReadString('ProgramSets', 'IconSet', 'Modern');
  TheGamesDBApiKey := FIni.ReadString('ProgramSets', 'TheGamesDBApiKey', '');
  ShowFilterTree := FIni.ReadBool('ProgramSets', 'ShowFilterTree', True);
  ShowSearchBox := FIni.ReadBool('ProgramSets', 'ShowSearchBox', True);
  ShowThumbNails := FIni.ReadBool('ProgramSets', 'ShowThumbNails', True);
  ShowMainMenu := FIni.ReadBool('ProgramSets', 'ShowMainMenu', True);
  ShowToolbar := FIni.ReadBool('ProgramSets', 'ShowToolbar', True);
  ShowToolbarButtonRun := FIni.ReadBool('ProgramSets', 'ShowToolbarButtonRun', True);
  ShowToolbarButtonRunSetup := FIni.ReadBool('ProgramSets', 'ShowToolbarButtonRunSetup', False);
  ShowToolbarButtonAdd := FIni.ReadBool('ProgramSets', 'ShowToolbarButtonAdd', True);
  ShowToolbarButtonEdit := FIni.ReadBool('ProgramSets', 'ShowToolbarButtonEdit', True);
  ShowToolbarButtonDelete := FIni.ReadBool('ProgramSets', 'ShowToolbarButtonDelete', True);
  ShowToolbarButtonSetup := FIni.ReadBool('ProgramSets', 'ShowToolbarButtonSetup', True);
  ShowToolbarButtonHelp := FIni.ReadBool('ProgramSets', 'ShowToolbarButtonHelp', True);
  FavoritesBold := FIni.ReadBool('ProgramSets', 'Favorites.Bold', True);
  FavoritesItalic := FIni.ReadBool('ProgramSets', 'Favorites.Italic', False);
  FavoritesUnderline := FIni.ReadBool('ProgramSets', 'Favorites.Underline', False);
  NonFavoritesBold := FIni.ReadBool('ProgramSets', 'NonFavorites.Bold', False);
  NonFavoritesItalic := FIni.ReadBool('ProgramSets', 'NonFavorites.Italic', False);
  NonFavoritesUnderline := FIni.ReadBool('ProgramSets', 'NonFavorites.Underline', False);
  RestoreLastSelectedProfile := FIni.ReadBool('ProgramSets', 'RestoreLastSelectedProfile', False);
  LastSelectedProfile := FIni.ReadString('ProgramSets', 'LastSelectedProfile', '');
  AskBeforeDelete := FIni.ReadBool('ProgramSets', 'AskBeforeDelete', True);

  MinimizeToTray := FIni.ReadBool('ProgramSets', 'MinimizeToTray', False);
  StartWithWindows := FIni.ReadBool('ProgramSets', 'StartWithWindows', False);
  SingleInstance := FIni.ReadBool('ProgramSets', 'SingleInstanceOnly', True);
  DeleteOnlyInBaseDir := FIni.ReadBool('ProgramSets', 'DeleteOnlyInBaseDir', True);
  UseChecksumsForProfiles := FIni.ReadBool('ProgramSets', 'UseCheckSumsForProfiles', True);
  DeleteToRecycleBin := FIni.ReadString('ProgramSets', 'DeleteToRecycleBin', '1011110');
  OfferRunAsAdmin := FIni.ReadBool('ProgramSets', 'OfferRunAsAdmin', False);

  DOSBoxCommandLineParameters := FIni.ReadString('ProgramSets', 'CommandLineParameters', '');
  HideDOSBoxConsole := FIni.ReadBool('ProgramSets', 'Hideconsole', True);
  CenterDOSBoxWindow := FIni.ReadBool('ProgramSets', 'CenterDOSBoxWindow', False);
  DisableScreensaver := FIni.ReadBool('ProgramSets', 'DisableScreensaver', False);
  WaitOnError := FIni.ReadBool('ProgramSets', 'WaitOnError', True);

  ScummVMAdditionalCommandLine := FIni.ReadString('ProgramSets', 'ScummVMAdditionalCommandLine', '');
  MinimizeOnScummVMStart := FIni.ReadBool('ProgramSets', 'MinimizeOnScummVMStart', False);
  CenterScummVMWindow := FIni.ReadBool('ProgramSets', 'CenterScummVMWindow', False);
  HideScummVMConsole := FIni.ReadBool('ProgramSets', 'HideScummVMConsole', True);
  RestoreWhenScummVMCloses := FIni.ReadBool('ProgramSets', 'RestoreWhenScummVMCloses', False);
end;

procedure TPrgSetup.Save;
begin
  FIni.WriteString('ProgramSets', 'DefLoc', BaseDir);
  FIni.WriteString('ProgramSets', 'Location', DOSBoxLocation);
  FIni.WriteString('ProgramSets', 'ScummVMPath', ScummVMPath);
  FIni.WriteString('ProgramSets', 'DefGameLoc', GamesDir);
  FIni.WriteString('ProgramSets', 'DefDataLoc', DefaultDataDir);
  FIni.WriteString('ProgramSets', 'CaptureDefaultPath', CaptureDefaultPath);
  FIni.WriteString('ProgramSets', 'LanguageFile', LanguageFile);
  FIni.WriteString('ProgramSets', 'VideoPlayer', VideoPlayer);
  FIni.WriteString('ProgramSets', 'ImageViewer', ImageViewer);
  FIni.WriteString('ProgramSets', 'SoundPlayer', SoundPlayer);
  FIni.WriteBool('ProgramSets', 'NonModalViewer', NonModalViewer);
  FIni.WriteString('ProgramSets', 'IconSet', IconSet);
  FIni.WriteString('ProgramSets', 'TheGamesDBApiKey', TheGamesDBApiKey);
  FIni.WriteBool('ProgramSets', 'ShowFilterTree', ShowFilterTree);
  FIni.WriteBool('ProgramSets', 'ShowSearchBox', ShowSearchBox);
  FIni.WriteBool('ProgramSets', 'ShowThumbNails', ShowThumbNails);
  FIni.WriteBool('ProgramSets', 'ShowMainMenu', ShowMainMenu);
  FIni.WriteBool('ProgramSets', 'ShowToolbar', ShowToolbar);
  FIni.WriteBool('ProgramSets', 'ShowToolbarButtonRun', ShowToolbarButtonRun);
  FIni.WriteBool('ProgramSets', 'ShowToolbarButtonRunSetup', ShowToolbarButtonRunSetup);
  FIni.WriteBool('ProgramSets', 'ShowToolbarButtonAdd', ShowToolbarButtonAdd);
  FIni.WriteBool('ProgramSets', 'ShowToolbarButtonEdit', ShowToolbarButtonEdit);
  FIni.WriteBool('ProgramSets', 'ShowToolbarButtonDelete', ShowToolbarButtonDelete);
  FIni.WriteBool('ProgramSets', 'ShowToolbarButtonSetup', ShowToolbarButtonSetup);
  FIni.WriteBool('ProgramSets', 'ShowToolbarButtonHelp', ShowToolbarButtonHelp);
  FIni.WriteBool('ProgramSets', 'Favorites.Bold', FavoritesBold);
  FIni.WriteBool('ProgramSets', 'Favorites.Italic', FavoritesItalic);
  FIni.WriteBool('ProgramSets', 'Favorites.Underline', FavoritesUnderline);
  FIni.WriteBool('ProgramSets', 'NonFavorites.Bold', NonFavoritesBold);
  FIni.WriteBool('ProgramSets', 'NonFavorites.Italic', NonFavoritesItalic);
  FIni.WriteBool('ProgramSets', 'NonFavorites.Underline', NonFavoritesUnderline);
  FIni.WriteBool('ProgramSets', 'RestoreLastSelectedProfile', RestoreLastSelectedProfile);
  FIni.WriteString('ProgramSets', 'LastSelectedProfile', LastSelectedProfile);
  FIni.WriteBool('ProgramSets', 'AskBeforeDelete', AskBeforeDelete);

  FIni.WriteBool('ProgramSets', 'MinimizeToTray', MinimizeToTray);
  FIni.WriteBool('ProgramSets', 'StartWithWindows', StartWithWindows);
  FIni.WriteBool('ProgramSets', 'SingleInstanceOnly', SingleInstance);
  FIni.WriteBool('ProgramSets', 'DeleteOnlyInBaseDir', DeleteOnlyInBaseDir);
  FIni.WriteBool('ProgramSets', 'UseCheckSumsForProfiles', UseChecksumsForProfiles);
  FIni.WriteString('ProgramSets', 'DeleteToRecycleBin', DeleteToRecycleBin);
  FIni.WriteBool('ProgramSets', 'OfferRunAsAdmin', OfferRunAsAdmin);

  FIni.WriteString('ProgramSets', 'CommandLineParameters', DOSBoxCommandLineParameters);
  FIni.WriteBool('ProgramSets', 'Hideconsole', HideDOSBoxConsole);
  FIni.WriteBool('ProgramSets', 'CenterDOSBoxWindow', CenterDOSBoxWindow);
  FIni.WriteBool('ProgramSets', 'DisableScreensaver', DisableScreensaver);
  FIni.WriteBool('ProgramSets', 'WaitOnError', WaitOnError);

  FIni.WriteString('ProgramSets', 'ScummVMAdditionalCommandLine', ScummVMAdditionalCommandLine);
  FIni.WriteBool('ProgramSets', 'MinimizeOnScummVMStart', MinimizeOnScummVMStart);
  FIni.WriteBool('ProgramSets', 'CenterScummVMWindow', CenterScummVMWindow);
  FIni.WriteBool('ProgramSets', 'HideScummVMConsole', HideScummVMConsole);
  FIni.WriteBool('ProgramSets', 'RestoreWhenScummVMCloses', RestoreWhenScummVMCloses);

  FIni.UpdateFile;
end;

end.
