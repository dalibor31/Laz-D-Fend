unit PrgSetupUnit;

{ Program settings - counterpart of the original PrgSetupUnit.pas.
  Stored in an INI file (in our case LazDFend.ini in the program root;
  original: DFend.ini according to operation mode) with the same names
  of sections/keys as in the original:
    [ProgramSets] Location        - DOSBoxSettings[0].DosBoxDir
                                    (in our case: emulator exe or folder;
                                     empty = bundled DOSBox Staging)
    [ProgramSets] DefLoc          - base folder (base dir)
    [ProgramSets] DefGameLoc      - default games folder
    [ProgramSets] DefDataLoc      - additional data folder
    [ProgramSets] CaptureDefaultPath
    [ProgramSets] ScummVMPath, ScummVMAdditionalCommandLine
    [ProgramSets] MinimizeToTray, StartWithWindows, SingleInstanceOnly
    [ProgramSets] DeleteOnlyInBaseDir, DeleteToRecycleBin,
                  UseCheckSumsForProfiles, OfferRunAsAdmin
    [ProgramSets] CommandLineParameters, Hideconsole, CenterDOSBoxWindow,
                  DisableScreensaver, WaitOnError
    [ProgramSets] MinimizeOnScummVMStart, CenterScummVMWindow,
                  HideScummVMConsole, RestoreWhenScummVMCloses
    [ProgramSets] LanguageFile, VideoPlayer/ImageViewer/SoundPlayer (''/Internal/Default/path), NonModalViewer
    [ProgramSets] ShowFilterTree / ShowSearchBox / ShowThumbNails
    [ProgramSets] ShowMainMenu, ShowToolbar, ShowToolbarButton*,
                  Favorites.Bold/Italic/Underline,
                  NonFavorites.Bold/Italic/Underline,
                  RestoreLastSelectedProfile, LastSelectedProfile
    [ProgramSets] AskBeforeDelete
  Unknown keys in the file are preserved (TMemIniFile). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, IniFiles;

type
  { One DOSBox installation (oracle TDOSBoxSetting): Nr=0 is stored in
    [ProgramSets], Nr>0 in [DOSBox-<Nr+1>]. }
  TDOSBoxSetting = class
  public
    Name: string;
    Location: string;
    MapperFile: string;
    LanguageFile: string;
    SDLVideodriver: string;
    CommandLineParameters: string;
    CustomSettings: string;
    KeyboardLayout: string;
    Codepage: string;
    HideConsole: Boolean;
    CenterWindow: Boolean;
    DisableScreensaver: Boolean;
    WaitOnError: Boolean;
    { LazDFend-specific: allow DOSBox CPU hotkeys (Ctrl+F11/F12);
      default disabled so they don't clash with system shortcuts }
    CycleHotkeys: Boolean;
    constructor Create;
    procedure LoadFromIni(AIni: TMemIniFile; ANr: Integer);
    procedure SaveToIni(AIni: TMemIniFile; ANr: Integer);
  end;

  { ZIP/RAR program (oracle TPackerSetting): section Packer-<Nr+1> }
  TPackerSetting = class
  public
    Name: string;
    ZipFileName: string;
    FileExtensions: string;
    ExtractFile: string;
    CreateFile: string;
    UpdateFile: string;
    TrailingBackslash: Boolean;
    constructor Create;
    procedure LoadFromIni(AIni: TMemIniFile; ANr: Integer);
    procedure SaveToIni(AIni: TMemIniFile; ANr: Integer);
  end;

  TPrgSetup = class
  private
    FIni: TMemIniFile;
    FFileName: string;
    FDOSBoxSettings: TList;
    FPackerSettings: TList;
    function GetPackerSettingsCount: Integer;
    function GetPackerSetting(I: Integer): TPackerSetting;
    procedure LoadPackerSettings;
    procedure LoadStringLists;
    procedure SaveStringLists;
    function DB0: TDOSBoxSetting;
    function GetDOSBoxLocation: string;
    procedure SetDOSBoxLocation(const AValue: string);
    function GetDOSBoxMapperFile: string;
    procedure SetDOSBoxMapperFile(const AValue: string);
    function GetDOSBoxLanguageFile: string;
    procedure SetDOSBoxLanguageFile(const AValue: string);
    function GetSDLVideodriver: string;
    procedure SetSDLVideodriver(const AValue: string);
    function GetDOSBoxCustomSettings: string;
    procedure SetDOSBoxCustomSettings(const AValue: string);
    function GetKeyboardLayout: string;
    procedure SetKeyboardLayout(const AValue: string);
    function GetCodepage: string;
    procedure SetCodepage(const AValue: string);
    function GetDOSBoxCommandLineParameters: string;
    procedure SetDOSBoxCommandLineParameters(const AValue: string);
    function GetHideDOSBoxConsole: Boolean;
    procedure SetHideDOSBoxConsole(AValue: Boolean);
    function GetCenterDOSBoxWindow: Boolean;
    procedure SetCenterDOSBoxWindow(AValue: Boolean);
    function GetDisableScreensaver: Boolean;
    procedure SetDisableScreensaver(AValue: Boolean);
    function GetWaitOnError: Boolean;
    procedure SetWaitOnError(AValue: Boolean);
    function GetDOSBoxSettingsCount: Integer;
    function GetDOSBoxSetting(I: Integer): TDOSBoxSetting;
    procedure LoadDOSBoxSettings;
  public
    property DOSBoxLocation: string read GetDOSBoxLocation write SetDOSBoxLocation;
  public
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
    MobyGamesApiKey: string;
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
    property DOSBoxCommandLineParameters: string
      read GetDOSBoxCommandLineParameters write SetDOSBoxCommandLineParameters;
    property HideDOSBoxConsole: Boolean
      read GetHideDOSBoxConsole write SetHideDOSBoxConsole;
    property CenterDOSBoxWindow: Boolean
      read GetCenterDOSBoxWindow write SetCenterDOSBoxWindow;
    property DisableScreensaver: Boolean
      read GetDisableScreensaver write SetDisableScreensaver;
    property WaitOnError: Boolean read GetWaitOnError write SetWaitOnError;
    property DOSBoxSettingsCount: Integer read GetDOSBoxSettingsCount;
    property DOSBoxSettings[I: Integer]: TDOSBoxSetting
      read GetDOSBoxSetting;
    function AddDOSBoxSetting(const AName: string): Integer;
    function DeleteDOSBoxSetting(AIndex: Integer): Boolean;
    property PackerSettingsCount: Integer read GetPackerSettingsCount;
    property PackerSettings[I: Integer]: TPackerSetting
      read GetPackerSetting;
    function AddPackerSetting(const AName: string): Integer;
    function DeletePackerSetting(AIndex: Integer): Boolean;
    function SwapPackerSetting(A1, A2: Integer): Boolean;
  public
    { Parallel lists (oracle indexed strings 500..1199):
      Interpreters Program/Parameters/Extensions 1..100,
      WindowsBasedEmulators Name/Program/Parameters/Extensions 1..100 }
    DOSBoxBasedUserInterpretersPrograms: TStringList;
    DOSBoxBasedUserInterpretersParameters: TStringList;
    DOSBoxBasedUserInterpretersExtensions: TStringList;
    WindowsBasedEmulatorsNames: TStringList;
    WindowsBasedEmulatorsPrograms: TStringList;
    WindowsBasedEmulatorsParameters: TStringList;
    WindowsBasedEmulatorsExtensions: TStringList;
    ScummVMAdditionalCommandLine: string;
    MinimizeOnScummVMStart: Boolean;
    CenterScummVMWindow: Boolean;
    HideScummVMConsole: Boolean;
    RestoreWhenScummVMCloses: Boolean;
    ColOrder: string;
    ColVisible: string;
    ILVS: string;
    PathToFREEDOS: string;
    UpdateCheckURL: string;
    GamesListViewBackground: string;
    GamesListViewFontColor: string;
    ScreenshotsListViewBackground: string;
    ScreenshotsListViewFontColor: string;
    GamesTreeViewBackground: string;
    GamesTreeViewFontColor: string;
    ToolbarBackground: string;
    UserGroups: string;
    WaveEncMp3: string;
    WaveEncOgg: string;
    WaveEncMp3Parameters: string;
    WaveEncOggParameters: string;
    ValueForNotSet: string;
    ProgramVersion: string;
    QBasicPath: string;
    QBasicParams: string;
    LastAddedDriveType: string;
    QuickStarterDOSBoxTemplate: string;
    TextEditor: string;
    FilterMain: string;
    FilterSub: string;
    ColWidths: string;
    ColumnWidthsNoExtraInfoMode: string;
    RenameAllExpression: string;
    ActiveDataReaderFields: string;
    InstallerNames: string;
    ExportColumns: string;
    ArchiveIDFiles: string;
    DefaultTreeFilter: string;
    DefaultFloppyDrive: string;
    ShellScriptPreamble: string;
    property DOSBoxMapperFile: string
      read GetDOSBoxMapperFile write SetDOSBoxMapperFile;
    property DOSBoxLanguageFile: string
      read GetDOSBoxLanguageFile write SetDOSBoxLanguageFile;
    property SDLVideodriver: string
      read GetSDLVideodriver write SetSDLVideodriver;
    property DOSBoxCustomSettings: string
      read GetDOSBoxCustomSettings write SetDOSBoxCustomSettings;
    property KeyboardLayout: string
      read GetKeyboardLayout write SetKeyboardLayout;
    property Codepage: string read GetCodepage write SetCodepage;
  public
    ShowLastTab: Boolean;
    MinimizeMain: Boolean;
    MainMaximized: Boolean;
    ShowExtraInfo: Boolean;
    TooltipsInGamesList: Boolean;
    DFendStyleProfileEditor: Boolean;
    EasySetup: Boolean;
    AllowMultiFloppyImagesMount: Boolean;
    AllowPhysFSUsage: Boolean;
    AllowTextModeLineChange: Boolean;
    VersionSpecificUpdateCheck: Boolean;
    FirstRun: Boolean;
    UseShortFolderNames: Boolean;
    AlwaysSetScreenshotFolderAutomatically: Boolean;
    ShowXMLExportMenuItem: Boolean;
    ShowXMLImportMenuItem: Boolean;
    WineEnable: Boolean;
    WineLinuxLinkMode: Boolean;
    WineRemapMounts: Boolean;
    WineRemapScreenshotFolder: Boolean;
    WineRemapMapperFile: Boolean;
    WineRemapDOSBoxFolder: Boolean;
    AllowVGAChipsetSettings: Boolean;
    AllowGlideSettings: Boolean;
    AllowPrinterSettings: Boolean;
    AllowNe2000: Boolean;
    AllowInnova: Boolean;
    ShowToolbarCaptions: Boolean;
    ShowToolbarButtonClose: Boolean;
    RestoreWindowWhenDOSBoxCloses: Boolean;
    ScreenshotsGamesListUseFirstScreenshot: Boolean;
    ShowFullscreenInfo: Boolean;
    GridLinesInGamesList: Boolean;
    QuickStarterMaximized: Boolean;
    QuickStarterDOSBoxFullscreen: Boolean;
    QuickStarterDOSBoxAutoClose: Boolean;
    FileTypeFallbackForEditor: Boolean;
    AutoFixLineWrap: Boolean;
    ShowShortNameWarnings: Boolean;
    UseWindowsExeIcons: Boolean;
    MinimizeOnWindowsGameStart: Boolean;
    RestoreWhenWindowsGameCloses: Boolean;
    RestoreFilter: Boolean;
    AllowPixelShader: Boolean;
    StoreColWidths: Boolean;
    RenameProfFileOnRenamingProfile: Boolean;
    ScanFolderAllGames: Boolean;
    ScanFolderUseFileName: Boolean;
    ShowAddGameInfoOnEmptyGamesList: Boolean;
    RestorePreviewerCategory: Boolean;
    IgnoreDirectoryCollisions: Boolean;
    CreateConfFilesForProfiles: Boolean;
    AddMountingDataAutomatically: Boolean;
    BinaryCache: Boolean;
    ImportZipWithoutDialogIfPossible: Boolean;
    DOSBoxStartLogging: Boolean;
    DataReaderAllPlatforms: Boolean;
    StoreHistory: Boolean;
    OldDeleteMenuItem: Boolean;
    DefaultUninstall: Boolean;
    AllowPackingWindowsGames: Boolean;
    DataReaderDownloadCompleteMediaLibrary: Boolean;
    ActivateIncompleteFeatures: Boolean;
    MainLeft: Integer;
    MainTop: Integer;
    MainWidth: Integer;
    MainHeight: Integer;
    TreeWidth: Integer;
    ScreenshotHeight: Integer;
    ScreenshotPreviewHeight: Integer;
    AddButtonFunction: Integer;
    CheckForUpdates: Integer;
    LastUpdateCheck: Integer;
    StartWindowSize: Integer;
    GamesListViewFontSize: Integer;
    ScreenshotsListViewFontSize: Integer;
    GamesTreeViewFontSize: Integer;
    ToolbarFontSize: Integer;
    CompressionLevel: Integer;
    ScreenshotsGamesListWidth: Integer;
    ScreenshotsGamesListHeight: Integer;
    QuickStarterLeft: Integer;
    QuickStarterTop: Integer;
    QuickStarterWidth: Integer;
    QuickStarterHeight: Integer;
    ScreenshotsGamesListUseScreenshotNr: Integer;
    DOSBoxShortFileNameAlgorithm: Integer;
    LastWizardMode: Integer;
    IconSize: Integer;
    ImageFilter: Integer;
    NoteLinesInTooltips: Integer;
    PreviewerCategory: Integer;
    LanguageEditorViewMode: Integer;
    LastDataReaderUpdateCheck: Integer;
    DataReaderCheckForUpdates: Integer;
    PackageListsCheckForUpdates: Integer;
    LastPackageListeUpdateCheck: Integer;
    CheatsDBCheckForUpdates: Integer;
    LastCheatsDBUpdateCheck: Integer;
    DOSBoxStartFailedTimeout: Integer;
    DataReaderMaxImages: Integer;
    ThumbnailCacheSize: Integer;
    DataReaderSource: Integer;
    WineShellLines: array[0..25] of string;

    constructor Create(const AFileName: string);
    destructor Destroy; override;
    procedure Load;
    procedure Save;
    property FileName: string read FFileName;
  end;

var
  PrgSetup: TPrgSetup;

{ Finds the program folder (project root with DOSBoxStaging/),
  or the exe folder if it doesn't exist }
function FindProgramDir: string;
procedure EnsurePrgSetup;

{ Converts a relative path (as in the original INI files, e.g.
  ".\Capture\") to an absolute one relative to ABaseDir and vice versa. }
function MakeAbsPath(const APath, ABaseDir: string): string;
function MakeRelPath(const APath, ABaseDir: string): string;

{ ActiveDataReaderFields (oracle DataReaderActiveSettings, 8 characters
  X/-): order Name, Genre, Developer, Publisher, Year, Cover,
  CoverAll, Description. A shorter string is padded with 'X' (oracle) }
function EncodeDataReaderFields(AName, AGenre, ADeveloper, APublisher,
  AYear, ACover, ACoverAll, ADescription: Boolean): string;
procedure DecodeDataReaderFields(const S: string;
  out AName, AGenre, ADeveloper, APublisher, AYear, ACover, ACoverAll,
  ADescription: Boolean);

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

function EncodeDataReaderFields(AName, AGenre, ADeveloper, APublisher,
  AYear, ACover, ACoverAll, ADescription: Boolean): string;

  function Ch(B: Boolean): string;
  begin
    if B then Result := 'X' else Result := '-';
  end;

begin
  Result := Ch(AName) + Ch(AGenre) + Ch(ADeveloper) + Ch(APublisher) +
    Ch(AYear) + Ch(ACover) + Ch(ACoverAll) + Ch(ADescription);
end;

procedure DecodeDataReaderFields(const S: string;
  out AName, AGenre, ADeveloper, APublisher, AYear, ACover, ACoverAll,
  ADescription: Boolean);
var
  P: string;

  function At(I: Integer): Boolean;
  begin
    Result := P[I] <> '-';
  end;

begin
  P := S;
  while Length(P) < 8 do P := P + 'X';
  AName := At(1);
  AGenre := At(2);
  ADeveloper := At(3);
  APublisher := At(4);
  AYear := At(5);
  ACover := At(6);
  ACoverAll := At(7);
  ADescription := At(8);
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
    // DOSBoxStaging found via ascent: the exe is in lib/<cpu>-<os>/,
    // so FindProgramDir returned a relative ".." path; normalize via cwd
    // (Create already reads the file by that path, which works on all platforms)
    PrgSetup.Load;
  end;
end;

function DOSBoxSettingSection(ANr: Integer): string;
begin
  if ANr = 0 then
    Result := 'ProgramSets'
  else
    Result := 'DOSBox-' + IntToStr(ANr + 1);
end;

constructor TDOSBoxSetting.Create;
begin
  inherited Create;
  Name := '';
  Location := '';
  MapperFile := '.\mapper.map';
  LanguageFile := '';
  SDLVideodriver := 'DirectX';
  CommandLineParameters := '';
  CustomSettings := '';
  KeyboardLayout := '';
  Codepage := '';
  HideConsole := True;
  CenterWindow := False;
  DisableScreensaver := False;
  WaitOnError := True;
  CycleHotkeys := False;
end;

procedure TDOSBoxSetting.LoadFromIni(AIni: TMemIniFile; ANr: Integer);
var
  Section: string;
begin
  Section := DOSBoxSettingSection(ANr);
  if ANr = 0 then
    Name := 'Default'
  else
    Name := AIni.ReadString(Section, 'Name', '');
  Location := AIni.ReadString(Section, 'Location', '');
  MapperFile := AIni.ReadString(Section, 'LocationMap', '.\mapper.map');
  LanguageFile := AIni.ReadString(Section, 'DosBoxLanguageFile', '');
  SDLVideodriver := AIni.ReadString(Section, 'SDLVideodriver', 'DirectX');
  CommandLineParameters := AIni.ReadString(Section, 'CommandLineParameters', '');
  CustomSettings := AIni.ReadString(Section, 'CustomSettings', '');
  KeyboardLayout := AIni.ReadString(Section, 'KeyboardLayout', '');
  Codepage := AIni.ReadString(Section, 'Codepage', '');
  HideConsole := AIni.ReadBool(Section, 'Hideconsole', True);
  CenterWindow := AIni.ReadBool(Section, 'CenterDOSBoxWindow', False);
  DisableScreensaver := AIni.ReadBool(Section, 'DisableScreensaver', False);
  WaitOnError := AIni.ReadBool(Section, 'WaitOnError', True);
  CycleHotkeys := AIni.ReadBool(Section, 'CycleHotkeys', False);
end;

procedure TDOSBoxSetting.SaveToIni(AIni: TMemIniFile; ANr: Integer);
var
  Section: string;
begin
  Section := DOSBoxSettingSection(ANr);
  if ANr <> 0 then
    AIni.WriteString(Section, 'Name', Name);
  AIni.WriteString(Section, 'Location', Location);
  AIni.WriteString(Section, 'LocationMap', MapperFile);
  AIni.WriteString(Section, 'DosBoxLanguageFile', LanguageFile);
  AIni.WriteString(Section, 'SDLVideodriver', SDLVideodriver);
  AIni.WriteString(Section, 'CommandLineParameters', CommandLineParameters);
  AIni.WriteString(Section, 'CustomSettings', CustomSettings);
  AIni.WriteString(Section, 'KeyboardLayout', KeyboardLayout);
  AIni.WriteString(Section, 'Codepage', Codepage);
  AIni.WriteBool(Section, 'Hideconsole', HideConsole);
  AIni.WriteBool(Section, 'CenterDOSBoxWindow', CenterWindow);
  AIni.WriteBool(Section, 'DisableScreensaver', DisableScreensaver);
  AIni.WriteBool(Section, 'WaitOnError', WaitOnError);
  AIni.WriteBool(Section, 'CycleHotkeys', CycleHotkeys);
end;

function TPrgSetup.DB0: TDOSBoxSetting;
begin
  if (FDOSBoxSettings <> nil) and (FDOSBoxSettings.Count > 0) then
    Result := TDOSBoxSetting(FDOSBoxSettings[0])
  else
    Result := nil;
end;

function TPrgSetup.GetDOSBoxLocation: string;
begin
  if DB0 <> nil then Result := DB0.Location else Result := '';
end;

procedure TPrgSetup.SetDOSBoxLocation(const AValue: string);
begin
  if DB0 <> nil then DB0.Location := AValue;
end;

function TPrgSetup.GetDOSBoxMapperFile: string;
begin
  if DB0 <> nil then Result := DB0.MapperFile else Result := '';
end;

procedure TPrgSetup.SetDOSBoxMapperFile(const AValue: string);
begin
  if DB0 <> nil then DB0.MapperFile := AValue;
end;

function TPrgSetup.GetDOSBoxLanguageFile: string;
begin
  if DB0 <> nil then Result := DB0.LanguageFile else Result := '';
end;

procedure TPrgSetup.SetDOSBoxLanguageFile(const AValue: string);
begin
  if DB0 <> nil then DB0.LanguageFile := AValue;
end;

function TPrgSetup.GetSDLVideodriver: string;
begin
  if DB0 <> nil then Result := DB0.SDLVideodriver else Result := '';
end;

procedure TPrgSetup.SetSDLVideodriver(const AValue: string);
begin
  if DB0 <> nil then DB0.SDLVideodriver := AValue;
end;

function TPrgSetup.GetDOSBoxCustomSettings: string;
begin
  if DB0 <> nil then Result := DB0.CustomSettings else Result := '';
end;

procedure TPrgSetup.SetDOSBoxCustomSettings(const AValue: string);
begin
  if DB0 <> nil then DB0.CustomSettings := AValue;
end;

function TPrgSetup.GetKeyboardLayout: string;
begin
  if DB0 <> nil then Result := DB0.KeyboardLayout else Result := '';
end;

procedure TPrgSetup.SetKeyboardLayout(const AValue: string);
begin
  if DB0 <> nil then DB0.KeyboardLayout := AValue;
end;

function TPrgSetup.GetCodepage: string;
begin
  if DB0 <> nil then Result := DB0.Codepage else Result := '';
end;

procedure TPrgSetup.SetCodepage(const AValue: string);
begin
  if DB0 <> nil then DB0.Codepage := AValue;
end;

function TPrgSetup.GetDOSBoxCommandLineParameters: string;
begin
  if DB0 <> nil then Result := DB0.CommandLineParameters else Result := '';
end;

procedure TPrgSetup.SetDOSBoxCommandLineParameters(const AValue: string);
begin
  if DB0 <> nil then DB0.CommandLineParameters := AValue;
end;

function TPrgSetup.GetHideDOSBoxConsole: Boolean;
begin
  if DB0 <> nil then Result := DB0.HideConsole else Result := True;
end;

procedure TPrgSetup.SetHideDOSBoxConsole(AValue: Boolean);
begin
  if DB0 <> nil then DB0.HideConsole := AValue;
end;

function TPrgSetup.GetCenterDOSBoxWindow: Boolean;
begin
  if DB0 <> nil then Result := DB0.CenterWindow else Result := False;
end;

procedure TPrgSetup.SetCenterDOSBoxWindow(AValue: Boolean);
begin
  if DB0 <> nil then DB0.CenterWindow := AValue;
end;

function TPrgSetup.GetDisableScreensaver: Boolean;
begin
  if DB0 <> nil then Result := DB0.DisableScreensaver else Result := False;
end;

procedure TPrgSetup.SetDisableScreensaver(AValue: Boolean);
begin
  if DB0 <> nil then DB0.DisableScreensaver := AValue;
end;

function TPrgSetup.GetWaitOnError: Boolean;
begin
  if DB0 <> nil then Result := DB0.WaitOnError else Result := True;
end;

procedure TPrgSetup.SetWaitOnError(AValue: Boolean);
begin
  if DB0 <> nil then DB0.WaitOnError := AValue;
end;

function TPrgSetup.GetDOSBoxSettingsCount: Integer;
begin
  if FDOSBoxSettings <> nil then
    Result := FDOSBoxSettings.Count
  else
    Result := 0;
end;

function TPrgSetup.GetDOSBoxSetting(I: Integer): TDOSBoxSetting;
begin
  if (FDOSBoxSettings <> nil) and (I >= 0) and
     (I < FDOSBoxSettings.Count) then
    Result := TDOSBoxSetting(FDOSBoxSettings[I])
  else
    Result := DB0;
end;

function TPrgSetup.AddDOSBoxSetting(const AName: string): Integer;
var
  S: TDOSBoxSetting;
begin
  S := TDOSBoxSetting.Create;
  S.Name := AName;
  FDOSBoxSettings.Add(S);
  Result := FDOSBoxSettings.Count - 1;
end;

function TPrgSetup.DeleteDOSBoxSetting(AIndex: Integer): Boolean;
begin
  Result := False;
  if (AIndex <= 0) or (FDOSBoxSettings = nil) or
     (AIndex >= FDOSBoxSettings.Count) then Exit;
  TDOSBoxSetting(FDOSBoxSettings[AIndex]).Free;
  FDOSBoxSettings.Delete(AIndex);
  Result := True;
end;

procedure TPrgSetup.LoadDOSBoxSettings;
var
  Nr: Integer;
  S: TDOSBoxSetting;
begin
  Nr := 1;
  while FIni.SectionExists('DOSBox-' + IntToStr(Nr + 1)) do
  begin
    S := TDOSBoxSetting.Create;
    S.LoadFromIni(FIni, Nr);
    FDOSBoxSettings.Add(S);
    Inc(Nr);
  end;
end;

constructor TPackerSetting.Create;
begin
  inherited Create;
  Name := '';
  ZipFileName := '';
  FileExtensions := '';
  ExtractFile := '';
  CreateFile := '';
  UpdateFile := '';
  TrailingBackslash := True;
end;

procedure TPackerSetting.LoadFromIni(AIni: TMemIniFile; ANr: Integer);
var
  Section: string;
begin
  Section := 'Packer-' + IntToStr(ANr + 1);
  Name := AIni.ReadString(Section, 'Name', '');
  ZipFileName := AIni.ReadString(Section, 'Filename', '');
  FileExtensions := AIni.ReadString(Section, 'FileExtensions', '');
  ExtractFile := AIni.ReadString(Section, 'ExtractFile', '');
  CreateFile := AIni.ReadString(Section, 'CreateFile', '');
  UpdateFile := AIni.ReadString(Section, 'UpdateFile', '');
  TrailingBackslash := AIni.ReadBool(Section, 'TrailingBackslash', True);
end;

procedure TPackerSetting.SaveToIni(AIni: TMemIniFile; ANr: Integer);
var
  Section: string;
begin
  Section := 'Packer-' + IntToStr(ANr + 1);
  AIni.WriteString(Section, 'Name', Name);
  AIni.WriteString(Section, 'Filename', ZipFileName);
  AIni.WriteString(Section, 'FileExtensions', FileExtensions);
  AIni.WriteString(Section, 'ExtractFile', ExtractFile);
  AIni.WriteString(Section, 'CreateFile', CreateFile);
  AIni.WriteString(Section, 'UpdateFile', UpdateFile);
  AIni.WriteBool(Section, 'TrailingBackslash', TrailingBackslash);
end;

function TPrgSetup.GetPackerSettingsCount: Integer;
begin
  if FPackerSettings <> nil then
    Result := FPackerSettings.Count
  else
    Result := 0;
end;

function TPrgSetup.GetPackerSetting(I: Integer): TPackerSetting;
begin
  if (FPackerSettings <> nil) and (I >= 0) and
     (I < FPackerSettings.Count) then
    Result := TPackerSetting(FPackerSettings[I])
  else
    Result := nil;
end;

function TPrgSetup.AddPackerSetting(const AName: string): Integer;
var
  S: TPackerSetting;
begin
  S := TPackerSetting.Create;
  S.Name := AName;
  FPackerSettings.Add(S);
  Result := FPackerSettings.Count - 1;
end;

function TPrgSetup.DeletePackerSetting(AIndex: Integer): Boolean;
begin
  Result := False;
  if (FPackerSettings = nil) or (AIndex < 0) or
     (AIndex >= FPackerSettings.Count) then Exit;
  TPackerSetting(FPackerSettings[AIndex]).Free;
  FPackerSettings.Delete(AIndex);
  Result := True;
end;

function TPrgSetup.SwapPackerSetting(A1, A2: Integer): Boolean;
begin
  Result := False;
  if (FPackerSettings = nil) or (A1 < 0) or (A2 < 0) or
     (A1 >= FPackerSettings.Count) or (A2 >= FPackerSettings.Count) then Exit;
  FPackerSettings.Exchange(A1, A2);
  Result := True;
end;

procedure TPrgSetup.LoadPackerSettings;
var
  Nr: Integer;
  S: TPackerSetting;
begin
  Nr := 1;
  while FIni.SectionExists('Packer-' + IntToStr(Nr)) do
  begin
    S := TPackerSetting.Create;
    S.LoadFromIni(FIni, Nr - 1);
    FPackerSettings.Add(S);
    Inc(Nr);
  end;
end;

procedure TPrgSetup.LoadStringLists;
var
  i: Integer;
  PS, PP, PE, EN, EP, EPa, EE: string;
begin
  { Interpreters: compaction as in oracle (empty triples are skipped) }
  for i := 0 to 99 do
  begin
    PS := Trim(FIni.ReadString('Interpreters', 'Program' + IntToStr(i + 1), ''));
    PP := Trim(FIni.ReadString('Interpreters', 'Parameters' + IntToStr(i + 1), ''));
    PE := Trim(FIni.ReadString('Interpreters', 'Extensions' + IntToStr(i + 1), ''));
    if (PS <> '') or (PP <> '') or (PE <> '') then
    begin
      DOSBoxBasedUserInterpretersPrograms.Add(PS);
      DOSBoxBasedUserInterpretersParameters.Add(PP);
      DOSBoxBasedUserInterpretersExtensions.Add(PE);
    end;
  end;
  for i := 0 to 99 do
  begin
    EN := Trim(FIni.ReadString('WindowsBasedEmulators', 'Name' + IntToStr(i + 1), ''));
    EP := Trim(FIni.ReadString('WindowsBasedEmulators', 'Program' + IntToStr(i + 1), ''));
    EPa := Trim(FIni.ReadString('WindowsBasedEmulators', 'Parameters' + IntToStr(i + 1), ''));
    EE := Trim(FIni.ReadString('WindowsBasedEmulators', 'Extensions' + IntToStr(i + 1), ''));
    if (EN <> '') or (EP <> '') or (EPa <> '') or (EE <> '') then
    begin
      WindowsBasedEmulatorsNames.Add(EN);
      WindowsBasedEmulatorsPrograms.Add(EP);
      WindowsBasedEmulatorsParameters.Add(EPa);
      WindowsBasedEmulatorsExtensions.Add(EE);
    end;
  end;
end;

procedure TPrgSetup.SaveStringLists;
var
  i, M: Integer;

  function At(L: TStringList; Idx: Integer): string;
  begin
    if (L <> nil) and (Idx >= 0) and (Idx < L.Count) then
      Result := Trim(L[Idx])
    else
      Result := '';
  end;

begin
  M := DOSBoxBasedUserInterpretersPrograms.Count;
  if DOSBoxBasedUserInterpretersParameters.Count > M then
    M := DOSBoxBasedUserInterpretersParameters.Count;
  if DOSBoxBasedUserInterpretersExtensions.Count > M then
    M := DOSBoxBasedUserInterpretersExtensions.Count;
  for i := 0 to 99 do
  begin
    if i < M then
    begin
      FIni.WriteString('Interpreters', 'Program' + IntToStr(i + 1),
        At(DOSBoxBasedUserInterpretersPrograms, i));
      FIni.WriteString('Interpreters', 'Parameters' + IntToStr(i + 1),
        At(DOSBoxBasedUserInterpretersParameters, i));
      FIni.WriteString('Interpreters', 'Extensions' + IntToStr(i + 1),
        At(DOSBoxBasedUserInterpretersExtensions, i));
    end
    else
    begin
      FIni.WriteString('Interpreters', 'Program' + IntToStr(i + 1), '');
      FIni.WriteString('Interpreters', 'Parameters' + IntToStr(i + 1), '');
      FIni.WriteString('Interpreters', 'Extensions' + IntToStr(i + 1), '');
    end;
  end;
  M := WindowsBasedEmulatorsNames.Count;
  if WindowsBasedEmulatorsPrograms.Count > M then
    M := WindowsBasedEmulatorsPrograms.Count;
  if WindowsBasedEmulatorsParameters.Count > M then
    M := WindowsBasedEmulatorsParameters.Count;
  if WindowsBasedEmulatorsExtensions.Count > M then
    M := WindowsBasedEmulatorsExtensions.Count;
  for i := 0 to 99 do
  begin
    if i < M then
    begin
      FIni.WriteString('WindowsBasedEmulators', 'Name' + IntToStr(i + 1),
        At(WindowsBasedEmulatorsNames, i));
      FIni.WriteString('WindowsBasedEmulators', 'Program' + IntToStr(i + 1),
        At(WindowsBasedEmulatorsPrograms, i));
      FIni.WriteString('WindowsBasedEmulators', 'Parameters' + IntToStr(i + 1),
        At(WindowsBasedEmulatorsParameters, i));
      FIni.WriteString('WindowsBasedEmulators', 'Extensions' + IntToStr(i + 1),
        At(WindowsBasedEmulatorsExtensions, i));
    end
    else
    begin
      FIni.WriteString('WindowsBasedEmulators', 'Name' + IntToStr(i + 1), '');
      FIni.WriteString('WindowsBasedEmulators', 'Program' + IntToStr(i + 1), '');
      FIni.WriteString('WindowsBasedEmulators', 'Parameters' + IntToStr(i + 1), '');
      FIni.WriteString('WindowsBasedEmulators', 'Extensions' + IntToStr(i + 1), '');
    end;
  end;
end;

constructor TPrgSetup.Create(const AFileName: string);
var
  i: Integer;
begin
  inherited Create;
  FFileName := AFileName;
  FIni := TMemIniFile.Create(AFileName);
  FDOSBoxSettings := TList.Create;
  FDOSBoxSettings.Add(TDOSBoxSetting.Create);
  FPackerSettings := TList.Create;
  DOSBoxBasedUserInterpretersPrograms := TStringList.Create;
  DOSBoxBasedUserInterpretersParameters := TStringList.Create;
  DOSBoxBasedUserInterpretersExtensions := TStringList.Create;
  WindowsBasedEmulatorsNames := TStringList.Create;
  WindowsBasedEmulatorsPrograms := TStringList.Create;
  WindowsBasedEmulatorsParameters := TStringList.Create;
  WindowsBasedEmulatorsExtensions := TStringList.Create;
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
  MobyGamesApiKey := '';
  ColOrder := '12345678';
  ColVisible := '11111100';
  ILVS := 'List';
  PathToFREEDOS := '.\VirtualHD\FREEDOS\';
  UpdateCheckURL := 'http://dfendreloaded.sourceforge.net/UpdateInfo.txt';
  GamesListViewBackground := '';
  GamesListViewFontColor := 'clWindowText';
  ScreenshotsListViewBackground := '';
  ScreenshotsListViewFontColor := 'clWindowText';
  GamesTreeViewBackground := '';
  GamesTreeViewFontColor := 'clWindowText';
  ToolbarBackground := '';
  UserGroups := '';
  WaveEncMp3 := '';
  WaveEncOgg := '';
  WaveEncMp3Parameters := '-h -V 0 "%1" "%2"';
  WaveEncOggParameters := '"%1" --output="%2" --quality=10';
  ValueForNotSet := '';
  ProgramVersion := '';
  QBasicPath := '';
  QBasicParams := '/run %s';
  LastAddedDriveType := 'Drive';
  QuickStarterDOSBoxTemplate := '';
  TextEditor := '';
  FilterMain := '';
  FilterSub := '';
  ColWidths := '';
  ColumnWidthsNoExtraInfoMode := '';
  RenameAllExpression := '%P_%N.%E';
  ActiveDataReaderFields := '-XXXXX';
  InstallerNames := 'INSTALL;SETUP;INSTHD;INST;INSTALAR;INSTALLE';
  ExportColumns := 'XXXXXXXXX';
  ArchiveIDFiles := 'FILE_ID.DIZ';
  DefaultTreeFilter := '11111111';
  DefaultFloppyDrive := '';
  ShellScriptPreamble := '#!/bin/bash';
  DOSBoxMapperFile := '.\mapper.map';
  DOSBoxLanguageFile := '';
  SDLVideodriver := 'DirectX';
  DOSBoxCustomSettings := '';
  KeyboardLayout := '';
  Codepage := '';
  ShowLastTab := False;
  MinimizeMain := False;
  MainMaximized := False;
  ShowExtraInfo := True;
  TooltipsInGamesList := True;
  DFendStyleProfileEditor := False;
  EasySetup := True;
  AllowMultiFloppyImagesMount := False;
  AllowPhysFSUsage := False;
  AllowTextModeLineChange := False;
  VersionSpecificUpdateCheck := True;
  FirstRun := True;
  UseShortFolderNames := True;
  AlwaysSetScreenshotFolderAutomatically := True;
  ShowXMLExportMenuItem := False;
  ShowXMLImportMenuItem := False;
  WineEnable := False;
  WineLinuxLinkMode := False;
  WineRemapMounts := False;
  WineRemapScreenshotFolder := False;
  WineRemapMapperFile := False;
  WineRemapDOSBoxFolder := False;
  AllowVGAChipsetSettings := False;
  AllowGlideSettings := False;
  AllowPrinterSettings := False;
  AllowNe2000 := False;
  AllowInnova := False;
  ShowToolbarCaptions := True;
  ShowToolbarButtonClose := False;
  RestoreWindowWhenDOSBoxCloses := False;
  ScreenshotsGamesListUseFirstScreenshot := True;
  ShowFullscreenInfo := True;
  GridLinesInGamesList := False;
  QuickStarterMaximized := False;
  QuickStarterDOSBoxFullscreen := False;
  QuickStarterDOSBoxAutoClose := True;
  FileTypeFallbackForEditor := True;
  AutoFixLineWrap := False;
  ShowShortNameWarnings := True;
  UseWindowsExeIcons := True;
  MinimizeOnWindowsGameStart := False;
  RestoreWhenWindowsGameCloses := False;
  RestoreFilter := True;
  AllowPixelShader := False;
  StoreColWidths := False;
  RenameProfFileOnRenamingProfile := False;
  ScanFolderAllGames := False;
  ScanFolderUseFileName := True;
  ShowAddGameInfoOnEmptyGamesList := True;
  RestorePreviewerCategory := True;
  IgnoreDirectoryCollisions := False;
  CreateConfFilesForProfiles := False;
  AddMountingDataAutomatically := True;
  BinaryCache := True;
  ImportZipWithoutDialogIfPossible := True;
  DOSBoxStartLogging := False;
  DataReaderAllPlatforms := False;
  StoreHistory := True;
  OldDeleteMenuItem := False;
  DefaultUninstall := True;
  AllowPackingWindowsGames := False;
  DataReaderDownloadCompleteMediaLibrary := True;
  ActivateIncompleteFeatures := False;
  MainLeft := -1;
  MainTop := -1;
  MainWidth := -1;
  MainHeight := -1;
  TreeWidth := -1;
  ScreenshotHeight := -1;
  ScreenshotPreviewHeight := 100;
  AddButtonFunction := 2;
  CheckForUpdates := 0;
  LastUpdateCheck := 0;
  StartWindowSize := 0;
  GamesListViewFontSize := 9;
  ScreenshotsListViewFontSize := 9;
  GamesTreeViewFontSize := 9;
  ToolbarFontSize := 9;
  CompressionLevel := 3;
  ScreenshotsGamesListWidth := 150;
  ScreenshotsGamesListHeight := 100;
  QuickStarterLeft := -1;
  QuickStarterTop := -1;
  QuickStarterWidth := -1;
  QuickStarterHeight := -1;
  ScreenshotsGamesListUseScreenshotNr := 1;
  DOSBoxShortFileNameAlgorithm := 3;
  LastWizardMode := 1;
  IconSize := 32;
  ImageFilter := 6;
  NoteLinesInTooltips := 5;
  PreviewerCategory := 0;
  LanguageEditorViewMode := 0;
  LastDataReaderUpdateCheck := 0;
  DataReaderCheckForUpdates := 1;
  PackageListsCheckForUpdates := 0;
  LastPackageListeUpdateCheck := 0;
  CheatsDBCheckForUpdates := 0;
  LastCheatsDBUpdateCheck := 0;
  DOSBoxStartFailedTimeout := 3;
  DataReaderMaxImages := 25;
  ThumbnailCacheSize := 500;
  DataReaderSource := 0;
  for i := 0 to 25 do WineShellLines[i] := '';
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
var
  i: Integer;
begin
  if FDOSBoxSettings <> nil then
  begin
    for i := 0 to FDOSBoxSettings.Count - 1 do
      TDOSBoxSetting(FDOSBoxSettings[i]).Free;
    FDOSBoxSettings.Free;
  end;
  if FPackerSettings <> nil then
  begin
    for i := 0 to FPackerSettings.Count - 1 do
      TPackerSetting(FPackerSettings[i]).Free;
    FPackerSettings.Free;
  end;
  DOSBoxBasedUserInterpretersPrograms.Free;
  DOSBoxBasedUserInterpretersParameters.Free;
  DOSBoxBasedUserInterpretersExtensions.Free;
  WindowsBasedEmulatorsNames.Free;
  WindowsBasedEmulatorsPrograms.Free;
  WindowsBasedEmulatorsParameters.Free;
  WindowsBasedEmulatorsExtensions.Free;
  FIni.Free;
  inherited Destroy;
end;

procedure TPrgSetup.Load;
var
  HomeDir: string;
  i: Integer;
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
  MobyGamesApiKey := FIni.ReadString('ProgramSets', 'MobyGamesApiKey', '');
  ColOrder := FIni.ReadString('ProgramSets', 'ColOrder', '12345678');
  ColVisible := FIni.ReadString('ProgramSets', 'ColVisible', '11111100');
  ILVS := FIni.ReadString('ProgramSets', 'ILVS', 'List');
  PathToFREEDOS := FIni.ReadString('ProgramSets', 'PathToFREEDOS', '.\VirtualHD\FREEDOS\');
  UpdateCheckURL := FIni.ReadString('ProgramSets', 'UpdateCheckURL', 'http://dfendreloaded.sourceforge.net/UpdateInfo.txt');
  GamesListViewBackground := FIni.ReadString('ProgramSets', 'GamesListViewBackground', '');
  GamesListViewFontColor := FIni.ReadString('ProgramSets', 'GamesListViewFontColor', 'clWindowText');
  ScreenshotsListViewBackground := FIni.ReadString('ProgramSets', 'ScreenshotsListViewBackground', '');
  ScreenshotsListViewFontColor := FIni.ReadString('ProgramSets', 'ScreenshotsListViewFontColor', 'clWindowText');
  GamesTreeViewBackground := FIni.ReadString('ProgramSets', 'GamesTreeViewBackground', '');
  GamesTreeViewFontColor := FIni.ReadString('ProgramSets', 'GamesTreeViewFontColor', 'clWindowText');
  ToolbarBackground := FIni.ReadString('ProgramSets', 'ToolbarBackground', '');
  UserGroups := FIni.ReadString('ProgramSets', 'UserGroups', '');
  WaveEncMp3 := FIni.ReadString('ProgramSets', 'WaveEncMp3', '');
  WaveEncOgg := FIni.ReadString('ProgramSets', 'WaveEncOgg', '');
  WaveEncMp3Parameters := FIni.ReadString('ProgramSets', 'WaveEncMp3Parameters', '-h -V 0 "%1" "%2"');
  WaveEncOggParameters := FIni.ReadString('ProgramSets', 'WaveEncOggParameters', '"%1" --output="%2" --quality=10');
  ValueForNotSet := FIni.ReadString('ProgramSets', 'ValueForNotSet', '');
  ProgramVersion := FIni.ReadString('ProgramSets', 'ProgramVersion', '');
  QBasicPath := FIni.ReadString('ProgramSets', 'QBasic', '');
  QBasicParams := FIni.ReadString('ProgramSets', 'QBasicParams', '/run %s');
  LastAddedDriveType := FIni.ReadString('ProgramSets', 'LastAddedDriveType', 'Drive');
  QuickStarterDOSBoxTemplate := FIni.ReadString('ProgramSets', 'QuickStarterDOSBoxTemplate', '');
  TextEditor := FIni.ReadString('ProgramSets', 'TextEditor', '');
  FilterMain := FIni.ReadString('ProgramSets', 'FilterMain', '');
  FilterSub := FIni.ReadString('ProgramSets', 'FilterSub', '');
  ColWidths := FIni.ReadString('ProgramSets', 'ColWidths', '');
  ColumnWidthsNoExtraInfoMode := FIni.ReadString('ProgramSets', 'ColumnWidthsNoExtraInfoMode', '');
  RenameAllExpression := FIni.ReadString('ProgramSets', 'RenameAllExpression', '%P_%N.%E');
  ActiveDataReaderFields := FIni.ReadString('ProgramSets', 'ActiveDataReaderFields', '-XXXXX');
  InstallerNames := FIni.ReadString('ProgramSets', 'InstallerNames', 'INSTALL;SETUP;INSTHD;INST;INSTALAR;INSTALLE');
  ExportColumns := FIni.ReadString('ProgramSets', 'ExportColumns', 'XXXXXXXXX');
  ArchiveIDFiles := FIni.ReadString('ProgramSets', 'ArchiveIDFiles', 'FILE_ID.DIZ');
  DefaultTreeFilter := FIni.ReadString('ProgramSets', 'DefaultTreeFilter', '11111111');
  DefaultFloppyDrive := FIni.ReadString('ProgramSets', 'DefaultFloppyDrive', '');
  ShellScriptPreamble := FIni.ReadString('WineSupport', 'ShellScriptPreamble', '#!/bin/bash');
  { DOSBox-0 keys per oracle TDOSBoxSetting.ReadSettings (section
    'ProgramSets' for Nr=0): LocationMap / DosBoxLanguageFile /
    CustomSettings. Fallback to our earlier (wrong) keys for
    existing LazDFend.ini. }
  DOSBoxMapperFile := FIni.ReadString('ProgramSets', 'LocationMap', '');
  if DOSBoxMapperFile = '' then
    DOSBoxMapperFile := FIni.ReadString('ProgramSets', 'DOSBoxMapperFile', '.\mapper.map');
  DOSBoxLanguageFile := FIni.ReadString('ProgramSets', 'DosBoxLanguageFile', '');
  SDLVideodriver := FIni.ReadString('ProgramSets', 'SDLVideodriver', 'DirectX');
  DOSBoxCustomSettings := FIni.ReadString('ProgramSets', 'CustomSettings', '');
  if DOSBoxCustomSettings = '' then
    DOSBoxCustomSettings := FIni.ReadString('ProgramSets', 'DOSBoxCustomSettings', '');
  KeyboardLayout := FIni.ReadString('ProgramSets', 'KeyboardLayout', '');
  Codepage := FIni.ReadString('ProgramSets', 'Codepage', '');
  ShowLastTab := FIni.ReadBool('ProgramSets', 'ShowLastTab', False);
  MinimizeMain := FIni.ReadBool('ProgramSets', 'Minimize', False);
  MainMaximized := FIni.ReadBool('ProgramSets', 'MainMaximized', False);
  ShowExtraInfo := FIni.ReadBool('ProgramSets', 'ShowExtraInfo', True);
  TooltipsInGamesList := FIni.ReadBool('ProgramSets', 'TooltipsInGamesList', True);
  DFendStyleProfileEditor := FIni.ReadBool('ProgramSets', 'DFendStyleProfileEditor', False);
  EasySetup := FIni.ReadBool('ProgramSets', 'EasySetup', True);
  AllowMultiFloppyImagesMount := FIni.ReadBool('ProgramSets', 'AllowMultiFloppyImagesMount', False);
  AllowPhysFSUsage := FIni.ReadBool('ProgramSets', 'AllowPhysFSUsage', False);
  AllowTextModeLineChange := FIni.ReadBool('ProgramSets', 'AllowTextModeLineChange', False);
  VersionSpecificUpdateCheck := FIni.ReadBool('ProgramSets', 'VersionSpecificUpdateCheck', True);
  FirstRun := FIni.ReadBool('ProgramSets', 'FirstRun', True);
  UseShortFolderNames := FIni.ReadBool('ProgramSets', 'UseShortFolderNames', True);
  AlwaysSetScreenshotFolderAutomatically := FIni.ReadBool('ProgramSets', 'AlwaysSetScreenshotFolderAutomatically', True);
  ShowXMLExportMenuItem := FIni.ReadBool('ProgramSets', 'ShowXMLExportMenuItem', False);
  ShowXMLImportMenuItem := FIni.ReadBool('ProgramSets', 'ShowXMLImportMenuItem', False);
  WineEnable := FIni.ReadBool('WineSupport', 'Enable', False);
  WineLinuxLinkMode := FIni.ReadBool('WineSupport', 'LinuxLinkMode', False);
  WineRemapMounts := FIni.ReadBool('WineSupport', 'RemapMounts', False);
  WineRemapScreenshotFolder := FIni.ReadBool('WineSupport', 'RemapScreenshotFolder', False);
  WineRemapMapperFile := FIni.ReadBool('WineSupport', 'RemapMapperFile', False);
  WineRemapDOSBoxFolder := FIni.ReadBool('WineSupport', 'RemapDOSBoxFolder', False);
  AllowVGAChipsetSettings := FIni.ReadBool('ProgramSets', 'AllowVGAChipsetSettings', False);
  AllowGlideSettings := FIni.ReadBool('ProgramSets', 'AllowGlideSettings', False);
  AllowPrinterSettings := FIni.ReadBool('ProgramSets', 'AllowPrinterSettings', False);
  AllowNe2000 := FIni.ReadBool('ProgramSets', 'AllowNe2000', False);
  AllowInnova := FIni.ReadBool('ProgramSets', 'AllowInnova', False);
  ShowToolbarCaptions := FIni.ReadBool('ProgramSets', 'ShowToolbarCaptions', True);
  ShowToolbarButtonClose := FIni.ReadBool('ProgramSets', 'ShowToolbarButtonClose', False);
  RestoreWindowWhenDOSBoxCloses := FIni.ReadBool('ProgramSets', 'RestoreWindowWhenDOSBoxCloses', False);
  ScreenshotsGamesListUseFirstScreenshot := FIni.ReadBool('ProgramSets', 'ScreenshotsGamesListUseFirstScreenshot', True);
  ShowFullscreenInfo := FIni.ReadBool('ProgramSets', 'ShowFullscreenInfo', True);
  GridLinesInGamesList := FIni.ReadBool('ProgramSets', 'GridLinesInGamesList', False);
  QuickStarterMaximized := FIni.ReadBool('ProgramSets', 'QuickStarterMaximized', False);
  QuickStarterDOSBoxFullscreen := FIni.ReadBool('ProgramSets', 'QuickStarterDOSBoxFullscreen', False);
  QuickStarterDOSBoxAutoClose := FIni.ReadBool('ProgramSets', 'QuickStarterDOSBoxAutoClose', True);
  FileTypeFallbackForEditor := FIni.ReadBool('ProgramSets', 'FileTypeFallbackForEditor', True);
  AutoFixLineWrap := FIni.ReadBool('ProgramSets', 'AutoFixLineWrap', False);
  ShowShortNameWarnings := FIni.ReadBool('ProgramSets', 'ShowShortNameWarnings', True);
  UseWindowsExeIcons := FIni.ReadBool('ProgramSets', 'UseWindowsExeIcons', True);
  MinimizeOnWindowsGameStart := FIni.ReadBool('ProgramSets', 'MinimizeOnWindowsGameStart', False);
  RestoreWhenWindowsGameCloses := FIni.ReadBool('ProgramSets', 'RestoreWhenWindowsGameCloses', False);
  RestoreFilter := FIni.ReadBool('ProgramSets', 'RestoreFilter', True);
  AllowPixelShader := FIni.ReadBool('ProgramSets', 'AllowPixelShader', False);
  StoreColWidths := FIni.ReadBool('ProgramSets', 'StoreColWidths', False);
  RenameProfFileOnRenamingProfile := FIni.ReadBool('ProgramSets', 'RenameProfFileOnRenamingProfile', False);
  ScanFolderAllGames := FIni.ReadBool('ProgramSets', 'ScanFolderAllGames', False);
  ScanFolderUseFileName := FIni.ReadBool('ProgramSets', 'ScanFolderUseFileName', True);
  ShowAddGameInfoOnEmptyGamesList := FIni.ReadBool('ProgramSets', 'ShowAddGameInfoOnEmptyGamesList', True);
  RestorePreviewerCategory := FIni.ReadBool('ProgramSets', 'RestorePreviewerCategory', True);
  IgnoreDirectoryCollisions := FIni.ReadBool('ProgramSets', 'IgnoreDirectoryCollisions', False);
  CreateConfFilesForProfiles := FIni.ReadBool('ProgramSets', 'CreateConfFilesForProfiles', False);
  AddMountingDataAutomatically := FIni.ReadBool('ProgramSets', 'AddMountingDataAutomatically', True);
  BinaryCache := FIni.ReadBool('ProgramSets', 'BinaryCache', True);
  ImportZipWithoutDialogIfPossible := FIni.ReadBool('ProgramSets', 'ImportZipWithoutDialogIfPossible', True);
  DOSBoxStartLogging := FIni.ReadBool('ProgramSets', 'DOSBoxStartLogging', False);
  DataReaderAllPlatforms := FIni.ReadBool('ProgramSets', 'DataReaderAllPlatforms', False);
  StoreHistory := FIni.ReadBool('ProgramSets', 'StoreHistory', True);
  OldDeleteMenuItem := FIni.ReadBool('ProgramSets', 'OldDeleteMenuItem', False);
  DefaultUninstall := FIni.ReadBool('ProgramSets', 'DefaultUninstall', True);
  AllowPackingWindowsGames := FIni.ReadBool('ProgramSets', 'AllowPackingWindowsGames', False);
  DataReaderDownloadCompleteMediaLibrary := FIni.ReadBool('ProgramSets', 'DataReaderDownloadCompleteMediaLibrary', True);
  ActivateIncompleteFeatures := FIni.ReadBool('ProgramSets', 'ActivateIncompleteFeatures', False);
  MainLeft := FIni.ReadInteger('ProgramSets', 'MainLeft', -1);
  MainTop := FIni.ReadInteger('ProgramSets', 'MainTop', -1);
  MainWidth := FIni.ReadInteger('ProgramSets', 'MainWidth', -1);
  MainHeight := FIni.ReadInteger('ProgramSets', 'MainHeight', -1);
  TreeWidth := FIni.ReadInteger('ProgramSets', 'TreeWidth', -1);
  ScreenshotHeight := FIni.ReadInteger('ProgramSets', 'ScreenshotHeight', -1);
  ScreenshotPreviewHeight := FIni.ReadInteger('ProgramSets', 'ScreenshotPreviewHeight', 100);
  AddButtonFunction := FIni.ReadInteger('ProgramSets', 'AddButtonFunction', 2);
  CheckForUpdates := FIni.ReadInteger('ProgramSets', 'CheckForUpdates', 0);
  LastUpdateCheck := FIni.ReadInteger('ProgramSets', 'LastUpdateCheck', 0);
  StartWindowSize := FIni.ReadInteger('ProgramSets', 'StartWindowSize', 0);
  GamesListViewFontSize := FIni.ReadInteger('ProgramSets', 'GamesListViewFontSize', 9);
  ScreenshotsListViewFontSize := FIni.ReadInteger('ProgramSets', 'ScreenshotsListViewFontSize', 9);
  GamesTreeViewFontSize := FIni.ReadInteger('ProgramSets', 'GamesTreeViewFontSize', 9);
  ToolbarFontSize := FIni.ReadInteger('ProgramSets', 'ToolbarFontSize', 9);
  CompressionLevel := FIni.ReadInteger('ProgramSets', 'CompressionLevel', 3);
  ScreenshotsGamesListWidth := FIni.ReadInteger('ProgramSets', 'ScreenshotsGamesListWidth', 150);
  ScreenshotsGamesListHeight := FIni.ReadInteger('ProgramSets', 'ScreenshotsGamesListHeight', 100);
  QuickStarterLeft := FIni.ReadInteger('ProgramSets', 'QuickStarterLeft', -1);
  QuickStarterTop := FIni.ReadInteger('ProgramSets', 'QuickStarterTop', -1);
  QuickStarterWidth := FIni.ReadInteger('ProgramSets', 'QuickStarterWidth', -1);
  QuickStarterHeight := FIni.ReadInteger('ProgramSets', 'QuickStarterHeight', -1);
  ScreenshotsGamesListUseScreenshotNr := FIni.ReadInteger('ProgramSets', 'ScreenshotsGamesListUseScreenshotNr', 1);
  DOSBoxShortFileNameAlgorithm := FIni.ReadInteger('ProgramSets', 'DOSBoxShortFileNameAlgorithm', 3);
  LastWizardMode := FIni.ReadInteger('ProgramSets', 'LastWizardMode', 1);
  IconSize := FIni.ReadInteger('ProgramSets', 'IconSize', 32);
  ImageFilter := FIni.ReadInteger('ProgramSets', 'ImageFilter', 6);
  NoteLinesInTooltips := FIni.ReadInteger('ProgramSets', 'NoteLinesInTooltips', 5);
  PreviewerCategory := FIni.ReadInteger('ProgramSets', 'PreviewerCategory', 0);
  LanguageEditorViewMode := FIni.ReadInteger('ProgramSets', 'LanguageEditorViewMode', 0);
  LastDataReaderUpdateCheck := FIni.ReadInteger('ProgramSets', 'LastDataReaderUpdateCheck', 0);
  DataReaderCheckForUpdates := FIni.ReadInteger('ProgramSets', 'DataReaderCheckForUpdates', 1);
  PackageListsCheckForUpdates := FIni.ReadInteger('ProgramSets', 'PackageListsCheckForUpdates', 0);
  LastPackageListeUpdateCheck := FIni.ReadInteger('ProgramSets', 'LastPackageListeUpdateCheck', 0);
  CheatsDBCheckForUpdates := FIni.ReadInteger('ProgramSets', 'CheatsDBCheckForUpdates', 0);
  LastCheatsDBUpdateCheck := FIni.ReadInteger('ProgramSets', 'LastCheatsDBUpdateCheck', 0);
  DOSBoxStartFailedTimeout := FIni.ReadInteger('ProgramSets', 'DOSBoxStartFailedTimeout', 3);
  DataReaderMaxImages := FIni.ReadInteger('ProgramSets', 'DataReaderMaxImages', 25);
  ThumbnailCacheSize := FIni.ReadInteger('ProgramSets', 'ThumbnailCacheSize', 500);
  DataReaderSource := FIni.ReadInteger('ProgramSets', 'DataReaderSource', 0);
  for i := 0 to 25 do WineShellLines[i] := FIni.ReadString('WineSupport', Chr(Ord('A') + i), '');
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
  if DB0 <> nil then
    DB0.CycleHotkeys := FIni.ReadBool('ProgramSets', 'CycleHotkeys', False);

  ScummVMAdditionalCommandLine := FIni.ReadString('ProgramSets', 'ScummVMAdditionalCommandLine', '');
  MinimizeOnScummVMStart := FIni.ReadBool('ProgramSets', 'MinimizeOnScummVMStart', False);
  CenterScummVMWindow := FIni.ReadBool('ProgramSets', 'CenterScummVMWindow', False);
  HideScummVMConsole := FIni.ReadBool('ProgramSets', 'HideScummVMConsole', True);
  RestoreWhenScummVMCloses := FIni.ReadBool('ProgramSets', 'RestoreWhenScummVMCloses', False);
  LoadDOSBoxSettings;
  LoadPackerSettings;
  LoadStringLists;
end;

procedure TPrgSetup.Save;
var
  i: Integer;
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
  FIni.WriteString('ProgramSets', 'MobyGamesApiKey', MobyGamesApiKey);
  FIni.WriteString('ProgramSets', 'ColOrder', ColOrder);
  FIni.WriteString('ProgramSets', 'ColVisible', ColVisible);
  FIni.WriteString('ProgramSets', 'ILVS', ILVS);
  FIni.WriteString('ProgramSets', 'PathToFREEDOS', PathToFREEDOS);
  FIni.WriteString('ProgramSets', 'UpdateCheckURL', UpdateCheckURL);
  FIni.WriteString('ProgramSets', 'GamesListViewBackground', GamesListViewBackground);
  FIni.WriteString('ProgramSets', 'GamesListViewFontColor', GamesListViewFontColor);
  FIni.WriteString('ProgramSets', 'ScreenshotsListViewBackground', ScreenshotsListViewBackground);
  FIni.WriteString('ProgramSets', 'ScreenshotsListViewFontColor', ScreenshotsListViewFontColor);
  FIni.WriteString('ProgramSets', 'GamesTreeViewBackground', GamesTreeViewBackground);
  FIni.WriteString('ProgramSets', 'GamesTreeViewFontColor', GamesTreeViewFontColor);
  FIni.WriteString('ProgramSets', 'ToolbarBackground', ToolbarBackground);
  FIni.WriteString('ProgramSets', 'UserGroups', UserGroups);
  FIni.WriteString('ProgramSets', 'WaveEncMp3', WaveEncMp3);
  FIni.WriteString('ProgramSets', 'WaveEncOgg', WaveEncOgg);
  FIni.WriteString('ProgramSets', 'WaveEncMp3Parameters', WaveEncMp3Parameters);
  FIni.WriteString('ProgramSets', 'WaveEncOggParameters', WaveEncOggParameters);
  FIni.WriteString('ProgramSets', 'ValueForNotSet', ValueForNotSet);
  FIni.WriteString('ProgramSets', 'ProgramVersion', ProgramVersion);
  FIni.WriteString('ProgramSets', 'QBasic', QBasicPath);
  FIni.WriteString('ProgramSets', 'QBasicParams', QBasicParams);
  FIni.WriteString('ProgramSets', 'LastAddedDriveType', LastAddedDriveType);
  FIni.WriteString('ProgramSets', 'QuickStarterDOSBoxTemplate', QuickStarterDOSBoxTemplate);
  FIni.WriteString('ProgramSets', 'TextEditor', TextEditor);
  FIni.WriteString('ProgramSets', 'FilterMain', FilterMain);
  FIni.WriteString('ProgramSets', 'FilterSub', FilterSub);
  FIni.WriteString('ProgramSets', 'ColWidths', ColWidths);
  FIni.WriteString('ProgramSets', 'ColumnWidthsNoExtraInfoMode', ColumnWidthsNoExtraInfoMode);
  FIni.WriteString('ProgramSets', 'RenameAllExpression', RenameAllExpression);
  FIni.WriteString('ProgramSets', 'ActiveDataReaderFields', ActiveDataReaderFields);
  FIni.WriteString('ProgramSets', 'InstallerNames', InstallerNames);
  FIni.WriteString('ProgramSets', 'ExportColumns', ExportColumns);
  FIni.WriteString('ProgramSets', 'ArchiveIDFiles', ArchiveIDFiles);
  FIni.WriteString('ProgramSets', 'DefaultTreeFilter', DefaultTreeFilter);
  FIni.WriteString('ProgramSets', 'DefaultFloppyDrive', DefaultFloppyDrive);
  FIni.WriteString('WineSupport', 'ShellScriptPreamble', ShellScriptPreamble);
  FIni.WriteString('ProgramSets', 'LocationMap', DOSBoxMapperFile);
  FIni.DeleteKey('ProgramSets', 'DOSBoxMapperFile');
  FIni.WriteString('ProgramSets', 'DosBoxLanguageFile', DOSBoxLanguageFile);
  FIni.WriteString('ProgramSets', 'SDLVideodriver', SDLVideodriver);
  FIni.WriteString('ProgramSets', 'CustomSettings', DOSBoxCustomSettings);
  FIni.DeleteKey('ProgramSets', 'DOSBoxCustomSettings');
  FIni.WriteString('ProgramSets', 'KeyboardLayout', KeyboardLayout);
  FIni.WriteString('ProgramSets', 'Codepage', Codepage);
  FIni.WriteBool('ProgramSets', 'ShowLastTab', ShowLastTab);
  FIni.WriteBool('ProgramSets', 'Minimize', MinimizeMain);
  FIni.WriteBool('ProgramSets', 'MainMaximized', MainMaximized);
  FIni.WriteBool('ProgramSets', 'ShowExtraInfo', ShowExtraInfo);
  FIni.WriteBool('ProgramSets', 'TooltipsInGamesList', TooltipsInGamesList);
  FIni.WriteBool('ProgramSets', 'DFendStyleProfileEditor', DFendStyleProfileEditor);
  FIni.WriteBool('ProgramSets', 'EasySetup', EasySetup);
  FIni.WriteBool('ProgramSets', 'AllowMultiFloppyImagesMount', AllowMultiFloppyImagesMount);
  FIni.WriteBool('ProgramSets', 'AllowPhysFSUsage', AllowPhysFSUsage);
  FIni.WriteBool('ProgramSets', 'AllowTextModeLineChange', AllowTextModeLineChange);
  FIni.WriteBool('ProgramSets', 'VersionSpecificUpdateCheck', VersionSpecificUpdateCheck);
  FIni.WriteBool('ProgramSets', 'FirstRun', FirstRun);
  FIni.WriteBool('ProgramSets', 'UseShortFolderNames', UseShortFolderNames);
  FIni.WriteBool('ProgramSets', 'AlwaysSetScreenshotFolderAutomatically', AlwaysSetScreenshotFolderAutomatically);
  FIni.WriteBool('ProgramSets', 'ShowXMLExportMenuItem', ShowXMLExportMenuItem);
  FIni.WriteBool('ProgramSets', 'ShowXMLImportMenuItem', ShowXMLImportMenuItem);
  FIni.WriteBool('WineSupport', 'Enable', WineEnable);
  FIni.WriteBool('WineSupport', 'LinuxLinkMode', WineLinuxLinkMode);
  FIni.WriteBool('WineSupport', 'RemapMounts', WineRemapMounts);
  FIni.WriteBool('WineSupport', 'RemapScreenshotFolder', WineRemapScreenshotFolder);
  FIni.WriteBool('WineSupport', 'RemapMapperFile', WineRemapMapperFile);
  FIni.WriteBool('WineSupport', 'RemapDOSBoxFolder', WineRemapDOSBoxFolder);
  FIni.WriteBool('ProgramSets', 'AllowVGAChipsetSettings', AllowVGAChipsetSettings);
  FIni.WriteBool('ProgramSets', 'AllowGlideSettings', AllowGlideSettings);
  FIni.WriteBool('ProgramSets', 'AllowPrinterSettings', AllowPrinterSettings);
  FIni.WriteBool('ProgramSets', 'AllowNe2000', AllowNe2000);
  FIni.WriteBool('ProgramSets', 'AllowInnova', AllowInnova);
  FIni.WriteBool('ProgramSets', 'ShowToolbarCaptions', ShowToolbarCaptions);
  FIni.WriteBool('ProgramSets', 'ShowToolbarButtonClose', ShowToolbarButtonClose);
  FIni.WriteBool('ProgramSets', 'RestoreWindowWhenDOSBoxCloses', RestoreWindowWhenDOSBoxCloses);
  FIni.WriteBool('ProgramSets', 'ScreenshotsGamesListUseFirstScreenshot', ScreenshotsGamesListUseFirstScreenshot);
  FIni.WriteBool('ProgramSets', 'ShowFullscreenInfo', ShowFullscreenInfo);
  FIni.WriteBool('ProgramSets', 'GridLinesInGamesList', GridLinesInGamesList);
  FIni.WriteBool('ProgramSets', 'QuickStarterMaximized', QuickStarterMaximized);
  FIni.WriteBool('ProgramSets', 'QuickStarterDOSBoxFullscreen', QuickStarterDOSBoxFullscreen);
  FIni.WriteBool('ProgramSets', 'QuickStarterDOSBoxAutoClose', QuickStarterDOSBoxAutoClose);
  FIni.WriteBool('ProgramSets', 'FileTypeFallbackForEditor', FileTypeFallbackForEditor);
  FIni.WriteBool('ProgramSets', 'AutoFixLineWrap', AutoFixLineWrap);
  FIni.WriteBool('ProgramSets', 'ShowShortNameWarnings', ShowShortNameWarnings);
  FIni.WriteBool('ProgramSets', 'UseWindowsExeIcons', UseWindowsExeIcons);
  FIni.WriteBool('ProgramSets', 'MinimizeOnWindowsGameStart', MinimizeOnWindowsGameStart);
  FIni.WriteBool('ProgramSets', 'RestoreWhenWindowsGameCloses', RestoreWhenWindowsGameCloses);
  FIni.WriteBool('ProgramSets', 'RestoreFilter', RestoreFilter);
  FIni.WriteBool('ProgramSets', 'AllowPixelShader', AllowPixelShader);
  FIni.WriteBool('ProgramSets', 'StoreColWidths', StoreColWidths);
  FIni.WriteBool('ProgramSets', 'RenameProfFileOnRenamingProfile', RenameProfFileOnRenamingProfile);
  FIni.WriteBool('ProgramSets', 'ScanFolderAllGames', ScanFolderAllGames);
  FIni.WriteBool('ProgramSets', 'ScanFolderUseFileName', ScanFolderUseFileName);
  FIni.WriteBool('ProgramSets', 'ShowAddGameInfoOnEmptyGamesList', ShowAddGameInfoOnEmptyGamesList);
  FIni.WriteBool('ProgramSets', 'RestorePreviewerCategory', RestorePreviewerCategory);
  FIni.WriteBool('ProgramSets', 'IgnoreDirectoryCollisions', IgnoreDirectoryCollisions);
  FIni.WriteBool('ProgramSets', 'CreateConfFilesForProfiles', CreateConfFilesForProfiles);
  FIni.WriteBool('ProgramSets', 'AddMountingDataAutomatically', AddMountingDataAutomatically);
  FIni.WriteBool('ProgramSets', 'BinaryCache', BinaryCache);
  FIni.WriteBool('ProgramSets', 'ImportZipWithoutDialogIfPossible', ImportZipWithoutDialogIfPossible);
  FIni.WriteBool('ProgramSets', 'DOSBoxStartLogging', DOSBoxStartLogging);
  FIni.WriteBool('ProgramSets', 'DataReaderAllPlatforms', DataReaderAllPlatforms);
  FIni.WriteBool('ProgramSets', 'StoreHistory', StoreHistory);
  FIni.WriteBool('ProgramSets', 'OldDeleteMenuItem', OldDeleteMenuItem);
  FIni.WriteBool('ProgramSets', 'DefaultUninstall', DefaultUninstall);
  FIni.WriteBool('ProgramSets', 'AllowPackingWindowsGames', AllowPackingWindowsGames);
  FIni.WriteBool('ProgramSets', 'DataReaderDownloadCompleteMediaLibrary', DataReaderDownloadCompleteMediaLibrary);
  FIni.WriteBool('ProgramSets', 'ActivateIncompleteFeatures', ActivateIncompleteFeatures);
  FIni.WriteInteger('ProgramSets', 'MainLeft', MainLeft);
  FIni.WriteInteger('ProgramSets', 'MainTop', MainTop);
  FIni.WriteInteger('ProgramSets', 'MainWidth', MainWidth);
  FIni.WriteInteger('ProgramSets', 'MainHeight', MainHeight);
  FIni.WriteInteger('ProgramSets', 'TreeWidth', TreeWidth);
  FIni.WriteInteger('ProgramSets', 'ScreenshotHeight', ScreenshotHeight);
  FIni.WriteInteger('ProgramSets', 'ScreenshotPreviewHeight', ScreenshotPreviewHeight);
  FIni.WriteInteger('ProgramSets', 'AddButtonFunction', AddButtonFunction);
  FIni.WriteInteger('ProgramSets', 'CheckForUpdates', CheckForUpdates);
  FIni.WriteInteger('ProgramSets', 'LastUpdateCheck', LastUpdateCheck);
  FIni.WriteInteger('ProgramSets', 'StartWindowSize', StartWindowSize);
  FIni.WriteInteger('ProgramSets', 'GamesListViewFontSize', GamesListViewFontSize);
  FIni.WriteInteger('ProgramSets', 'ScreenshotsListViewFontSize', ScreenshotsListViewFontSize);
  FIni.WriteInteger('ProgramSets', 'GamesTreeViewFontSize', GamesTreeViewFontSize);
  FIni.WriteInteger('ProgramSets', 'ToolbarFontSize', ToolbarFontSize);
  FIni.WriteInteger('ProgramSets', 'CompressionLevel', CompressionLevel);
  FIni.WriteInteger('ProgramSets', 'ScreenshotsGamesListWidth', ScreenshotsGamesListWidth);
  FIni.WriteInteger('ProgramSets', 'ScreenshotsGamesListHeight', ScreenshotsGamesListHeight);
  FIni.WriteInteger('ProgramSets', 'QuickStarterLeft', QuickStarterLeft);
  FIni.WriteInteger('ProgramSets', 'QuickStarterTop', QuickStarterTop);
  FIni.WriteInteger('ProgramSets', 'QuickStarterWidth', QuickStarterWidth);
  FIni.WriteInteger('ProgramSets', 'QuickStarterHeight', QuickStarterHeight);
  FIni.WriteInteger('ProgramSets', 'ScreenshotsGamesListUseScreenshotNr', ScreenshotsGamesListUseScreenshotNr);
  FIni.WriteInteger('ProgramSets', 'DOSBoxShortFileNameAlgorithm', DOSBoxShortFileNameAlgorithm);
  FIni.WriteInteger('ProgramSets', 'LastWizardMode', LastWizardMode);
  FIni.WriteInteger('ProgramSets', 'IconSize', IconSize);
  FIni.WriteInteger('ProgramSets', 'ImageFilter', ImageFilter);
  FIni.WriteInteger('ProgramSets', 'NoteLinesInTooltips', NoteLinesInTooltips);
  FIni.WriteInteger('ProgramSets', 'PreviewerCategory', PreviewerCategory);
  FIni.WriteInteger('ProgramSets', 'LanguageEditorViewMode', LanguageEditorViewMode);
  FIni.WriteInteger('ProgramSets', 'LastDataReaderUpdateCheck', LastDataReaderUpdateCheck);
  FIni.WriteInteger('ProgramSets', 'DataReaderCheckForUpdates', DataReaderCheckForUpdates);
  FIni.WriteInteger('ProgramSets', 'PackageListsCheckForUpdates', PackageListsCheckForUpdates);
  FIni.WriteInteger('ProgramSets', 'LastPackageListeUpdateCheck', LastPackageListeUpdateCheck);
  FIni.WriteInteger('ProgramSets', 'CheatsDBCheckForUpdates', CheatsDBCheckForUpdates);
  FIni.WriteInteger('ProgramSets', 'LastCheatsDBUpdateCheck', LastCheatsDBUpdateCheck);
  FIni.WriteInteger('ProgramSets', 'DOSBoxStartFailedTimeout', DOSBoxStartFailedTimeout);
  FIni.WriteInteger('ProgramSets', 'DataReaderMaxImages', DataReaderMaxImages);
  FIni.WriteInteger('ProgramSets', 'ThumbnailCacheSize', ThumbnailCacheSize);
  FIni.WriteInteger('ProgramSets', 'DataReaderSource', DataReaderSource);
  for i := 0 to 25 do FIni.WriteString('WineSupport', Chr(Ord('A') + i), WineShellLines[i]);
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

  { installations 1..N in [DOSBox-2..] sections; surplus sections after
    the list are deleted (oracle DeleteOldDOSBoxSettings) }
  for i := 1 to FDOSBoxSettings.Count - 1 do
    TDOSBoxSetting(FDOSBoxSettings[i]).SaveToIni(FIni, i);
  i := FDOSBoxSettings.Count + 1;
  while FIni.SectionExists('DOSBox-' + IntToStr(i)) do
  begin
    FIni.EraseSection('DOSBox-' + IntToStr(i));
    Inc(i);
  end;
  for i := 0 to FPackerSettings.Count - 1 do
    TPackerSetting(FPackerSettings[i]).SaveToIni(FIni, i);
  i := FPackerSettings.Count + 1;
  while FIni.SectionExists('Packer-' + IntToStr(i)) do
  begin
    FIni.EraseSection('Packer-' + IntToStr(i));
    Inc(i);
  end;
  SaveStringLists;

  FIni.UpdateFile;
end;

end.
