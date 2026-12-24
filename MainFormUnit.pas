unit MainFormUnit;

{ Main form - replica of the original D-Fend Reloaded layout:
  toolbar + search at the top, group tree on the left, game list on the right,
  work panel with tabs (Screenshots/Sounds/Videos/Notes/Data) below.
  UI phase: data comes from demo profiles in GameProfileUnit, launching
  DOSBox/ScummVM is not implemented yet. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Forms, Controls, Graphics, Dialogs, Menus, StdCtrls,
  ComCtrls, ExtCtrls, Buttons, Process, GameProfileUnit, DosBoxUnit;

type
  TMainForm = class(TForm)
    MainMenu1: TMainMenu;
    MenuFile: TMenuItem;
    MenuFileImport: TMenuItem;
    MenuFileImportConf: TMenuItem;
    MenuFileImportProf: TMenuItem;
    SepFileImport1: TMenuItem;
    MenuFileImportZip: TMenuItem;
    MenuFileImportFolder: TMenuItem;
    MenuFileExport: TMenuItem;
    MenuFileCreateConf: TMenuItem;
    MenuFileSetup: TMenuItem;
    MenuFileQuit: TMenuItem;
    MenuView: TMenuItem;
    MenuViewMenubar: TMenuItem;
    MenuViewToolbar: TMenuItem;
    MenuViewTree: TMenuItem;
    MenuViewCapture: TMenuItem;
    MenuViewSearch: TMenuItem;
    MenuViewExtraInfo: TMenuItem;
    MenuViewTooltips: TMenuItem;
    SepViewModes: TMenuItem;
    MenuViewSimpleListNoIcons: TMenuItem;
    MenuViewSimpleList: TMenuItem;
    MenuViewListNoIcons: TMenuItem;
    MenuViewReport: TMenuItem;
    MenuViewSmallIcons: TMenuItem;
    MenuViewIcons: TMenuItem;
    MenuViewScreenshots: TMenuItem;
    SepViewQuickStarter: TMenuItem;
    MenuViewQuickStarter: TMenuItem;
    MenuRun: TMenuItem;
    MenuRunGame: TMenuItem;
    MenuRunSetup: TMenuItem;
    SepRun1: TMenuItem;
    MenuRunExtraFile: TMenuItem;
    MenuRunDosBox: TMenuItem;
    MenuRunDosBoxKeymapper: TMenuItem;
    MenuRunOpenDosBoxConf: TMenuItem;
    MenuRunDosBoxOutputTest: TMenuItem;
    SepRun2: TMenuItem;
    MenuRunScummVM: TMenuItem;
    MenuRunOpenScummVMConf: TMenuItem;
    MenuProfile: TMenuItem;
    MenuProfileAddManually: TMenuItem;
    MenuProfileAdd: TMenuItem;
    MenuProfileAddWizard: TMenuItem;
    MenuProfileAddScummVM: TMenuItem;
    MenuProfileAddWindows: TMenuItem;
    MenuProfileAddOther: TMenuItem;
    MenuProfileAddFromTemplate: TMenuItem;
    MenuProfileImportZip: TMenuItem;
    MenuProfileAddInstallationSupport: TMenuItem;
    MenuProfileDownloadPackages: TMenuItem;
    SepProfileAdd1: TMenuItem;
    SepProfile1: TMenuItem;
    MenuProfileEdit: TMenuItem;
    MenuProfileCopy: TMenuItem;
    MenuProfileDelete: TMenuItem;
    MenuProfileDeinstall: TMenuItem;
    MenuProfileFavorite: TMenuItem;
    SepProfile3: TMenuItem;
    MenuProfileViewConf: TMenuItem;
    MenuProfileViewIni: TMenuItem;
    MenuProfileFilesFolders: TMenuItem;
    MenuProfileOpenFolder: TMenuItem;
    MenuProfileOpenCaptureFolder: TMenuItem;
    MenuProfileOpenDataFolder: TMenuItem;
    MenuProfileOpenFileInProgramFolder: TMenuItem;
    MenuProfileOpenFileInDataFolder: TMenuItem;
    MenuProfileWWW: TMenuItem;
    MenuProfileSearchGame: TMenuItem;
    SepProfile2: TMenuItem;
    MenuProfileShortcut: TMenuItem;
    MenuExtras: TMenuItem;
    MenuExtrasSetup: TMenuItem;
    MenuExtrasTemplates: TMenuItem;
    MenuExtrasIcons: TMenuItem;
    MenuExtrasShortcuts: TMenuItem;
    MenuFileExportGamesList: TMenuItem;
    SepFileExport1: TMenuItem;
    MenuFileCreateZip: TMenuItem;
    MenuProfileCreatePackage: TMenuItem;
    MenuExtrasPackages: TMenuItem;
    MenuExtrasScan: TMenuItem;
    MenuExtrasOpenGamesFolder: TMenuItem;
    MenuExtrasViewLogs: TMenuItem;
    MenuExtrasChangeProfiles: TMenuItem;
    MenuExtrasDeinstallMultiple: TMenuItem;
    MenuExtrasTransfer: TMenuItem;
    MenuExtrasImageFiles: TMenuItem;
    MenuExtrasCreateImage: TMenuItem;
    MenuExtrasImageFromFolder: TMenuItem;
    MenuExtrasExtractImage: TMenuItem;
    MenuExtrasImageFromProfile: TMenuItem;
    MenuExtrasCheckProfiles: TMenuItem;
    SepExtrasTranslation: TMenuItem;
    MenuExtrasTranslation: TMenuItem;
    MenuExtrasTranslationDFendReloaded: TMenuItem;
    MenuExtrasTranslationDOSBox: TMenuItem;
    MenuHelp: TMenuItem;
    MenuProfileEditMultiple: TMenuItem;
    MenuHelpContents: TMenuItem;
    MenuHelpHelp: TMenuItem;
    MenuHelpIntroduction: TMenuItem;
    MenuHelpGetGames: TMenuItem;
    MenuHelpAddingGames: TMenuItem;
    SepHelp1: TMenuItem;
    MenuHelpHomepage: TMenuItem;
    MenuHelpForum: TMenuItem;
    SepHelp2: TMenuItem;
    MenuHelpDosBox: TMenuItem;
    MenuHelpDosBoxManual: TMenuItem;
    MenuHelpDosBoxFAQ: TMenuItem;
    MenuHelpDosBoxIntroWeb: TMenuItem;
    MenuHelpDosBoxIntro: TMenuItem;
    MenuHelpDosBoxHotkeysWeb: TMenuItem;
    MenuHelpDosBoxHotkeys: TMenuItem;
    SepHelpDosBox1: TMenuItem;
    MenuHelpDosBoxHomepage: TMenuItem;
    MenuHelpDosBoxCompatibility: TMenuItem;
    MenuHelpDemoCompatibility: TMenuItem;
    MenuHelpScummVM: TMenuItem;
    MenuHelpScummVMManual: TMenuItem;
    MenuHelpScummVMFAQ: TMenuItem;
    SepHelpScummVM1: TMenuItem;
    MenuHelpScummVMHomepage: TMenuItem;
    MenuHelpScummVMCompatibility: TMenuItem;
    MenuHelpScummVMCompatibilityIntern: TMenuItem;
    SepHelp3: TMenuItem;
    MenuHelpAbandonware: TMenuItem;
    MenuHelpOperationMode: TMenuItem;
    MenuHelpStatistics: TMenuItem;
    MenuHelpUpdates: TMenuItem;
    MenuHelpAbout: TMenuItem;
    PanelTop: TPanel;
    btnRun: TBitBtn;
    btnRunSetup: TBitBtn;
    btnAdd: TBitBtn;
    btnEdit: TBitBtn;
    btnDelete: TBitBtn;
    btnSetup: TBitBtn;
    btnHelp: TBitBtn;
    lblSearch: TLabel;
    SearchEdit: TEdit;
    PanelLeft: TPanel;
    TreeView: TTreeView;
    SplitterLeft: TSplitter;
    PanelRight: TPanel;
    GamesListView: TListView;
    GameIconImageList: TImageList;
    TreeImageList: TImageList;
    SplitterHor: TSplitter;
    CapturePageControl: TPageControl;
    TabScreenshots: TTabSheet;
    TabSounds: TTabSheet;
    TabVideos: TTabSheet;
    TabNotes: TTabSheet;
    TabData: TTabSheet;
    ScreenshotScroll: TScrollBox;
    ScreenshotPaint: TPanel;
    lblScreenshotsInfo: TLabel;
    lblSoundsInfo: TLabel;
    lblVideosInfo: TLabel;
    SoundListView: TListView;
    VideoListView: TListView;
    NotesMemo: TMemo;
    PanelNotesBar: TPanel;
    btnNotesCut: TBitBtn;
    btnNotesCopy: TBitBtn;
    btnNotesPaste: TBitBtn;
    btnNotesUndo: TBitBtn;
    lblDataInfo: TLabel;
    StatusBar: TStatusBar;
    PopupMenuGames: TPopupMenu;
    PopupRun: TMenuItem;
    PopupRunSetup: TMenuItem;
    PopupEdit: TMenuItem;
    PopupDelete: TMenuItem;
    PopupDeinstall: TMenuItem;
    PopupFavorite: TMenuItem;
    PopupOpenInEditor: TMenuItem;
    SepPopup1: TMenuItem;
    PopupRunExtraFile: TMenuItem;
    PopupCopy: TMenuItem;
    SepPopup2: TMenuItem;
    PopupCreatePackage: TMenuItem;
    PopupViewConf: TMenuItem;
    PopupViewIni: TMenuItem;
    PopupCreateShortcut: TMenuItem;
    SepPopup3: TMenuItem;
    PopupFilesFolders: TMenuItem;
    PopupOpenFolder: TMenuItem;
    PopupOpenCaptureFolder: TMenuItem;
    PopupOpenDataFolder: TMenuItem;
    PopupOpenFileInProgramFolder: TMenuItem;
    PopupOpenFileInDataFolder: TMenuItem;
    PopupWWW: TMenuItem;
    PopupSearchGame: TMenuItem;
    PopupViews: TMenuItem;
    PopupViewSimpleListNoIcons: TMenuItem;
    PopupViewSimpleList: TMenuItem;
    PopupViewListNoIcons: TMenuItem;
    PopupViewReport: TMenuItem;
    PopupViewSmallIcons: TMenuItem;
    PopupViewIcons: TMenuItem;
    PopupViewScreenshots: TMenuItem;
    PopupScreenshots: TPopupMenu;
    PopupScrRenameAll: TMenuItem;
    ScrPopOpen: TMenuItem;
    ScrPopOpenExternal: TMenuItem;
    ScrPopOpenCaptureFolder: TMenuItem;
    SepScr1: TMenuItem;
    ScrPopRefresh: TMenuItem;
    SepScr2: TMenuItem;
    ScrPopImport: TMenuItem;
    ScrPopCopy: TMenuItem;
    ScrPopSave: TMenuItem;
    ScrPopRename: TMenuItem;
    ScrPopDelete: TMenuItem;
    ScrPopDeleteAll: TMenuItem;
    PopupSounds: TPopupMenu;
    PopupSndRenameAll: TMenuItem;
    SndPopOpen: TMenuItem;
    SndPopOpenExternal: TMenuItem;
    SndPopOpenCaptureFolder: TMenuItem;
    SepSnd1: TMenuItem;
    SndPopRefresh: TMenuItem;
    SepSnd2: TMenuItem;
    SndPopImport: TMenuItem;
    SndPopSave: TMenuItem;
    SndPopSaveMp3: TMenuItem;
    SndPopSaveOgg: TMenuItem;
    SndPopRename: TMenuItem;
    SndPopDelete: TMenuItem;
    SndPopDeleteAll: TMenuItem;
    SepSnd3: TMenuItem;
    SndPopSaveMp3All: TMenuItem;
    SndPopSaveOggAll: TMenuItem;
    PopupVideos: TPopupMenu;
    PopupTreeView: TPopupMenu;
    TreePopUserFilters: TMenuItem;
    PopupToolbar: TPopupMenu;
    ToolbarPopShowMenubar: TMenuItem;
    SepToolbarPop: TMenuItem;
    ToolbarPopSetupButtons: TMenuItem;
    ToolbarPopSetupIconSet: TMenuItem;
    PopupVidRenameAll: TMenuItem;
    VidPopOpen: TMenuItem;
    VidPopOpenExternal: TMenuItem;
    VidPopOpenCaptureFolder: TMenuItem;
    SepVid1: TMenuItem;
    VidPopRefresh: TMenuItem;
    SepVid2: TMenuItem;
    VidPopImport: TMenuItem;
    VidPopSave: TMenuItem;
    VidPopRename: TMenuItem;
    VidPopDelete: TMenuItem;
    VidPopDeleteAll: TMenuItem;
    OpenDialogExe: TOpenDialog;
    SelectDirectoryDialog1: TSelectDirectoryDialog;
    procedure FormCreate(Sender: TObject);
    procedure FormDestroy(Sender: TObject);
    procedure FormShow(Sender: TObject);
    procedure QuitClick(Sender: TObject);
    procedure ImportProfilesClick(Sender: TObject);
    procedure MenuFileImportClick(Sender: TObject);
    procedure MenuFileImportProfClick(Sender: TObject);
    procedure MenuFileExportClick(Sender: TObject);
    procedure MenuFileCreateConfClick(Sender: TObject);
    procedure StubClick(Sender: TObject);
    procedure MenuHelpContentsClick(Sender: TObject);
    procedure SetupClick(Sender: TObject);
    procedure ScanClick(Sender: TObject);
    procedure TemplatesClick(Sender: TObject);
    procedure IconsClick(Sender: TObject);
    procedure ShortcutClick(Sender: TObject);
    procedure ShortcutsClick(Sender: TObject);
    procedure InstallPackageClick(Sender: TObject);
    procedure CreatePackageClick(Sender: TObject);
    procedure PackagesClick(Sender: TObject);
    procedure AboutClick(Sender: TObject);
    procedure MenuHelpUpdatesClick(Sender: TObject);
    procedure AddClick(Sender: TObject);
    procedure AddWizardClick(Sender: TObject);
    procedure ProfileAddMenuWork(Sender: TObject);
    procedure AddProfile(const ExeFile, Mode: string; TemplateNr: Integer);
    procedure AddProfileForWindowsEmulator(Nr: Integer);
    function SelectProgramFile(var FileName: string;
      const HintFirstFile, HintSecondFile: string;
      WindowsMode: Boolean; OtherEmulator: Integer): Boolean;
    procedure UpdateProfileAddMenus;
    procedure SelectProfileInList(P: TGameProfile);
    function FindProfileByName(const AName: string): TGameProfile;
    function SaveNewProfile(P: TGameProfile): Boolean;
    function RunGameProfile(P: TGameProfile; RunSetup: Boolean): Boolean;
    procedure EditClick(Sender: TObject);
    procedure EditMultipleClick(Sender: TObject);
    procedure DeleteClick(Sender: TObject);
    procedure DeleteButtonClick(Sender: TObject);
    procedure UninstallClick(Sender: TObject);
    procedure UninstallMultipleClick(Sender: TObject);
    procedure TransferClick(Sender: TObject);
    procedure CreateImageClick(Sender: TObject);
    procedure ImageFromFolderClick(Sender: TObject);
    procedure ImageFromProfileClick(Sender: TObject);
    procedure ExtractImageClick(Sender: TObject);
    procedure LanguageEditorDFendClick(Sender: TObject);
    procedure LanguageEditorDOSBoxClick(Sender: TObject);
    procedure ReloadLanguageAfterEdit;
    procedure OpenLanguageEditorAfterSetup(Mode: Integer);
    procedure CheckProfilesClick(Sender: TObject);
    procedure ShowInfoTextDialog(const ACaption: string; ALines: TStringList);
    procedure CopyClick(Sender: TObject);
    procedure FavoriteClick(Sender: TObject);
    procedure PopupOpenInEditorClick(Sender: TObject);
    procedure AddScummVMClick(Sender: TObject);
    procedure ViewConfClick(Sender: TObject);
    procedure ViewScummVMIniClick(Sender: TObject);
    procedure OpenProgramFolderClick(Sender: TObject);
    procedure OpenCaptureFolderClick(Sender: TObject);
    procedure OpenDataFolderClick(Sender: TObject);
    procedure RebuildExtraFileMenus;
    procedure ExtraFileClick(Sender: TObject);
    procedure RebuildFolderFileMenus;
    function AddDirToMenu(const ADir: string; ADataFolder: Boolean;
      AMenu1, AMenu2: TMenuItem; ALevel: Integer): Boolean;
    procedure OpenFolderFileClick(Sender: TObject);
    procedure RebuildWWWMenus;
    procedure RebuildSearchMenus;
    procedure WWWLinkClick(Sender: TObject);
    procedure SearchLinkClick(Sender: TObject);
    procedure RebuildOldGamesMenu;
    procedure OldGamesLinkClick(Sender: TObject);
    procedure ScummVMGamesListClick(Sender: TObject);
    procedure DosBoxOutputTestClick(Sender: TObject);
    procedure RenameAllScrClick(Sender: TObject);
    procedure RenameAllSndClick(Sender: TObject);
    procedure RenameAllVidClick(Sender: TObject);
    procedure ScrOpenClick(Sender: TObject);
    procedure ScrOpenExternalClick(Sender: TObject);
    procedure ScrImportClick(Sender: TObject);
    procedure ScrCopyClick(Sender: TObject);
    procedure ScrSaveClick(Sender: TObject);
    procedure ScrRenameClick(Sender: TObject);
    procedure ScrDeleteClick(Sender: TObject);
    procedure ScrDeleteAllClick(Sender: TObject);
    procedure SndOpenClick(Sender: TObject);
    procedure SndOpenExternalClick(Sender: TObject);
    procedure SndImportClick(Sender: TObject);
    procedure SndSaveClick(Sender: TObject);
    procedure SndSaveMp3Click(Sender: TObject);
    procedure SndSaveOggClick(Sender: TObject);
    procedure SndRenameClick(Sender: TObject);
    procedure SndDeleteClick(Sender: TObject);
    procedure SndDeleteAllClick(Sender: TObject);
    procedure SndSaveMp3AllClick(Sender: TObject);
    procedure SndSaveOggAllClick(Sender: TObject);
    procedure VidOpenClick(Sender: TObject);
    procedure VidOpenExternalClick(Sender: TObject);
    procedure VidImportClick(Sender: TObject);
    procedure VidSaveClick(Sender: TObject);
    procedure VidRenameClick(Sender: TObject);
    procedure VidDeleteClick(Sender: TObject);
    procedure VidDeleteAllClick(Sender: TObject);
    procedure MediaRefreshClick(Sender: TObject);
    function SelectedScreenshotIndex: Integer;
    function SelectedScreenshotFile: string;
    function SelectedListFile(AList: TListView): string;
    procedure OpenPathInShell(const APath: string);
    function DeleteMediaFile(const APath: string): Boolean;
    procedure RenameMediaFile(const AOldPath: string);
    procedure ImportMediaFile(const AFilter, ATitle: string);
    procedure SaveMediaFile(const APath: string; AAsImage: Boolean);
    procedure EncodeSoundFile(const AWavPath, AOutPath: string; AOgg, AWait: Boolean);
    procedure OpenScreenshotAt(AIdx: Integer);
    procedure ScrPopupPopup(Sender: TObject);
    procedure SndPopupPopup(Sender: TObject);
    procedure VidPopupPopup(Sender: TObject);
    procedure RenameMediaWithDialog(AKind: TRenameFiles);
    procedure RunClick(Sender: TObject);
    procedure RunSetupClick(Sender: TObject);
    procedure MenuRunScummVMClick(Sender: TObject);
    function LaunchSelectedScummVM(P: TGameProfile): Boolean;
    function RunWindowsGame(P: TGameProfile; RunSetup: Boolean): Boolean;
    function RunWindowsExtraFile(P: TGameProfile; Nr: Integer): Boolean;
    function WindowsRunCheck(var S: string): Boolean;
    function StartWindowsFile(const FileName, Parameters: string;
      AsAdmin: Boolean; out Err: string): Boolean;
    function ShowMiniRunDialog: Boolean;
    procedure AppIdleScumm(Sender: TObject; var Done: Boolean);
    procedure MinimizeForDOSBoxStart;
    function CheckChecksumBeforeRun(P: TGameProfile; ASetup: Boolean): Boolean;
    procedure ApplyMainGeometry;
    procedure ApplyGamesListAppearance;
    procedure ApplyToolbarCaptions;
    procedure ApplyGamesColumns;
    procedure SaveGamesColWidths;
    procedure AddButtonClick(Sender: TObject);
    procedure CloseButtonClick(Sender: TObject);
    procedure SearchChange(Sender: TObject);
    procedure TreeChange(Sender: TObject; Node: TTreeNode);
    procedure CapturePageChange(Sender: TObject);
    procedure GamesSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure GamesDblClick(Sender: TObject);
    procedure ScreenshotDblClick(Sender: TObject);
    procedure VideoDblClick(Sender: TObject);
    procedure SoundDblClick(Sender: TObject);
    procedure PlayVideoFile(const AFileName: string);
    procedure PlaySoundFile(const AFileName: string);
    procedure PlayMediaFile(const AFileName, ASetting, AKind,
      AIniKey: string);
    procedure ScreenshotMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
    procedure ScreenshotMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
    procedure ScreenshotBoxPaint(Sender: TObject);
    procedure TestCapturesAsync(Data: PtrInt);
    procedure TestProfileParityAsync(Data: PtrInt);
    procedure FirstRunAsync(Data: PtrInt);
    procedure TestRunAsync(Data: PtrInt);
    procedure TestPlayVideoAsync(Data: PtrInt);
    procedure TestDataReaderAsync(Data: PtrInt);
    procedure TestCreateConfAsync(Data: PtrInt);
    procedure TestExportListAsync(Data: PtrInt);
    procedure NotesExit(Sender: TObject);
    procedure NotesCutClick(Sender: TObject);
    procedure NotesCopyClick(Sender: TObject);
    procedure NotesPasteClick(Sender: TObject);
    procedure NotesUndoClick(Sender: TObject);
    procedure ViewMenubarClick(Sender: TObject);
    procedure ViewToolbarClick(Sender: TObject);
    procedure ViewTreeClick(Sender: TObject);
    procedure ViewCaptureClick(Sender: TObject);
    procedure ViewSearchClick(Sender: TObject);
    procedure ViewExtraInfoClick(Sender: TObject);
    procedure ViewTooltipsClick(Sender: TObject);
    procedure ViewModeClick(Sender: TObject);
    procedure ViewQuickStarterClick(Sender: TObject);
    procedure QuickStartAddProfile(Sender: TObject; const FileName: string;
      WindowsProfile, UseWizard: Boolean);
    procedure QuickStartPlayMedia(Sender: TObject; const FileName: string;
      IsVideo: Boolean);
    procedure QuickStartCloseNotify(Sender: TObject);
    procedure AddWizardForFile(const AFile: string);
    procedure TreePopupSetupClick(Sender: TObject);
    procedure ToolbarPopupPopup(Sender: TObject);
    procedure ToolbarPopSetupButtonsClick(Sender: TObject);
    procedure ToolbarPopSetupIconSetClick(Sender: TObject);
    procedure AppShowHint(var HintStr: string; var CanShow: Boolean;
      var HintInfo: THintInfo);
    procedure RefreshViewModeChecks;
    procedure RunDosBoxClick(Sender: TObject);
    procedure RunDosBoxKeymapperClick(Sender: TObject);
    procedure OpenDosBoxConfClick(Sender: TObject);
    procedure OpenScummVMConfClick(Sender: TObject);
    procedure OpenGamesFolderClick(Sender: TObject);
    procedure ViewHistoryClick(Sender: TObject);
    procedure OpenHelpPage(const APageFile: string);
    procedure MenuHelpIntroductionClick(Sender: TObject);
    procedure MenuHelpGetGamesClick(Sender: TObject);
    procedure MenuHelpAddingGamesClick(Sender: TObject);
    procedure MenuHelpHomepageClick(Sender: TObject);
    procedure MenuHelpForumClick(Sender: TObject);
    procedure HelpOpenURLClick(Sender: TObject);
    procedure HelpDosBoxManualClick(Sender: TObject);
    procedure HelpDosBoxIntroClick(Sender: TObject);
    procedure HelpScummVMManualClick(Sender: TObject);
    procedure HelpScummVMFAQClick(Sender: TObject);
    procedure HelpScummVMHomepageClick(Sender: TObject);
    procedure HelpScummVMCompatClick(Sender: TObject);
    procedure OperationModeClick(Sender: TObject);
    procedure StatisticsClick(Sender: TObject);
    procedure GamesListCustomDrawItem(Sender: TCustomListView; Item: TListItem;
      State: TCustomDrawState; var DefaultDraw: Boolean);
    procedure FormClose(Sender: TObject; var CloseAction: TCloseAction);
  private
    FProfiles: TList;
    FUpdatingNotes: Boolean;
    FTestShown: Boolean;
    FProfilesDir: string;
    FScummProc: TProcess;
    FMinimizedForDOSBox: Boolean;
    FStartupUpdateDone: Boolean;
    FBtnClose: TBitBtn;
    FToolbarBgPic: TPicture;
    FTrayIcon: TTrayIcon;
    FTrayPopup: TPopupMenu;
    FTrayRecentItem: TMenuItem;
    FTrayRestoreItem: TMenuItem;
    FTrayRunItem: TMenuItem;
    FTrayAddItem: TMenuItem;
    FTrayAddScummVMItem: TMenuItem;
    FTrayAddWindowsItem: TMenuItem;
    FTrayAddOtherItem: TMenuItem;
    FTrayAddFromTemplateItem: TMenuItem;
    FTrayAddWithWizardItem: TMenuItem;
    FTrayCloseItem: TMenuItem;
    FWindowsProcs: TList;
    FWindowsMinimizedByUs: Boolean;
    FWindowsMinimizedAt: TDateTime;
    FActiveMiniRun: TForm;
    FQuickStartForm: TForm;
    FRecentGames: TStringList;
    FSearchNames: TStringList;
    FSearchLinks: TStringList;
    FOldNames: TStringList;
    FOldLinks: TStringList;
    FOldGamesInfoShown: Boolean;
    FAppliedIconSize: Integer;
    FScummMinimizedByUs: Boolean;
    FSetupInitialCategory: Integer;
    FSetupInitialPage: string;
    FTestRunName: string;
    FTestRunSetup: Boolean;
    FCurrentCaptureDir: string;
    FThumbs: TList; // TBitmap thumbnails, parallel to FThumbFiles
    FIconCache: TStringList; // full icon path -> index in GameIconImageList
    FThumbFiles: TStringList;
    FLastMouseX, FLastMouseY: Integer;
    function ResolveIconFile(P: TGameProfile): string;
    function IconIndexForProfile(P: TGameProfile): Integer;
    procedure ApplySettingsVisibility;
    procedure ApplyToolbarIcons;
    procedure BuildTreeIcons;
    procedure ApplyToolbarBackground;
    procedure ApplyStartWithWindows;
    procedure PanelTopPaint(Sender: TObject);
    procedure PanelTopResize(Sender: TObject);
    procedure AppMinimizeEvt(Sender: TObject);
    procedure TrayDblClick(Sender: TObject);
    procedure TrayPopupClick(Sender: TObject);
    procedure TrayMenuPopup(Sender: TObject);
    procedure RestoreFromTray;
    procedure AddRecentGame(const AName: string);
    function TrayAvailable: Boolean;
    function IconSetFile(const AName: string): string;
    procedure RestoreLastSelected;
    procedure UpdateCaptureLists;
    procedure UpdateOpenFolderMenus;
    procedure FillTree;
    procedure RefreshList;
    function SelectedProfile: TGameProfile;
    procedure OpenFolderPath(const APath: string);
{ TreeFilterGenre removed (B3): the filter is computed from root/sub text }
    procedure SetStatus(const S: string);
    function FindProjectRoot: string;
    procedure LoadInitialProfiles;
    procedure LoadMenuLanguage;
    procedure RelayoutToolbarButtons;
    function SaveProfileAsNew(P: TGameProfile): Boolean;
    procedure SaveProfileQuiet(P: TGameProfile);
    procedure MaybeCreateConfFile(P: TGameProfile);
    procedure RenameProfileFileIfNeeded(P: TGameProfile);
    function StoredPath(const AAbsPath: string): string;
  public
  end;

var
  MainForm: TMainForm;

implementation

uses
{$IFDEF WINDOWS}
  Windows, ShellAPI, Registry,
{$ENDIF}
  ProfileEditorFormUnit, SetupFormUnit, WizardFormUnit, PrgSetupUnit,
  DataReaderFormUnit, DialogIconsUnit, FileExportFormUnit, ScummVMUnit, md5,
  ViewImageFormUnit, ProfileMountEditorFormUnit, ScanGamesFolderFormUnit,
  ProgramUpdateCheckUnit, TemplateManagerFormUnit, IconManagerFormUnit,
  MultipleProfilesEditorFormUnit, CreateShortcutFormUnit, PackageUnit,
  LanguageSetupUnit,
  PackageManagerFormUnit, ShortcutUnit, LclIntf, LCLType, Clipbrd, UninstallFormUnit, HistoryUnit, HistoryFormUnit,
  LinkFileUnit, ConfOptUnit, Grids,
  AutoSetupUnit, IconLibraryUnit, TransferFormUnit, CreateImageFormUnit,
  MakeBootImageFromProfileFormUnit, LanguageEditorFormUnit,
  DOSBoxLangEditFormUnit,
  FirstRunWizardFormUnit, QuickStartFormUnit;

{$R *.lfm}

function CompareProfilesByName(Item1, Item2: Pointer): Integer;
begin
  Result := CompareText(TGameProfile(Item1).Name, TGameProfile(Item2).Name);
end;

function ProfileIsWindows(AProfile: TGameProfile): Boolean;
begin
  Result := False;
  if AProfile = nil then Exit;
  Result := SameText(Trim(AProfile.ProfileMode), 'Windows') or
    SameText(Trim(AProfile.IniReadString('Extra', 'ProfileMode', '')), 'Windows');
end;

{ Oracle CommonTools.RemoveUnderline: '&&' -> '&', single '&' is removed }
function RemoveUnderline(const S: string): string;
var
  i: Integer;
begin
  Result := '';
  i := 1;
  while i <= Length(S) do
  begin
    if S[i] = '&' then
    begin
      if (i < Length(S)) and (S[i + 1] = '&') then
      begin
        Result := Result + '&';
        Inc(i);
      end;
    end
    else
      Result := Result + S[i];
    Inc(i);
  end;
end;

procedure SetMenuItemIcon(M: TMenuItem; const Gif: string);
var
  Bmp: Graphics.TBitmap;
begin
  if M = nil then Exit;
  Bmp := LoadDialogIconBitmap(Gif);
  if Bmp = nil then Exit;
  try
    M.Bitmap.Assign(Bmp);
  finally
    Bmp.Free;
  end;
end;

{ MakeAbsIconName from the original (CommonTools): path -> relative to
  BaseDir; name only -> IconLibrary (and subfolders) }
function FindIconInLibrary(const Dir, AName: string; ADepth: Integer): string;
var
  Rec: TSearchRec;
  Cand: string;
begin
  Result := '';
  if (Dir = '') or (ADepth < 0) then Exit;
  Cand := IncludeTrailingPathDelimiter(Dir) + AName;
  if FileExists(Cand) then
  begin
    Result := Cand;
    Exit;
  end;
  if ADepth = 0 then Exit;
  if FindFirst(IncludeTrailingPathDelimiter(Dir) + '*', faDirectory, Rec) = 0 then
  begin
    repeat
      if (Rec.Attr and faDirectory <> 0) and (Rec.Name <> '.') and (Rec.Name <> '..') then
      begin
        Result := FindIconInLibrary(IncludeTrailingPathDelimiter(Dir) + Rec.Name, AName, ADepth - 1);
        if Result <> '' then
        begin
          SysUtils.FindClose(Rec);
          Exit;
        end;
      end;
    until FindNext(Rec) <> 0;
    SysUtils.FindClose(Rec);
  end;
end;

function MakeIconBitmap(const AFile: string; W, H: Integer): Graphics.TBitmap;
var
  Pic: TPicture;
  SW, SH, DW, DH: Integer;
  Scale: Double;
begin
  Result := LoadBitmapFromFile(AFile, W, H, True);
  if Result <> nil then Exit;
  if (ExtractFileExt(AFile) = '.ico') or (ExtractFileExt(AFile) = '.cur') then Exit;
  { fallback: old TPicture path }
  Pic := TPicture.Create;
  try
    try
      Pic.LoadFromFile(AFile);
    except
      Exit;
    end;
    { .ico: choose the layer for the target size (the largest 256px layer
      would stretch when scaled down to 16/32px) }
    if Pic.Graphic is TCustomIcon then
      TCustomIcon(Pic.Graphic).Current :=
        TCustomIcon(Pic.Graphic).GetBestIndexForSize(Types.Size(W, H));
    SW := Pic.Width;
    SH := Pic.Height;
    if (SW <= 0) or (SH <= 0) then Exit;
    if SW / SH > W / H then
      Scale := W / SW
    else
      Scale := H / SH;
    DW := Round(SW * Scale);
    DH := Round(SH * Scale);
    Result := Graphics.TBitmap.Create;
    Result.SetSize(W, H);
    { transparent background instead of clBtnFace square (the mask is built
      while drawing the transparent graphic; Transparent=True enables it) }
    Result.Canvas.Brush.Style := bsClear;
    Result.Canvas.FillRect(0, 0, W, H);
    Result.Canvas.StretchDraw(Types.Rect((W - DW) div 2, (H - DH) div 2, (W - DW) div 2 + DW, (H - DH) div 2 + DH), Pic.Graphic);
    Result.Transparent := True;
  finally
    Pic.Free;
  end;
end;

function TMainForm.ResolveIconFile(P: TGameProfile): string;
var
  LibDirs: TStringList;
  i: Integer;
begin
  Result := '';
  LibDirs := TStringList.Create;
  try
    if P.BaseDir <> '' then
      LibDirs.Add(P.BaseDir + 'IconLibrary');
    LibDirs.Add(FindProgramDir + 'IconLibrary');
    if Trim(P.Icon) <> '' then
    begin
      if (Pos('\', P.Icon) > 0) or (Pos('/', P.Icon) > 0) then
      begin
        Result := P.ResolvePath(P.Icon);
        if FileExists(Result) then Exit;
        Result := '';
      end
      else
      begin
        for i := 0 to LibDirs.Count - 1 do
        begin
          Result := FindIconInLibrary(LibDirs[i], P.Icon, 2);
          if Result <> '' then Exit;
        end;
      end;
    end;
    // default icon: oracle uses ImageList index 0 =
    // Icons.ini [Main] slot 1 (disk.gif, floppy)
    Result := IconSetImageFile('disk.gif');
  finally
    LibDirs.Free;
  end;
end;

function TMainForm.IconIndexForProfile(P: TGameProfile): Integer;
var
  AFile, Key: string;
  Bmp: Graphics.TBitmap;
  Idx: Integer;
begin
  Result := -1;
  AFile := ResolveIconFile(P);
  if AFile = '' then Exit;
  Key := LowerCase(AFile);
  Idx := FIconCache.IndexOf(Key);
  if Idx >= 0 then
  begin
    Result := PtrInt(FIconCache.Objects[Idx]);
    Exit;
  end;
  Bmp := MakeIconBitmap(AFile, GameIconImageList.Width, GameIconImageList.Height);
  if Bmp = nil then Exit;
  try
    Result := AddIconToImageList(GameIconImageList, Bmp, AFile);
  finally
    Bmp.Free;
  end;
  FIconCache.AddObject(Key, TObject(PtrInt(Result)));
end;

function TMainForm.FindProjectRoot: string;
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

procedure TMainForm.LoadInitialProfiles;
var
  Root, HomeDir: string;
  Count: Integer;
begin
  Root := FindProjectRoot;
  FProfilesDir := Root + 'Confs';
  // 1) our Confs folder next to the program (as in original: <BaseDir>\Confs)
  if DirectoryExists(FProfilesDir) then
  begin
    Count := LoadProfilesFromFolder(FProfilesDir, FProfiles);
    if Count > 0 then Exit;
  end;
  // 2) existing D-Fend library ~/DOS/Confs (751 .prof files on the user's system)
  HomeDir := SysUtils.GetEnvironmentVariable('HOME');
  if HomeDir <> '' then
  begin
    if DirectoryExists(HomeDir + PathDelim + 'DOS' + PathDelim + 'Confs') then
    begin
      FProfilesDir := HomeDir + PathDelim + 'DOS' + PathDelim + 'Confs';
      Count := LoadProfilesFromFolder(FProfilesDir, FProfiles);
      if Count > 0 then Exit;
    end;
  end;
  // 3) demo profiles (UI phase)
  FProfilesDir := Root + 'Confs';
  FreeProfiles(FProfiles);
  FProfiles := CreateDemoProfiles;
end;

function TMainForm.SaveProfileAsNew(P: TGameProfile): Boolean;
var
  SafeName, FileName: string;
  i, N: Integer;
begin
  Result := False;
  if not DirectoryExists(FProfilesDir) then
    ForceDirectories(FProfilesDir);
  SafeName := P.Name;
  if SafeName = '' then SafeName := 'New game';
  for i := 1 to Length(SafeName) do
    if SafeName[i] in ['\', '/', ':', '*', '?', '"', '<', '>', '|'] then
      SafeName[i] := '_';
  FileName := IncludeTrailingPathDelimiter(FProfilesDir) + SafeName + '.prof';
  N := 2;
  while FileExists(FileName) do
  begin
    FileName := IncludeTrailingPathDelimiter(FProfilesDir) + SafeName + ' (' + IntToStr(N) + ').prof';
    Inc(N);
  end;
  Result := P.SaveToFile(FileName);
  if Result then MaybeCreateConfFile(P);
end;

{ RenameProfFileOnRenamingProfile (oracle ModernProfileEditorBaseFrame):
  if the profile name differs from the .prof filename, the file is renamed }
procedure TMainForm.RenameProfileFileIfNeeded(P: TGameProfile);
var
  SafeName, NewFile: string;
  i, N: Integer;
begin
  if (P = nil) or (P.ProfileFile = '') or (Trim(P.Name) = '') then Exit;
  SafeName := P.Name;
  for i := 1 to Length(SafeName) do
    if SafeName[i] in ['\', '/', ':', '*', '?', '"', '<', '>', '|'] then
      SafeName[i] := '_';
  NewFile := IncludeTrailingPathDelimiter(ExtractFilePath(P.ProfileFile)) +
    SafeName + '.prof';
  if SameText(NewFile, P.ProfileFile) then Exit;
  N := 2;
  while FileExists(NewFile) and (not SameText(NewFile, P.ProfileFile)) do
  begin
    NewFile := IncludeTrailingPathDelimiter(ExtractFilePath(P.ProfileFile)) +
      SafeName + ' (' + IntToStr(N) + ').prof';
    Inc(N);
  end;
  if SameText(NewFile, P.ProfileFile) then Exit;
  if SysUtils.RenameFile(P.ProfileFile, NewFile) then
    P.ProfileFile := NewFile;
end;

{ CreateConfFilesForProfiles (oracle GameDB.CreateConfFilesOnSave):
  when saving a profile, also writes <name>.conf next to the .prof file }
procedure TMainForm.MaybeCreateConfFile(P: TGameProfile);
begin
  if (PrgSetup = nil) or (not PrgSetup.CreateConfFilesForProfiles) then Exit;
  if (P = nil) or (P.ProfileFile = '') or (Trim(P.GameExe) = '') then Exit;
  try
    WriteProfileConfEx(P, ChangeFileExt(P.ProfileFile, '.conf'),
      P.GameExe, P.GameParameters,
      P.IniReadBool('Extra', 'CloseOnExit', False));
  except
    // .conf is an auxiliary output, it must not break saving the profile
  end;
end;

procedure TMainForm.SaveProfileQuiet(P: TGameProfile);
begin
  if (P = nil) or (P.ProfileFile = '') then Exit;
  try
    P.SaveToFile(P.ProfileFile);
  except
    // background saving must not crash the program
  end;
  MaybeCreateConfFile(P);
end;

procedure TMainForm.FormCreate(Sender: TObject);
var
  Col: TListColumn;
  i: Integer;

  function AddTrayItem(const ACaption: string; ATag: Integer): TMenuItem;
  begin
    Result := TMenuItem.Create(FTrayPopup);
    Result.Caption := ACaption;
    Result.Tag := ATag;
    Result.OnClick := @TrayPopupClick;
    FTrayPopup.Items.Add(Result);
  end;

begin
  FProfiles := TList.Create;
  FIconCache := TStringList.Create;
  FWindowsProcs := TList.Create;
  { Toolbar popup also on panel children (GTK2 panel background does not
    receive right-click; buttons/search are windowed controls) }
  if PanelTop <> nil then
    for i := 0 to PanelTop.ControlCount - 1 do
      if not (PanelTop.Controls[i] is TEdit) then
        PanelTop.Controls[i].PopupMenu := PopupToolbar;
  GamesListView.SmallImages := GameIconImageList;
  GamesListView.LargeImages := GameIconImageList;
  FUpdatingNotes := False;
  FSetupInitialCategory := -1;
  FSetupInitialPage := '';
  EnsurePrgSetup;
  LoadInitialProfiles;
  if PrgSetup.FirstRun then
    Application.QueueAsyncCall(@FirstRunAsync, 0);

  Col := GamesListView.Columns.Add; Col.Caption := LangStr('ProfileEditorForm', 'Mounting.Label', 'Name'); Col.Width := 280;
  Col := GamesListView.Columns.Add; Col.Caption := LangStr('GameSetup', 'Genre', 'Genre'); Col.Width := 120;
  Col := GamesListView.Columns.Add; Col.Caption := LangStr('GameSetup', 'Developer', 'Developer'); Col.Width := 150;
  Col := GamesListView.Columns.Add; Col.Caption := LangStr('GameSetup', 'Publisher', 'Publisher'); Col.Width := 150;
  Col := GamesListView.Columns.Add; Col.Caption := LangStr('GameSetup', 'Year', 'Year'); Col.Width := 60;
  Col := GamesListView.Columns.Add; Col.Caption := LangStr('GameSetup', 'Favorite', 'Favorite'); Col.Width := 70;

  FThumbs := TList.Create;
  FThumbFiles := TStringList.Create;
  Col := SoundListView.Columns.Add; Col.Caption := LangStr('ProfileEditorForm', 'SoundSheet', 'Sound'); Col.Width := 300;
  Col := VideoListView.Columns.Add; Col.Caption := LangStr('LazDFend', 'Video', 'Video'); Col.Width := 300;

  GamesListView.OnCustomDrawItem := @GamesListCustomDrawItem;
  Application.OnIdle := @AppIdleScumm;

  FBtnClose := TBitBtn.Create(Self);
  FBtnClose.Name := 'btnCloseToolbar';
  FBtnClose.Parent := PanelTop;
  FBtnClose.Left := btnHelp.Left + btnHelp.Width + 8;
  FBtnClose.Top := btnRun.Top;
  FBtnClose.Width := 75;
  FBtnClose.Height := btnRun.Height;
  FBtnClose.Caption := LangStr('LazDFend', 'Close', 'Close');
  FBtnClose.OnClick := @CloseButtonClick;
  SetBtnGlyph(FBtnClose, 'door_in.gif');
  PanelTop.OnPaint := @PanelTopPaint;
  PanelTop.OnResize := @PanelTopResize;

  { Tray icon (C1): popup according to oracle TrayIconPopupMenu layout
    (Restore / Run / Recently started / Add group / Close) }
  FTrayPopup := TPopupMenu.Create(Self);
  FTrayPopup.OnPopup := @TrayMenuPopup;
  FTrayRestoreItem := AddTrayItem(LangStr('TrayIconMenu', 'Restore', 'Restore'), 0);
  AddTrayItem('-', 0);
  FTrayRunItem := AddTrayItem(LangStr('TrayIconMenu', 'Run', 'Run...'), 5);
  FTrayRecentItem := TMenuItem.Create(FTrayPopup);
  FTrayRecentItem.Caption := LangStr('GameSetup', 'RecentlyPlayed', 'Recently started');
  FTrayPopup.Items.Add(FTrayRecentItem);
  AddTrayItem('-', 0);
  FTrayAddItem := AddTrayItem(LangStr('TrayIconMenu', 'Add', 'Add DOSBox profile...'), 1);
  FTrayAddScummVMItem := AddTrayItem(LangStr('Menu', 'Profile.AddScummVM', 'Add &ScummVM profile...'), 2);
  FTrayAddWindowsItem := AddTrayItem(LangStr('Menu', 'Profile.AddWindowsGame', 'Add &Windows game profile...'), 6);
  FTrayAddOtherItem := TMenuItem.Create(FTrayPopup);
  FTrayAddOtherItem.Caption := LangStr('Menu', 'Profile.AddOtherPlatform', 'Add game for other platform');
  FTrayAddOtherItem.Visible := False;
  FTrayPopup.Items.Add(FTrayAddOtherItem);
  FTrayAddFromTemplateItem := AddTrayItem(LangStr('TrayIconMenu', 'AddFromTemplate', 'Add profile from template...'), 7);
  FTrayAddWithWizardItem := AddTrayItem(LangStr('TrayIconMenu', 'AddWithWizard', 'Add profile with wizard...'), 3);
  AddTrayItem('-', 0);
  FTrayCloseItem := AddTrayItem(LangStr('TrayIconMenu', 'Quit', 'Quit'), 4);
  SetMenuItemIcon(FTrayRunItem, 'action_go.gif');
  SetMenuItemIcon(FTrayAddItem, 'dosbox.gif');
  SetMenuItemIcon(FTrayAddScummVMItem, 'scummvm.gif');
  SetMenuItemIcon(FTrayCloseItem, 'door_in.gif');
  FTrayIcon := TTrayIcon.Create(Self);
  FTrayIcon.Hint := LangStr('LazDFend', 'LazDFend', 'Laz-D-Fend');
  FTrayIcon.PopupMenu := FTrayPopup;
  FTrayIcon.OnDblClick := @TrayDblClick;
  FTrayIcon.Visible := False;
  if FileExists(FindProgramDir + 'Resources' + PathDelim + 'LazDFend.ico') then
  begin
    Icon.LoadFromFile(FindProgramDir + 'Resources' + PathDelim + 'LazDFend.ico');
    Application.Icon.Assign(Icon);
    FTrayIcon.Icon.LoadFromFile(FindProgramDir + 'Resources' + PathDelim + 'LazDFend.ico');
  end
  else if FileExists(FindProgramDir + 'IconLibrary' + PathDelim + 'dosbox.ico') then
  begin
    Icon.LoadFromFile(FindProgramDir + 'IconLibrary' + PathDelim + 'dosbox.ico');
    FTrayIcon.Icon.LoadFromFile(FindProgramDir + 'IconLibrary' +
      PathDelim + 'dosbox.ico');
  end;
  FRecentGames := TStringList.Create;
  Application.AddOnMinimizeHandler(@AppMinimizeEvt);
  Application.OnShowHint := @AppShowHint;

  ApplyMainGeometry;
  if (PrgSetup <> nil) and PrgSetup.MinimizeToTray and TrayAvailable and
     ((PrgSetup.StartWindowSize = 2) or
      ((PrgSetup.StartWindowSize = 0) and PrgSetup.MinimizeMain)) then
  begin
    FTrayIcon.Visible := True;
    Visible := False;
  end;
  CapturePageControl.OnChange := @CapturePageChange;
  ScreenshotPaint.OnPaint := @ScreenshotBoxPaint;
  if (PrgSetup <> nil) and PrgSetup.RestorePreviewerCategory and
     (PrgSetup.PreviewerCategory >= 0) and
     (PrgSetup.PreviewerCategory < CapturePageControl.PageCount) then
    CapturePageControl.ActivePageIndex := PrgSetup.PreviewerCategory;

  { Before FillTree/RefreshList: ApplySettingsVisibility sets the size of
    GameIconImageList (16/32/...) and then the first RefreshList would load
    icons at the wrong size, so the second one would clear them and load them
    again. This way the list is filled only once, already at the correct size. }
  ApplySettingsVisibility;
  FillTree;
  RefreshList;
  ApplyToolbarIcons;
  FSearchNames := TStringList.Create;
  FSearchLinks := TStringList.Create;
  LoadSearchLinks(FSearchNames, FSearchLinks);
  LoadMenuLanguage;
  RebuildSearchMenus;
  RebuildWWWMenus;
  FOldNames := TStringList.Create;
  FOldLinks := TStringList.Create;
  LoadLinkFile('Links.txt', FOldNames, FOldLinks);
  RebuildOldGamesMenu;
  RestoreLastSelected;
  SetStatus(LangStr('LazDFend', 'Ready', 'Ready'));
end;

{ UI icons from IconSets/<IconSet> (oracle: UserIconLoader + Icons.ini);
  file resolution (incl. Classic fallback and dosbox.ico) is
  centralized in DialogIconsUnit.IconSetImageFile. }
function TMainForm.IconSetFile(const AName: string): string;
begin
  Result := IconSetImageFile(AName);
end;

procedure TMainForm.ApplyToolbarIcons;

  function LoadIconBitmap(const Gif: string): Graphics.TBitmap;
  begin
    Result := LoadDialogIconBitmap(Gif);
  end;

  procedure SetBtnGlyph(B: TBitBtn; const Gif: string);
  var
    Bmp: Graphics.TBitmap;
  begin
    Bmp := LoadIconBitmap(Gif);
    if Bmp = nil then Exit;
    try
      B.Glyph.Assign(Bmp);
      B.Layout := blGlyphLeft;
      B.Spacing := 4;
    finally
      Bmp.Free;
    end;
  end;

  procedure SetMenuIcon(M: TMenuItem; const Gif: string);
  var
    Bmp: Graphics.TBitmap;
  begin
    Bmp := LoadIconBitmap(Gif);
    if Bmp = nil then Exit;
    try
      M.Bitmap.Assign(Bmp);
    finally
      Bmp.Free;
    end;
  end;

begin
  if PrgSetup = nil then Exit;
  { Modern set, [Main] indices from oracle Icons.ini:
    2=action_go (Run), 3=cog (Run setup), 4=add, 5=pencil (Edit),
    6=delete, 7=wrench (Setup), 18=icon_info (Help) }
  SetBtnGlyph(btnRun, 'action_go.gif');
  SetBtnGlyph(btnRunSetup, 'cog.gif');
  SetBtnGlyph(btnAdd, 'add.gif');
  SetBtnGlyph(btnEdit, 'pencil.gif');
  SetBtnGlyph(btnDelete, 'delete.gif');
  SetBtnGlyph(btnSetup, 'wrench.gif');
  SetBtnGlyph(btnHelp, 'icon_info.gif');

  { Menu icons by oracle MainUnit ImageIndex -> Icons.ini [Main] slot
    (index = slot-1): 1=action_go, 2=cog, 6=wrench, 7=door_in,
    9=folder_star, 11=folder, 13=folder_page, 15=page_copy,
    16=dosbox (slot 17, built-in), 19=link, 21=page_down,
    22=page_up, 37=scummvm, 41=wand, 42=folder_camera }
  SetMenuIcon(MenuFileImport, 'page_down.gif');
  SetMenuIcon(MenuFileExport, 'page_up.gif');
  SetMenuIcon(MenuFileImportConf, 'dosbox.gif');
  SetMenuIcon(MenuFileImportProf, 'disk.gif');
  SetMenuIcon(MenuFileImportZip, 'compress.gif');
  SetMenuIcon(MenuFileCreateConf, 'dosbox.gif');
  SetMenuIcon(MenuFileCreateZip, 'compress.gif');
  SetMenuIcon(MenuFileExportGamesList, 'table.gif');
  SetMenuIcon(MenuFileImportFolder, 'folder.gif');
  SetMenuIcon(MenuFileSetup, 'wrench.gif');
  SetMenuIcon(MenuFileQuit, 'door_in.gif');
  SetMenuIcon(MenuRunGame, 'action_go.gif');
  SetMenuIcon(MenuRunSetup, 'cog.gif');
  SetMenuIcon(MenuRunDosBox, 'dosbox.gif');
  SetMenuIcon(MenuRunDosBoxKeymapper, 'keyboard.gif');
  SetMenuIcon(MenuRunOpenDosBoxConf, 'tag.gif');
  SetMenuIcon(MenuRunOpenScummVMConf, 'tag.gif');
  SetMenuIcon(MenuHelpHomepage, 'page_world.gif');
  SetMenuIcon(MenuHelpForum, 'comment.gif');
  SetMenuIcon(MenuHelpDosBox, 'dosbox.gif');
  SetMenuIcon(MenuHelpScummVM, 'scummvm.gif');
  SetMenuIcon(MenuHelpDosBoxManual, 'folder_page.gif');
  SetMenuIcon(MenuRunScummVM, 'scummvm.gif');
  SetMenuIcon(MenuProfileAdd, 'dosbox.gif');
  SetMenuIcon(MenuProfileAddScummVM, 'scummvm.gif');
  SetMenuIcon(MenuProfileImportZip, 'compress.gif');
  SetMenuIcon(MenuProfileDownloadPackages, 'folder.gif');
  SetMenuIcon(MenuProfileViewConf, 'tag.gif');
  SetMenuIcon(MenuProfileViewIni, 'tag.gif');
  SetMenuIcon(MenuProfileFilesFolders, 'folder.gif');
  SetMenuIcon(MenuProfileOpenFolder, 'folder.gif');
  SetMenuIcon(MenuProfileOpenCaptureFolder, 'folder_camera.gif');
  SetMenuIcon(MenuProfileOpenDataFolder, 'folder_page.gif');
  SetMenuIcon(PopupCopy, 'page_copy.gif');
  SetMenuIcon(PopupCreatePackage, 'compress.gif');
  SetMenuIcon(PopupViewConf, 'tag.gif');
  SetMenuIcon(PopupViewIni, 'tag.gif');
  SetMenuIcon(PopupCreateShortcut, 'link.gif');
  SetMenuIcon(PopupFilesFolders, 'folder.gif');
  SetMenuIcon(PopupOpenFolder, 'folder.gif');
  SetMenuIcon(PopupOpenCaptureFolder, 'folder_camera.gif');
  SetMenuIcon(PopupOpenDataFolder, 'folder_page.gif');
  SetMenuIcon(MenuProfileAddWizard, 'wand.gif');
  SetMenuIcon(MenuProfileEdit, 'pencil.gif');
  SetMenuIcon(MenuProfileEditMultiple, 'pencil.gif');
  SetMenuIcon(MenuProfileCopy, 'page_copy.gif');
  SetMenuIcon(MenuProfileDelete, 'delete.gif');
  SetMenuIcon(MenuProfileFavorite, 'folder_star.gif');
  SetMenuIcon(MenuProfileShortcut, 'link.gif');
  SetMenuIcon(MenuExtrasShortcuts, 'link.gif');
  SetMenuIcon(MenuProfileCreatePackage, 'page_save.gif');
  SetMenuIcon(MenuExtrasPackages, 'folder.gif');
  SetMenuIcon(MenuExtrasSetup, 'wrench.gif');
  SetMenuIcon(MenuExtrasIcons, 'folder_camera.gif');
  SetMenuIcon(MenuExtrasTranslation, 'page_world.gif');
  SetMenuIcon(MenuHelpContents, 'folder_page.gif');
  SetMenuIcon(ScrPopOpen, 'picture.gif');
  SetMenuIcon(ScrPopOpenCaptureFolder, 'folder.gif');
  SetMenuIcon(ScrPopImport, 'page_down.gif');
  SetMenuIcon(ScrPopCopy, 'page_copy.gif');
  SetMenuIcon(ScrPopSave, 'page_save.gif');
  SetMenuIcon(ScrPopDelete, 'delete.gif');
  SetMenuIcon(SndPopOpen, 'sound.gif');
  SetMenuIcon(SndPopOpenCaptureFolder, 'folder.gif');
  SetMenuIcon(SndPopImport, 'page_down.gif');
  SetMenuIcon(SndPopSave, 'page_save.gif');
  SetMenuIcon(SndPopDelete, 'delete.gif');
  SetMenuIcon(VidPopOpen, 'film.gif');
  SetMenuIcon(VidPopOpenCaptureFolder, 'folder.gif');
  SetMenuIcon(VidPopImport, 'page_down.gif');
  SetMenuIcon(VidPopSave, 'page_save.gif');
  SetMenuIcon(VidPopDelete, 'delete.gif');
  SetMenuIcon(MenuHelpUpdates, 'arrow_refresh.gif');
  SetMenuIcon(PopupRun, 'action_go.gif');
  SetMenuIcon(PopupRunSetup, 'cog.gif');
  SetMenuIcon(PopupEdit, 'pencil.gif');
  SetMenuIcon(PopupDelete, 'delete.gif');
  SetMenuIcon(PopupFavorite, 'folder_star.gif');
  SetBtnGlyph(btnNotesCut, 'cut.gif');
  SetBtnGlyph(btnNotesCopy, 'page_copy.gif');
  SetBtnGlyph(btnNotesPaste, 'action_paste.gif');
  SetBtnGlyph(btnNotesUndo, 'arrow_undo.gif'); // not in the set -> caption 'Undo' remains
  BuildTreeIcons;
end;

{ I4: group tree icons - oracle TreeView.Images = [Main] ImageList,
  node indices from GameDBToolsUnit.InitTreeViewForGamesList:
  All=8, Favorites=9, category root/Emulation=12, list=10,
  DOSBox=16, ScummVM=37, Windows=40. The list is filled up to 40 with
  empty slots so the indices match oracle. }
procedure TMainForm.BuildTreeIcons;
var
  i: Integer;
  Bmp: Graphics.TBitmap;
  F: string;

  procedure AddSlot(const AGif: string);
  begin
    F := '';
    Bmp := nil;
    if AGif <> '' then
    begin
      F := IconSetFile(AGif);
      if F <> '' then Bmp := MakeIconBitmap(F, 16, 16);
    end;
    if Bmp = nil then
    begin
      Bmp := Graphics.TBitmap.Create;
      Bmp.SetSize(16, 16);
      Bmp.Canvas.Brush.Color := clWhite;
      Bmp.Canvas.FillRect(Bmp.Canvas.ClipRect);
      F := '';
    end;
    try
      AddIconToImageList(TreeImageList, Bmp, F);
    finally
      Bmp.Free;
    end;
  end;

begin
  if TreeImageList = nil then Exit;
  TreeImageList.Clear;
  for i := 0 to 40 do
    case i of
      8: AddSlot('table_multiple.gif');
      9: AddSlot('folder_star.gif');
      10: AddSlot('table.gif');
      12: AddSlot('folder_magnify.gif');
      16: AddSlot('dosbox.gif');
      37: AddSlot('scummvm.gif');
      { oracle slot 41 = built-in Windows icon; we have no file,
        so we use page_world as the closest }
      40: AddSlot('page_world.gif');
    else
      AddSlot('');
    end;
end;

procedure TMainForm.ApplyMainGeometry;
begin
  if PrgSetup = nil then Exit;
  { Oracle MainUnit: StartWindowSize 0=design, 1=restore last,
    2=minimized, 3=maximized, 4=fullscreen without borders }
  case PrgSetup.StartWindowSize of
    0:
      begin
        { legacy 'Minimize' field (oracle replaced it with StartWindowSize=2) }
        if PrgSetup.MinimizeMain then WindowState := wsMinimized;
      end;
    1:
      begin
        if PrgSetup.MainWidth > 100 then Width := PrgSetup.MainWidth;
        if PrgSetup.MainHeight > 50 then Height := PrgSetup.MainHeight;
        if PrgSetup.MainLeft >= 0 then Left := PrgSetup.MainLeft;
        if PrgSetup.MainTop >= 0 then Top := PrgSetup.MainTop;
        if PrgSetup.TreeWidth > 50 then PanelLeft.Width := PrgSetup.TreeWidth;
        if PrgSetup.ScreenshotHeight > 50 then
          CapturePageControl.Height := PrgSetup.ScreenshotHeight;
        if PrgSetup.MainMaximized then WindowState := wsMaximized;
      end;
    2: WindowState := wsMinimized;
    3: WindowState := wsMaximized;
    4:
      begin
        BorderStyle := bsNone;
        WindowState := wsMaximized;
      end;
  end;
end;

procedure TMainForm.CloseButtonClick(Sender: TObject);
begin
  Close;
end;

procedure TMainForm.AddButtonClick(Sender: TObject);
var
  PM: TPopupMenu;
  Group, Other, MI: TMenuItem;
  Pt: TPoint;
  i: Integer;

  function NewItem(AParent: TMenuItem; const ACaption: string;
    ATag: Integer; AHandler: TNotifyEvent; const Gif: string): TMenuItem;
  begin
    Result := TMenuItem.Create(AParent);
    Result.Caption := ACaption;
    Result.Tag := ATag;
    if Assigned(AHandler) then
      Result.OnClick := AHandler;
    if Gif <> '' then
      SetMenuItemIcon(Result, Gif);
    AParent.Add(Result);
  end;

  procedure AddSep(AParent: TMenuItem);
  begin
    NewItem(AParent, '-', 0, nil, '');
  end;

begin
  case PrgSetup.AddButtonFunction of
    1: AddWizardClick(Self);
    2: begin
         PM := TPopupMenu.Create(Self);
         try
           Group := NewItem(PM.Items,
             LangStr('Menu', 'Profile.Add.Manually', 'Add manually...'),
             0, nil, '');
           MI := NewItem(Group,
             LangStr('Menu', 'Profile.Add', '&Add DOSBox profile...'),
             4001, @ProfileAddMenuWork, 'dosbox.gif');
           MI.ShortCut := ShortCut(45, []);
           MI := NewItem(Group,
             LangStr('Menu', 'Profile.AddScummVM', 'Add &ScummVM profile...'),
             4014, @ProfileAddMenuWork, 'scummvm.gif');
           MI.Visible := Trim(PrgSetup.ScummVMPath) <> '';
           NewItem(Group,
             LangStr('Menu', 'Profile.AddWindowsGame', 'Add &Windows game profile...'),
             4018, @ProfileAddMenuWork, '');
           Other := NewItem(Group,
             LangStr('Menu', 'Profile.AddOtherPlatform', 'Add game for other platform'),
             0, nil, '');
           Other.Visible := PrgSetup.WindowsBasedEmulatorsNames.Count > 0;
           for i := 0 to PrgSetup.WindowsBasedEmulatorsNames.Count - 1 do
             NewItem(Other,
               Format(LangStr('Menu', 'Profile.AddOtherPlatform.BasedGame',
                 '%s-based game...'), [PrgSetup.WindowsBasedEmulatorsNames[i]]),
               4100 + i, @ProfileAddMenuWork, '');
           NewItem(PM.Items,
             LangStr('Menu', 'Profile.AddFromTemplate', 'Add from &template'),
             0, @TemplatesClick, 'page_copy.gif');
           MI := NewItem(PM.Items,
             LangStr('Menu', 'Profile.AddWithWizard', 'Add with &wizard...'),
             4002, @ProfileAddMenuWork, 'wand.gif');
           MI.ShortCut := ShortCut(114, []);
           AddSep(PM.Items);
           NewItem(PM.Items,
             LangStr('Menu', 'File.Import.Zip', 'Import archive file...'),
             1010, @InstallPackageClick, 'compress.gif');
           NewItem(PM.Items,
             LangStr('Menu', 'Profile.AddWithInstallationSupport',
               '&Install from source media...'), 4020, nil, '');
           NewItem(PM.Items,
             LangStr('Menu', 'File.Import.Download', 'Download packages...'),
             1011, @PackagesClick, 'folder.gif');
           AddSep(PM.Items);
           NewItem(PM.Items, LangStr('Menu', 'Help.GetGames', 'How to get games'),
             6028, @MenuHelpGetGamesClick, 'icon_info.gif');
           Pt := btnAdd.ClientToScreen(Types.Point(btnAdd.Left, btnAdd.Top + btnAdd.Height));
           PM.Popup(Pt.X, Pt.Y);
         finally
           PM.Free;
         end;
       end;
  else
    AddProfile('', '', -1);
  end;
end;

{ Oracle column numbering (GameDBTools InitListViewForGamesList):
  0=Name, 1=Setup, 2=Genre, 3=Developer, 4=Publisher, 5=Year,
  6=Language, 7=Notes, 8=Number of starts }
function ColNrForCaption(const ACaption: string): Integer;
begin
  if SameText(ACaption, 'Name') then Result := 0
  else if SameText(ACaption, 'Setup') then Result := 1
  else if SameText(ACaption, 'Genre') then Result := 2
  else if SameText(ACaption, 'Developer') then Result := 3
  else if SameText(ACaption, 'Publisher') then Result := 4
  else if SameText(ACaption, 'Year') then Result := 5
  else if SameText(ACaption, 'Language') then Result := 6
  else if SameText(ACaption, 'Notes') then Result := 7
  else if SameText(ACaption, 'Number of starts') then Result := 8
  else Result := -1;
end;

function ColCaptionForNr(ANr: Integer): string;
begin
  case ANr of
    1: Result := 'Setup';
    2: Result := 'Genre';
    3: Result := 'Developer';
    4: Result := 'Publisher';
    5: Result := 'Year';
    6: Result := 'Language';
    7: Result := 'Notes';
    8: Result := 'Number of starts';
  else
    Result := '';
  end;
end;

procedure TMainForm.ApplyGamesColumns;
var
  St: TStringList;
  O, V: string;
  i, Nr, W: Integer;
  C: TListColumn;
begin
  if PrgSetup = nil then Exit;
  O := PrgSetup.ColOrder;
  V := PrgSetup.ColVisible;
  while Length(O) < 8 do
    O := O + Chr(Ord('0') + Length(O) + 1);
  while Length(V) < 8 do
    V := V + '1';
  { Oracle InitListViewForGamesList: columns are rebuilt from scratch -
    Name always; without ShowExtraInfo only Name+Setup, with it
    visible columns according to ColOrder/ColVisible }
  GamesListView.Columns.BeginUpdate;
  try
    GamesListView.Columns.Clear;
    C := GamesListView.Columns.Add;
    C.Caption := LangStr('ProfileEditorForm', 'Mounting.Label', 'Name');
    C.Width := 300;
    if not PrgSetup.ShowExtraInfo then
    begin
      C := GamesListView.Columns.Add;
      C.Caption := LangStr('ProfileEditorForm', 'Setup', 'Setup');
      C.Width := 60;
    end
    else
      for i := 1 to Length(O) do
      begin
        Nr := -1;
        if O[i] in ['1'..'9'] then
          Nr := StrToInt(O[i])
        else if O[i] in ['A'..'Z'] then
          Nr := Ord(O[i]) - Ord('A') + 10
        else if O[i] in ['a'..'z'] then
          Nr := Ord(O[i]) - Ord('a') + 10;
        if Nr < 1 then Continue;
        if Nr > 8 then Continue; // user columns have no model in our implementation
        if V[Nr] = '0' then Continue;
        C := GamesListView.Columns.Add;
        C.Caption := ColCaptionForNr(Nr);
        case Nr of
          1: C.Width := 60;
          5: C.Width := 70;
          7: C.Width := 300;
          8: C.Width := 90;
        else
          C.Width := 150;
        end;
      end;
  finally
    GamesListView.Columns.EndUpdate;
  end;
  { widths: ColWidths[0]=Name, ColWidths[Nr]=column Nr (oracle format) }
  St := TStringList.Create;
  try
    St.Delimiter := ';';
    St.StrictDelimiter := True;
    St.DelimitedText := PrgSetup.ColWidths;
    if (St.Count > 0) and TryStrToInt(St[0], W) and (W > 0) and (W < 1000) then
      GamesListView.Column[0].Width := W;
    for i := 1 to GamesListView.Columns.Count - 1 do
    begin
      Nr := ColNrForCaption(GamesListView.Columns[i].Caption);
      if (Nr >= 1) and (Nr < St.Count) and TryStrToInt(St[Nr], W) and
         (W > 0) and (W < 1000) then
        GamesListView.Columns[i].Width := W;
    end;
  finally
    St.Free;
  end;
end;

procedure TMainForm.SaveGamesColWidths;
var
  St: TStringList;
  i, Nr: Integer;
begin
  if not PrgSetup.StoreColWidths then Exit;
  St := TStringList.Create;
  try
    St.Delimiter := ';';
    St.StrictDelimiter := True;
    St.DelimitedText := PrgSetup.ColWidths;
    while St.Count < 9 do St.Add('');
    St[0] := IntToStr(GamesListView.Column[0].Width);
    for i := 1 to GamesListView.Columns.Count - 1 do
    begin
      Nr := ColNrForCaption(GamesListView.Columns[i].Caption);
      if (Nr >= 1) and (Nr < St.Count) then
        St[Nr] := IntToStr(GamesListView.Columns[i].Width);
    end;
    PrgSetup.ColWidths := St.DelimitedText;
  finally
    St.Free;
  end;
end;

{ Legacy system tray does not exist on GNOME (the icon would be invisible,
  and the window hidden with no way to restore it) - there we do not hide to tray }
function TMainForm.TrayAvailable: Boolean;
var
  Desk: string;
begin
  Desk := UpperCase(SysUtils.GetEnvironmentVariable('XDG_CURRENT_DESKTOP'));
  Result := Pos('GNOME', Desk) = 0;
end;

procedure TMainForm.AppMinimizeEvt(Sender: TObject);
begin
  if (PrgSetup <> nil) and PrgSetup.MinimizeToTray and TrayAvailable then
  begin
    FTrayIcon.Visible := True;
    Visible := False;
  end;
end;

procedure TMainForm.RestoreFromTray;
begin
  if FTrayIcon <> nil then FTrayIcon.Visible := False;
  Visible := True;
  WindowState := wsNormal;
  BringToFront;
end;

procedure TMainForm.TrayDblClick(Sender: TObject);
begin
  RestoreFromTray;
end;

procedure TMainForm.AddRecentGame(const AName: string);
var
  i: Integer;
begin
  if (FRecentGames = nil) or (Trim(AName) = '') then Exit;
  i := FRecentGames.IndexOf(AName);
  if i >= 0 then FRecentGames.Delete(i);
  FRecentGames.Insert(0, AName);
  while FRecentGames.Count > 10 do
    FRecentGames.Delete(FRecentGames.Count - 1);
end;

type
  { Oracle MiniRunFormUnit: modal profile selection for launching
    (tray "Run..."), with a filter by name substring. }
  TMiniRunForm = class(TForm)
  private
    FMain: TMainForm;
    FEdit: TEdit;
    FListBox: TListBox;
    FProfiles: TStringList;
    FProfilesUpper: TStringList;
    FSelected: TGameProfile;
    procedure ApplyFilter;
    procedure EditKeyUp(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure OkClick(Sender: TObject);
  public
    constructor CreateFor(AOwner: TComponent; AMain: TMainForm);
    destructor Destroy; override;
    property Selected: TGameProfile read FSelected;
  end;

constructor TMiniRunForm.CreateFor(AOwner: TComponent; AMain: TMainForm);
var
  i: Integer;
  BtnPanel: TPanel;
  OkBtn, CancelBtn: TBitBtn;
begin
  inherited CreateNew(AOwner);
  FMain := AMain;
  Caption := LangStr('TrayIconMenu', 'Run.Info', 'Select profile to run');
  Position := poScreenCenter;
  Width := 380;
  Height := 440;

  FEdit := TEdit.Create(Self);
  FEdit.Parent := Self;
  FEdit.Align := alTop;
  FEdit.Text := '';
  FEdit.OnKeyUp := @EditKeyUp;

  FListBox := TListBox.Create(Self);
  FListBox.Parent := Self;
  FListBox.Align := alClient;
  FListBox.OnDblClick := @OkClick;

  BtnPanel := TPanel.Create(Self);
  BtnPanel.Parent := Self;
  BtnPanel.Align := alBottom;
  BtnPanel.Height := 44;
  BtnPanel.BevelOuter := bvNone;
  OkBtn := TBitBtn.Create(Self);
  OkBtn.Parent := BtnPanel;
  OkBtn.Caption := LangStr('Global', 'OK', 'OK');
  OkBtn.Width := 90;
  OkBtn.Left := 170;
  OkBtn.Top := 8;
  OkBtn.OnClick := @OkClick;
  SetBtnGlyph(OkBtn, 'accept.gif');
  CancelBtn := TBitBtn.Create(Self);
  CancelBtn.Parent := BtnPanel;
  CancelBtn.Caption := LangStr('Global', 'Cancel', 'Cancel');
  CancelBtn.Width := 90;
  CancelBtn.Left := 270;
  CancelBtn.Top := 8;
  CancelBtn.ModalResult := mrCancel;
  SetBtnGlyph(CancelBtn, 'door_in.gif');

  FProfiles := TStringList.Create;
  if (FMain <> nil) and (FMain.FProfiles <> nil) then
    for i := 0 to FMain.FProfiles.Count - 1 do
      FProfiles.AddObject(TGameProfile(FMain.FProfiles[i]).Name,
        TObject(FMain.FProfiles[i]));
  FProfiles.Sort;
  FProfilesUpper := TStringList.Create;
  for i := 0 to FProfiles.Count - 1 do
    FProfilesUpper.Add(Trim(UpperCase(FProfiles[i])));
  ApplyFilter;
end;

destructor TMiniRunForm.Destroy;
begin
  FProfilesUpper.Free;
  FProfiles.Free;
  inherited Destroy;
end;

procedure TMiniRunForm.ApplyFilter;
var
  S: string;
  i, NewIndex: Integer;
  SelObj: TObject;
begin
  SelObj := nil;
  if FListBox.ItemIndex >= 0 then
    SelObj := FListBox.Items.Objects[FListBox.ItemIndex];
  S := Trim(UpperCase(FEdit.Text));
  FListBox.Items.BeginUpdate;
  try
    FListBox.Items.Clear;
    NewIndex := -1;
    for i := 0 to FProfilesUpper.Count - 1 do
      if (S = '') or (Pos(S, FProfilesUpper[i]) > 0) then
      begin
        FListBox.Items.AddObject(FProfiles[i], FProfiles.Objects[i]);
        if FProfiles.Objects[i] = SelObj then
          NewIndex := FListBox.Items.Count - 1;
      end;
  finally
    FListBox.Items.EndUpdate;
  end;
  if NewIndex >= 0 then
  begin
    FListBox.ItemIndex := NewIndex;
    FListBox.TopIndex := NewIndex;
  end;
end;

procedure TMiniRunForm.EditKeyUp(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Key = VK_RETURN then
  begin
    if Shift = [] then
      OkClick(Sender);
    Exit;
  end;
  ApplyFilter;
end;

procedure TMiniRunForm.OkClick(Sender: TObject);
begin
  if FListBox.ItemIndex < 0 then
  begin
    MessageDlg(LangStr('Messages', 'NoGameSelected',
      'No game is selected in list.'), mtError, [mbOK], 0);
    Exit;
  end;
  FSelected := TGameProfile(FListBox.Items.Objects[FListBox.ItemIndex]);
  ModalResult := mrOk;
end;

function TMainForm.ShowMiniRunDialog: Boolean;
var
  F: TMiniRunForm;
begin
  Result := False;
  F := TMiniRunForm.CreateFor(Self, Self);
  FActiveMiniRun := F;
  try
    if F.ShowModal = mrOk then
    begin
      Result := True;
      RunGameProfile(F.Selected, False);
    end;
  finally
    FActiveMiniRun := nil;
    F.Free;
  end;
end;

procedure TMainForm.TrayMenuPopup(Sender: TObject);
var
  i: Integer;
  M: TMenuItem;
  Rec: TStringList;
begin
  { oracle TrayIconPopupMenuPopup: the active mini-run dialog is closed }
  if FActiveMiniRun <> nil then
    FActiveMiniRun.ModalResult := mrCancel;
  if FTrayRecentItem = nil then Exit;
  while FTrayRecentItem.Count > 0 do
    FTrayRecentItem.Items[0].Free;
  Rec := HistoryGetRecentlyStarted(10);
  try
    if (Rec.Count = 0) and (FRecentGames <> nil) then
      Rec.Assign(FRecentGames);
    for i := 0 to Rec.Count - 1 do
    begin
      M := TMenuItem.Create(FTrayRecentItem);
      M.Caption := Rec[i];
      M.Tag := 10 + i;
      M.OnClick := @TrayPopupClick;
      FTrayRecentItem.Add(M);
    end;
  finally
    Rec.Free;
  end;
end;

procedure TMainForm.TrayPopupClick(Sender: TObject);
var
  P: TGameProfile;
begin
  case TComponent(Sender).Tag of
    0: RestoreFromTray;
    1: begin RestoreFromTray; AddProfile('', '', -1); end;
    2: begin RestoreFromTray; AddProfile('', 'ScummVM', -1); end;
    3: begin RestoreFromTray; AddWizardClick(Self); end;
    4: Close;
    5: ShowMiniRunDialog;
    6: begin RestoreFromTray; AddProfile('', 'Windows', -1); end;
    7: begin RestoreFromTray; TemplatesClick(Self); end;
    10..19:
      begin
        P := FindProfileByName(TMenuItem(Sender).Caption);
        if P = nil then
          P := FindProfileByName(RemoveUnderline(TMenuItem(Sender).Caption));
        if P <> nil then
          RunGameProfile(P, False);
      end;
  end;
end;

procedure TMainForm.ApplyGamesListAppearance;

  procedure TrySetColor(AObj: TObject; const AColorName: string;
    AIsFont: Boolean);
  var
    C: TColor;
  begin
    if Trim(AColorName) = '' then Exit;
    try
      C := StringToColor(AColorName);
    except
      Exit;
    end;
    if AIsFont then
    begin
      if AObj is TListView then TListView(AObj).Font.Color := C
      else if AObj is TTreeView then TTreeView(AObj).Font.Color := C;
    end
    else
    begin
      if AObj is TListView then TListView(AObj).Color := C
      else if AObj is TTreeView then TTreeView(AObj).Color := C;
    end;
  end;

var
  NewSize: Integer;
  S: string;
begin
  if PrgSetup = nil then Exit;
  if GamesListView.Columns.Count > 0 then
  begin
    if PrgSetup.GamesListViewFontSize > 0 then
      GamesListView.Font.Size := PrgSetup.GamesListViewFontSize;
    if PrgSetup.GamesTreeViewFontSize > 0 then
      TreeView.Font.Size := PrgSetup.GamesTreeViewFontSize;
    GamesListView.GridLines := PrgSetup.GridLinesInGamesList;
    TrySetColor(GamesListView, PrgSetup.GamesListViewBackground, False);
    TrySetColor(GamesListView, PrgSetup.GamesListViewFontColor, True);
    TrySetColor(TreeView, PrgSetup.GamesTreeViewBackground, False);
    TrySetColor(TreeView, PrgSetup.GamesTreeViewFontColor, True);

    { Oracle: report/list small icons are 16px (ListviewImageList);
      IconSize (32/64/128/256) applies only to icon mode }
    S := UpperCase(Trim(PrgSetup.ILVS));
    if (S = 'ICONS') or (S = 'SCREENSHOTS') then
      NewSize := PrgSetup.IconSize
    else
      NewSize := 16;
    if NewSize < 16 then NewSize := 16;
    if NewSize > 256 then NewSize := 256;
    if NewSize <> FAppliedIconSize then
    begin
      GameIconImageList.Width := NewSize;
      GameIconImageList.Height := NewSize;
      GameIconImageList.Clear;
      if FIconCache <> nil then FIconCache.Clear;
      FAppliedIconSize := NewSize;
      RefreshList;
    end;

    if (S = 'ICONS') or (S = 'SCREENSHOTS') then
      GamesListView.ViewStyle := vsIcon
    else if S = 'SMALLICONS' then
    begin
      GamesListView.ViewStyle := vsSmallIcon;
      GamesListView.SmallImages := GameIconImageList;
    end
    else if S = 'SIMPLELIST' then
    begin
      GamesListView.ViewStyle := vsList;
      GamesListView.SmallImages := GameIconImageList;
    end
    else if (S = 'LISTNOICONS') or (S = 'SIMPLELISTNOICONS') then
    begin
      if S = 'SIMPLELISTNOICONS' then
        GamesListView.ViewStyle := vsList
      else
        GamesListView.ViewStyle := vsReport;
      GamesListView.SmallImages := nil;
    end
    else
    begin
      GamesListView.ViewStyle := vsReport;
      GamesListView.SmallImages := GameIconImageList;
    end;
    GamesListView.LargeImages := GameIconImageList;

    ApplyGamesColumns;
    RefreshViewModeChecks;
  end;
end;

procedure TMainForm.ApplyToolbarCaptions;
var
  Btns: array[0..7] of TBitBtn;
  i: Integer;
begin
  if PrgSetup = nil then Exit;
  Btns[0] := btnRun;
  Btns[1] := btnRunSetup;
  Btns[2] := btnAdd;
  Btns[3] := btnEdit;
  Btns[4] := btnDelete;
  Btns[5] := btnSetup;
  Btns[6] := btnHelp;
  Btns[7] := FBtnClose;
  for i := 0 to 7 do
  begin
    if Btns[i] = nil then Continue;
    if PrgSetup.ShowToolbarCaptions then
    begin
      Btns[i].Layout := blGlyphTop;
      Btns[i].Height := 44;
    end
    else
    begin
      Btns[i].Layout := blGlyphLeft;
      Btns[i].Height := 26;
    end;
    if PrgSetup.ToolbarFontSize > 0 then
      Btns[i].Font.Size := PrgSetup.ToolbarFontSize;
  end;
end;

procedure TMainForm.ApplySettingsVisibility;
begin
  if PrgSetup = nil then Exit;

  if PrgSetup.ShowMainMenu then Menu := MainMenu1 else Menu := nil;
  MenuViewMenubar.Checked := PrgSetup.ShowMainMenu;

  PanelTop.Visible := PrgSetup.ShowToolbar;
  MenuViewToolbar.Checked := PrgSetup.ShowToolbar;
  btnRun.Visible := PrgSetup.ShowToolbarButtonRun;
  btnRunSetup.Visible := PrgSetup.ShowToolbarButtonRunSetup;
  btnAdd.Visible := PrgSetup.ShowToolbarButtonAdd;
  btnEdit.Visible := PrgSetup.ShowToolbarButtonEdit;
  btnDelete.Visible := PrgSetup.ShowToolbarButtonDelete;
  btnSetup.Visible := PrgSetup.ShowToolbarButtonSetup;
  btnHelp.Visible := PrgSetup.ShowToolbarButtonHelp;

  PanelLeft.Visible := PrgSetup.ShowFilterTree;
  SplitterLeft.Visible := PrgSetup.ShowFilterTree;
  MenuViewTree.Checked := PrgSetup.ShowFilterTree;
  SearchEdit.Visible := PrgSetup.ShowSearchBox;
  lblSearch.Visible := PrgSetup.ShowSearchBox;
  MenuViewSearch.Checked := PrgSetup.ShowSearchBox;
  MenuViewExtraInfo.Checked := PrgSetup.ShowExtraInfo;
  MenuViewTooltips.Checked := PrgSetup.TooltipsInGamesList;
  GamesListView.ShowHint := PrgSetup.TooltipsInGamesList;

  { toolbar captions + Close button }
  if FBtnClose <> nil then
    FBtnClose.Visible := PrgSetup.ShowToolbarButtonClose;
  if PrgSetup.ShowToolbarCaptions then
    PanelTop.Height := 52
  else
    PanelTop.Height := 38;
  ApplyToolbarCaptions;
  RelayoutToolbarButtons;
  ApplyGamesListAppearance;
  ApplyToolbarBackground;
end;

{ In oracle, the ToolbarBackground field is either a color or an image file
  (SetupFrameToolbar ToolbarImage); the file takes precedence if it exists }
{ StartWithWindows: Linux .desktop autostart / Windows Run key;
  applied when saving settings (oracle parity) }
procedure TMainForm.ApplyStartWithWindows;
var
  Exe: string;
{$IFNDEF WINDOWS}
  AutoDir, AutoFile, ExecLine: string;
  Lines: TStringList;
{$ENDIF}
begin
  if PrgSetup = nil then Exit;
  Exe := ExpandFileName(ParamStr(0));
{$IFDEF WINDOWS}
  with TRegistry.Create do
  try
    RootKey := HKEY_CURRENT_USER;
    if OpenKey('\Software\Microsoft\Windows\CurrentVersion\Run', True) then
    begin
      if PrgSetup.StartWithWindows then
        WriteString('LazDFend', '"' + Exe + '"')
      else
        DeleteValue('LazDFend');
      CloseKey;
    end;
  finally
    Free;
  end;
{$ELSE}
  AutoDir := SysUtils.GetEnvironmentVariable('HOME') + PathDelim + '.config' +
    PathDelim + 'autostart';
  AutoFile := IncludeTrailingPathDelimiter(AutoDir) + 'lazdfend.desktop';
  if PrgSetup.StartWithWindows then
  begin
    ForceDirectories(AutoDir);
    ExecLine := Exe;
    if Pos(' ', ExecLine) > 0 then ExecLine := '"' + ExecLine + '"';
    Lines := TStringList.Create;
    try
      Lines.Add('[Desktop Entry]');
      Lines.Add('Type=Application');
      Lines.Add('Name=Laz-D-Fend');
      Lines.Add('Exec=' + ExecLine);
      Lines.Add('X-GNOME-Autostart-enabled=true');
      Lines.SaveToFile(AutoFile);
    finally
      Lines.Free;
    end;
  end
  else if FileExists(AutoFile) then
    SysUtils.DeleteFile(AutoFile);
{$ENDIF}
end;

procedure TMainForm.ApplyToolbarBackground;
var
  S: string;
  C: TColor;
begin
  if FToolbarBgPic = nil then
    FToolbarBgPic := TPicture.Create;
  FToolbarBgPic.Clear;
  S := Trim(PrgSetup.ToolbarBackground);
  if S <> '' then
  begin
    if FileExists(S) then
    begin
      try
        FToolbarBgPic.LoadFromFile(S);
      except
        FToolbarBgPic.Clear;
      end;
    end;
    if FToolbarBgPic.Graphic = nil then
    begin
      try
        C := StringToColor(S);
        PanelTop.Color := C;
      except
        PanelTop.Color := clBtnFace;
      end;
    end;
  end
  else
    PanelTop.Color := clBtnFace;
  PanelTop.Invalidate;
end;

procedure TMainForm.PanelTopPaint(Sender: TObject);
begin
  PanelTop.Canvas.Brush.Color := PanelTop.Color;
  PanelTop.Canvas.FillRect(PanelTop.ClientRect);
  if (FToolbarBgPic <> nil) and (FToolbarBgPic.Graphic <> nil) then
    PanelTop.Canvas.StretchDraw(PanelTop.ClientRect, FToolbarBgPic.Graphic);
end;

procedure TMainForm.RestoreLastSelected;
var
  i: Integer;
  P: TGameProfile;
begin
  if (PrgSetup = nil) or (not PrgSetup.RestoreLastSelectedProfile) then Exit;
  if PrgSetup.LastSelectedProfile = '' then Exit;
  for i := 0 to GamesListView.Items.Count - 1 do
  begin
    P := TGameProfile(GamesListView.Items[i].Data);
    if (P <> nil) and SameText(P.ProfileFile, PrgSetup.LastSelectedProfile) then
    begin
      GamesListView.Items[i].Selected := True;
      GamesListView.Items[i].Focused := True;
      Exit;
    end;
  end;
end;

procedure TMainForm.GamesListCustomDrawItem(Sender: TCustomListView;
  Item: TListItem; State: TCustomDrawState; var DefaultDraw: Boolean);
var
  P: TGameProfile;
  Style: TFontStyles;
begin
  if (PrgSetup = nil) or (Item = nil) then Exit;
  P := TGameProfile(Item.Data);
  if P = nil then Exit;
  Style := [];
  if P.Favorite then
  begin
    if PrgSetup.FavoritesBold then Include(Style, fsBold);
    if PrgSetup.FavoritesItalic then Include(Style, fsItalic);
    if PrgSetup.FavoritesUnderline then Include(Style, fsUnderline);
  end
  else
  begin
    if PrgSetup.NonFavoritesBold then Include(Style, fsBold);
    if PrgSetup.NonFavoritesItalic then Include(Style, fsItalic);
    if PrgSetup.NonFavoritesUnderline then Include(Style, fsUnderline);
  end;
  Sender.Canvas.Font.Style := Style;
end;

procedure TMainForm.FormClose(Sender: TObject; var CloseAction: TCloseAction);
var
  P: TGameProfile;
begin
  FreeAndNil(FRecentGames);
  if PrgSetup = nil then Exit;
  P := SelectedProfile;
  if P <> nil then PrgSetup.LastSelectedProfile := P.ProfileFile;
  if WindowState = wsNormal then
  begin
    PrgSetup.MainLeft := Left;
    PrgSetup.MainTop := Top;
    PrgSetup.MainWidth := Width;
    PrgSetup.MainHeight := Height;
  end;
  PrgSetup.MainMaximized := WindowState = wsMaximized;
  PrgSetup.TreeWidth := PanelLeft.Width;
  PrgSetup.ScreenshotHeight := CapturePageControl.Height;
  case GamesListView.ViewStyle of
    vsIcon: PrgSetup.ILVS := 'Icons';
    vsReport: PrgSetup.ILVS := 'List';
  else
    PrgSetup.ILVS := 'List';
  end;
  SaveGamesColWidths;
  PrgSetup.Save;
end;

procedure TMainForm.FormDestroy(Sender: TObject);
var
  i: Integer;
begin
  FSearchNames.Free;
  FSearchLinks.Free;
  FOldNames.Free;
  FOldLinks.Free;
  if FWindowsProcs <> nil then
  begin
    for i := 0 to FWindowsProcs.Count - 1 do
      TProcess(FWindowsProcs[i]).Free;
    FWindowsProcs.Free;
    FWindowsProcs := nil;
  end;
  if FIconCache <> nil then
  begin
    FIconCache.Free;
    FIconCache := nil;
  end;
  if FThumbs <> nil then
  begin
    for i := 0 to FThumbs.Count - 1 do
      Graphics.TBitmap(FThumbs[i]).Free;
    FThumbs.Free;
    FThumbs := nil;
  end;
  if FThumbFiles <> nil then
  begin
    FThumbFiles.Free;
    FThumbFiles := nil;
  end;
  FreeProfiles(FProfiles);
end;


{ Phase H: menu and toolbar button captions from the current
  language (Lang/*.ini, oracle [Menu] keys); defaults are the
  current English captions, so without a file nothing changes }
procedure TMainForm.LoadMenuLanguage;

  procedure MI(Item: TMenuItem; const AKey, ADefault: string);
  begin
    if Item <> nil then
      Item.Caption := LangStr('Menu', AKey, ADefault);
  end;

  procedure SetDelIcon(Item: TMenuItem);
  var
    Bmp: Graphics.TBitmap;
  begin
    if Item = nil then Exit;
    Bmp := LoadDialogIconBitmap('delete.gif');
    if Bmp = nil then Exit;
    try
      Item.Bitmap.Assign(Bmp);
    finally
      Bmp.Free;
    end;
  end;

begin
  LoadLanguage;
  MI(MenuFile, 'File', '&File');
  MI(MenuFileImport, 'File.Import', '&Import');
  MI(MenuFileImportConf, 'File.Import.Conf', 'Import conf file...');
  MI(MenuFileImportProf, 'File.Import.Prof', 'Import prof file...');
  MI(MenuFileImportZip, 'File.Import.Zip', 'Import archive file...');
  MI(MenuFileImportFolder, 'File.Import.Folder', 'Import folder...');
  MI(MenuFileExport, 'File.Export', '&Export');
  MI(MenuFileExportGamesList, 'File.Export.GamesList', 'Export &gamelist...');
  MI(MenuFileCreateConf, 'File.Export.CreateConf', 'Create &conf files...');
  MI(MenuFileCreateZip, 'File.Export.CreateZip', 'Create &archive file...');
  MI(MenuFileSetup, 'File.Setup', '&Program options...');
  MI(MenuFileQuit, 'File.Quit', '&Quit');
  MI(MenuView, 'View', '&View');
  MI(MenuViewMenubar, 'View.ShowMenubar', 'Show menubar');
  MI(MenuViewToolbar, 'View.ShowToolbar', 'Show toolbar');
  MI(MenuViewTree, 'View.ShowGroupsTree', 'Show groups tree');
  MI(MenuViewCapture, 'View.ShowScreenshots', 'Show screenshots and sound files');
  MI(MenuViewSearch, 'View.ShowSearchBox', 'Show searchbox');
  MI(MenuViewExtraInfo, 'View.ShowExtraInfo', 'Show infocolumns in games list');
  MI(MenuViewTooltips, 'View.ShowTooltips', 'Show tooltips in games list');
  MI(MenuViewQuickStarter, 'View.QuickStarter', 'Show quick starter window');
  MI(MenuViewSimpleListNoIcons, 'View.ListNoIcons', 'List (no icons)');
  MI(MenuViewSimpleList, 'View.List', 'List');
  MI(MenuViewListNoIcons, 'View.ReportNoIcons', 'Report (no icons)');
  MI(MenuViewReport, 'View.Report', 'Report');
  MI(MenuViewSmallIcons, 'View.SmallIcons', 'Small icons');
  MI(MenuViewIcons, 'View.Icons', 'Icons');
  MI(MenuViewScreenshots, 'View.Screenshots', 'Screenshots');
  MI(MenuRun, 'Run', '&Run');
  MI(MenuRunGame, 'Run.Game', 'Run &program');
  MI(MenuRunSetup, 'Run.Setup', 'Run &setup');
  MI(MenuRunDosBox, 'Run.RunDOSBox', 'Run &DOSBox');
  MI(MenuRunExtraFile, 'Run.ExtraFile', 'Additional program file');
  MI(PopupRunExtraFile, 'Popup.RunExtraFile', 'Additional program file');
  MI(MenuProfileOpenFileInProgramFolder, 'Profile.OpenFileInProgramFolder', 'Open file in program folder');
  MI(MenuProfileOpenFileInDataFolder, 'Profile.OpenFileInDataFolder', 'Open file in data folder');
  MI(MenuProfileWWW, 'GameSetup.InternetAddress', 'Internet address');
  MI(PopupWWW, 'GameSetup.InternetAddress', 'Internet address');
  MI(MenuProfileSearchGame, 'Profile.SearchGame', 'Search game');
  MI(PopupSearchGame, 'Popup.SearchGame', 'Search game');
  MI(PopupOpenFileInProgramFolder, 'Profile.OpenFileInProgramFolder', 'Open file in program folder');
  MI(PopupOpenFileInDataFolder, 'Profile.OpenFileInDataFolder', 'Open file in data folder');
  MI(MenuRunScummVM, 'Run.RunScummVM', 'Run &ScummVM');
  MI(MenuRunDosBoxKeymapper, 'Run.RunDOSBoxKeymapper', 'Run DOSBox &keymapper');
  MI(MenuRunOpenDosBoxConf, 'Run.OpenDOSBoxConfig', 'Open DOSBox &configuration file');
  MI(MenuRunOpenScummVMConf, 'Run.OpenScummVMConfig', 'Open ScummVM configuration file');
  MI(MenuRunDosBoxOutputTest, 'Run.DOSBoxOutputTest', 'Test DOSBox output methods');
  MI(MenuHelpScummVMCompatibilityIntern, 'Help.ScummVM.GamesList', 'Compatibility list (from installed ScummVM)');
  MI(MenuHelpAbandonware, 'Help.Abandonware', 'Old &games');
  MI(MenuExtrasOpenGamesFolder, 'Extras.OpenGamesFolder', '&Open games folder...');
  MI(MenuExtrasViewLogs, 'Extras.ViewLogs', 'View &history...');
  MI(MenuExtrasChangeProfiles, 'Extras.ChangeProfiles', 'Edit &multiple profiles...');
  MI(MenuHelpHelp, 'Help.Help', 'Help');
  MI(MenuHelpIntroduction, 'Help.Introduction', 'Introduction');
  MI(MenuHelpGetGames, 'Help.GetGames', 'How to get games');
  MI(MenuHelpAddingGames, 'Help.AddingGames', 'Adding games');
  MI(MenuHelpHomepage, 'Help.Homepage', 'D-Fend Reloaded homepage');
  MI(MenuHelpForum, 'Help.Forum', '&Forum');
  MI(MenuHelpDosBox, 'Help.DOSBox', '&DOSBox');
  MI(MenuHelpDosBoxManual, 'Help.DOSBox.Readme', 'Manual');
  MI(MenuHelpDosBoxFAQ, 'Help.DOSBox.FAQ', '&FAQ (Webpage)');
  MI(MenuHelpDosBoxIntroWeb, 'Help.DOSBox.Intro', 'Introduction (Webpage)');
  MI(MenuHelpDosBoxIntro, 'Help.DOSBox.Intro.DOSBox', 'Introduction (DOSBox)');
  MI(MenuHelpDosBoxHotkeysWeb, 'Help.DOSBox.Hotkeys', '&Hotkeys (Webpage)');
  MI(MenuHelpDosBoxHotkeys, 'Help.DOSBox.Hotkeys.DOSBox', '&Hotkeys (DOSBox)');
  MI(MenuHelpDosBoxHomepage, 'Help.DOSBox.Homepage', 'DOSBox homepage');
  MI(MenuHelpDosBoxCompatibility, 'Help.DOSBox.Compatibility', 'Compatibility list (Webpage)');
  MI(MenuHelpDemoCompatibility, 'Help.DOSBox.DemoCompatibility', 'Demo compatibility list (Webpage)');
  MI(MenuHelpScummVM, 'Help.ScummVM', 'ScummVM');
  MI(MenuHelpScummVMManual, 'Help.ScummVM.Readme', 'Manual');
  MI(MenuHelpScummVMFAQ, 'Help.ScummVM.FAQ', '&FAQ (Webpage)');
  MI(MenuHelpScummVMHomepage, 'Help.ScummVM.Homepage', 'ScummVM homepage');
  MI(MenuHelpScummVMCompatibility, 'Help.ScummVM.Compatibility', 'Compatibility list (Webpage)');
  MI(MenuHelpOperationMode, 'Help.OperationMode', 'Operation mode...');
  MI(MenuHelpStatistics, 'Help.Statistics', 'Statistics...');
  MI(PopupViews, 'View.ShowScreenshots', '&View');
  MI(PopupViewSimpleListNoIcons, 'View.ListNoIcons', 'List (no icons)');
  MI(PopupViewSimpleList, 'View.List', 'List');
  MI(PopupViewListNoIcons, 'View.ReportNoIcons', 'Report (no icons)');
  MI(PopupViewReport, 'View.Report', 'Report');
  MI(PopupViewSmallIcons, 'View.SmallIcons', 'Small icons');
  MI(PopupViewIcons, 'View.Icons', 'Icons');
  MI(PopupViewScreenshots, 'View.Screenshots', 'Screenshots');
  MI(TreePopUserFilters, 'TreeViewPopup.UserDefinedCategories', 'Setup user-defined categories...');
  MI(ToolbarPopShowMenubar, 'View.ShowMenubar', 'Show menubar');
  MI(ToolbarPopSetupButtons, 'ToolbarPopup.SetupButtons', 'Setup toolbar buttons...');
  MI(ToolbarPopSetupIconSet, 'ToolbarPopup.SetupIconSet', 'Setup icon set...');
  MI(MenuProfile, 'Profile', '&Profile');
  MI(MenuProfileAddManually, 'Profile.Add.Manually', 'Add manually...');
  MI(MenuProfileAdd, 'Profile.Add', '&Add DOSBox profile...');
  MI(MenuProfileAddWizard, 'Profile.AddWithWizard', 'Add with &wizard...');
  MI(MenuProfileAddWindows, 'Profile.AddWindowsGame', 'Add &Windows game profile...');
  MI(MenuProfileAddOther, 'Profile.AddOtherPlatform', 'Add game for other platform');
  MI(MenuProfileImportZip, 'File.Import.Zip', 'Import archive file...');
  MI(MenuProfileAddInstallationSupport, 'Profile.AddWithInstallationSupport', '&Install from source media...');
  MI(MenuProfileDownloadPackages, 'File.Import.Download', 'Download packages...');
  MI(MenuProfileEdit, 'Profile.Edit', '&Edit...');
  MI(MenuProfileEditMultiple, 'Extras.ChangeProfiles', 'Edit &multiple profiles...');
  MI(MenuProfileCopy, 'Profile.Copy', '&Copy...');
  MI(MenuProfileDelete, 'Profile.Delete', '&Delete...');
  MI(PopupDelete, 'Profile.Delete', '&Delete...');
  MI(MenuProfileDeinstall, 'Profile.Deinstall', '&Uninstall...');
  MI(PopupDeinstall, 'Profile.Deinstall', '&Uninstall...');
  MI(MenuExtrasDeinstallMultiple, 'Extras.DeinstallMultipleGames', 'Uninstall &multiple games...');
  MI(MenuExtrasTransfer, 'Extras.TransferProfiles', '&Transfer profiles...');
  MI(MenuExtrasImageFiles, 'Extras.ImageFiles', 'Image files');
  MI(MenuExtrasCreateImage, 'Extras.CreateImageFile', '&Create image file...');
  MI(MenuExtrasImageFromFolder, 'Extras.ImageFromFolder',
    'Create image file from folder content...');
  MI(MenuExtrasExtractImage, 'Extras.ExtractImage',
    'Extract image file to folder...');
  MI(MenuExtrasImageFromProfile, 'Extras.ImageFromProfile',
    'Create image file based profile from normal &profile...');
  MI(MenuExtrasTranslation, 'Extras.TranslationEditor', '&Translation editor');
  MI(MenuExtrasTranslationDFendReloaded,
    'Extras.TranslationEditor.DFendReloaded',
    'Laz-D-Fend translation editor...');
  MI(MenuExtrasTranslationDOSBox,
    'Extras.TranslationEditor.DOSBox', 'DOSBox translation editor...');
  MI(MenuExtrasCheckProfiles, 'Extras.CheckProfiles', 'Check profiles for not existing files...');
  MI(MenuProfileFavorite, 'Profile.MarkAsFavorite', 'Mark as &favorite');
  MI(MenuProfileCreatePackage, 'Profile.MakeZipArchive', 'Create &package...');
  MI(MenuProfileShortcut, 'Profile.CreateShortcut', 'Create &shortcut...');
  MI(MenuProfileAddScummVM, 'Profile.AddScummVM', 'Add &ScummVM profile...');
  MI(MenuProfileAddFromTemplate, 'Profile.AddFromTemplate', 'Add from &template');
  MI(MenuProfileViewConf, 'Profile.ViewConfFile', '&View DOSBox conf file');
  MI(MenuProfileViewIni, 'Profile.ViewIniFile', '&View ScummVM ini file');
  MI(MenuProfileFilesFolders, 'Profile.FilesAndFolders', 'Files && Folders');
  MI(MenuProfileOpenFolder, 'Profile.OpenFolder', 'Open &program folder');
  MI(MenuProfileOpenCaptureFolder, 'Profile.OpenCaptureFolder', 'Open &capture folder');
  MI(MenuProfileOpenDataFolder, 'Profile.OpenDataFolder', 'Open &data folder');
  MI(PopupCopy, 'Profile.Copy', '&Copy...');
  MI(PopupCreatePackage, 'Profile.MakeZipArchive', 'Make &archive file package...');
  MI(PopupViewConf, 'Profile.ViewConfFile', '&View DOSBox conf file');
  MI(PopupViewIni, 'Profile.ViewIniFile', '&View ScummVM ini file');
  MI(PopupCreateShortcut, 'Profile.CreateShortcut', 'Create &shortcut...');
  MI(PopupFilesFolders, 'Profile.FilesAndFolders', 'Files && Folders');
  MI(PopupOpenFolder, 'Profile.OpenFolder', 'Open &program folder');
  MI(PopupOpenCaptureFolder, 'Profile.OpenCaptureFolder', 'Open &capture folder');
  MI(PopupOpenDataFolder, 'Profile.OpenDataFolder', 'Open &data folder');
  MI(MenuExtras, 'Extras', '&Extras');
  MI(MenuExtrasSetup, 'File.Setup', '&Program options...');
  MI(MenuExtrasTemplates, 'Extras.Templates', '&Templates');
  MI(MenuExtrasIcons, 'Extras.IconManager.Caption', '&Icon manager');
  MI(MenuExtrasShortcuts, 'Extras.CreateShortcuts', 'Create &shortcuts...');
  MI(MenuExtrasScan, 'Extras.ScanGamesFolder', '&Scan games folder');
  MI(MenuHelp, 'Help', '&Help');
  MI(MenuHelpContents, 'Help.HelpContent', '&Help contents');
  MI(MenuHelpUpdates, 'Help.SearchForUpdates', 'Check for &updates');
  MI(MenuHelpAbout, 'Help.About', '&About...');
  MI(PopupRun, 'Popup.RunGame', 'Run &program');
  MI(PopupRunSetup, 'Popup.RunSetup', 'Run &setup');
  MI(PopupEdit, 'Popup.Edit', '&Edit...');
  MI(PopupFavorite, 'Popup.MarkAsFavorite', 'Mark as &favorite');
  MI(MenuExtrasPackages, 'Extras.PackageManager', 'Package manager...');
  if btnNotesCut <> nil then btnNotesCut.Hint := LangStr('Global', 'Cut', 'Cut');
  if btnNotesCopy <> nil then btnNotesCopy.Hint := LangStr('Global', 'Copy', 'Copy');
  if btnNotesPaste <> nil then btnNotesPaste.Hint := LangStr('Global', 'Paste', 'Paste');
  if SelectDirectoryDialog1 <> nil then
    SelectDirectoryDialog1.Title := LangStr('Menu', 'File.Import.Folder.Caption', 'Select folder to import');
  if OpenDialogExe <> nil then
    OpenDialogExe.Title := LangStr('Global', 'ChooseFile', 'Choose file');
  if PopupOpenInEditor <> nil then
    PopupOpenInEditor.Caption :=
      LangStr('QuickStarter', 'Menu.OpenInTextEditor', 'Open in text editor');
  if PopupScrRenameAll <> nil then
    PopupScrRenameAll.Caption := LangStr('Menu', 'ScreenshotPopup.RenameAll', 'Rename &all...');
  if PopupSndRenameAll <> nil then
    PopupSndRenameAll.Caption := LangStr('Menu', 'ScreenshotPopup.RenameAll', 'Rename &all...');
  if PopupVidRenameAll <> nil then
    PopupVidRenameAll.Caption := LangStr('Menu', 'ScreenshotPopup.RenameAll', 'Rename &all...');
  MI(ScrPopOpen, 'ScreenshotPopup.Open', '&Open...');
  MI(ScrPopOpenExternal, 'ScreenshotPopup.OpenExternal', 'Open in default viewer');
  MI(ScrPopOpenCaptureFolder, 'Profile.OpenCaptureFolder', 'Open &capture folder');
  MI(ScrPopRefresh, 'ScreenshotPopup.Refresh', '&Update');
  MI(ScrPopImport, 'ScreenshotPopup.Import', 'Import...');
  MI(ScrPopCopy, 'ScreenshotPopup.Copy', '&Copy');
  MI(ScrPopSave, 'ScreenshotPopup.Save', '&Save...');
  MI(ScrPopRename, 'ScreenshotPopup.Rename', '&Rename...');
  MI(ScrPopDelete, 'ScreenshotPopup.Delete', '&Delete');
  MI(ScrPopDeleteAll, 'ScreenshotPopup.DeleteAll', 'Delete &all');
  MI(SndPopOpen, 'ScreenshotPopup.Open', '&Open');
  MI(SndPopOpenExternal, 'SoundsPopup.OpenExternal', 'Open in default media player');
  MI(SndPopOpenCaptureFolder, 'Profile.OpenCaptureFolder', 'Open &capture folder');
  MI(SndPopRefresh, 'ScreenshotPopup.Refresh', '&Update');
  MI(SndPopImport, 'ScreenshotPopup.Import', 'Import...');
  MI(SndPopSave, 'ScreenshotPopup.Save', '&Save...');
  MI(SndPopSaveMp3, 'SoundsPopup.SaveMp3', 'Save as &mp3 file...');
  MI(SndPopSaveOgg, 'SoundsPopup.SaveOgg', 'Save as &ogg file...');
  MI(SndPopRename, 'ScreenshotPopup.Rename', '&Rename...');
  MI(SndPopDelete, 'ScreenshotPopup.Delete', '&Delete');
  MI(SndPopDeleteAll, 'ScreenshotPopup.DeleteAll', 'Delete &all');
  MI(SndPopSaveMp3All, 'SoundsPopup.SaveMp3All', 'Save all wave files as mp3 files');
  MI(SndPopSaveOggAll, 'SoundsPopup.SaveOggAll', 'Save all wave files as ogg files');
  MI(VidPopOpen, 'ScreenshotPopup.Open', '&Open...');
  MI(VidPopOpenExternal, 'SoundsPopup.OpenExternal', 'Open in default media player');
  MI(VidPopOpenCaptureFolder, 'Profile.OpenCaptureFolder', 'Open &capture folder');
  MI(VidPopRefresh, 'ScreenshotPopup.Refresh', '&Update');
  MI(VidPopImport, 'ScreenshotPopup.Import', 'Import...');
  MI(VidPopSave, 'ScreenshotPopup.Save', '&Save...');
  MI(VidPopRename, 'ScreenshotPopup.Rename', '&Rename...');
  MI(VidPopDelete, 'ScreenshotPopup.Delete', '&Delete');
  MI(VidPopDeleteAll, 'ScreenshotPopup.DeleteAll', 'Delete &all');
  TabScreenshots.Caption := LangStr('Capture', 'Screenshots', 'Screenshots');
  TabSounds.Caption := LangStr('Capture', 'Sounds', 'Sounds');
  TabVideos.Caption := LangStr('Capture', 'Videos', 'Videos');
  TabNotes.Caption := LangStr('Capture', 'Notes', 'Notes');
  TabData.Caption := LangStr('LazDFend', 'CaptureDataFiles', 'Data files');
  if lblScreenshotsInfo <> nil then
    lblScreenshotsInfo.Caption := LangStr('Capture', 'Screenshots.Info',
      'You can save screenshots by pressing Ctrl+F5 in DOSBox.');
  if lblSoundsInfo <> nil then
    lblSoundsInfo.Caption := LangStr('Capture', 'Sounds.Info',
      'You can start/stop sound recording by pressing Ctrl+F6 in DOSBox.');
  if lblVideosInfo <> nil then
    lblVideosInfo.Caption := LangStr('Capture', 'Videos.Info',
      'You can start/stop video recording by pressing Ctrl+Alt+F5 in DOSBox.');
  if lblDataInfo <> nil then
    lblDataInfo.Caption := LangStr('LazDFend', 'NoFilesInDataFolder',
      'No files in data folder (UI phase).');
  if btnNotesUndo <> nil then
    btnNotesUndo.Caption := LangStr('Global', 'Undo', 'Undo');
  if btnRun <> nil then btnRun.Caption := LangStr('Menu', 'Button.Run', 'Run');
  if btnRunSetup <> nil then btnRunSetup.Caption := LangStr('Menu', 'Button.RunSetup', 'Run setup');
  if btnAdd <> nil then btnAdd.Caption := LangStr('Menu', 'Button.Add', 'Add...');
  if btnEdit <> nil then btnEdit.Caption := LangStr('Menu', 'Button.Edit', 'Edit...');
  if btnDelete <> nil then btnDelete.Caption := LangStr('Menu', 'Button.Delete', 'Delete');
  if btnSetup <> nil then btnSetup.Caption := LangStr('Menu', 'File.Setup', 'Program options...');
  if btnHelp <> nil then btnHelp.Caption := LangStr('Menu', 'Button.Help', 'Help');
  if FBtnClose <> nil then FBtnClose.Caption := LangStr('Menu', 'Button.Close', 'Close');
  if lblSearch <> nil then lblSearch.Caption := LangStr('Global', 'Search', 'Search') + ':';
  RelayoutToolbarButtons;
  { Oracle OldDeleteMenuItem semantics: in modern mode (default)
    the Delete item is hidden and Uninstall has caption 'Delete...'
    and shortcut Del (the toolbar Delete button then performs uninstall);
    in old mode both items are visible, Delete=Del,
    Uninstall=Shift+Del. }
  if PrgSetup <> nil then
  begin
    if PrgSetup.OldDeleteMenuItem then
    begin
      MenuProfileDelete.Visible := True;
      PopupDelete.Visible := True;
      MenuProfileDelete.ShortCut := ShortCut(46, []);
      MenuProfileDeinstall.ShortCut := ShortCut(46, [ssShift]);
      PopupDeinstall.ShortCut := ShortCut(46, [ssShift]);
    end
    else
    begin
      MenuProfileDelete.Visible := False;
      PopupDelete.Visible := False;
      MenuProfileDelete.ShortCut := 0;
      PopupDelete.ShortCut := 0;
      MenuProfileDeinstall.Caption :=
        LangStr('Menu', 'Profile.Delete', '&Delete...');
      PopupDeinstall.Caption :=
        LangStr('Menu', 'Profile.Delete', '&Delete...');
      MenuProfileDeinstall.ShortCut := ShortCut(46, []);
      PopupDeinstall.ShortCut := ShortCut(46, []);
      SetDelIcon(MenuProfileDeinstall);
      SetDelIcon(PopupDeinstall);
    end;
  end;
  if FTrayRestoreItem <> nil then
    FTrayRestoreItem.Caption := LangStr('TrayIconMenu', 'Restore', 'Restore');
  if FTrayRunItem <> nil then
    FTrayRunItem.Caption := LangStr('TrayIconMenu', 'Run', 'Run...');
  if FTrayRecentItem <> nil then
    FTrayRecentItem.Caption := LangStr('GameSetup', 'RecentlyPlayed', 'Recently started');
  if FTrayAddItem <> nil then
    FTrayAddItem.Caption := LangStr('TrayIconMenu', 'Add', 'Add DOSBox profile...');
  if FTrayAddScummVMItem <> nil then
    FTrayAddScummVMItem.Caption := LangStr('Menu', 'Profile.AddScummVM', 'Add &ScummVM profile...');
  if FTrayAddWindowsItem <> nil then
    FTrayAddWindowsItem.Caption := LangStr('Menu', 'Profile.AddWindowsGame', 'Add &Windows game profile...');
  if FTrayAddOtherItem <> nil then
    FTrayAddOtherItem.Caption := LangStr('Menu', 'Profile.AddOtherPlatform', 'Add game for other platform');
  if FTrayAddFromTemplateItem <> nil then
    FTrayAddFromTemplateItem.Caption := LangStr('TrayIconMenu', 'AddFromTemplate', 'Add profile from template...');
  if FTrayAddWithWizardItem <> nil then
    FTrayAddWithWizardItem.Caption := LangStr('TrayIconMenu', 'AddWithWizard', 'Add profile with wizard...');
  if FTrayCloseItem <> nil then
    FTrayCloseItem.Caption := LangStr('TrayIconMenu', 'Quit', 'Quit');
  UpdateProfileAddMenus;
end;

{ Oracle LoadGUISetup part: ScummVM items visible only when the ScummVM
  path is set, "other platform" only when there are defined emulators;
  submenus are filled from WindowsBasedEmulators lists (Tag 4100+I). }
procedure TMainForm.UpdateProfileAddMenus;
var
  ScummVisible, OtherVisible: Boolean;
  i: Integer;
  M: TMenuItem;

  procedure RebuildOther(AParent: TMenuItem);
  var
    K: Integer;
    N: TMenuItem;
  begin
    if AParent = nil then Exit;
    while AParent.Count > 0 do
      AParent.Items[0].Free;
    for K := 0 to PrgSetup.WindowsBasedEmulatorsNames.Count - 1 do
    begin
      N := TMenuItem.Create(AParent);
      N.Caption := Format(
        LangStr('Menu', 'Profile.AddOtherPlatform.BasedGame', '%s-based game...'),
        [PrgSetup.WindowsBasedEmulatorsNames[K]]);
      N.Tag := 4100 + K;
      N.OnClick := @ProfileAddMenuWork;
      AParent.Add(N);
    end;
  end;

begin
  if PrgSetup = nil then Exit;
  ScummVisible := Trim(PrgSetup.ScummVMPath) <> '';
  OtherVisible := PrgSetup.WindowsBasedEmulatorsNames.Count > 0;

  if MenuProfileAddScummVM <> nil then MenuProfileAddScummVM.Visible := ScummVisible;
  if MenuProfileAddOther <> nil then MenuProfileAddOther.Visible := OtherVisible;
  if FTrayAddScummVMItem <> nil then FTrayAddScummVMItem.Visible := ScummVisible;
  if FTrayAddOtherItem <> nil then FTrayAddOtherItem.Visible := OtherVisible;

  RebuildOther(MenuProfileAddOther);
  RebuildOther(FTrayAddOtherItem);
end;

{ Toolbar buttons follow caption length (translations can be longer
  than the English ones, e.g. German Hinzufügen/Bearbeiten) }
procedure TMainForm.RelayoutToolbarButtons;
var
  Btns: array[0..7] of TBitBtn;
  i, X, RightEdge, Space, EditW, LabelW: Integer;
  ShowSearch: Boolean;
begin
  Btns[0] := btnRun;
  Btns[1] := btnRunSetup;
  Btns[2] := btnAdd;
  Btns[3] := btnEdit;
  Btns[4] := btnDelete;
  Btns[5] := btnSetup;
  Btns[6] := btnHelp;
  Btns[7] := FBtnClose;
  X := 8;
  RightEdge := 8;
  for i := 0 to 7 do
  begin
    if Btns[i] = nil then Continue;
    Btns[i].Width := Canvas.TextWidth(Btns[i].Caption) + 48;
    if Btns[i].Visible then
    begin
      Btns[i].Left := X;
      RightEdge := Btns[i].Left + Btns[i].Width;
      X := RightEdge + 8;
    end;
  end;

  if (lblSearch = nil) or (SearchEdit = nil) then Exit;
  ShowSearch := (PrgSetup <> nil) and PrgSetup.ShowSearchBox;
  if not ShowSearch then
  begin
    lblSearch.Visible := False;
    SearchEdit.Visible := False;
    Exit;
  end;

  { Search is right-aligned; when the window narrows, the field shrinks so
    it does not overlap the toolbar buttons, and below the minimum it is hidden. }
  LabelW := Canvas.TextWidth(lblSearch.Caption) + 6;
  Space := PanelTop.ClientWidth - 8 - (RightEdge + 8) - LabelW - 4;
  EditW := 216;
  if Space < EditW then EditW := Space;
  if EditW >= 80 then
  begin
    SearchEdit.Width := EditW;
    SearchEdit.Left := PanelTop.ClientWidth - 8 - EditW;
    lblSearch.Left := SearchEdit.Left - 4 - LabelW;
    SearchEdit.Visible := True;
    lblSearch.Visible := True;
  end
  else
  begin
    SearchEdit.Visible := False;
    lblSearch.Visible := False;
  end;
end;

procedure TMainForm.PanelTopResize(Sender: TObject);
begin
  RelayoutToolbarButtons;
end;

procedure TMainForm.FirstRunAsync(Data: PtrInt);
begin
  if (PrgSetup = nil) or (not PrgSetup.FirstRun) then Exit;
  if ShowFirstRunWizardDialog(Self) then
  begin
    LoadMenuLanguage;
    SetStatus(LangStr('LazDFend', 'FirstRunSettingsSaved', 'First run settings saved.'));
  end;
  PrgSetup.FirstRun := False;
  PrgSetup.Save;
end;

procedure TMainForm.TestCapturesAsync(Data: PtrInt);
var
  j: Integer;
begin
  for j := 0 to GamesListView.Items.Count - 1 do
    if GamesListView.Items[j].Caption = 'Prince of Persia' then
    begin
      GamesListView.Selected := GamesListView.Items[j];
      Break;
    end;
  UpdateCaptureLists;
  if SelectedProfile <> nil then
    SetStatus(Format(LangStr('LazDFend', 'CapturesForIn', 'Captures for %s: %s in %s'), [SelectedProfile.Name, IntToStr(FThumbs.Count), FCurrentCaptureDir]))
  else
    SetStatus(LangStr('LazDFend', 'TestCapturesNoProfileSelected', 'test-captures: no profile selected'));
end;

{ I5 batch 17 self-test: Profile menu structure, dynamic "other
  platform" submenu, ScummVM visibility, editor Windows mode, setup
  parameters, mini-run filter, IsDOSExe and StartWindowsFile. }
procedure TMainForm.TestProfileParityAsync(Data: PtrInt);
var
  Results: TStringList;
  TmpDir, LogFile, OldScumm, Err, S: string;
  OldGames, OldCapture: string;
  OldNames: TStringList;
  EF: TProfileEditorForm;
  MF: TMiniRunForm;
  QS: TQuickStartForm;
  QTree: TTreeView;
  QList: TListView;
  QCombo: TComboBox;
  QMenu: TPopupMenu;
  QMenuItem: TMenuItem;
  Item: TListItem;
  P: TGameProfile;
  St: TStringList;
  OK: Boolean;

  procedure Check(const AName: string; ACond: Boolean);
  begin
    if ACond then
      Results.Add('PASS ' + AName)
    else
      Results.Add('FAIL ' + AName);
  end;

  procedure WriteFakeExe(const AFile: string; APE: Boolean; ASize: Integer);
  var
    FS: TFileStream;
    Buf: array[0..$1FF] of Byte;
    Off: LongWord;
  begin
    FillChar(Buf, SizeOf(Buf), 0);
    Buf[0] := Ord('M');
    Buf[1] := Ord('Z');
    Off := $100;
    Move(Off, Buf[$3C], SizeOf(Off));
    if APE then
    begin
      Buf[$100] := Ord('P');
      Buf[$101] := Ord('E');
      Buf[$102] := 0;
      Buf[$103] := 0;
    end
    else
    begin
      Buf[$100] := $CD;
      Buf[$101] := $20;
    end;
    FS := TFileStream.Create(AFile, fmCreate);
    try
      if ASize > 0 then FS.WriteBuffer(Buf, ASize);
    finally
      FS.Free;
    end;
  end;

  procedure WriteTextFile(const AFile, AText: string);
  var
    FS: TFileStream;
  begin
    FS := TFileStream.Create(AFile, fmCreate);
    try
      FS.WriteBuffer(AText[1], Length(AText));
    finally
      FS.Free;
    end;
  end;

  function FindListItem(AList: TListView; const ACaption: string): TListItem;
  var
    K: Integer;
  begin
    Result := nil;
    if AList = nil then Exit;
    for K := 0 to AList.Items.Count - 1 do
      if SameText(AList.Items[K].Caption, ACaption) then
      begin
        Result := AList.Items[K];
        Exit;
      end;
  end;

  function FindMenuByTag(AParent: TMenuItem; ATag: Integer): TMenuItem;
  var
    K: Integer;
    M: TMenuItem;
  begin
    Result := nil;
    if AParent = nil then Exit;
    for K := 0 to AParent.Count - 1 do
    begin
      M := AParent.Items[K];
      if M.Tag = ATag then
      begin
        Result := M;
        Exit;
      end;
      Result := FindMenuByTag(M, ATag);
      if Result <> nil then Exit;
    end;
  end;

begin
  Results := TStringList.Create;
  LogFile := SysUtils.GetEnvironmentVariable('LAZDFEND_TEST_LOG');
  if LogFile = '' then
    LogFile := IncludeTrailingPathDelimiter(GetTempDir) + 'profile-parity.log';
  TmpDir := IncludeTrailingPathDelimiter(GetTempDir) + 'lazdfend-parity';
  try
    ForceDirectories(TmpDir);
    TmpDir := IncludeTrailingPathDelimiter(TmpDir);

    { IsDOSExe }
    WriteFakeExe(TmpDir + 'dos.exe', False, $200);
    WriteFakeExe(TmpDir + 'pe.exe', True, $200);
    WriteFakeExe(TmpDir + 'short.exe', False, 10);
    WriteTextFile(TmpDir + 'text.exe', 'hello');
    WriteFakeExe(TmpDir + 'dos.bin', False, $200);
    Check('IsDOSExe MZ without PE', IsDOSExe(TmpDir + 'dos.exe'));
    Check('IsDOSExe PE header', not IsDOSExe(TmpDir + 'pe.exe'));
    Check('IsDOSExe too short', not IsDOSExe(TmpDir + 'short.exe'));
    Check('IsDOSExe text', not IsDOSExe(TmpDir + 'text.exe'));
    Check('IsDOSExe non EXE extension', not IsDOSExe(TmpDir + 'dos.bin'));

    { Profile menu }
    Check('menu add-manually group', MenuProfileAddManually <> nil);
    Check('menu add-manually 4 items', MenuProfileAddManually.Count = 4);
    Check('menu add tag', MenuProfileAddManually.Items[0].Tag = 4001);
    Check('menu scummvm tag', MenuProfileAddManually.Items[1].Tag = 4014);
    Check('menu windows tag', MenuProfileAddManually.Items[2].Tag = 4018);
    Check('menu other is 4th', MenuProfileAddManually.Items[3] = MenuProfileAddOther);
    Check('menu wizard tag', MenuProfileAddWizard.Tag = 4002);
    Check('menu import zip tag', MenuProfileImportZip.Tag = 1010);
    Check('menu download packages tag', MenuProfileDownloadPackages.Tag = 1011);

    { dynamic Other + ScummVM visibility }
    OldNames := TStringList.Create;
    OldNames.Assign(PrgSetup.WindowsBasedEmulatorsNames);
    OldScumm := PrgSetup.ScummVMPath;
    try
      PrgSetup.WindowsBasedEmulatorsNames.Clear;
      PrgSetup.WindowsBasedEmulatorsNames.Add('TestEmuA');
      PrgSetup.WindowsBasedEmulatorsNames.Add('TestEmuB');
      PrgSetup.ScummVMPath := '';
      UpdateProfileAddMenus;
      Check('other menu visible', MenuProfileAddOther.Visible);
      Check('other menu count', MenuProfileAddOther.Count = 2);
      Check('other menu tag', MenuProfileAddOther.Items[1].Tag = 4101);
      Check('other menu caption',
        Pos('TestEmuB', MenuProfileAddOther.Items[1].Caption) > 0);
      Check('other tray count', FTrayAddOtherItem.Count = 2);
      Check('scummvm menu hidden', not MenuProfileAddScummVM.Visible);
      Check('scummvm tray hidden', not FTrayAddScummVMItem.Visible);
      PrgSetup.ScummVMPath := TmpDir + 'scummvm';
      UpdateProfileAddMenus;
      Check('scummvm menu visible', MenuProfileAddScummVM.Visible);
      Check('scummvm tray visible', FTrayAddScummVMItem.Visible);
      PrgSetup.WindowsBasedEmulatorsNames.Clear;
      UpdateProfileAddMenus;
      Check('other menu hidden', not MenuProfileAddOther.Visible);
      Check('other menu cleared', MenuProfileAddOther.Count = 0);
    finally
      PrgSetup.WindowsBasedEmulatorsNames.Assign(OldNames);
      PrgSetup.ScummVMPath := OldScumm;
      UpdateProfileAddMenus;
      OldNames.Free;
    end;

    { Editor Windows mode }
    P := TGameProfile.Create;
    EF := TProfileEditorForm.Create(Self);
    try
      P.BaseDir := TmpDir;
      P.ProfileMode := 'Windows';
      P.SetupParameters := 'from-profile';
      EF.Profile := P;
      EF.PresetWindows := True;
      EF.NewProfileName := 'ParityTest';
      EF.NewExeFile := TmpDir + 'dos.exe';
      EF.FormShow(nil);
      Check('editor windows hides DOSBox', not EF.TabDOSBox.TabVisible);
      Check('editor windows hides Sound', not EF.TabSound.TabVisible);
      Check('editor windows hides ScummVM', not EF.TabScummVM.TabVisible);
      Check('editor windows hides DOSBoxExt', not EF.TabDOSBoxExt.TabVisible);
      Check('editor windows hides Autoexec', not EF.TabAutoexec.TabVisible);
      Check('editor windows keeps Program', EF.TabProgram.TabVisible);
      Check('editor windows selects Program', EF.PageControl1.ActivePage = EF.TabProgram);
      Check('editor prefill name', EF.edtName.Text = 'ParityTest');
      Check('editor prefill exe', EF.edtGameExe.Text = TmpDir + 'dos.exe');
      Check('editor loads setup params', EF.edtSetupParams.Text = 'from-profile');
      Check('editor windows extra files button', EF.btnExtraExeFiles.Visible);
      EF.edtSetupParams.Text := 'changed';
      EF.btnOkClick(nil);
      Check('editor saves setup params', P.SetupParameters = 'changed');
      Check('editor keeps profile mode', SameText(P.ProfileMode, 'Windows'));
    finally
      EF.Free;
      P.Free;
    end;

    { Extra program files: model roundtrip (oracle ExtraExe<N>) }
    P := TGameProfile.Create;
    try
      P.Name := 'ExtraTest';
      P.ExtraPrgFile[0] := 'Tool;.\tool.exe';
      P.ExtraPrgFileParameter[0] := '-x';
      Check('extra save', P.SaveToFile(TmpDir + 'extra.prof'));
    finally
      P.Free;
    end;
    P := TGameProfile.Create;
    try
      Check('extra load', P.LoadFromFile(TmpDir + 'extra.prof'));
      Check('extra value', P.ExtraPrgFile[0] = 'Tool;.\tool.exe');
      Check('extra parameter', P.ExtraPrgFileParameter[0] = '-x');
      P.ExtraPrgFile[0] := '';
      P.ExtraPrgFileParameter[0] := '';
      P.SaveToFile(TmpDir + 'extra.prof');
    finally
      P.Free;
    end;
    P := TGameProfile.Create;
    try
      P.LoadFromFile(TmpDir + 'extra.prof');
      Check('extra cleared', Trim(P.ExtraPrgFile[0]) = '');
    finally
      P.Free;
    end;

    { Quick starter }
    Check('view quickstarter menu',
      (MenuViewQuickStarter <> nil) and (MenuViewQuickStarter.ShortCut = 120));
    OldGames := PrgSetup.GamesDir;
    OldCapture := PrgSetup.CaptureDefaultPath;
    try
      ForceDirectories(TmpDir + 'QuickGames' + PathDelim + 'Sub');
      ForceDirectories(TmpDir + 'QuickCapture');
      WriteFakeExe(TmpDir + 'QuickGames' + PathDelim + 'dos.exe', False, $200);
      WriteFakeExe(TmpDir + 'QuickGames' + PathDelim + 'win.exe', True, $200);
      WriteTextFile(TmpDir + 'QuickGames' + PathDelim + 'readme.txt', 'hello');
      WriteTextFile(TmpDir + 'QuickCapture' + PathDelim + 'shot.png', 'x');
      PrgSetup.GamesDir := TmpDir + 'QuickGames';
      PrgSetup.CaptureDefaultPath := TmpDir + 'QuickCapture';
      QS := TQuickStartForm.Create(Self);
      try
        Application.ProcessMessages;
        QTree := TTreeView(QS.FindComponent('Tree'));
        QList := TListView(QS.FindComponent('List'));
        QCombo := TComboBox(QS.FindComponent('TypeCombo'));
        Check('quickstarter type modes',
          (QCombo <> nil) and (QCombo.Items.Count = 4));
        Check('quickstarter tree',
          (QTree <> nil) and (QTree.Items.Count > 0) and (QTree.Selected <> nil));
        Check('quickstarter list columns',
          (QList <> nil) and (QList.Columns.Count = 3));
        Check('quickstarter games files',
          (QList <> nil) and (QList.Items.Count = 3));
        Item := FindListItem(QList, 'dos.exe');
        Check('quickstarter DOS type', (Item <> nil) and SameText(
          Item.SubItems[1],
          LangStr('QuickStarter', 'Columns.Type.DOS', 'DOS program file')));
        Item := FindListItem(QList, 'win.exe');
        Check('quickstarter Windows type', (Item <> nil) and SameText(
          Item.SubItems[1],
          LangStr('QuickStarter', 'Columns.Type.Windows', 'Windows program file')));
        Item := FindListItem(QList, 'readme.txt');
        Check('quickstarter text type', (Item <> nil) and SameText(
          Item.SubItems[1],
          LangStr('QuickStarter', 'Columns.Type.Text', 'Text file')));
        QMenu := TPopupMenu(QS.FindComponent('TreePopup'));
        Check('quickstarter tree popup', QMenu <> nil);
        QMenuItem := nil;
        if QMenu <> nil then
        begin
          QMenuItem := FindMenuByTag(QMenu.Items, 12);
          if (QMenuItem <> nil) and Assigned(QMenuItem.OnClick) then
            QMenuItem.OnClick(QMenuItem);
        end;
        Check('quickstarter view mode item', QMenuItem <> nil);
        Check('quickstarter type switched', QCombo.ItemIndex = 1);
        Application.ProcessMessages;
        Check('quickstarter capture root', (QTree.Items.Count > 0) and
          SameText(QTree.Items[0].Text,
            LangStr('QuickStarter', 'Type.CaptureDir', 'Capture folder')));
        Check('quickstarter capture file', (QList.Items.Count = 1) and
          SameText(QList.Items[0].Caption, 'shot.png'));
      finally
        QS.Free;
      end;
    finally
      PrgSetup.GamesDir := OldGames;
      PrgSetup.CaptureDefaultPath := OldCapture;
    end;

    { Mini-run filter }
    MF := TMiniRunForm.CreateFor(Self, Self);
    try
      Check('minirun lists profiles', MF.FListBox.Items.Count = FProfiles.Count);
      MF.FEdit.Text := 'zzzz-no-match';
      MF.ApplyFilter;
      Check('minirun filter no match', MF.FListBox.Items.Count = 0);
      MF.FEdit.Text := '';
      MF.ApplyFilter;
      Check('minirun filter cleared', MF.FListBox.Items.Count = FProfiles.Count);
    finally
      MF.Free;
    end;

    { Parameter splitting }
    St := TStringList.Create;
    try
      AddCommandLineParams(St, 'a "b c" d');
      Check('params split', (St.Count = 3) and (St[0] = 'a') and
        (St[1] = 'b c') and (St[2] = 'd'));
    finally
      St.Free;
    end;

    { Launching a Windows file (on Linux /bin/true) }
{$IFDEF UNIX}
    S := '/bin/true';
    Check('windows run check valid', WindowsRunCheck(S) and (S = '/bin/true'));
    Err := '';
    OK := StartWindowsFile('/bin/true', '--x "y z"', False, Err);
    Check('start windows file', OK and (Err = ''));
    if FWindowsProcs.Count > 0 then
    begin
      TProcess(FWindowsProcs[0]).Free;
      FWindowsProcs.Delete(0);
    end;
    { Additional program file: empty ExtraExe falls back to the main exe }
    P := TGameProfile.Create;
    try
      P.BaseDir := TmpDir;
      P.ProfileMode := 'Windows';
      P.GameExe := '/bin/true';
      Check('windows extra falls back', RunWindowsExtraFile(P, 0));
    finally
      P.Free;
    end;
    while FWindowsProcs.Count > 0 do
    begin
      TProcess(FWindowsProcs[0]).Free;
      FWindowsProcs.Delete(0);
    end;
{$ENDIF}
  except
    on E: Exception do
      Results.Add('EXCEPTION ' + E.ClassName + ': ' + E.Message);
  end;
  try
    Results.SaveToFile(LogFile);
  except
  end;
  Results.Free;
  Application.Terminate;
end;

procedure TMainForm.TestRunAsync(Data: PtrInt);
var
  j: Integer;
  Found: Boolean;
begin
  Found := False;
  for j := 0 to GamesListView.Items.Count - 1 do
    if SameText(GamesListView.Items[j].Caption, FTestRunName) then
    begin
      GamesListView.Selected := GamesListView.Items[j];
      GamesListView.Items[j].Focused := True;
      Found := True;
      Break;
    end;
  if not Found then
  begin
    SetStatus(Format(LangStr('LazDFend', 'TestRunProfileNotFound', 'test-run: profile not found: %s'), [FTestRunName]));
    Exit;
  end;
  if FTestRunSetup then
    RunSetupClick(Self)
  else
    RunClick(Self);
end;

procedure TMainForm.FormShow(Sender: TObject);
var
  i, j: Integer;
  Arg: string;
  WF: TWizardForm;
begin
  // Test/preview mode: LazDFend --test-form=editor|setup|wizard
  if FTestShown then Exit;
  FTestShown := True;
  for i := 1 to ParamCount do
  begin
    Arg := ParamStr(i);
    if Arg = '--test-form=editor' then AddClick(Self)
    else if Arg = '--test-form=setup' then SetupClick(Self)
    else if Arg = '--test-form=setup-dosbox' then
    begin
      FSetupInitialPage := 'DOSBox';
      SetupClick(Self);
    end
    else if Copy(Arg, 1, Length('--test-form=setup-page:')) = '--test-form=setup-page:' then
    begin
      FSetupInitialPage := Copy(Arg, Length('--test-form=setup-page:') + 1, MaxInt);
      SetupClick(Self);
    end
    else if Arg = '--test-form=wizard' then AddWizardClick(Self)
    else if Arg = '--test-form=wizard-game' then
    begin
      WF := TWizardForm.Create(Self);
      try
        WF.SetGameExe(ParamStr(2));
        WF.ShowModal;
      finally
        WF.Free;
      end;
    end
    else if Arg = '--test-form=scan' then ScanClick(Self)
    else if Arg = '--test-form=templates' then TemplatesClick(Self)
    else if Arg = '--test-form=icons' then IconsClick(Self)
    else if Arg = '--test-form=multiple' then EditMultipleClick(Self)
    else if Arg = '--test-form=shortcut' then ShortcutClick(Self)
    else if Arg = '--test-form=shortcut1' then
    begin
      if GamesListView.Items.Count > 0 then
        GamesListView.Selected := GamesListView.Items[0];
      ShortcutClick(Self);
    end
    else if Arg = '--test-form=shortcuts' then ShortcutsClick(Self)
    else if Arg = '--test-form=packages' then PackagesClick(Self)
    else if Arg = '--test-form=checkprofiles' then CheckProfilesClick(Self)
    else if Arg = '--test-form=statistics' then StatisticsClick(Self)
    else if Arg = '--test-form=renameall' then
    begin
      for j := 0 to GamesListView.Items.Count - 1 do
        if SameText(GamesListView.Items[j].Caption, '1942 Pacific Air War') then
        begin
          GamesListView.Selected := GamesListView.Items[j];
          Break;
        end;
      RenameMediaWithDialog(rfScreenshots);
    end
    else if Arg = '--test-form=mount' then
    begin
      if TProfileMountEditorForm.EditMount(Self, '.\VirtualHD\;Drive;C;false', 'DE', Arg) then
        SetStatus(Format(LangStr('LazDFend', 'Mount', 'Mount: %s'), [Arg]));
    end
    else if Arg = '--test-captures' then
    begin
      // async: TreeView realization after FormShow triggers RefreshList
      // and would clear the selection; select only once that settles
      Application.QueueAsyncCall(@TestCapturesAsync, 0);
    end
    else if Arg = '--test-profile-parity' then
      Application.QueueAsyncCall(@TestProfileParityAsync, 0)
    else if Copy(Arg, 1, Length('--test-form=run:')) = '--test-form=run:' then
    begin
      FTestRunName := Copy(Arg, Length('--test-form=run:') + 1, MaxInt);
      FTestRunSetup := False;
      Application.QueueAsyncCall(@TestRunAsync, 0);
    end
    else if Copy(Arg, 1, Length('--test-form=runsetup:')) = '--test-form=runsetup:' then
    begin
      FTestRunName := Copy(Arg, Length('--test-form=runsetup:') + 1, MaxInt);
      FTestRunSetup := True;
      Application.QueueAsyncCall(@TestRunAsync, 0);
    end
    else if Arg = '--test-form=playvideo' then
      Application.QueueAsyncCall(@TestPlayVideoAsync, 0)
    else if Arg = '--test-form=datareader' then
      Application.QueueAsyncCall(@TestDataReaderAsync, 0)
    else if Arg = '--test-form=createconf' then
      Application.QueueAsyncCall(@TestCreateConfAsync, 0)
    else if Arg = '--test-form=exportlist' then
      Application.QueueAsyncCall(@TestExportListAsync, 0);
  end;
end;

function ProfileFieldValue(P: TGameProfile; const AKey: string): string; forward;

procedure TMainForm.FillTree;
var
  SelRoot, SelSub, Filter, Rest, One: string;
  i, J: Integer;
  N, RootNode, Child: TTreeNode;
  P: TGameProfile;
  Lines, Seen: TStringList;

  procedure AddFieldRoot(const ARootCaption, AKey: string);
  var
    Vals: TStringList;
    K, M: Integer;
    PP: TGameProfile;
    R, Token: string;
  begin
    Vals := TStringList.Create;
    try
      Vals.Sorted := True;
      Vals.Duplicates := dupIgnore;
      for K := 0 to FProfiles.Count - 1 do
      begin
        PP := TGameProfile(FProfiles[K]);
        // original profiles: multiple values separated by ';' (e.g. Action;Adventure)
        R := ProfileFieldValue(PP, AKey);
        while R <> '' do
        begin
          M := Pos(';', R);
          if M = 0 then
          begin
            Token := Trim(R);
            R := '';
          end
          else
          begin
            Token := Trim(Copy(R, 1, M - 1));
            R := Copy(R, M + 1, MaxInt);
          end;
          if Token <> '' then Vals.Add(Token);
        end;
      end;
      if Vals.Count > 0 then
      begin
        RootNode := TreeView.Items.Add(nil, ARootCaption);
        RootNode.ImageIndex := 12;
        RootNode.SelectedIndex := 12;
        for K := 0 to Vals.Count - 1 do
        begin
          Child := TreeView.Items.AddChild(RootNode, Vals[K]);
          Child.ImageIndex := 10;
          Child.SelectedIndex := 10;
        end;
      end;
    finally
      Vals.Free;
    end;
  end;

begin
  SelRoot := '';
  SelSub := '';
  if TreeView.Selected <> nil then
  begin
    if TreeView.Selected.Level = 1 then
    begin
      SelRoot := TreeView.Selected.Parent.Text;
      SelSub := TreeView.Selected.Text;
    end
    else
      SelRoot := TreeView.Selected.Text;
  end;
  if PrgSetup <> nil then
    Filter := PrgSetup.DefaultTreeFilter
  else
    Filter := '';
  while Length(Filter) < 8 do Filter := Filter + '1';

  TreeView.Items.BeginUpdate;
  try
    TreeView.Items.Clear;
    N := TreeView.Items.Add(nil, 'All games');
    N.ImageIndex := 8;
    N.SelectedIndex := 8;
    N := TreeView.Items.Add(nil, 'Favorites');
    N.ImageIndex := 9;
    N.SelectedIndex := 9;
    { DefaultTreeFilter bits (oracle GameDBTools InitTreeViewForGamesList):
      1 Genre, 2 Developer, 3 Publisher, 4 Year, 5 Language, 6 License,
      7 Emulation type, 8 Recently played (no field in our implementation - skipped) }
    if Filter[1] <> '0' then AddFieldRoot('Genres', 'Genre');
    if Filter[2] <> '0' then AddFieldRoot('Developers', 'Developer');
    if Filter[3] <> '0' then AddFieldRoot('Publishers', 'Publisher');
    if Filter[4] <> '0' then AddFieldRoot('Years', 'Year');
    if Filter[5] <> '0' then AddFieldRoot('Languages', 'Language');
    if Filter[6] <> '0' then AddFieldRoot('Licenses', 'License');
    if Filter[7] <> '0' then
    begin
      RootNode := TreeView.Items.Add(nil, 'Emulation type');
      RootNode.ImageIndex := 12;
      RootNode.SelectedIndex := 12;
      Child := TreeView.Items.AddChild(RootNode, 'DOSBox');
      Child.ImageIndex := 16;
      Child.SelectedIndex := 16;
      Child := TreeView.Items.AddChild(RootNode, 'ScummVM');
      Child.ImageIndex := 37;
      Child.SelectedIndex := 37;
      Child := TreeView.Items.AddChild(RootNode, 'Windows');
      Child.ImageIndex := 40;
      Child.SelectedIndex := 40;
    end;
    { User groups: each line is the name of a profile [ExtraInfo] field;
      the children are the distinct values of that field (oracle GetKeyValueList) }
    if PrgSetup <> nil then
    begin
      Lines := TStringList.Create;
      Seen := TStringList.Create;
      try
        Lines.Text := DecodeMultiline(PrgSetup.UserGroups);
        for i := 0 to Lines.Count - 1 do
        begin
          Rest := Trim(Lines[i]);
          if (Rest <> '') and (Seen.IndexOf(Rest) < 0) then
          begin
            Seen.Add(Rest);
            AddFieldRoot(Rest, Rest);
          end;
        end;
      finally
        Lines.Free;
        Seen.Free;
      end;
    end;
  finally
    TreeView.Items.EndUpdate;
  end;

  if (SelRoot = '') and (PrgSetup <> nil) and PrgSetup.RestoreFilter then
  begin
    SelRoot := PrgSetup.FilterMain;
    SelSub := PrgSetup.FilterSub;
  end;
  N := nil;
  if SelRoot <> '' then
    for i := 0 to TreeView.Items.Count - 1 do
    begin
      if not SameText(TreeView.Items[i].Text, SelRoot) then Continue;
      N := TreeView.Items[i];
      if SelSub <> '' then
      begin
        Child := N.GetFirstChild;
        while Child <> nil do
        begin
          if SameText(Child.Text, SelSub) then
          begin
            N := Child;
            Break;
          end;
          Child := Child.GetNextSibling;
        end;
      end;
      Break;
    end;
  if N = nil then N := TreeView.Items[0];
  TreeView.Selected := N;
  { Oracle starts with groups collapsed; expand only the path
    to the selected node (FullExpand would open all groups) }
  N := N.Parent;
  while N <> nil do
  begin
    N.Expand(False);
    N := N.Parent;
  end;
end;

{ Value of a profile [ExtraInfo] field by name (for tree filters and
  user groups); unknown names pass through by reading from .prof }
function ProfileFieldValue(P: TGameProfile; const AKey: string): string;
begin
  Result := '';
  if P = nil then Exit;
  if SameText(AKey, 'Name') then Result := P.Name
  else if SameText(AKey, 'Genre') then Result := P.Genre
  else if SameText(AKey, 'Developer') then Result := P.Developer
  else if SameText(AKey, 'Publisher') then Result := P.Publisher
  else if SameText(AKey, 'Year') then
  begin
    if P.Year > 0 then Result := IntToStr(P.Year);
  end
  else if SameText(AKey, 'Language') then Result := P.Language
  else Result := P.IniReadString('ExtraInfo', AKey, '');
end;

{ Field values can consist of multiple members separated by ';' }
function ProfileHasValueToken(P: TGameProfile; const AKey,
  AToken: string): Boolean;
var
  Rest: string;
  J: Integer;
  One: string;
begin
  Result := False;
  Rest := ProfileFieldValue(P, AKey);
  while Rest <> '' do
  begin
    J := Pos(';', Rest);
    if J = 0 then
    begin
      One := Trim(Rest);
      Rest := '';
    end
    else
    begin
      One := Trim(Copy(Rest, 1, J - 1));
      Rest := Copy(Rest, J + 1, MaxInt);
    end;
    if CompareText(One, AToken) = 0 then
    begin
      Result := True;
      Exit;
    end;
  end;
end;

{ Value for an extra list column (oracle AddGameToList subitems) }
function ProfileColumnValue(P: TGameProfile; const ACaption: string): string;
var
  S: string;
  Cnt: Integer;
begin
  Result := '';
  if P = nil then Exit;
  if SameText(ACaption, 'Setup') then
  begin
    if Trim(P.SetupExe) <> '' then Result := 'Yes' else Result := 'No';
  end
  else if SameText(ACaption, 'Genre') then Result := P.Genre
  else if SameText(ACaption, 'Developer') then Result := P.Developer
  else if SameText(ACaption, 'Publisher') then Result := P.Publisher
  else if SameText(ACaption, 'Year') then
  begin
    if P.Year > 0 then Result := IntToStr(P.Year);
  end
  else if SameText(ACaption, 'Language') then Result := P.Language
  else if SameText(ACaption, 'Notes') then
  begin
    S := StringReplace(P.Notes, #13, ' ', [rfReplaceAll]);
    S := StringReplace(S, #10, ' ', [rfReplaceAll]);
    if Length(S) > 100 then S := Copy(S, 1, 100) + '...';
    Result := S;
  end
  else if SameText(ACaption, 'Number of starts') then
  begin
    Cnt := HistoryGameStartCount(P.Name);
    if Cnt > 0 then Result := IntToStr(Cnt);
  end
end;

function ProfileEmulationType(P: TGameProfile): string;
begin
  if ProfileIsScummVM(P) then
    Result := 'ScummVM'
  else if SameText(Trim(P.IniReadString('Extra', 'ProfileMode', '')), 'Windows') then
    Result := 'Windows'
  else
    Result := 'DOSBox';
end;

{ (TreeFilterGenre replaced by Root/Sub logic in RefreshList, B3) }

procedure TMainForm.RefreshList;
var
  i, ci, ImgIdx: Integer;
  P: TGameProfile;
  Item: TListItem;
  RootText, SubText, Search: string;
  FiltOK: Boolean;
begin
  GamesListView.Items.BeginUpdate;
  try
    GamesListView.Items.Clear;
    RootText := '';
    SubText := '';
    if TreeView.Selected <> nil then
    begin
      if TreeView.Selected.Level = 1 then
      begin
        RootText := TreeView.Selected.Parent.Text;
        SubText := TreeView.Selected.Text;
      end
      else
        RootText := TreeView.Selected.Text;
    end;
    Search := Trim(LowerCase(SearchEdit.Text));
    for i := 0 to FProfiles.Count - 1 do
    begin
      P := TGameProfile(FProfiles[i]);
      if SameText(RootText, 'Favorites') then
      begin
        if not P.Favorite then Continue;
      end
      else if SubText <> '' then
      begin
        FiltOK := False;
        if SameText(RootText, 'Genres') then
          FiltOK := ProfileHasValueToken(P, 'Genre', SubText)
        else if SameText(RootText, 'Developers') then
          FiltOK := ProfileHasValueToken(P, 'Developer', SubText)
        else if SameText(RootText, 'Publishers') then
          FiltOK := ProfileHasValueToken(P, 'Publisher', SubText)
        else if SameText(RootText, 'Years') then
          FiltOK := ProfileHasValueToken(P, 'Year', SubText)
        else if SameText(RootText, 'Languages') then
          FiltOK := ProfileHasValueToken(P, 'Language', SubText)
        else if SameText(RootText, 'Licenses') then
          FiltOK := ProfileHasValueToken(P, 'License', SubText)
        else if SameText(RootText, 'Emulation type') then
          FiltOK := SameText(ProfileEmulationType(P), SubText)
        else
          { user group: root caption is the name of the [ExtraInfo] field }
          FiltOK := ProfileHasValueToken(P, RootText, SubText);
        if not FiltOK then Continue;
      end;
      if Search <> '' then
      begin
        if Pos(Search, LowerCase(P.Name)) = 0 then Continue;
      end;
      Item := GamesListView.Items.Add;
      Item.Caption := P.Name;
      ImgIdx := IconIndexForProfile(P);
      if ImgIdx >= 0 then Item.ImageIndex := ImgIdx;
      for ci := 1 to GamesListView.Columns.Count - 1 do
        Item.SubItems.Add(ProfileColumnValue(P,
          GamesListView.Columns[ci].Caption));
      Item.Data := P;
    end;
  finally
    GamesListView.Items.EndUpdate;
  end;
  StatusBar.Panels[0].Text := Format(LangStr('LazDFend', 'StatusGameCount', '%d game(s)'), [GamesListView.Items.Count]);
  UpdateCaptureLists;
end;

function TMainForm.SelectedProfile: TGameProfile;
begin
  Result := nil;
  if GamesListView.Selected <> nil then
    Result := TGameProfile(GamesListView.Selected.Data);
end;

procedure TMainForm.SetStatus(const S: string);
begin
  StatusBar.Panels[1].Text := S;
end;

procedure TMainForm.QuitClick(Sender: TObject);
begin
  Close;
end;

{ S1: Help contents - oracle opens HTML Help (.chm from Help/English
  or Help/German); we open Index.html from the same source in the
  default browser. For other languages, fall back to English
  (oracle only ships English and German help). }
procedure TMainForm.OpenHelpPage(const APageFile: string);
var
  LangBase, HelpFolder, IndexFile: string;
begin
  LangBase := ChangeFileExt(ExtractFileName(LangCurrentFile), '');
  if LangBase = 'German' then
    HelpFolder := 'German'
  else
    HelpFolder := 'English';
  IndexFile := FindProgramDir + 'Help' + PathDelim + HelpFolder +
    PathDelim + APageFile;
  if FileExists(IndexFile) then
  begin
    if OpenURL('file://' +
        StringReplace(IndexFile, ' ', '%20', [rfReplaceAll])) then
      Exit;
  end;
  ShowMessage(Format(LangStr('LazDFend', 'HelpFilesCouldNotBeOpenedThe2', 'Help files could not be opened.[13][10][13][10]The help pages are in the Help folder next to the program (Help%s%s%s%s).[13][10]Open that file in any web browser to read the manual.'), [PathDelim, HelpFolder, PathDelim, APageFile]));
end;

procedure TMainForm.MenuHelpContentsClick(Sender: TObject);
begin
  OpenHelpPage('Index.html');
end;

procedure TMainForm.StubClick(Sender: TObject);
begin
  // UI phase: functionality comes later, in our own way
  SetStatus(Format(LangStr('LazDFend', 'NotYetImplementedUIPhase', 'Not yet implemented (UI phase): %s'), [TMenuItem(Sender).Caption]));
  ShowMessage(LangStr('LazDFend', 'ThisPartIsNotImplementedYetThe', 'This part is not implemented yet.[13][10]The current phase is the user interface. Functionality will be added later.'));
end;

procedure TMainForm.SetupClick(Sender: TObject);
var
  F: TSetupForm;
  EditorMode: Integer;
begin
  EditorMode := 0;
  F := TSetupForm.Create(Self);
  try
    F.ProfilesDir := FProfilesDir;
    if FSetupInitialPage <> '' then
      F.InitialPage := FSetupInitialPage
    else if FSetupInitialCategory >= 0 then
      F.InitialCategory := FSetupInitialCategory;
    if F.ShowModal = mrOk then
    begin
      EditorMode := F.LanguageEditorMode;
      LoadMenuLanguage;
      // Service actions directly modified .prof files on disk;
      // reload the list so the UI sees the new values
      if F.ServiceChangedProfiles then
      begin
        FreeProfiles(FProfiles);
        FProfiles := TList.Create;
        LoadProfilesFromFolder(FProfilesDir, FProfiles);
      end;
      // SetupForm has already saved into PrgSetup (btnOkClick); apply here
      ApplySettingsVisibility;
      ApplyToolbarIcons;
      ApplyStartWithWindows;
      FillTree;
      RefreshList;
      SetStatus(Format(LangStr('LazDFend', 'SettingsSaved', 'Settings saved: %s'), [PrgSetup.FileName]));
    end;
  finally
    F.Free;
  end;
  if EditorMode > 0 then
    OpenLanguageEditorAfterSetup(EditorMode);
end;

procedure TMainForm.ScanClick(Sender: TObject);
var
  Added: Integer;
  BaseDir: string;
begin
  BaseDir := ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
  Added := TScanGamesFolderForm.ShowScan(Self, FProfiles, FProfilesDir, BaseDir);
  if Added > 0 then
  begin
    FillTree;
    RefreshList;
    SetStatus(Format(LangStr('LazDFend', 'StatusGamesAddedFromScan', '%d game(s) added from folder scan'), [Added]));
  end;
end;

procedure TMainForm.IconsClick(Sender: TObject);
var
  S: string;
begin
  S := '';
  if ShowIconManager(Self, S, '') then
    SetStatus(Format(LangStr('LazDFend', 'IconManagerSelected', 'Icon manager: selected %s'), [S]));
end;

procedure TMainForm.EditMultipleClick(Sender: TObject);
var
  F: TMultipleProfilesEditorForm;
  i: Integer;
  P: TGameProfile;
begin
  if (FProfiles = nil) or (FProfiles.Count = 0) then
  begin
    ShowMessage(LangStr('LazDFend', 'NoProfilesLoaded', 'No profiles loaded.'));
    Exit;
  end;
  P := SelectedProfile;
  F := TMultipleProfilesEditorForm.Create(Self);
  try
    if F.Execute(FProfiles) then
    begin
      for i := 0 to F.ChangedProfiles.Count - 1 do
        SaveProfileQuiet(TGameProfile(F.ChangedProfiles[i]));
      FillTree;
      RefreshList;
      if P <> nil then
        for i := 0 to GamesListView.Items.Count - 1 do
          if GamesListView.Items[i].Data = Pointer(P) then
          begin
            GamesListView.Selected := GamesListView.Items[i];
            Break;
          end;
      SetStatus(Format(LangStr('LazDFend', 'ProfileSUpdated', '%s profile(s) updated.'), [IntToStr(F.ChangedProfiles.Count)]));
    end;
  finally
    F.Free;
  end;
end;

procedure TMainForm.ShortcutClick(Sender: TObject);
var
  P: TGameProfile;
begin
  P := SelectedProfile;
  if P = nil then
  begin
    SetStatus(LangStr('LazDFend', 'NoGameSelected', 'No game selected'));
    ShowMessage(LangStr('LazDFend', 'SelectAProfileInTheGamesList', 'Select a profile in the games list first.'));
    Exit;
  end;
  if ShowCreateShortcutDialog(Self, P) then
    SetStatus(Format(LangStr('LazDFend', 'ShortcutCreatedFor', 'Shortcut created for: %s'), [P.Name]));
end;

procedure TMainForm.ShortcutsClick(Sender: TObject);
begin
  if ShowCreateShortcutsDialog(Self, FProfiles) then
    SetStatus(LangStr('LazDFend', 'ShortcutsCreated', 'Shortcuts created.'));
end;


procedure TMainForm.InstallPackageClick(Sender: TObject);
var
  Dlg: TOpenDialog;
  P: TGameProfile;
  Err: string;
  i: Integer;
  BaseDir: string;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'InstallPackage', 'Install package');
    Dlg.Filter := LangStr('LazDFend', 'FilterZIPPackagesAll', 'ZIP packages (*.zip)|*.zip|All files (*.*)|*.*');
    if not Dlg.Execute then Exit;
    BaseDir := ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
    P := InstallGamePackage(Dlg.FileName, FProfilesDir, BaseDir, Err);
    if P = nil then
    begin
      ShowMessage(Format(LangStr('LazDFend', 'InstallFailed', 'Install failed: %s'), [Err]));
      Exit;
    end;
    FProfiles.Add(P);
    FillTree;
    RefreshList;
    for i := 0 to GamesListView.Items.Count - 1 do
      if GamesListView.Items[i].Data = Pointer(P) then
      begin
        GamesListView.Selected := GamesListView.Items[i];
        Break;
      end;
    SetStatus(Format(LangStr('LazDFend', 'InstalledPackage', 'Installed package: %s'), [P.Name]));
  finally
    Dlg.Free;
  end;
end;

procedure TMainForm.CreatePackageClick(Sender: TObject);
var
  Dlg: TSaveDialog;
  P: TGameProfile;
  Err, BaseDir, PkgDir: string;
begin
  P := SelectedProfile;
  if P = nil then
  begin
    SetStatus(LangStr('LazDFend', 'NoGameSelected', 'No game selected'));
    ShowMessage(LangStr('LazDFend', 'SelectAProfileInTheGamesList', 'Select a profile in the games list first.'));
    Exit;
  end;
  BaseDir := ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
  PkgDir := IncludeTrailingPathDelimiter(BaseDir) + 'Packages' + PathDelim;
  ForceDirectories(PkgDir);
  Dlg := TSaveDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'CreatePackage', 'Create package');
    Dlg.Filter := LangStr('LazDFend', 'FilterZIPPackages', 'ZIP packages (*.zip)|*.zip');
    Dlg.DefaultExt := 'zip';
    Dlg.InitialDir := PkgDir;
    Dlg.FileName := MakeFileSysOKName(P.Name) + '.zip';
    if not Dlg.Execute then Exit;
    if CreateGamePackage(P, Dlg.FileName, Err) then
      SetStatus(Format(LangStr('LazDFend', 'PackageCreated', 'Package created: %s'), [Dlg.FileName]))
    else
      ShowMessage(Format(LangStr('LazDFend', 'CreatingPackageFailed', 'Creating package failed: %s'), [Err]));
  finally
    Dlg.Free;
  end;
end;

procedure TMainForm.PackagesClick(Sender: TObject);
var
  Installed: TList;
  BaseDir: string;
  i: Integer;
begin
  Installed := TList.Create;
  try
    BaseDir := ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
    if ShowPackageManager(Self, FProfilesDir, BaseDir, SelectedProfile, Installed) then
    begin
      for i := 0 to Installed.Count - 1 do
        FProfiles.Add(Installed[i]);
      if Installed.Count > 0 then
      begin
        FillTree;
        RefreshList;
        SetStatus(Format(LangStr('LazDFend', 'PackageSInstalled', '%s package(s) installed.'), [IntToStr(Installed.Count)]));
      end;
    end;
  finally
    Installed.Free;
  end;
end;

procedure TMainForm.TemplatesClick(Sender: TObject);
var
  F: TTemplateManagerForm;
  EF: TProfileEditorForm;
  Src, NP: TGameProfile;
  Sel: TGameProfile;
begin
  F := TTemplateManagerForm.Create(Self);
  try
    F.ProfilesDir := FProfilesDir;
    Sel := SelectedProfile;
    F.SourceProfile := Sel;
    if Sel <> nil then
      F.SourceFile := Sel.ProfileFile;
    if not F.Execute then Exit;
    if F.SelectedTemplateFile = '' then Exit;

    { Profile from template: clone with the template name, save as new
      then open in the editor (like the AddClick flow) }
    Src := TGameProfile.Create;
    try
      if not Src.LoadFromFile(F.SelectedTemplateFile) then
      begin
        ShowMessage(Format(LangStr('LazDFend', 'CouldNotLoadTemplate', 'Could not load template: %s'), [F.SelectedTemplateFile]));
        Exit;
      end;
      NP := Src.Clone;
    finally
      Src.Free;
    end;
    NP.BaseDir := ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
    NP.ProfileFile := '';
    if NP.Name = '' then NP.Name := 'New game';
    EF := TProfileEditorForm.Create(Self);
    try
      EF.Profile := NP;
      EF.Caption := Format(LangStr('LazDFend', 'AddProfileFromTemplate', 'Add profile from template: %s'), [NP.Name]);
      if EF.ShowModal = mrOk then
      begin
        if NP.Name = '' then NP.Name := 'New game';
        if SaveProfileAsNew(NP) then
        begin
          FProfiles.Add(NP);
          FillTree;
          RefreshList;
          SetStatus(Format(LangStr('LazDFend', 'ProfileSaved', 'Profile saved: %s'), [NP.ProfileFile]));
        end
        else
        begin
          ShowMessage(Format(LangStr('LazDFend', 'CouldNotSaveProfileFileIn', 'Could not save profile file in %s'), [FProfilesDir]));
          NP.Free;
        end;
      end
      else
        NP.Free;
    finally
      EF.Free;
    end;
  finally
    F.Free;
  end;
end;

procedure TMainForm.MenuHelpUpdatesClick(Sender: TObject);
var
  FoundVer, Err: string;
  R: TUpdateResult;
begin
  R := CheckForProgramUpdate(FoundVer, Err);
  case R of
    urUpdateAvailable:
      ShowMessage(Format(LangStr('LazDFend', 'ANewVersionIsAvailableCurrentVersion', 'A new version is available: %s[13][10]Current version: %s[13][10](Automatic installation is not available in this build.)'), [FoundVer, LazDFendVersion]));
    urNoUpdatesAvailable:
      ShowMessage(LangStr('UpdateCheck', 'Status.NoUpdates', 'No updates available.'));
  else
    ShowMessage(Err);
  end;
end;

procedure TMainForm.AboutClick(Sender: TObject);
begin
  ShowMessage(Format(LangStr('LazDFend', 'LazDFendLazarusEditionInDevelopment', 'Laz-D-Fend - Lazarus edition (in development)[13][10]Reimplementation compatible with D-Fend Reloaded (GPLv3).[13][10]Bundled emulator: DOSBox Staging %s[13][10]Current phase: interface / forms look.'), [BundledDOSBoxVersion]));
end;

procedure TMainForm.AddClick(Sender: TObject);
begin
  AddProfile('', '', -1);
end;

procedure TMainForm.ProfileAddMenuWork(Sender: TObject);
var
  ATag: Integer;
begin
  ATag := TComponent(Sender).Tag;
  case ATag of
    4001: AddProfile('', '', -1);
    4002: AddWizardClick(Sender);
    4014: AddProfile('', 'ScummVM', -1);
    4018: AddProfile('', 'Windows', -1);
    4100..4199: AddProfileForWindowsEmulator(ATag - 4100);
    1010: InstallPackageClick(Sender);
    1011: PackagesClick(Sender);
    6028: MenuHelpGetGamesClick(Sender);
  end;
end;

procedure TMainForm.SelectProfileInList(P: TGameProfile);
var
  i: Integer;
begin
  if P = nil then Exit;
  for i := 0 to GamesListView.Items.Count - 1 do
    if GamesListView.Items[i].Data = Pointer(P) then
    begin
      GamesListView.Selected := GamesListView.Items[i];
      GamesListView.Items[i].Focused := True;
      Break;
    end;
end;

function TMainForm.FindProfileByName(const AName: string): TGameProfile;
var
  i: Integer;
begin
  Result := nil;
  if FProfiles = nil then Exit;
  for i := 0 to FProfiles.Count - 1 do
    if SameText(Trim(TGameProfile(FProfiles[i]).Name), Trim(AName)) then
    begin
      Result := TGameProfile(FProfiles[i]);
      Exit;
    end;
end;

function TMainForm.SaveNewProfile(P: TGameProfile): Boolean;
begin
  Result := False;
  if P = nil then Exit;
  if P.Name = '' then P.Name := 'New game';
  if not SaveProfileAsNew(P) then
  begin
    ShowMessage(Format(LangStr('LazDFend', 'CouldNotSaveProfileFileIn', 'Could not save profile file in %s'), [FProfilesDir]));
    Exit;
  end;
  FProfiles.Add(P);
  FillTree;
  RefreshList;
  SelectProfileInList(P);
  SetStatus(Format(LangStr('LazDFend', 'ProfileSaved', 'Profile saved: %s'), [P.ProfileFile]));
  Result := True;
end;

{ Oracle AddProfile: new profile (or template copy) in the editor.
  TemplateNr >= 0 is not supported here - our templates go through
  TemplatesClick (template manager). }
procedure TMainForm.AddProfile(const ExeFile, Mode: string; TemplateNr: Integer);
var
  P: TGameProfile;
  F: TProfileEditorForm;
begin
  if TemplateNr >= 0 then
  begin
    TemplatesClick(Self);
    Exit;
  end;
  P := TGameProfile.Create;
  try
    P.BaseDir := ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
    if Mode <> '' then P.ProfileMode := Mode;
    F := TProfileEditorForm.Create(Self);
    try
      F.Profile := P;
      F.PresetScummVM := SameText(Mode, 'ScummVM');
      F.PresetWindows := SameText(Mode, 'Windows');
      F.NewExeFile := ExeFile;
      if Mode = '' then
        F.Caption := LangStr('LazDFend', 'AddProfile2', 'Add profile')
      else
        F.Caption := Format(LangStr('LazDFend', 'AddProfile', 'Add %s profile'), [Mode]);
      if F.ShowModal = mrOk then
        if SaveNewProfile(P) then
          P := nil;
    finally
      F.Free;
    end;
  finally
    P.Free;
  end;
end;

procedure TMainForm.AddProfileForWindowsEmulator(Nr: Integer);
var
  S: string;
  P: TGameProfile;
  F: TProfileEditorForm;
  ExeRel, ParamsTemplate: string;
begin
  if (PrgSetup = nil) or (Nr < 0) or
     (Nr >= PrgSetup.WindowsBasedEmulatorsNames.Count) then Exit;
  S := '';
  if not SelectProgramFile(S, '', '', True, Nr) then Exit;
  if (Nr >= PrgSetup.WindowsBasedEmulatorsPrograms.Count) or
     (Nr >= PrgSetup.WindowsBasedEmulatorsParameters.Count) then Exit;

  P := TGameProfile.Create;
  try
    P.BaseDir := ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
    P.ProfileMode := 'Windows';
    ExeRel := MakeRelPath(PrgSetup.WindowsBasedEmulatorsPrograms[Nr],
      PrgSetup.BaseDir);
    ParamsTemplate := PrgSetup.WindowsBasedEmulatorsParameters[Nr];
    try
      if Pos('%', ParamsTemplate) > 0 then
        P.GameParameters := Format(ParamsTemplate, [S])
      else
        P.GameParameters := ParamsTemplate;
    except
      P.GameParameters := ParamsTemplate;
    end;
    F := TProfileEditorForm.Create(Self);
    try
      F.Profile := P;
      F.PresetWindows := True;
      F.NewProfileName := ChangeFileExt(ExtractFileName(S), '');
      F.NewExeFile := ExeRel;
      F.Caption := Format(
        LangStr('Menu', 'Profile.AddOtherPlatform.BasedGameDialog', '%s-based game'),
        [PrgSetup.WindowsBasedEmulatorsNames[Nr]]);
      if F.ShowModal = mrOk then
        if SaveNewProfile(P) then
          P := nil;
    finally
      F.Free;
    end;
  finally
    P.Free;
  end;
end;

{ Oracle GameDBToolsUnit.SelectProgramFile: selects a program/data file with
  filters by emulator or by user interpreters; returns a
  relative path with respect to BaseDir. }
function TMainForm.SelectProgramFile(var FileName: string;
  const HintFirstFile, HintSecondFile: string;
  WindowsMode: Boolean; OtherEmulator: Integer): Boolean;
var
  Dlg: TOpenDialog;
  S, S1, S2, S3, T, U, E: string;
  St, St2: TStringList;
  i, j, n: Integer;
begin
  Result := False;
  Dlg := TOpenDialog.Create(Self);
  try
    if WindowsMode and (OtherEmulator >= 0) then
    begin
      Dlg.Title := LangStr('Menu', 'Profile.AddOtherPlatform.SelectTitle',
        'Select data file to run');
      Dlg.DefaultExt := '';
      if (PrgSetup.WindowsBasedEmulatorsNames.Count <= OtherEmulator) or
         (PrgSetup.WindowsBasedEmulatorsPrograms.Count <= OtherEmulator) or
         (PrgSetup.WindowsBasedEmulatorsParameters.Count <= OtherEmulator) or
         (PrgSetup.WindowsBasedEmulatorsExtensions.Count <= OtherEmulator) then Exit;
      S := Trim(PrgSetup.WindowsBasedEmulatorsExtensions[OtherEmulator]);
      T := '';
      U := '';
      while S <> '' do
      begin
        i := Pos(';', S);
        if T <> '' then T := T + ', ';
        if U <> '' then U := U + ';';
        if i = 0 then
        begin
          if Dlg.DefaultExt = '' then Dlg.DefaultExt := Trim(S);
          T := T + '*.' + Trim(S);
          U := U + '*.' + Trim(S);
          S := '';
        end
        else
        begin
          if Dlg.DefaultExt = '' then Dlg.DefaultExt := Trim(Copy(S, 1, i - 1));
          T := T + '*.' + Trim(Copy(S, 1, i - 1));
          U := U + '*.' + Trim(Copy(S, 1, i - 1));
          S := Trim(Copy(S, i + 1, MaxInt));
        end;
      end;
      Dlg.Filter := Format(
        LangStr('Menu', 'Profile.AddOtherPlatform.SelectFilter',
          '%s data files (%s)|%s|All files (*.*)|*.*'),
        [PrgSetup.WindowsBasedEmulatorsNames[OtherEmulator], T, U]);
    end
    else
    begin
      Dlg.DefaultExt := 'exe';
      Dlg.Title := LangStr('ProfileEditorForm', 'EXEDialog.Title',
        'Select program file');
      if (Trim(PrgSetup.QBasicPath) <> '') and
         FileExists(Trim(PrgSetup.QBasicPath)) and (not WindowsMode) then
        S := LangStr('ProfileEditorForm', 'EXEDialog.FilterWithBasic',
          'All executables (*.exe, *.com, *.bat, *.bas%s)|*.exe;*.com;*.bat;*.bas%s|Basic files (*.bas)|*.bas|Program and batch files (*.exe, *.com, *.bat)|*.exe;*.com;*.bat%s|All files (*.*)|*.*')
      else
        S := LangStr('ProfileEditorForm', 'EXEDialog.Filter',
          'All executables (*.exe, *.com, *.bat%s)|*.exe;*.com;*.bat%s%s|All files (*.*)|*.*');
      S1 := '';
      S2 := '';
      S3 := '';
      if not WindowsMode then
      begin
        St := TStringList.Create;
        try
          n := PrgSetup.DOSBoxBasedUserInterpretersPrograms.Count;
          if PrgSetup.DOSBoxBasedUserInterpretersExtensions.Count < n then
            n := PrgSetup.DOSBoxBasedUserInterpretersExtensions.Count;
          for i := 0 to n - 1 do
          begin
            St2 := ValueToList(PrgSetup.DOSBoxBasedUserInterpretersExtensions[i]);
            try
              T := '';
              U := '';
              for j := 0 to St2.Count - 1 do
              begin
                E := LowerCase(Trim(St2[j]));
                if (E <> '') and (St.IndexOf(UpperCase(E)) < 0) then
                begin
                  St.Add(UpperCase(E));
                  S1 := S1 + ', *.' + E;
                  S2 := S2 + ';*.' + E;
                end;
                if T = '' then T := '*.' + E else T := T + ', *.' + E;
                if U = '' then U := '*.' + E else U := U + ';*.' + E;
              end;
              S3 := S3 + '|' + ChangeFileExt(ExtractFileName(
                PrgSetup.DOSBoxBasedUserInterpretersPrograms[i]), '') +
                ' (' + T + ')|' + U;
            finally
              St2.Free;
            end;
          end;
        finally
          St.Free;
        end;
      end;
      Dlg.Filter := Format(S, [S1, S2, S3]);
    end;

    S := '';
    if FileName <> '' then
      S := ExtractFilePath(MakeAbsPath(FileName, PrgSetup.BaseDir));
    if (S = '') and (Trim(HintFirstFile) <> '') then
      S := ExtractFilePath(MakeAbsPath(HintFirstFile, PrgSetup.BaseDir));
    if (S = '') and (Trim(HintSecondFile) <> '') then
      S := ExtractFilePath(MakeAbsPath(HintSecondFile, PrgSetup.BaseDir));
    if (S = '') and WindowsMode then
    begin
{$IFDEF WINDOWS}
      S := SysUtils.GetEnvironmentVariable('ProgramFiles');
{$ENDIF}
    end;
    if S = '' then S := PrgSetup.GamesDir;
    if S = '' then S := PrgSetup.BaseDir;
    Dlg.InitialDir := S;

    if not Dlg.Execute then Exit;
    S := MakeRelPath(Dlg.FileName, PrgSetup.BaseDir);
    if S = '' then Exit;
    FileName := S;
    Result := True;
  finally
    Dlg.Free;
  end;
end;

function TMainForm.StoredPath(const AAbsPath: string): string;
var
  Base, S: string;
begin
  Result := AAbsPath;
  if AAbsPath = '' then Exit;
  Base := ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
  if Base = '' then Exit;
  S := AAbsPath;
  S := StringReplace(S, '/', PathDelim, [rfReplaceAll]);
  Base := StringReplace(Base, '/', PathDelim, [rfReplaceAll]);
  if Copy(S, 1, Length(Base)) = Base then
    Result := '.' + PathDelim + Copy(S, Length(Base) + 1, MaxInt);
end;

procedure TMainForm.AddWizardClick(Sender: TObject);
begin
  AddWizardForFile('');
end;

procedure TMainForm.AddWizardForFile(const AFile: string);
var
  F: TWizardForm;
  EF: TProfileEditorForm;
  P: TGameProfile;
  SetupAbs, FolderStored: string;
  i: Integer;
begin
  F := TWizardForm.Create(Self);
  try
    F.ProfilesBaseDir :=
      ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
    if AFile <> '' then
      F.SetGameExe(AFile);
    if F.ShowModal = mrOk then
    begin
      P := TGameProfile.Create;
      P.BaseDir := F.ProfilesBaseDir;
      if F.StoredCaptureDir <> '' then
        P.CaptureDir := F.StoredCaptureDir;
      P.GameExe := StoredPath(F.GameExeFile);
      if F.GameName <> '' then
        P.Name := F.GameName
      else
        P.Name := ChangeFileExt(ExtractFileName(F.GameExeFile), '');
      P.Genre := F.GameGenre;
      P.Developer := F.GameDeveloper;
      P.Publisher := F.GamePublisher;
      P.Year := F.GameYear;
      P.Favorite := F.GameFavorite;
      P.Notes := F.GameNotes;
      SetupAbs := F.SetupExeFile;
      if SetupAbs <> '' then
      begin
        if ExtractFilePath(SetupAbs) = ExtractFilePath(F.GameExeFile) then
          P.SetupExe := ExtractFileName(SetupAbs)
        else
          P.SetupExe := StoredPath(SetupAbs);
      end;
      FolderStored := StoredPath(ExtractFilePath(F.GameExeFile));
      P.DataDir := FolderStored;
      P.Mounts.Add(FolderStored + ';Drive;C;false');
      if F.OpenEditorAfter then
      begin
        EF := TProfileEditorForm.Create(Self);
        try
          EF.Profile := P;
          EF.Caption := Format(LangStr('LazDFend', 'EditProfile', 'Edit profile: %s'), [P.Name]);
          EF.ShowModal;
        finally
          EF.Free;
        end;
      end;
      if SaveProfileAsNew(P) then
      begin
        FProfiles.Add(P);
        FillTree;
        RefreshList;
        for i := 0 to GamesListView.Items.Count - 1 do
          if TGameProfile(GamesListView.Items[i].Data) = P then
          begin
            GamesListView.Selected := GamesListView.Items[i];
            Break;
          end;
        SetStatus(Format(LangStr('LazDFend', 'ProfileCreated', 'Profile created: %s'), [P.ProfileFile]));
      end
      else
      begin
        ShowMessage(Format(LangStr('LazDFend', 'CouldNotSaveProfileFileIn', 'Could not save profile file in %s'), [FProfilesDir]));
        P.Free;
      end;
    end;
  finally
    F.Free;
  end;
end;

procedure TMainForm.EditClick(Sender: TObject);
var
  F: TProfileEditorForm;
  P: TGameProfile;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  F := TProfileEditorForm.Create(Self);
  try
    F.Profile := P;
    F.Caption := Format(LangStr('LazDFend', 'EditProfile', 'Edit profile: %s'), [P.Name]);
    if F.ShowModal = mrOk then
    begin
      if (P.ProfileFile <> '') and (PrgSetup <> nil) and
         PrgSetup.RenameProfFileOnRenamingProfile then
        RenameProfileFileIfNeeded(P);
      if P.ProfileFile <> '' then
        SaveProfileQuiet(P)
      else
        SaveProfileAsNew(P);
      FillTree;
      RefreshList;
    end;
  finally
    F.Free;
  end;
end;

{ Freedesktop trash (Linux) / recycle bin (Windows), like oracle
  ExtDeleteFile with the ftProfile bit from DeleteToRecycleBin. }
function TrashEscapePath(const S: string): string;
var
  i: Integer;
  C: Char;
begin
  Result := '';
  for i := 1 to Length(S) do
  begin
    C := S[i];
    if C in ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.', '~', '/'] then
      Result := Result + C
    else
      Result := Result + '%' + IntToHex(Ord(C), 2);
  end;
end;

function TrashPath(const APath: string): Boolean;
{$IFDEF UNIX}
var
  TrashRoot, FilesDir, InfoDir, BaseName, Dest, InfoFile: string;
  n: Integer;
  F: TextFile;
  Proc: TProcess;
  SrcS, DstS: TFileStream;
begin
  Result := False;
  TrashRoot := SysUtils.GetEnvironmentVariable('XDG_DATA_HOME');
  if TrashRoot = '' then
  begin
    TrashRoot := SysUtils.GetEnvironmentVariable('HOME');
    if TrashRoot <> '' then
      TrashRoot := TrashRoot + PathDelim + '.local' + PathDelim + 'share';
  end;
  if TrashRoot = '' then Exit;
  TrashRoot := IncludeTrailingPathDelimiter(TrashRoot + PathDelim + 'Trash');
  FilesDir := TrashRoot + 'files';
  InfoDir := TrashRoot + 'info';
  ForceDirectories(FilesDir);
  ForceDirectories(InfoDir);
  BaseName := ExtractFileName(ExcludeTrailingPathDelimiter(APath));
  if BaseName = '' then Exit;
  Dest := FilesDir + PathDelim + BaseName;
  n := 1;
  while FileExists(Dest) or DirectoryExists(Dest) do
  begin
    Dest := FilesDir + PathDelim + BaseName + '.' + IntToStr(n);
    Inc(n);
  end;
  InfoFile := InfoDir + PathDelim + ExtractFileName(Dest) + '.trashinfo';
  try
    AssignFile(F, InfoFile);
    Rewrite(F);
    try
      Writeln(F, '[Trash Info]');
      Writeln(F, 'Path=' + TrashEscapePath(ExpandFileName(APath)));
      Writeln(F, 'DeletionDate=' + FormatDateTime('yyyy-mm-dd"T"hh:nn:ss', Now));
    finally
      CloseFile(F);
    end;
  except
    Exit;
  end;
  if RenameFile(APath, Dest) then
  begin
    Result := True;
    Exit;
  end;
  { cross-device: copy then delete the source (recursively for folders) }
  if FileExists(APath) then
  begin
    try
      SrcS := TFileStream.Create(APath, fmOpenRead);
      try
        DstS := TFileStream.Create(Dest, fmCreate);
        try
          DstS.CopyFrom(SrcS, SrcS.Size);
        finally
          DstS.Free;
        end;
      finally
        SrcS.Free;
      end;
      if SysUtils.DeleteFile(APath) then
      begin
        Result := True;
        Exit;
      end;
      SysUtils.DeleteFile(Dest);
    except
      SysUtils.DeleteFile(Dest);
    end;
  end
  else if DirectoryExists(APath) then
  begin
    { folders go through the gio fallback below (recursive copying
      is not needed for profile delete - .prof is a file) }
  end;
  SysUtils.DeleteFile(InfoFile);
  { fallback (e.g. another filesystem): gio trash }
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := 'gio';
    Proc.Parameters.Add('trash');
    Proc.Parameters.Add(APath);
    Proc.Options := [poWaitOnExit];
    try
      Proc.Execute;
      Result := not FileExists(APath);
    except
      Result := False;
    end;
  finally
    Proc.Free;
  end;
end;
{$ELSE}
var
  Op: SHFILEOPSTRUCTW;
  FromW: UnicodeString;
begin
  Result := False;
  if (not FileExists(APath)) and (not DirectoryExists(APath)) then
  begin
    Result := True;
    Exit;
  end;
  FromW := UnicodeString(ExcludeTrailingPathDelimiter(APath)) + #0 + #0;
  FillChar(Op, SizeOf(Op), 0);
  Op.wnd := 0;
  Op.wFunc := FO_DELETE;
  Op.pFrom := PWideChar(FromW);
  Op.pTo := nil;
  Op.fFlags := FOF_ALLOWUNDO or FOF_NOCONFIRMATION or FOF_SILENT or FOF_NOERRORUI;
  if SHFileOperationW(@Op) <> 0 then Exit;
  Result := (not FileExists(APath)) and (not DirectoryExists(APath));
end;
{$ENDIF}

function IsPathUnderDir(const APath, ADir: string): Boolean;
var
  P, D: string;
begin
  P := ExpandFileName(APath);
  D := IncludeTrailingPathDelimiter(ExpandFileName(ADir));
{$IFDEF WINDOWS}
  Result := SameText(Copy(P, 1, Length(D)), D);
{$ELSE}
  Result := Copy(P, 1, Length(D)) = D;
{$ENDIF}
end;

procedure TMainForm.DeleteButtonClick(Sender: TObject);
begin
  if (PrgSetup <> nil) and (not PrgSetup.OldDeleteMenuItem) then
    UninstallClick(Sender)
  else
    DeleteClick(Sender);
end;

procedure TMainForm.UninstallClick(Sender: TObject);
var
  P: TGameProfile;
  Nm: string;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  if SameText(Trim(P.ProfileMode), 'Windows') then
  begin
    { oracle 4006 Windows branch: delete the entry only }
    DeleteClick(Self);
    Exit;
  end;
  Nm := P.Name;
  if UninstallProfile(Self, FProfiles, P) then
  begin
    FProfiles.Remove(P);
    P.Free;
    NotesMemo.Text := '';
    FillTree;
    RefreshList;
    SetStatus(Format(LangStr('LazDFend', 'ProfileUninstalled', 'Profile uninstalled: %s'), [Nm]));
  end;
end;

procedure TMainForm.CreateImageClick(Sender: TObject);
var
  F: string;
  P: TGameProfile;
  BaseDir: string;
begin
  BaseDir := ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
  F := ShowCreateImageDialog(Self, BaseDir);
  if NewProfileFromImageCreator <> nil then
  begin
    P := NewProfileFromImageCreator;
    NewProfileFromImageCreator := nil;
    if SaveNewProfile(P) then
    begin
      FillTree;
      RefreshList;
      SelectProfileInList(P);
      SetStatus(Format(LangStr('LazDFend', 'ProfileCreated', 'Profile created: %s'), [P.ProfileFile]));
    end
    else
    begin
      ShowMessage(Format(LangStr('LazDFend', 'CouldNotSaveProfileFileIn', 'Could not save profile file in %s'), [FProfilesDir]));
      P.Free;
    end;
  end;
  if F <> '' then
    SetStatus(Format(LangStr('LazDFend', 'ImageCreated2', 'Image created: %s'), [F]));
end;

procedure TMainForm.ImageFromFolderClick(Sender: TObject);
begin
  if ShowImageFromFolderDialog(Self) then
    SetStatus(LangStr('LazDFend', 'ImageCreated', 'Image created.'));
end;

procedure TMainForm.ImageFromProfileClick(Sender: TObject);
var
  P: TGameProfile;
  BaseDir: string;
begin
  BaseDir := ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
  P := ShowMakeBootImageFromProfileDialog(Self, FProfiles, SelectedProfile,
    BaseDir);
  if P = nil then Exit;
  if SaveNewProfile(P) then
  begin
    FillTree;
    RefreshList;
    SelectProfileInList(P);
    SetStatus(Format(LangStr('LazDFend', 'ProfileCreated', 'Profile created: %s'), [P.ProfileFile]));
  end
  else
  begin
    ShowMessage(Format(LangStr('LazDFend', 'CouldNotSaveProfileFileIn', 'Could not save profile file in %s'), [FProfilesDir]));
    P.Free;
  end;
end;

procedure TMainForm.ReloadLanguageAfterEdit;
begin
  LoadLanguage;
  LoadMenuLanguage;
  ApplyToolbarIcons;
  FillTree;
  RefreshList;
end;

procedure TMainForm.LanguageEditorDFendClick(Sender: TObject);
var
  S: string;
begin
  if not ShowLanguageEditorStartDialog(Self, S) then Exit;
  ShowLanguageEditorDialog(Self, S);
  if SameText(ExtractFileName(S), LangCurrentFile) then
    ReloadLanguageAfterEdit;
end;

procedure TMainForm.LanguageEditorDOSBoxClick(Sender: TObject);
var
  S, T: string;
begin
  if not ShowDOSBoxLangStartDialog(Self, S, T) then Exit;
  ShowDOSBoxLangEditDialog(Self, S, T);
end;

procedure TMainForm.OpenLanguageEditorAfterSetup(Mode: Integer);
var
  S: string;
begin
  if Mode = 1 then
  begin
    S := LangDir + LangCurrentFile;
    ShowLanguageEditorDialog(Self, S);
    if SameText(ExtractFileName(S), LangCurrentFile) then
      ReloadLanguageAfterEdit;
  end
  else if Mode = 2 then
    if ShowLanguageEditorStartDialog(Self, S, True) then
    begin
      ShowLanguageEditorDialog(Self, S);
      if SameText(ExtractFileName(S), LangCurrentFile) then
        ReloadLanguageAfterEdit;
    end;
end;

procedure TMainForm.ExtractImageClick(Sender: TObject);
begin
  if ShowExtractImageDialog(Self) then
    SetStatus(LangStr('LazDFend', 'ImageExtracted', 'Image extracted.'));
end;

procedure TMainForm.TransferClick(Sender: TObject);
begin
  TransferGames(Self, FProfiles);
end;

procedure TMainForm.UninstallMultipleClick(Sender: TObject);
begin
  if UninstallMultipleProfiles(Self, FProfiles) then
  begin
    NotesMemo.Text := '';
    FillTree;
    RefreshList;
    SetStatus(LangStr('LazDFend', 'ProfilesUninstalled', 'Profiles uninstalled'));
  end;
end;

procedure TMainForm.ShowInfoTextDialog(const ACaption: string;
  ALines: TStringList);
var
  F: TForm;
  Bottom: TPanel;
  Memo: TMemo;
  Btn: TBitBtn;
begin
  F := TForm.Create(Self);
  try
    F.Caption := ACaption;
    F.BorderStyle := bsDialog;
    F.Position := poScreenCenter;
    F.Width := 640;
    F.Height := 460;
    Bottom := TPanel.Create(F);
    Bottom.Parent := F;
    Bottom.Align := alBottom;
    Bottom.Height := 44;
    Bottom.BevelOuter := bvNone;
    Memo := TMemo.Create(F);
    Memo.Parent := F;
    Memo.Align := alClient;
    Memo.ReadOnly := True;
    Memo.WordWrap := False;
    Memo.ScrollBars := ssBoth;
    Memo.Lines.Assign(ALines);
    Btn := TBitBtn.Create(F);
    Btn.Parent := Bottom;
    Btn.Align := alRight;
    Btn.BorderSpacing.Around := 7;
    Btn.Width := 104;
    Btn.Caption := LangStr('Global', 'OK', 'OK');
    Btn.ModalResult := mrOk;
    Btn.Default := True;
    SetBtnGlyph(Btn, 'accept.gif');
    F.ShowModal;
  finally
    F.Free;
  end;
end;

{ Oracle CheckGameDB (GameDBToolsUnit) equivalent: collects errors per
  profile (first title then indented entries), without a progress window
  (the status line is updated). }
procedure TMainForm.CheckProfilesClick(Sender: TObject);
var
  i, j: Integer;
  P: TGameProfile;
  St, Errors: TStringList;
  FirstError: Boolean;
  S, Stored, Actual: string;

  procedure Err(const AText: string);
  begin
    if FirstError then
    begin
      FirstError := False;
      if Errors.Count > 0 then Errors.Add('');
      Errors.Add(P.Name);
    end;
    Errors.Add('  ' + AText);
  end;

  function Msg(const AKey, ADef, APath: string): string;
  begin
    Result := Format(LangStr('MissingFilesCheck', AKey, ADef), [APath]);
  end;

begin
  Errors := TStringList.Create;
  try
    for i := 0 to FProfiles.Count - 1 do
    begin
      P := TGameProfile(FProfiles[i]);
      FirstError := True;

      if SameText(Trim(P.ProfileMode), 'ScummVM') then
      begin
        S := Trim(P.ScummVMGamePath);
        if (S <> '') and not DirectoryExists(P.ResolvePath(S)) then
          Err(Msg('GameDirectory', 'The game directory "%s" does not exist.',
            IncludeTrailingPathDelimiter(P.ResolvePath(S))));
      end
      else
      begin
        { DOSBox and Windows profiles: exe + setup (oracle DOSBox
          branch checks setup only for DOSBOX: paths - seems like an oracle
          bug, here we always check) }
        S := Trim(P.GameExe);
        if (S <> '') and (Copy(UpperCase(S), 1, 7) <> 'DOSBOX:') then
        begin
          S := P.ResolvePath(S);
          if not FileExists(S) then
            Err(Msg('GameFile', 'The program file "%s" does not exist.', S))
          else if ProfileChecksumMismatch(P, False, Stored, Actual) then
            Err(Msg('GameChecksum',
              'The program file "%s" does not match with the stored program file.', S));
        end;
        S := Trim(P.SetupExe);
        if (S <> '') and (Copy(UpperCase(S), 1, 7) <> 'DOSBOX:') then
        begin
          S := P.ResolvePath(S);
          if not FileExists(S) then
            Err(Msg('SetupFile', 'The setup file "%s" does not exist.', S))
          else if ProfileChecksumMismatch(P, True, Stored, Actual) then
            Err(Msg('SetupChecksum',
              'The setup file "%s" does not match with the stored program file.', S));
        end;
      end;

      S := Trim(P.CaptureDir);
      if (S <> '') and not DirectoryExists(P.ResolvePath(S)) then
        Err(Msg('CaptureFolder', 'The capture folder "%s" does not exist.',
          IncludeTrailingPathDelimiter(P.ResolvePath(S))));

      S := Trim(P.Icon);
      if S <> '' then
      begin
        S := P.ResolvePath(S);
        if not FileExists(S) and (ExtractFilePath(Trim(P.Icon)) = '') then
          S := FindProgramDir + 'IconLibrary' + PathDelim + Trim(P.Icon);
        if not FileExists(S) then
          Err(Msg('IconFile', 'The icon file "%s" does not exist.', S));
      end;

      S := Trim(P.DataDir);
      if (S <> '') and not DirectoryExists(P.ResolvePath(S)) then
        Err(Msg('DataDirectory', 'The data directory "%s" does not exist.',
          IncludeTrailingPathDelimiter(P.ResolvePath(S))));

      St := TStringList.Create;
      try
        St.Delimiter := ';';
        St.StrictDelimiter := True;
        St.DelimitedText := P.IniReadString('Extra', 'ExtraFiles', '');
        for j := 0 to St.Count - 1 do
          if Trim(St[j]) <> '' then
          begin
            S := P.ResolvePath(Trim(St[j]));
            if not FileExists(S) then
              Err(Msg('ExtraFile', 'The extra file "%s" does not exist.', S));
          end;
      finally
        St.Free;
      end;

      St := TStringList.Create;
      try
        St.Delimiter := ';';
        St.StrictDelimiter := True;
        St.DelimitedText := P.IniReadString('Extra', 'ExtraDirs', '');
        for j := 0 to St.Count - 1 do
          if Trim(St[j]) <> '' then
          begin
            S := P.ResolvePath(Trim(St[j]));
            if not DirectoryExists(S) then
              Err(Msg('ExtraDirectory',
                'The extra directory "%s" does not exist.',
                IncludeTrailingPathDelimiter(S)));
          end;
      finally
        St.Free;
      end;

      if (i mod 25) = 0 then
      begin
        SetStatus(Format(LangStr('LazDFend', 'CheckingProfiles', 'Checking profiles... %s / %s'), [IntToStr(i + 1), IntToStr(FProfiles.Count)]));
        Application.ProcessMessages;
      end;
    end;

    if Errors.Count = 0 then
      ShowMessage(LangStr('MissingFilesCheck', 'OK',
        'There are no missing files. All files and directories for all profiles are available.'))
    else
      ShowInfoTextDialog(
        LangStr('MissingFilesCheck', 'Caption', 'Missing files'), Errors);
  finally
    Errors.Free;
  end;
  SetStatus(LangStr('LazDFend', 'Ready', 'Ready'));
end;

procedure TMainForm.DeleteClick(Sender: TObject);
var
  P: TGameProfile;
  ProfFile, ProfName, S, MoveText: string;
  ToTrash, FileOK: Boolean;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  ProfName := P.Name;
  ProfFile := P.ProfileFile;
  { ftProfile bit (position 3, enum 2) from DeleteToRecycleBin }
  ToTrash := True;
  if PrgSetup <> nil then
  begin
    S := Copy(PrgSetup.DeleteToRecycleBin, 1, 7);
    S := S + Copy('1011110', Length(S) + 1, MaxInt);
    ToTrash := S[3] = '1';
  end;
  MoveText := LangStr('LazDFend', 'DeletedPermanently', 'deleted permanently');
  if ToTrash then MoveText := LangStr('LazDFend', 'MovedToRecycleBin', 'moved to the recycle bin');
  if (PrgSetup = nil) or PrgSetup.AskBeforeDelete then
  begin
    if MessageDlg(LangStr('LazDFend', 'DeleteProfile', 'Delete profile?'),
        Format(LangStr('LazDFend', 'RemoveFromTheListTheProfileFile', 'Remove "%s" from the list?[13][10]The profile file will be %s:[13][10]%s'), [ProfName, MoveText, ProfFile]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
      Exit;
  end;
  if (ProfFile <> '') and FileExists(ProfFile) then
  begin
    if (PrgSetup <> nil) and PrgSetup.DeleteOnlyInBaseDir and
       (P.BaseDir <> '') and (not IsPathUnderDir(ProfFile, P.BaseDir)) then
    begin
      MessageDlg(Format(LangStr('LazDFend', 'TheProfileFileIsOutsideTheBase', 'The profile file is outside the base folder and will be kept on disk:[13][10]%s'), [ProfFile]), mtWarning, [mbOK], 0);
    end
    else if ToTrash then
    begin
      FileOK := TrashPath(ProfFile);
      if not FileOK then
      begin
        MessageDlg(Format(LangStr('LazDFend', 'CouldNotMoveTheProfileFileTo', 'Could not move the profile file to the recycle bin:[13][10]%s'), [ProfFile]), mtError, [mbOK], 0);
        Exit;
      end;
    end
    else
    begin
      if not SysUtils.DeleteFile(ProfFile) then
      begin
        MessageDlg(Format(LangStr('LazDFend', 'CouldNotDeleteTheProfileFile', 'Could not delete the profile file:[13][10]%s'), [ProfFile]), mtError, [mbOK], 0);
        Exit;
      end;
    end;
  end;
  FProfiles.Remove(P);
  P.Free;
  NotesMemo.Text := '';
  FillTree;
  RefreshList;
  SetStatus(Format(LangStr('LazDFend', 'ProfileDeleted', 'Profile deleted: %s'), [ProfName]));
end;

procedure TMainForm.CopyClick(Sender: TObject);
var
  P, C: TGameProfile;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  C := P.Clone;
  C.Name := P.Name + ' (copy)';
  if SaveProfileAsNew(C) then
  begin
    FProfiles.Add(C);
    FillTree;
    RefreshList;
    SetStatus(Format(LangStr('LazDFend', 'ProfileCopied', 'Profile copied: %s'), [C.ProfileFile]));
  end
  else
  begin
    ShowMessage(Format(LangStr('LazDFend', 'CouldNotSaveCopiedProfileFileIn', 'Could not save copied profile file in %s'), [FProfilesDir]));
    C.Free;
  end;
end;

procedure TMainForm.ImportProfilesClick(Sender: TObject);
var
  Temp: TList;
  i, j, Added: integer;
  P: TGameProfile;
  Found: Boolean;
begin
  SelectDirectoryDialog1.InitialDir := FProfilesDir;
  if not SelectDirectoryDialog1.Execute then Exit;
  Temp := TList.Create;
  try
    LoadProfilesFromFolder(SelectDirectoryDialog1.FileName, Temp);
    Added := 0;
    for i := 0 to Temp.Count - 1 do
    begin
      P := TGameProfile(Temp[i]);
      Found := False;
      if P.ProfileFile <> '' then
      begin
        for j := 0 to FProfiles.Count - 1 do
          if CompareText(TGameProfile(FProfiles[j]).ProfileFile, P.ProfileFile) = 0 then
          begin
            Found := True;
            Break;
          end;
      end;
      if Found then
        P.Free
      else
      begin
        FProfiles.Add(P);
        Inc(Added);
      end;
    end;
    Temp.Clear; // objects are owned by FProfiles
    FProfiles.Sort(@CompareProfilesByName);
    if Added > 0 then
      FProfilesDir := SelectDirectoryDialog1.FileName;
    FillTree;
    RefreshList;
    SetStatus(Format(LangStr('LazDFend', 'StatusImportedProfiles', 'Imported %d profile(s) from %s'), [Added, SelectDirectoryDialog1.FileName]));
  finally
    Temp.Free;
  end;
end;

procedure TMainForm.MenuFileImportClick(Sender: TObject);
var
  D: TOpenDialog;
  i, Added, Failed: Integer;
  P: TGameProfile;
begin
  D := TOpenDialog.Create(Self);
  try
    D.Title := LangStr('LazDFend', 'ImportDOSBoxConfFileS', 'Import DOSBox conf file(s)');
    D.Filter := LangStr('LazDFend', 'FilterDOSBoxConfAll', 'DOSBox configuration files (*.conf)|*.conf|All files (*.*)|*.*');
    D.Options := D.Options + [ofAllowMultiSelect, ofFileMustExist];
    if not D.Execute then Exit;
    Added := 0;
    Failed := 0;
    for i := 0 to D.Files.Count - 1 do
    begin
      P := TGameProfile.Create;
      P.BaseDir := ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
      if ImportConfFileToProfile(D.Files[i], P) and SaveProfileAsNew(P) then
      begin
        FProfiles.Add(P);
        Inc(Added);
      end
      else
      begin
        P.Free;
        Inc(Failed);
      end;
    end;
    FillTree;
    RefreshList;
    SetStatus(Format(LangStr('LazDFend', 'ImportedConfProfileSFailed', 'Imported %s conf profile(s), %s failed'), [IntToStr(Added), IntToStr(Failed)]));
    if Failed > 0 then
      MessageDlg(Format(LangStr('LazDFend', 'ConfFileSCouldNotBeImported', '%s conf file(s) could not be imported.'), [IntToStr(Failed)]),
        mtWarning, [mbOK], 0);
  finally
    D.Free;
  end;
end;

procedure TMainForm.MenuFileImportProfClick(Sender: TObject);
var
  D: TOpenDialog;
  i, Added, Failed: Integer;
  P: TGameProfile;
begin
  D := TOpenDialog.Create(Self);
  try
    D.Title := LangStr('LazDFend', 'ImportProfileFileS', 'Import profile file(s)');
    D.Filter := LangStr('Menu', 'File.Import.Prof.Filter', 'prof files (*.prof)|*.prof|All files (*.*)|*.*');
    D.Options := D.Options + [ofAllowMultiSelect, ofFileMustExist];
    if not D.Execute then Exit;
    Added := 0;
    Failed := 0;
    for i := 0 to D.Files.Count - 1 do
    begin
      P := TGameProfile.Create;
      P.BaseDir := ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
      if P.LoadFromFile(D.Files[i]) and SaveProfileAsNew(P) then
      begin
        FProfiles.Add(P);
        Inc(Added);
      end
      else
      begin
        P.Free;
        Inc(Failed);
      end;
    end;
    FillTree;
    RefreshList;
    SetStatus(Format(LangStr('LazDFend', 'ImportedProfileSFailed', 'Imported %s profile(s), %s failed'), [IntToStr(Added), IntToStr(Failed)]));
    if Failed > 0 then
      MessageDlg(Format(LangStr('LazDFend', 'ProfFileSCouldNotBeImported', '%s prof file(s) could not be imported.'), [IntToStr(Failed)]),
        mtWarning, [mbOK], 0);
  finally
    D.Free;
  end;
end;

procedure TMainForm.MenuFileExportClick(Sender: TObject);
begin
  if ShowExportListDialog(Self, FProfiles) then
    SetStatus(LangStr('LazDFend', 'GamesListExported', 'Games list exported'));
end;

procedure TMainForm.MenuFileCreateConfClick(Sender: TObject);
begin
  if ShowCreateConfDialog(Self, FProfiles) then
    SetStatus(LangStr('LazDFend', 'ConfFilesCreated', 'Conf files created'));
end;

{ S5: selected game's .prof in an external text editor
  (oracle OpenFileInEditor equivalent in the main form) }
procedure TMainForm.AddScummVMClick(Sender: TObject);
begin
  AddProfile('', 'ScummVM', -1);
end;

{ Oracle ViewConfFile: generate conf then open in the text editor }
procedure TMainForm.ViewConfClick(Sender: TObject);
var
  P: TGameProfile;
  TempPath: string;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  TempPath := GetTempDir + 'lazdfend-viewconf.conf';
  if not WriteProfileConfEx(P, TempPath, P.ResolvePath(P.GameExe), '', False) then
  begin
    ShowMessage(LangStr('LazDFend', 'CouldNotCreateTheDOSBoxConfFile', 'Could not create the DOSBox conf file for viewing.'));
    Exit;
  end;
  if not OpenFileInTextEditor(TempPath) then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheConfFileIn', 'Could not open the conf file in a text editor.[13][10][13][10]Set a text editor path in Program options > Text editor.'));
end;

{ Oracle ViewIniFile: temporary ScummVM ini from the profile then into the editor }
procedure TMainForm.ViewScummVMIniClick(Sender: TObject);
var
  P: TGameProfile;
  TempPath: string;
  Lines: TStringList;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  if not ProfileIsScummVM(P) then
  begin
    ShowMessage(LangStr('LazDFend', 'TheSelectedProfileIsNotAScummVM', 'The selected profile is not a ScummVM profile.'));
    Exit;
  end;
  TempPath := GetTempDir + 'lazdfend-viewscummvm.ini';
  Lines := BuildScummVMIni(P);
  try
    Lines.SaveToFile(TempPath);
  finally
    Lines.Free;
  end;
  if not OpenFileInTextEditor(TempPath) then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheScummVMIniFile', 'Could not open the ScummVM ini file in a text editor.[13][10][13][10]Set a text editor path in Program options > Text editor.'));
end;

procedure TMainForm.OpenPathInShell(const APath: string);
var
  Proc: TProcess;
begin
{$IFDEF UNIX}
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := 'xdg-open';
    Proc.Parameters.Add(APath);
    Proc.Execute;
  except
    ShowMessage(LangStr('LazDFend', 'OpeningTheFileOrFolderIsNot', 'Opening the file or folder is not supported on this system.'));
  end;
  Proc.Free;
{$ELSE}
  if ShellExecute(Handle, 'open', PChar(APath), nil, nil, SW_SHOW) <= 32 then
    ShowMessage(Format(LangStr('LazDFend', 'CouldNotOpen', 'Could not open:[13][10]%s'), [APath]));
{$ENDIF}
end;

procedure TMainForm.OpenFolderPath(const APath: string);
begin
  if (APath = '') or not DirectoryExists(APath) then
  begin
    ShowMessage(Format(LangStr('LazDFend', 'FolderNotFound', 'Folder not found:[13][10]%s'), [APath]));
    Exit;
  end;
  OpenPathInShell(APath);
end;

procedure TMainForm.UpdateOpenFolderMenus;
var
  P: TGameProfile;
  HasProgram, HasCapture, HasData: Boolean;
begin
  P := SelectedProfile;
  HasProgram := False;
  HasCapture := False;
  HasData := False;
  if P <> nil then
  begin
    HasProgram := (Trim(P.GameExe) <> '') or
      (SameText(Trim(P.ProfileMode), 'ScummVM') and
       (Trim(P.ScummVMGamePath) <> ''));
    HasData := Trim(P.DataDir) <> '';
    if Trim(P.CaptureDir) <> '' then
      HasCapture := DirectoryExists(P.ResolvePath(P.CaptureDir));
  end;

  if MenuProfileOpenFolder <> nil then
    MenuProfileOpenFolder.Enabled := HasProgram;
  if MenuProfileOpenCaptureFolder <> nil then
    MenuProfileOpenCaptureFolder.Enabled := HasCapture;
  if MenuProfileOpenDataFolder <> nil then
    MenuProfileOpenDataFolder.Enabled := HasData;
  if PopupOpenFolder <> nil then
    PopupOpenFolder.Enabled := HasProgram;
  if PopupOpenCaptureFolder <> nil then
    PopupOpenCaptureFolder.Enabled := HasCapture;
  if PopupOpenDataFolder <> nil then
    PopupOpenDataFolder.Enabled := HasData;
end;

procedure TMainForm.OpenProgramFolderClick(Sender: TObject);
var
  P: TGameProfile;
  Dir: string;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  if SameText(Trim(P.ProfileMode), 'ScummVM') then
    Dir := P.ResolvePath(P.ScummVMGamePath)
  else
    Dir := ExtractFilePath(P.ResolvePath(P.GameExe));
  if Trim(Dir) = '' then Exit;
  OpenFolderPath(Dir);
end;

procedure TMainForm.OpenCaptureFolderClick(Sender: TObject);
var
  P: TGameProfile;
  Dir: string;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  if Trim(P.CaptureDir) = '' then Exit;
  Dir := P.ResolvePath(P.CaptureDir);
  if not DirectoryExists(Dir) then Exit;
  OpenPathInShell(Dir);
end;

procedure TMainForm.OpenDataFolderClick(Sender: TObject);
var
  P: TGameProfile;
  Dir: string;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  if Trim(P.DataDir) = '' then Exit;
  Dir := P.ResolvePath(P.DataDir);
  if not DirectoryExists(Dir) then Exit;
  OpenPathInShell(Dir);
end;

procedure TMainForm.PopupOpenInEditorClick(Sender: TObject);
var
  P: TGameProfile;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  if (P.ProfileFile = '') or not FileExists(P.ProfileFile) then
  begin
    ShowMessage(Format(LangStr('LazDFend', 'ProfileFileNotFound', 'Profile file not found:[13][10]%s'), [P.ProfileFile]));
    Exit;
  end;
  if not OpenFileInTextEditor(P.ProfileFile) then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheProfileInA', 'Could not open the profile in a text editor.[13][10][13][10]Set a text editor path in Program options > Text editor.'));
end;

{ S2: Rename All dialog (oracle RenameAllScreenshotsFormUnit,
  form built in code) + RenameMediaFiles flow }
procedure TMainForm.RenameMediaWithDialog(AKind: TRenameFiles);

  function ShowDialog(var AExpr: string; var AAllProfiles: Boolean;
    AOnlyAll: Boolean): Boolean;
  var
    F: TForm;
    Info: TLabel;
    Edt: TEdit;
    RadThis, RadAll: TRadioButton;
    BtnOk, BtnCancel: TBitBtn;
    CapKey, CapDef: string;
  begin
    Result := False;
    case AKind of
      rfScreenshots: begin CapKey := 'Screenshots'; CapDef := 'Rename all screenshots'; end;
      rfSounds: begin CapKey := 'Sounds'; CapDef := 'Rename all sounds'; end;
    else
      CapKey := 'Videos'; CapDef := 'Rename all videos';
    end;
    F := TForm.Create(Self);
    try
      F.Caption := LangStr('RenameAll', CapKey, CapDef);
      F.BorderStyle := bsDialog;
      F.Position := poScreenCenter;
      F.Width := 560;
      F.Height := 212;
      Info := TLabel.Create(F);
      Info.Parent := F;
      Info.Left := 12;
      Info.Top := 12;
      Info.Width := 520;
      Info.Height := 36;
      Info.WordWrap := True;
      Info.Caption := LangStr('RenameAll', 'Scheme',
        'Use "%P" for the name of the profile, "%N" for the number and "%E" for the extension.');
      Edt := TEdit.Create(F);
      Edt.Parent := F;
      Edt.Left := 12;
      Edt.Top := 56;
      Edt.Width := 520;
      Edt.Height := 26;
      Edt.Text := PrgSetup.RenameAllExpression;
      RadThis := TRadioButton.Create(F);
      RadThis.Parent := F;
      RadThis.Left := 12;
      RadThis.Top := 92;
      RadThis.Width := 520;
      RadThis.Height := 26;
      RadThis.Caption := LangStr('RenameAll', 'ThisProfile',
        'Rename all files in the selected profile');
      RadAll := TRadioButton.Create(F);
      RadAll.Parent := F;
      RadAll.Left := 12;
      RadAll.Top := 120;
      RadAll.Width := 520;
      RadAll.Height := 26;
      RadAll.Caption := LangStr('RenameAll', 'AllProfiles',
        'Rename all files in all profiles');
      if AOnlyAll then
      begin
        RadThis.Enabled := False;
        RadAll.Checked := True;
        RadAll.Enabled := False;
      end
      else
        RadThis.Checked := True;
      BtnOk := TBitBtn.Create(F);
      BtnOk.Parent := F;
      BtnOk.Left := 336;
      BtnOk.Top := 156;
      BtnOk.Width := 100;
      BtnOk.Height := 30;
      BtnOk.Caption := LangStr('Global', 'OK', 'OK');
      BtnOk.ModalResult := mrOk;
      SetBtnGlyph(BtnOk, 'accept.gif');
      BtnCancel := TBitBtn.Create(F);
      BtnCancel.Parent := F;
      BtnCancel.Left := 444;
      BtnCancel.Top := 156;
      BtnCancel.Width := 100;
      BtnCancel.Height := 30;
      BtnCancel.Caption := LangStr('Global', 'Cancel', 'Cancel');
      BtnCancel.ModalResult := mrCancel;
      SetBtnGlyph(BtnCancel, 'door_in.gif');
      if F.ShowModal = mrOk then
      begin
        AExpr := Edt.Text;
        AAllProfiles := RadAll.Checked;
        Result := True;
      end;
    finally
      F.Free;
    end;
  end;

var
  P: TGameProfile;
  Expr: string;
  AllProf: Boolean;
  Folder, Err: string;
  i: Integer;
  PP: TGameProfile;
begin
  P := SelectedProfile;
  if not ShowDialog(Expr, AllProf, P = nil) then Exit;
  PrgSetup.RenameAllExpression := Expr;
  { placeholder check upfront so that in AllProfiles an error
    is not shown per profile }
  if Pos('%N', Expr) = 0 then
  begin
    ShowMessage(Format(LangStr('RenameAll', 'PlaceholderError',
      'There has to be the %s placeholder in the rename expression string.'),
      ['%N']));
    Exit;
  end;
  if Pos('%E', Expr) = 0 then
  begin
    ShowMessage(Format(LangStr('RenameAll', 'PlaceholderError',
      'There has to be the %s placeholder in the rename expression string.'),
      ['%E']));
    Exit;
  end;
  if AllProf then
  begin
    for i := 0 to FProfiles.Count - 1 do
    begin
      PP := TGameProfile(FProfiles[i]);
      if Trim(PP.CaptureDir) = '' then Continue;
      Folder := PP.ResolvePath(PP.CaptureDir);
      if DirectoryExists(Folder) then
        RenameAllFiles(Folder, Expr, PP.Name, AKind, False, Err);
    end;
  end
  else
  begin
    if P = nil then Exit;
    if Trim(P.CaptureDir) = '' then Exit;
    Folder := P.ResolvePath(P.CaptureDir);
    if not RenameAllFiles(Folder, Expr, P.Name, AKind, True, Err) then
      ShowMessage(Err)
    else if Err <> '' then
      ShowMessage(Err);
  end;
  UpdateCaptureLists;
end;

procedure TMainForm.RenameAllScrClick(Sender: TObject);
begin
  RenameMediaWithDialog(rfScreenshots);
end;

procedure TMainForm.RenameAllSndClick(Sender: TObject);
begin
  RenameMediaWithDialog(rfSounds);
end;

procedure TMainForm.RenameAllVidClick(Sender: TObject);
begin
  RenameMediaWithDialog(rfVideos);
end;

{ I5 batch 4: media popup helpers and handlers (oracle
  ScreenshotMenuWork/SoundMenuWork/VideoMenuWork) }

function CopyFileLocal(const ASrc, ADest: string): Boolean;
var
  InF, OutF: TFileStream;
  Buf: array[0..8191] of Byte;
  N: Integer;
begin
  Result := False;
  try
    InF := TFileStream.Create(ASrc, fmOpenRead);
    try
      OutF := TFileStream.Create(ADest, fmCreate);
      try
        repeat
          N := InF.Read(Buf, SizeOf(Buf));
          if N > 0 then OutF.Write(Buf, N);
        until N < SizeOf(Buf);
        Result := True;
      finally
        OutF.Free;
      end;
    finally
      InF.Free;
    end;
  except
    Result := False;
  end;
end;

function TMainForm.SelectedScreenshotIndex: Integer;
var
  Cols, Col, Row: Integer;
begin
  Result := -1;
  if (FThumbs = nil) or (FThumbs.Count = 0) then Exit;
  Cols := ScreenshotPaint.Width div 176;
  if Cols < 1 then Cols := 1;
  Col := (FLastMouseX - 4) div 176;
  Row := (FLastMouseY - 4) div 140;
  if (Col < 0) or (Row < 0) then Exit;
  Result := Row * Cols + Col;
  if (Result < 0) or (Result >= FThumbs.Count) then Result := -1;
end;

function TMainForm.SelectedScreenshotFile: string;
var
  Idx: Integer;
begin
  Result := '';
  Idx := SelectedScreenshotIndex;
  if Idx < 0 then Exit;
  Result := IncludeTrailingPathDelimiter(FCurrentCaptureDir) + FThumbFiles[Idx];
end;

function TMainForm.SelectedListFile(AList: TListView): string;
begin
  Result := '';
  if (AList = nil) or (AList.Selected = nil) then Exit;
  Result := IncludeTrailingPathDelimiter(FCurrentCaptureDir) +
    AList.Selected.Caption;
end;

function TMainForm.DeleteMediaFile(const APath: string): Boolean;
var
  S: string;
  ToTrash: Boolean;
begin
  Result := False;
  if not FileExists(APath) then
  begin
    Result := True;
    Exit;
  end;
  { ftMediaViewer=5 -> bit 6 in DeleteToRecycleBin (oracle ExtDeleteFile) }
  ToTrash := True;
  if PrgSetup <> nil then
  begin
    S := Copy(PrgSetup.DeleteToRecycleBin, 1, 7);
    S := S + Copy('1011110', Length(S) + 1, MaxInt);
    ToTrash := S[6] = '1';
  end;
  if ToTrash then
    Result := TrashPath(APath)
  else
    Result := SysUtils.DeleteFile(APath);
  if not Result then
    ShowMessage(Format(LangStr('LazDFend', 'CouldNotDeleteTheFile', 'Could not delete the file:[13][10]%s'), [APath]));
end;

procedure TMainForm.RenameMediaFile(const AOldPath: string);
var
  NewBase, NewPath: string;
begin
  if AOldPath = '' then Exit;
  NewBase := ChangeFileExt(ExtractFileName(AOldPath), '');
  if not InputQuery(LangStr('Menu', 'ScreenshotPopup.Rename.Caption', 'Rename file'),
      LangStr('Menu', 'ScreenshotPopup.Rename.Label', 'New filename (without Extension)'),
      NewBase) then Exit;
  NewPath := ExtractFilePath(AOldPath) + NewBase +
    ExtractFileExt(AOldPath);
  if SameText(NewPath, AOldPath) then Exit;
  if FileExists(NewPath) then
  begin
    ShowMessage(Format(LangStr('LazDFend', 'AFileWithThatNameAlreadyExists2', 'A file with that name already exists:[13][10]%s'), [NewPath]));
    Exit;
  end;
  if not RenameFile(AOldPath, NewPath) then
    ShowMessage(Format(LangStr('LazDFend', 'CouldNotRenameTheFileTo', 'Could not rename the file:[13][10]%s[13][10]to:[13][10]%s'), [AOldPath, NewPath]))
  else
    UpdateCaptureLists;
end;

procedure TMainForm.ImportMediaFile(const AFilter, ATitle: string);
var
  D: TOpenDialog;
  Dest: string;
begin
  if FCurrentCaptureDir = '' then Exit;
  D := TOpenDialog.Create(Self);
  try
    D.Title := ATitle;
    D.Filter := AFilter;
    D.Options := D.Options + [ofFileMustExist];
    if not D.Execute then Exit;
    Dest := IncludeTrailingPathDelimiter(FCurrentCaptureDir) +
      ExtractFileName(D.FileName);
    if FileExists(Dest) then
    begin
      ShowMessage(Format(LangStr('LazDFend', 'AFileWithThatNameAlreadyExists', 'A file with that name already exists in the capture folder:[13][10]%s'), [Dest]));
      Exit;
    end;
    if not CopyFileLocal(D.FileName, Dest) then
      ShowMessage(Format(LangStr('LazDFend', 'CouldNotCopyTheFile', 'Could not copy the file:[13][10]%s'), [D.FileName]))
    else
      UpdateCaptureLists;
  finally
    D.Free;
  end;
end;

procedure TMainForm.SaveMediaFile(const APath: string; AAsImage: Boolean);
var
  D: TSaveDialog;
  Pic: TPicture;
begin
  if APath = '' then Exit;
  D := TSaveDialog.Create(Self);
  try
    D.FileName := ExtractFileName(APath);
    if AAsImage then
    begin
      D.Title := LangStr('ViewImageForm', 'SaveDialog.Title', 'Save screenshot');
      D.Filter := LangStr('ViewImageForm', 'SaveDialog.Filter',
        'JPEG image (*.jpeg)|*.jpeg;*.jpg|GIF image (*.gif)|*.gif|Windows BMP image (*.bmp)|*.bmp|Portable Network Graphics (*.png)|*.png|All files (*.*)|*.*');
    end
    else
    begin
      D.Title := LangStr('Capture', 'SaveDialog.Title', 'Save file');
      D.Filter := LangStr('LazDFend', 'FilterAllFiles', 'All files (*.*)|*.*');
    end;
    if not D.Execute then Exit;
    if AAsImage then
    begin
      Pic := TPicture.Create;
      try
        try
          Pic.LoadFromFile(APath);
          Pic.SaveToFile(D.FileName);
        except
          if not CopyFileLocal(APath, D.FileName) then
            ShowMessage(Format(LangStr('LazDFend', 'CouldNotSaveTheFile', 'Could not save the file:[13][10]%s'), [D.FileName]));
        end;
      finally
        Pic.Free;
      end;
    end
    else if not CopyFileLocal(APath, D.FileName) then
      ShowMessage(Format(LangStr('LazDFend', 'CouldNotSaveTheFile', 'Could not save the file:[13][10]%s'), [D.FileName]));
  finally
    D.Free;
  end;
end;

procedure TMainForm.EncodeSoundFile(const AWavPath, AOutPath: string;
  AOgg, AWait: Boolean);
var
  Enc, Params: string;
  Parts: TStringList;
  Proc: TProcess;
  i, Len, QuoteAt: Integer;
  Cur: string;

  procedure FlushPart;
  begin
    if Cur <> '' then
    begin
      Parts.Add(Cur);
      Cur := '';
    end;
  end;

begin
  if PrgSetup = nil then Exit;
  if AOgg then
  begin
    Enc := Trim(PrgSetup.WaveEncOgg);
    Params := PrgSetup.WaveEncOggParameters;
  end
  else
  begin
    Enc := Trim(PrgSetup.WaveEncMp3);
    Params := PrgSetup.WaveEncMp3Parameters;
  end;
  if Enc <> '' then Enc := MakeAbsPath(Enc, PrgSetup.BaseDir);
  if (Enc = '') or not FileExists(Enc) then
  begin
    ShowMessage(LangStr('LazDFend', 'WaveEncoderNotConfiguredOrNotFound', 'Wave encoder not configured or not found. Set it in Program options > Wave encoder.'));
    Exit;
  end;
  Params := StringReplace(Params, '%1', AWavPath, [rfReplaceAll]);
  Params := StringReplace(Params, '%2', AOutPath, [rfReplaceAll]);
  Parts := TStringList.Create;
  try
    Cur := '';
    i := 1;
    while i <= Length(Params) do
    begin
      if Params[i] = '"' then
      begin
        QuoteAt := Pos('"', Copy(Params, i + 1, MaxInt));
        if QuoteAt > 0 then
        begin
          Cur := Cur + Copy(Params, i + 1, QuoteAt - 1);
          i := i + QuoteAt + 1;
        end
        else
        begin
          Cur := Cur + Copy(Params, i + 1, MaxInt);
          i := Length(Params) + 1;
        end;
      end
      else if Params[i] = ' ' then
      begin
        FlushPart;
        Inc(i);
      end
      else
      begin
        Cur := Cur + Params[i];
        Inc(i);
      end;
    end;
    FlushPart;
    Proc := TProcess.Create(nil);
    try
      Proc.Executable := Enc;
      for i := 0 to Parts.Count - 1 do
        Proc.Parameters.Add(Parts[i]);
      if AWait then Proc.Options := [poWaitOnExit];
      Proc.Execute;
    except
      on E: Exception do
        ShowMessage(Format(LangStr('LazDFend', 'CouldNotStartTheWaveEncoder', 'Could not start the wave encoder:[13][10]%s'), [E.Message]));
    end;
    Proc.Free;
  finally
    Parts.Free;
  end;
  Len := i;
end;

procedure TMainForm.ScrOpenClick(Sender: TObject);
begin
  OpenScreenshotAt(SelectedScreenshotIndex);
end;

procedure TMainForm.ScrOpenExternalClick(Sender: TObject);
var
  F: string;
begin
  F := SelectedScreenshotFile;
  if F <> '' then OpenPathInShell(F);
end;

procedure TMainForm.ScrImportClick(Sender: TObject);
begin
  ImportMediaFile(
    LangStr('Menu', 'ScreenshotPopup.Import.Filter',
      'All readable image files|*.png;*.jpeg;*.jpg;*.gif;*.bmp|All files (*.*)|*.*'),
    LangStr('Menu', 'ScreenshotPopup.Import.Title', 'Import screenshot'));
end;

procedure TMainForm.ScrCopyClick(Sender: TObject);
var
  F: string;
  Pic: TPicture;
begin
  F := SelectedScreenshotFile;
  if F = '' then Exit;
  Pic := TPicture.Create;
  try
    try
      Pic.LoadFromFile(F);
      Clipboard.Assign(Pic);
    except
      ShowMessage(LangStr('LazDFend', 'CouldNotCopyTheImageToThe', 'Could not copy the image to the clipboard.'));
    end;
  finally
    Pic.Free;
  end;
end;

procedure TMainForm.ScrSaveClick(Sender: TObject);
begin
  SaveMediaFile(SelectedScreenshotFile, True);
end;

procedure TMainForm.ScrRenameClick(Sender: TObject);
begin
  RenameMediaFile(SelectedScreenshotFile);
end;

procedure TMainForm.ScrDeleteClick(Sender: TObject);
var
  F: string;
begin
  F := SelectedScreenshotFile;
  if F = '' then Exit;
  if DeleteMediaFile(F) then UpdateCaptureLists;
end;

procedure TMainForm.ScrDeleteAllClick(Sender: TObject);
var
  i: Integer;
  F: string;
begin
  if FThumbFiles = nil then Exit;
  for i := FThumbFiles.Count - 1 downto 0 do
  begin
    F := IncludeTrailingPathDelimiter(FCurrentCaptureDir) + FThumbFiles[i];
    DeleteMediaFile(F);
  end;
  UpdateCaptureLists;
end;

procedure TMainForm.SndOpenClick(Sender: TObject);
var
  F: string;
begin
  F := SelectedListFile(SoundListView);
  if F <> '' then PlaySoundFile(F);
end;

procedure TMainForm.SndOpenExternalClick(Sender: TObject);
var
  F: string;
begin
  F := SelectedListFile(SoundListView);
  if F <> '' then OpenPathInShell(F);
end;

procedure TMainForm.SndImportClick(Sender: TObject);
begin
  ImportMediaFile(
    LangStr('LazDFend', 'ImportSoundFileFilter',
      'Sound files (*.wav;*.mp3;*.ogg;*.mid;*.midi)|*.wav;*.mp3;*.ogg;*.mid;*.midi|All files (*.*)|*.*'),
    LangStr('LazDFend', 'ImportSoundFileTitle', 'Import sound file'));
end;

procedure TMainForm.SndSaveClick(Sender: TObject);
begin
  SaveMediaFile(SelectedListFile(SoundListView), False);
end;

procedure TMainForm.SndSaveMp3Click(Sender: TObject);
var
  D: TSaveDialog;
  F: string;
begin
  F := SelectedListFile(SoundListView);
  if F = '' then Exit;
  D := TSaveDialog.Create(Self);
  try
    D.DefaultExt := 'mp3';
    D.FileName := ChangeFileExt(ExtractFileName(F), '.mp3');
    if not D.Execute then Exit;
    EncodeSoundFile(F, D.FileName, False, False);
  finally
    D.Free;
  end;
end;

procedure TMainForm.SndSaveOggClick(Sender: TObject);
var
  D: TSaveDialog;
  F: string;
begin
  F := SelectedListFile(SoundListView);
  if F = '' then Exit;
  D := TSaveDialog.Create(Self);
  try
    D.DefaultExt := 'ogg';
    D.FileName := ChangeFileExt(ExtractFileName(F), '.ogg');
    if not D.Execute then Exit;
    EncodeSoundFile(F, D.FileName, True, False);
  finally
    D.Free;
  end;
end;

procedure TMainForm.SndRenameClick(Sender: TObject);
begin
  RenameMediaFile(SelectedListFile(SoundListView));
end;

procedure TMainForm.SndDeleteClick(Sender: TObject);
var
  F: string;
begin
  F := SelectedListFile(SoundListView);
  if F = '' then Exit;
  if DeleteMediaFile(F) then UpdateCaptureLists;
end;

procedure TMainForm.SndDeleteAllClick(Sender: TObject);
var
  i: Integer;
begin
  for i := SoundListView.Items.Count - 1 downto 0 do
    DeleteMediaFile(IncludeTrailingPathDelimiter(FCurrentCaptureDir) +
      SoundListView.Items[i].Caption);
  UpdateCaptureLists;
end;

procedure TMainForm.SndSaveMp3AllClick(Sender: TObject);
var
  i: Integer;
  F: string;
begin
  for i := 0 to SoundListView.Items.Count - 1 do
  begin
    F := IncludeTrailingPathDelimiter(FCurrentCaptureDir) +
      SoundListView.Items[i].Caption;
    EncodeSoundFile(F, ChangeFileExt(F, '.mp3'), False, True);
  end;
  UpdateCaptureLists;
end;

procedure TMainForm.SndSaveOggAllClick(Sender: TObject);
var
  i: Integer;
  F: string;
begin
  for i := 0 to SoundListView.Items.Count - 1 do
  begin
    F := IncludeTrailingPathDelimiter(FCurrentCaptureDir) +
      SoundListView.Items[i].Caption;
    EncodeSoundFile(F, ChangeFileExt(F, '.ogg'), True, True);
  end;
  UpdateCaptureLists;
end;

procedure TMainForm.VidOpenClick(Sender: TObject);
var
  F: string;
begin
  F := SelectedListFile(VideoListView);
  if F <> '' then PlayVideoFile(F);
end;

procedure TMainForm.VidOpenExternalClick(Sender: TObject);
var
  F: string;
begin
  F := SelectedListFile(VideoListView);
  if F <> '' then OpenPathInShell(F);
end;

procedure TMainForm.VidImportClick(Sender: TObject);
begin
  ImportMediaFile(
    LangStr('LazDFend', 'ImportVideoFileFilter',
      'Video files (*.avi;*.mpg;*.mpeg;*.wmv)|*.avi;*.mpg;*.mpeg;*.wmv|All files (*.*)|*.*'),
    LangStr('LazDFend', 'ImportVideoFileTitle', 'Import video file'));
end;

procedure TMainForm.VidSaveClick(Sender: TObject);
begin
  SaveMediaFile(SelectedListFile(VideoListView), False);
end;

procedure TMainForm.VidRenameClick(Sender: TObject);
begin
  RenameMediaFile(SelectedListFile(VideoListView));
end;

procedure TMainForm.VidDeleteClick(Sender: TObject);
var
  F: string;
begin
  F := SelectedListFile(VideoListView);
  if F = '' then Exit;
  if DeleteMediaFile(F) then UpdateCaptureLists;
end;

procedure TMainForm.VidDeleteAllClick(Sender: TObject);
var
  i: Integer;
begin
  for i := VideoListView.Items.Count - 1 downto 0 do
    DeleteMediaFile(IncludeTrailingPathDelimiter(FCurrentCaptureDir) +
      VideoListView.Items[i].Caption);
  UpdateCaptureLists;
end;

procedure TMainForm.MediaRefreshClick(Sender: TObject);
begin
  UpdateCaptureLists;
end;

procedure TMainForm.ScrPopupPopup(Sender: TObject);
var
  HasSel, HasAny: Boolean;
begin
  HasAny := (FThumbFiles <> nil) and (FThumbFiles.Count > 0);
  HasSel := SelectedScreenshotIndex >= 0;
  ScrPopOpen.Enabled := HasSel;
  ScrPopOpenExternal.Enabled := HasSel;
  ScrPopCopy.Enabled := HasSel;
  ScrPopSave.Enabled := HasSel;
  ScrPopRename.Enabled := HasSel;
  ScrPopDelete.Enabled := HasSel;
  ScrPopOpenCaptureFolder.Enabled := FCurrentCaptureDir <> '';
  ScrPopRefresh.Enabled := HasAny;
  ScrPopImport.Enabled := FCurrentCaptureDir <> '';
  ScrPopDeleteAll.Enabled := HasAny;
  PopupScrRenameAll.Enabled := HasAny;
end;

procedure TMainForm.SndPopupPopup(Sender: TObject);
var
  HasSel, HasAny: Boolean;
begin
  HasAny := SoundListView.Items.Count > 0;
  HasSel := SoundListView.Selected <> nil;
  SndPopOpen.Enabled := HasSel;
  SndPopOpenExternal.Enabled := HasSel;
  SndPopSave.Enabled := HasSel;
  SndPopSaveMp3.Enabled := HasSel;
  SndPopSaveOgg.Enabled := HasSel;
  SndPopRename.Enabled := HasSel;
  SndPopDelete.Enabled := HasSel;
  SndPopOpenCaptureFolder.Enabled := FCurrentCaptureDir <> '';
  SndPopRefresh.Enabled := HasAny;
  SndPopImport.Enabled := FCurrentCaptureDir <> '';
  SndPopDeleteAll.Enabled := HasAny;
  SndPopSaveMp3All.Enabled := HasAny;
  SndPopSaveOggAll.Enabled := HasAny;
  PopupSndRenameAll.Enabled := HasAny;
end;

procedure TMainForm.VidPopupPopup(Sender: TObject);
var
  HasSel, HasAny: Boolean;
begin
  HasAny := VideoListView.Items.Count > 0;
  HasSel := VideoListView.Selected <> nil;
  VidPopOpen.Enabled := HasSel;
  VidPopOpenExternal.Enabled := HasSel;
  VidPopSave.Enabled := HasSel;
  VidPopRename.Enabled := HasSel;
  VidPopDelete.Enabled := HasSel;
  VidPopOpenCaptureFolder.Enabled := FCurrentCaptureDir <> '';
  VidPopRefresh.Enabled := HasAny;
  VidPopImport.Enabled := FCurrentCaptureDir <> '';
  VidPopDeleteAll.Enabled := HasAny;
  PopupVidRenameAll.Enabled := HasAny;
end;

procedure TMainForm.FavoriteClick(Sender: TObject);
var
  P: TGameProfile;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  P.Favorite := not P.Favorite;
  SaveProfileQuiet(P);
  RefreshList;
end;

{ Oracle RunCheck: True = continue launching }
function TMainForm.CheckChecksumBeforeRun(P: TGameProfile;
  ASetup: Boolean): Boolean;
var
  Stored, Actual, ExeAbs: string;
  Choice: Integer;
begin
  Result := True;
  if (P = nil) or (PrgSetup = nil) or
     (not PrgSetup.UseChecksumsForProfiles) then Exit;
  if not ProfileChecksumMismatch(P, ASetup, Stored, Actual) then Exit;
  if ASetup then
    ExeAbs := P.ResolvePath(P.SetupExe)
  else
    ExeAbs := P.ResolvePath(P.GameExe);
  Choice := ConfirmChecksumMismatch(ExeAbs);
  case Choice of
    0: begin
         if ASetup then P.SetupExeMD5 := Actual else P.GameExeMD5 := Actual;
         SaveProfileQuiet(P);
       end;
    2: begin
         P.GameExeMD5 := 'Off';
         P.SetupExeMD5 := 'Off';
         SaveProfileQuiet(P);
       end;
  else
    Result := False;
  end;
end;

{ Oracle WindowsProfileUnit.WindowsRunCheck: empty name, missing file
  and DOS .EXE warning (the warning does not abort launching). }
function TMainForm.WindowsRunCheck(var S: string): Boolean;
var
  AbsPath: string;
begin
  Result := False;
  if Trim(S) = '' then
  begin
    Application.Restore;
    MessageDlg(LangStr('Messages', 'NoFileName', 'No filename was given.'),
      mtError, [mbOK], 0);
    Exit;
  end;
  AbsPath := MakeAbsPath(Trim(S), PrgSetup.BaseDir);
  if not FileExists(AbsPath) then
  begin
    Application.Restore;
    MessageDlg(Format(LangStr('Messages', 'FileNotFound',
      'The file %s does not exist.'), [AbsPath]), mtError, [mbOK], 0);
    Exit;
  end;
  if IsDOSExe(AbsPath) then
  begin
    Application.Restore;
    MessageDlg(Format(LangStr('Messages', 'DOSExe.ExecuteWarning',
      'The file "%s" is a DOS executable. You should use DOSBox for running this file instead of starting it directly.'),
      [AbsPath]), mtError, [mbOK], 0);
  end;
  S := AbsPath;
  Result := True;
end;

{ Launching a Windows program. On Windows the admin variant goes through
  AdminLauncher (ShellExecute); the rest is TProcess (also works on Linux for
  tests). Returns False with Err when it cannot be launched. }
function TMainForm.StartWindowsFile(const FileName, Parameters: string;
  AsAdmin: Boolean; out Err: string): Boolean;
var
  Proc: TProcess;
{$IFDEF WINDOWS}
  Dir: string;
{$ENDIF}
begin
  Result := False;
  Err := '';
{$IFDEF WINDOWS}
  if AsAdmin then
  begin
    Dir := IncludeTrailingPathDelimiter(ExtractFilePath(FileName));
    ShellExecute(Application.MainForm.Handle, 'open',
      PChar(ExtractFilePath(Application.ExeName) + 'AdminLauncher.exe'),
      PChar('/dir=' + Dir + ' /run="' + FileName + '" ' + Parameters),
      PChar(Dir), SW_SHOW);
    Result := True;
    Exit;
  end;
{$ENDIF}
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := FileName;
    AddCommandLineParams(Proc.Parameters, Parameters);
    Proc.CurrentDirectory := ExtractFilePath(FileName);
    try
      Proc.Execute;
    except
      on E: Exception do
      begin
        Err := Format(LangStr('Messages', 'CouldNotStartProgram',
          'Could not start %s.'), [FileName]) + LineEnding + E.Message;
        Exit;
      end;
    end;
    FWindowsProcs.Add(Proc);
    Proc := nil;
    Result := True;
  finally
    Proc.Free;
  end;
end;

function TMainForm.RunWindowsGame(P: TGameProfile;
  RunSetup: Boolean): Boolean;
var
  S, T, Err: string;
  AlreadyMinimized: Boolean;
begin
  Result := False;
  if P = nil then Exit;
  if RunSetup then
  begin
    S := Trim(P.SetupExe);
    T := P.SetupParameters;
  end
  else
  begin
    S := Trim(P.GameExe);
    T := P.GameParameters;
  end;
  if not WindowsRunCheck(S) then Exit;
  if not CheckChecksumBeforeRun(P, RunSetup) then Exit;
  HistoryAdd(P.Name);
  AlreadyMinimized := WindowState = wsMinimized;
  if (PrgSetup <> nil) and PrgSetup.MinimizeOnWindowsGameStart and
     (not AlreadyMinimized) then
  begin
    FWindowsMinimizedByUs := True;
    FWindowsMinimizedAt := Now;
    Application.Minimize;
  end;
  if StartWindowsFile(S, T,
      P.IniReadBool('Extra', 'RunAsAdmin', False) and
        (PrgSetup <> nil) and PrgSetup.OfferRunAsAdmin, Err) then
  begin
    AddRecentGame(P.Name);
    SetStatus(Format(LangStr('LazDFend', 'StartedWindowsProgram', 'Started Windows program: %s'), [S]));
    Result := True;
  end
  else
  begin
    if FWindowsMinimizedByUs then
    begin
      Application.Restore;
      FWindowsMinimizedByUs := False;
    end;
    SetStatus(Err);
    ShowMessage(Err);
  end;
end;

{ Oracle RunWindowssExtraFile: ExtraExe<N> = 'Name;Path'; empty or without
  ';' falls back to the main GameExe/GameParameters. Checksum is not checked
  for extra files (oracle RunCheck returns True for RunExtraFile). }
function TMainForm.RunWindowsExtraFile(P: TGameProfile; Nr: Integer): Boolean;
var
  S, T, Err: string;
  I: Integer;
  AlreadyMinimized: Boolean;
begin
  Result := False;
  if P = nil then Exit;
  S := Trim(P.ExtraPrgFile[Nr]);
  I := Pos(';', S);
  if (S = '') or (I = 0) then
  begin
    S := Trim(P.GameExe);
    T := P.GameParameters;
  end
  else
  begin
    S := Trim(Copy(S, I + 1, MaxInt));
    T := P.ExtraPrgFileParameter[Nr];
  end;
  if not WindowsRunCheck(S) then Exit;
  HistoryAdd(P.Name);
  AlreadyMinimized := WindowState = wsMinimized;
  if (PrgSetup <> nil) and PrgSetup.MinimizeOnWindowsGameStart and
     (not AlreadyMinimized) then
  begin
    FWindowsMinimizedByUs := True;
    FWindowsMinimizedAt := Now;
    Application.Minimize;
  end;
  if StartWindowsFile(S, T,
      P.IniReadBool('Extra', 'RunAsAdmin', False) and
        (PrgSetup <> nil) and PrgSetup.OfferRunAsAdmin, Err) then
  begin
    AddRecentGame(P.Name);
    SetStatus(Format(LangStr('LazDFend', 'StartedWindowsProgram', 'Started Windows program: %s'), [S]));
    Result := True;
  end
  else
  begin
    if FWindowsMinimizedByUs then
    begin
      Application.Restore;
      FWindowsMinimizedByUs := False;
    end;
    SetStatus(Err);
    ShowMessage(Err);
  end;
end;

function TMainForm.LaunchSelectedScummVM(P: TGameProfile): Boolean;
var
  Err: string;
  Proc: TProcess;
begin
  Result := False;
  if P = nil then Exit;
  if (FScummProc <> nil) and FScummProc.Active then
  begin
    SetStatus(Format(LangStr('LazDFend', 'ScummVMIsAlreadyRunning', 'ScummVM is already running: %s'), [P.Name]));
    Exit;
  end;
  FScummMinimizedByUs := False;
  if (PrgSetup <> nil) and PrgSetup.MinimizeOnScummVMStart then
  begin
    FScummMinimizedByUs := WindowState <> wsMinimized;
    Application.Minimize;
  end;
  if LaunchScummVMProfile(P, Err, Proc) then
  begin
    FScummProc := Proc;
    SetStatus(Format(LangStr('LazDFend', 'StartedWithScummVM', 'Started with ScummVM: %s'), [P.Name]));
    Result := True;
  end
  else
  begin
    if FScummMinimizedByUs and (PrgSetup <> nil) and
       PrgSetup.RestoreWhenScummVMCloses then
      Application.Restore;
    FScummMinimizedByUs := False;
    SetStatus(Err);
    ShowMessage(Err);
  end;
end;

procedure TMainForm.MenuRunScummVMClick(Sender: TObject);
var
  P: TGameProfile;
begin
  P := SelectedProfile;
  if P = nil then
  begin
    SetStatus(LangStr('LazDFend', 'NoGameSelected', 'No game selected'));
    ShowMessage(LangStr('LazDFend', 'NoGameSelectedSelectAScummVMProfile', 'No game selected.[13][10]Select a ScummVM profile in the games list first.'));
    Exit;
  end;
  if not ProfileIsScummVM(P) then
  begin
    SetStatus(Format(LangStr('LazDFend', 'NotAScummVMProfile', 'Not a ScummVM profile: %s'), [P.Name]));
    ShowMessage(Format(LangStr('LazDFend', 'IsNotAScummVMProfileItsExtra', '"%s" is not a ScummVM profile.[13][10]Its [Extra] ProfileMode is not ScummVM.'), [P.Name]));
    Exit;
  end;
  LaunchSelectedScummVM(P);
end;

procedure TMainForm.MinimizeForDOSBoxStart;
begin
  if (PrgSetup <> nil) and PrgSetup.MinimizeMain and
     (WindowState <> wsMinimized) then
  begin
    WindowState := wsMinimized;
    FMinimizedForDOSBox := True;
  end;
end;

procedure TMainForm.AppIdleScumm(Sender: TObject; var Done: Boolean);
var
  FoundVer, Err: string;
  i: Integer;
  Proc: TProcess;
begin
  Done := True;
  { Silent update check on the first idle, according to the setting
    (oracle RunUpdateCheckIfSetup); default is mode 0 = never }
  if not FStartupUpdateDone then
  begin
    FStartupUpdateDone := True;
    if ProgramUpdateDue then
    begin
      if CheckForProgramUpdate(FoundVer, Err) = urUpdateAvailable then
        SetStatus(Format(LangStr('LazDFend', 'NewVersionAvailableHelpCheckForUpdates', 'New version available: %s (Help | Check for updates)'), [FoundVer]));
    end;
  end;
  if FMinimizedForDOSBox and (not DOSBoxProcessActive) then
  begin
    if (PrgSetup <> nil) and PrgSetup.RestoreWindowWhenDOSBoxCloses and
       (WindowState = wsMinimized) then
    begin
      WindowState := wsNormal;
      Visible := True;
      if FTrayIcon <> nil then FTrayIcon.Visible := False;
    end;
    FMinimizedForDOSBox := False;
  end;
  if FWindowsProcs <> nil then
  begin
    i := 0;
    while i < FWindowsProcs.Count do
    begin
      Proc := TProcess(FWindowsProcs[i]);
      if Proc.Active then
        Inc(i)
      else
      begin
        FWindowsProcs.Delete(i);
        Proc.Free;
      end;
    end;
    if FWindowsMinimizedByUs and (FWindowsProcs.Count = 0) then
    begin
      if (PrgSetup <> nil) and PrgSetup.RestoreWhenWindowsGameCloses and
         (WindowState = wsMinimized) then
      begin
        { oracle AppIdle: the window returns only after 5 seconds }
        if Now - FWindowsMinimizedAt >= 5 / SecsPerDay then
        begin
          FWindowsMinimizedByUs := False;
          if PrgSetup.MinimizeToTray then
            RestoreFromTray
          else
            Application.Restore;
        end;
      end
      else
        FWindowsMinimizedByUs := False;
    end;
  end;
  if (FScummProc <> nil) and (not FScummProc.Active) then
  begin
    if FScummMinimizedByUs and (PrgSetup <> nil) and
       PrgSetup.RestoreWhenScummVMCloses then
      Application.Restore;
    FScummMinimizedByUs := False;
    FScummProc.Free;
    FScummProc := nil;
    SetStatus(LangStr('LazDFend', 'ScummVMClosed', 'ScummVM closed'));
  end;
end;

procedure TMainForm.RunClick(Sender: TObject);
begin
  RunGameProfile(SelectedProfile, False);
end;

{ Shared dispatch by ProfileMode (tray/mini-run/buttons):
  ScummVM -> ScummVM, Windows -> Windows, otherwise DOSBox. }
function TMainForm.RunGameProfile(P: TGameProfile; RunSetup: Boolean): Boolean;
var
  Err: string;
begin
  Result := False;
  if P = nil then
  begin
    SetStatus(LangStr('LazDFend', 'NoGameSelected', 'No game selected'));
    ShowMessage(LangStr('LazDFend', 'NoGameSelectedSelectAProfileIn', 'No game selected.[13][10]Select a profile in the games list first.'));
    Exit;
  end;
  if ProfileIsScummVM(P) then
  begin
    Result := LaunchSelectedScummVM(P);
    if Result and (not RunSetup) then AddRecentGame(P.Name);
    Exit;
  end;
  if ProfileIsWindows(P) then
  begin
    Result := RunWindowsGame(P, RunSetup);
    Exit;
  end;
  if RunSetup then
  begin
    if P.SetupExe = '' then
    begin
      SetStatus(Format(LangStr('LazDFend', 'NoSetupExecutableSetForProfile', 'No setup executable set for profile: %s'), [P.Name]));
      ShowMessage(LangStr('LazDFend', 'ThisProfileHasNoSetupExecutableOpen', 'This profile has no setup executable.[13][10]Open the profile editor (Edit...) and set the setup file.'));
      Exit;
    end;
    if not CheckChecksumBeforeRun(P, True) then
    begin
      SetStatus(Format(LangStr('LazDFend', 'SetupCancelledChecksumMismatch', 'Setup cancelled (checksum mismatch): %s'), [P.Name]));
      Exit;
    end;
    if LaunchSetupProfile(P, Err) then
    begin
      MinimizeForDOSBoxStart;
      SetStatus(Format(LangStr('LazDFend', 'SetupStartedWithDOSBoxStaging', 'Setup started with DOSBox Staging: %s'), [P.Name]));
      Result := True;
    end
    else
    begin
      SetStatus(Err);
      ShowMessage(Err);
    end;
    Exit;
  end;
  if P.GameExe = '' then
  begin
    SetStatus(Format(LangStr('LazDFend', 'NoGameExecutableSetForProfile', 'No game executable set for profile: %s'), [P.Name]));
    ShowMessage(LangStr('LazDFend', 'ThisProfileHasNoGameExecutableOpen', 'This profile has no game executable.[13][10]Open the profile editor (Edit...) and set the main executable file.'));
    Exit;
  end;
  if not CheckChecksumBeforeRun(P, False) then
  begin
    SetStatus(Format(LangStr('LazDFend', 'StartCancelledChecksumMismatch', 'Start cancelled (checksum mismatch): %s'), [P.Name]));
    Exit;
  end;
  if LaunchProfile(P, Err) then
  begin
    AddRecentGame(P.Name);
    MinimizeForDOSBoxStart;
    SetStatus(Format(LangStr('LazDFend', 'StartedWithDOSBoxStagingDetails',
      'Started with DOSBox Staging: %s (if nothing appears, see DOSBox output / errorlevel)'), [P.Name]));
    Result := True;
  end
  else
  begin
    SetStatus(Err);
    ShowMessage(Err);
  end;
end;

procedure TMainForm.RunSetupClick(Sender: TObject);
begin
  RunGameProfile(SelectedProfile, True);
end;

procedure TMainForm.SearchChange(Sender: TObject);
begin
  RefreshList;
end;

procedure TMainForm.CapturePageChange(Sender: TObject);
begin
  if PrgSetup <> nil then
    PrgSetup.PreviewerCategory := CapturePageControl.ActivePageIndex;
end;

procedure TMainForm.TreeChange(Sender: TObject; Node: TTreeNode);
begin
  if (PrgSetup <> nil) and (Node <> nil) then
  begin
    if Node.Level = 1 then
    begin
      PrgSetup.FilterMain := Node.Parent.Text;
      PrgSetup.FilterSub := Node.Text;
    end
    else
    begin
      PrgSetup.FilterMain := Node.Text;
      PrgSetup.FilterSub := '';
    end;
  end;
  RefreshList;
end;

{ --- Capture tabs: counterpart of UpdateScreenshotList/AddScreenshotsToList
      from the original (MainUnit.pas / GameDBToolsUnit.pas) --- }

function CollectCaptureFiles(const Dir: string; const Exts: TStringList): TStringList;
var
  Rec: TSearchRec;
  Ext: string;
  i: Integer;
begin
  Result := TStringList.Create;
  if (Dir = '') or not DirectoryExists(Dir) then Exit;
  if FindFirst(IncludeTrailingPathDelimiter(Dir) + '*.*', faAnyFile, Rec) = 0 then
  begin
    repeat
      if (Rec.Attr and faDirectory) = 0 then
      begin
        Ext := LowerCase(ExtractFileExt(Rec.Name));
        for i := 0 to Exts.Count - 1 do
          if Ext = '.' + Exts[i] then
          begin
            Result.Add(Rec.Name);
            Break;
          end;
      end;
    until FindNext(Rec) <> 0;
    SysUtils.FindClose(Rec);
  end;
  Result.Sort;
end;

{ On-disk thumbnail cache (oracle ScreenshotsCache: one cache file with
  ThumbnailCacheSize entries, gated by BinaryCache; in our implementation a folder with PNG
  files keyed by MD5 of path|size|time|WxH) }
function ThumbCacheDir: string;
begin
  Result := FindProgramDir + 'Cache' + PathDelim + 'thumbs' + PathDelim;
end;

procedure EvictThumbCache;
var
  Rec: TSearchRec;
  Files: TStringList;
  i, Limit: Integer;
  Oldest: string;
  OldestTime: TDateTime;
begin
  if (PrgSetup = nil) or (PrgSetup.ThumbnailCacheSize <= 0) then Exit;
  Limit := PrgSetup.ThumbnailCacheSize;
  Files := TStringList.Create;
  try
    if FindFirst(ThumbCacheDir + '*.png', faAnyFile, Rec) = 0 then
    try
      repeat
        Files.AddObject(Rec.Name, TObject(Pointer(Trunc(Rec.Time))));
      until FindNext(Rec) <> 0;
    finally
      SysUtils.FindClose(Rec);
    end;
    while Files.Count > Limit do
    begin
      Oldest := '';
      OldestTime := 0;
      for i := 0 to Files.Count - 1 do
        if (Oldest = '') or
           (TDateTime(PtrInt(Files.Objects[i])) < OldestTime) then
        begin
          Oldest := Files[i];
          OldestTime := TDateTime(PtrInt(Files.Objects[i]));
        end;
      if Oldest = '' then Break;
      SysUtils.DeleteFile(ThumbCacheDir + Oldest);
      Files.Delete(Files.IndexOf(Oldest));
    end;
  finally
    Files.Free;
  end;
end;

function MakeThumbnail(const AFile: string): Graphics.TBitmap;
var
  Pic: TPicture;
  W, H, SW, SH, DW, DH: Integer;
  Scale: Double;
  UseCache, CacheOK: Boolean;
  CacheFile, Key: string;
  Rec: TSearchRec;
  PNG: TPortableNetworkGraphic;
begin
  Result := nil;
  W := 160;
  H := 100;
  UseCache := (PrgSetup <> nil) and PrgSetup.BinaryCache;
  CacheFile := '';
  if UseCache and (FindFirst(AFile, faAnyFile, Rec) = 0) then
  try
    Key := AFile + '|' + IntToStr(Rec.Size) + '|' +
      IntToStr(Trunc(Rec.Time)) + '|' + IntToStr(W) + 'x' + IntToStr(H);
    CacheFile := ThumbCacheDir + MD5Print(MD5String(Key)) + '.png';
  finally
    SysUtils.FindClose(Rec);
  end;
  if (CacheFile <> '') and FileExists(CacheFile) then
  begin
    Pic := TPicture.Create;
    try
      try
        Pic.LoadFromFile(CacheFile);
      except
        Exit;
      end;
      if (Pic.Graphic <> nil) and (Pic.Width > 0) and (Pic.Height > 0) then
      begin
        Result := Graphics.TBitmap.Create;
        Result.SetSize(Pic.Width, Pic.Height);
        Result.Canvas.Draw(0, 0, Pic.Graphic);
      end;
      Exit;
    finally
      Pic.Free;
    end;
  end;
  Pic := TPicture.Create;
  try
    try
      Pic.LoadFromFile(AFile);
    except
      Exit;
    end;
    SW := Pic.Width;
    SH := Pic.Height;
    if (SW <= 0) or (SH <= 0) then Exit;
    if SW / SH > W / H then
      Scale := W / SW
    else
      Scale := H / SH;
    DW := Round(SW * Scale);
    DH := Round(SH * Scale);
    Result := Graphics.TBitmap.Create;
    Result.SetSize(W, H);
    Result.Canvas.Brush.Color := clBlack;
    Result.Canvas.FillRect(0, 0, W, H);
    Result.Canvas.StretchDraw(Types.Rect((W - DW) div 2, (H - DH) div 2, (W - DW) div 2 + DW, (H - DH) div 2 + DH), Pic.Graphic);
  finally
    Pic.Free;
  end;
  if (CacheFile <> '') and (Result <> nil) then
  begin
    CacheOK := False;
    try
      ForceDirectories(ThumbCacheDir);
      PNG := TPortableNetworkGraphic.Create;
      try
        PNG.Assign(Result);
        PNG.SaveToFile(CacheFile);
        CacheOK := True;
      finally
        PNG.Free;
      end;
    except
      CacheOK := False;
    end;
    if CacheOK then EvictThumbCache;
  end;
end;

procedure TMainForm.UpdateCaptureLists;
var
  P: TGameProfile;
  Dir: string;
  Files, Exts: TStringList;
  i: Integer;
  Item: TListItem;
  Bmp: Graphics.TBitmap;
begin
  P := SelectedProfile;
  if FThumbs <> nil then
  begin
    for i := 0 to FThumbs.Count - 1 do
      Graphics.TBitmap(FThumbs[i]).Free;
    FThumbs.Clear;
  end;
  if FThumbFiles <> nil then FThumbFiles.Clear;
  SoundListView.Items.Clear;
  VideoListView.Items.Clear;
  lblScreenshotsInfo.Visible := False;
  lblSoundsInfo.Visible := False;
  lblVideosInfo.Visible := False;
  FCurrentCaptureDir := '';
  UpdateOpenFolderMenus;
  if P = nil then Exit;

  Dir := '';
  if Trim(P.CaptureDir) <> '' then
  begin
    Dir := P.ResolvePath(P.CaptureDir);
    if DirectoryExists(Dir) then
      FCurrentCaptureDir := Dir;
  end;

  // Screenshots (png, jpg, jpeg, gif, bmp)
  Exts := TStringList.Create;
  try
    Exts.Add('png'); Exts.Add('jpg'); Exts.Add('jpeg'); Exts.Add('gif'); Exts.Add('bmp');
    Files := CollectCaptureFiles(Dir, Exts);
    try
      for i := 0 to Files.Count - 1 do
      begin
        Bmp := MakeThumbnail(IncludeTrailingPathDelimiter(Dir) + Files[i]);
        if Bmp <> nil then
        begin
          FThumbs.Add(Bmp);
          FThumbFiles.Add(Files[i]);
        end;
      end;
    finally
      Files.Free;
    end;
  finally
    Exts.Free;
  end;
  lblScreenshotsInfo.Visible := FThumbs.Count = 0;
  // paintbox height by gallery rows (cell 176x140)
  if FThumbs.Count = 0 then
    ScreenshotPaint.Height := 200
  else
  begin
    i := ScreenshotScroll.ClientWidth div 176;
    if i < 1 then i := 1;
    ScreenshotPaint.Height := ((FThumbs.Count + i - 1) div i) * 140 + 8;
  end;
  // TPaintBox is a graphic control: use Repaint (synchronously) because Invalidate
  // after filling in FormShow seems to get lost before the first paint
  ScreenshotPaint.Repaint;

  // Sounds (wav, mp3, ogg, mid, midi)
  Exts := TStringList.Create;
  try
    Exts.Add('wav'); Exts.Add('mp3'); Exts.Add('ogg'); Exts.Add('mid'); Exts.Add('midi');
    Files := CollectCaptureFiles(Dir, Exts);
    try
      for i := 0 to Files.Count - 1 do
      begin
        Item := SoundListView.Items.Add;
        Item.Caption := Files[i];
      end;
    finally
      Files.Free;
    end;
  finally
    Exts.Free;
  end;
  lblSoundsInfo.Visible := SoundListView.Items.Count = 0;

  // Videos (avi, mpg, mpeg, wmv)
  Exts := TStringList.Create;
  try
    Exts.Add('avi'); Exts.Add('mpg'); Exts.Add('mpeg'); Exts.Add('wmv');
    Files := CollectCaptureFiles(Dir, Exts);
    try
      for i := 0 to Files.Count - 1 do
      begin
        Item := VideoListView.Items.Add;
        Item.Caption := Files[i];
      end;
    finally
      Files.Free;
    end;
  finally
    Exts.Free;
  end;
  lblVideosInfo.Visible := VideoListView.Items.Count = 0;
end;

{ Gallery: PaintBox draws thumbnails in columns of 176x140
  (GTK owner-draw ListBox/ListView is not called reliably, hence manually) }
procedure TMainForm.ScreenshotBoxPaint(Sender: TObject);
var
  i, Cols, Col, Row, X, Y: Integer;
  Bmp: Graphics.TBitmap;
  CapStart: Integer;
  Pnl: TPanel;
  Cnv: TCanvas;
begin
  Pnl := Sender as TPanel;
  Cnv := Pnl.Canvas;
  Cnv.Brush.Color := clWindow;
  Cnv.Font.Color := clWindowText;
  Cnv.FillRect(Pnl.ClientRect);

  if (FThumbs = nil) or (FThumbs.Count = 0) then Exit;
  Cols := Pnl.Width div 176;
  if Cols < 1 then Cols := 1;
  for i := 0 to FThumbs.Count - 1 do
  begin
    Col := i mod Cols;
    Row := i div Cols;
    X := 4 + Col * 176;
    Y := 4 + Row * 140;
    Bmp := Graphics.TBitmap(FThumbs[i]);
    Cnv.Draw(X + (160 - Bmp.Width) div 2, Y, Bmp);
    CapStart := X + (160 - Cnv.TextWidth(FThumbFiles[i])) div 2;
    if CapStart < X then CapStart := X;
    Cnv.TextOut(CapStart, Y + 104, FThumbFiles[i]);
  end;
end;

procedure TMainForm.ScreenshotMouseDown(Sender: TObject; Button: TMouseButton; Shift: TShiftState; X, Y: Integer);
begin
  FLastMouseX := X;
  FLastMouseY := Y;
end;

procedure TMainForm.ScreenshotMouseMove(Sender: TObject; Shift: TShiftState; X, Y: Integer);
begin
  FLastMouseX := X;
  FLastMouseY := Y;
end;

{ Oracle equivalent: CommonTools.OpenMediaFile + PlayVideoForm.
  Windows in our implementation: internal mediaplr.dll + ZMBV codec (InstallVideoCodec.exe)
  exists only on Windows; on Linux "internal" = first found
  vlc/mpv/ffplay/totem, "Default" = xdg-open, otherwise custom path. }
procedure TMainForm.PlayMediaFile(const AFileName, ASetting, AKind,
  AIniKey: string);

  function FindExeInPath(const AName: string): string;
  var
    PathEnv, Dir: string;
    i, Len: Integer;
    Sep: Char;
  begin
    Result := '';
{$IFDEF WINDOWS}
    Sep := ';';
{$ELSE}
    Sep := ':';
{$ENDIF}
    PathEnv := SysUtils.GetEnvironmentVariable('PATH');
    i := 1;
    while i <= Length(PathEnv) do
    begin
      Len := Pos(Sep, Copy(PathEnv, i, Length(PathEnv)));
      if Len = 0 then Len := Length(PathEnv) - i + 2;
      Dir := Copy(PathEnv, i, Len - 1);
      if Dir <> '' then
      begin
        if FileExists(Dir + PathDelim + AName) then
        begin
          Result := Dir + PathDelim + AName;
          Exit;
        end;
      end;
      i := i + Len;
    end;
  end;

var
  S, Player, Base: string;
  Proc: TProcess;
begin
  if not FileExists(AFileName) then
  begin
    ShowMessage(Format(LangStr('LazDFend', 'FileNotFound', '%s file not found:[13][10]%s'), [AKind, AFileName]));
    Exit;
  end;
  Player := '';
  S := '';
  Base := '';
  if PrgSetup <> nil then
  begin
    S := Trim(ASetting);
    Base := PrgSetup.BaseDir;
  end;
  if SameText(S, 'DEFAULT') then
  begin
    Player := FindExeInPath('xdg-open');
    if Player = '' then Player := FindExeInPath('vlc');
    if Player = '' then Player := FindExeInPath('mpv');
  end
  else if (S <> '') and not SameText(S, 'INTERNAL') then
  begin
    Player := MakeAbsPath(S, Base);
    if not FileExists(Player) then
    begin
      ShowMessage(Format(LangStr('LazDFend', 'PlayerNotFound', '%s player not found:[13][10]%s'), [AKind, Player]));
      Exit;
    end;
  end
  else
  begin
    Player := FindExeInPath('vlc');
    if Player = '' then Player := FindExeInPath('mpv');
    if Player = '' then Player := FindExeInPath('ffplay');
    if Player = '' then Player := FindExeInPath('totem');
  end;
  if Player = '' then
  begin
    ShowMessage(Format(LangStr('LazDFend', 'NoPlayerFoundInstallVlcMpvFfmpeg', 'No %s player found.[13][10]Install vlc/mpv/ffmpeg, or set a player path in Program options > Viewer programs.'), [LowerCase(AKind)]));
    Exit;
  end;
  Proc := TProcess.Create(nil);
  try
    {$IFDEF UNIX}
    { FPC 3.2 has no poRunAndFree: launch via a shell that detaches
      the player in the background, then wait only for the shell (the player is then reparented to init) }
    Proc.Executable := '/bin/sh';
    Proc.Parameters.Add('-c');
    Proc.Parameters.Add('nohup "$1" "$2" >/dev/null 2>&1 &');
    Proc.Parameters.Add('lazdfend-player');
    Proc.Parameters.Add(Player);
    Proc.Parameters.Add(AFileName);
    Proc.Options := [poWaitOnExit];
    {$ELSE}
    Proc.Executable := Player;
    Proc.Parameters.Add(AFileName);
    {$ENDIF}
    Proc.Execute;
    SetStatus(Format(LangStr('LazDFend', 'Playing', 'Playing %s: %s (%s)'), [LowerCase(AKind), ExtractFileName(AFileName), Player]));
  except
    on E: Exception do
      ShowMessage(Format(LangStr('LazDFend', 'CouldNotStartPlayer', 'Could not start %s player (%s): %s'), [LowerCase(AKind), Player, E.Message]));
  end;
end;

procedure TMainForm.PlayVideoFile(const AFileName: string);
var
  S: string;
begin
  S := '';
  if PrgSetup <> nil then S := PrgSetup.VideoPlayer;
  PlayMediaFile(AFileName, S, 'Video', 'VideoPlayer');
end;

procedure TMainForm.PlaySoundFile(const AFileName: string);
var
  S: string;
begin
  S := '';
  if PrgSetup <> nil then S := PrgSetup.SoundPlayer;
  PlayMediaFile(AFileName, S, 'Sound', 'SoundPlayer');
end;

procedure TMainForm.SoundDblClick(Sender: TObject);
begin
  if SoundListView.Selected = nil then Exit;
  PlaySoundFile(IncludeTrailingPathDelimiter(FCurrentCaptureDir) +
    SoundListView.Selected.Caption);
end;

procedure TMainForm.VideoDblClick(Sender: TObject);
begin
  if VideoListView.Selected = nil then Exit;
  PlayVideoFile(IncludeTrailingPathDelimiter(FCurrentCaptureDir) +
    VideoListView.Selected.Caption);
end;

procedure TMainForm.TestPlayVideoAsync(Data: PtrInt);
var
  j: Integer;
  P: TGameProfile;
  Dir: string;
  Exts, Files: TStringList;
begin
  Exts := TStringList.Create;
  try
    Exts.Add('avi'); Exts.Add('mpg'); Exts.Add('mpeg'); Exts.Add('wmv');
    for j := 0 to FProfiles.Count - 1 do
    begin
      P := TGameProfile(FProfiles[j]);
      if Trim(P.CaptureDir) = '' then Continue;
      Dir := P.ResolvePath(P.CaptureDir);
      Files := CollectCaptureFiles(Dir, Exts);
      try
        if Files.Count > 0 then
        begin
          PlayVideoFile(IncludeTrailingPathDelimiter(Dir) + Files[0]);
          Exit;
        end;
      finally
        Files.Free;
      end;
    end;
  finally
    Exts.Free;
  end;
  SetStatus(LangStr('LazDFend', 'TestPlayvideoNoProfileWithVideosFound', 'test-playvideo: no profile with videos found'));
end;

procedure TMainForm.TestDataReaderAsync(Data: PtrInt);
var
  NM, GN, DV, PB, YR, NT: string;
begin
  if ShowTGDBDataReader(Self, 'Doom', GetTempDir + 'lazdfend-tgdb-test/',
      NM, GN, DV, PB, YR, NT) then
    SetStatus(Format(LangStr('LazDFend', 'TestDatareader', 'test-datareader: %s | %s | %s | %s | %s'), [NM, GN, DV, PB, YR]))
  else
    SetStatus(LangStr('LazDFend', 'TestDatareaderCancelled', 'test-datareader: cancelled'));
end;

procedure TMainForm.TestCreateConfAsync(Data: PtrInt);
begin
  ShowCreateConfDialog(Self, FProfiles);
  SetStatus(LangStr('LazDFend', 'TestCreateconfDone', 'test-createconf done'));
end;

procedure TMainForm.TestExportListAsync(Data: PtrInt);
begin
  ShowExportListDialog(Self, FProfiles);
  SetStatus(LangStr('LazDFend', 'TestExportlistDone', 'test-exportlist done'));
end;

procedure TMainForm.ScreenshotDblClick(Sender: TObject);
var
  Files: TStringList;
  Cols, Col, Row, Idx, i: Integer;
begin
  if (FThumbs = nil) or (FThumbs.Count = 0) then Exit;
  Cols := ScreenshotPaint.Width div 176;
  if Cols < 1 then Cols := 1;
  Col := (FLastMouseX - 4) div 176;
  Row := (FLastMouseY - 4) div 140;
  if (Col < 0) or (Row < 0) then Exit;
  Idx := Row * Cols + Col;
  if (Idx < 0) or (Idx >= FThumbs.Count) then Exit;
  OpenScreenshotAt(Idx);
end;

procedure TMainForm.OpenScreenshotAt(AIdx: Integer);
var
  Files: TStringList;
  i: Integer;
begin
  if (AIdx < 0) or (FThumbFiles = nil) or (AIdx >= FThumbFiles.Count) then Exit;
  Files := TStringList.Create;
  try
    for i := 0 to FThumbFiles.Count - 1 do
      Files.Add(IncludeTrailingPathDelimiter(FCurrentCaptureDir) + FThumbFiles[i]);
    if (PrgSetup <> nil) and (Trim(PrgSetup.ImageViewer) <> '') and
       not SameText(Trim(PrgSetup.ImageViewer), 'INTERNAL') then
      PlayMediaFile(Files[AIdx], PrgSetup.ImageViewer, 'Image', 'ImageViewer')
    else if (PrgSetup <> nil) and PrgSetup.NonModalViewer then
      TViewImageForm.ShowImageModeless(Self, Files, AIdx)
    else
      TViewImageForm.ShowImage(Self, Files, AIdx);
  finally
    Files.Free;
  end;
end;

{ I5 batch 9: dynamic submenus (Additional program files,
  files in the program/data folder) - oracle MenuWork 3010+ and
  AddDirToMenu semantics }

function MaskAmp(const S: string): string;
var
  J: Integer;
begin
  J := Pos('&', S);
  if J = 0 then
  begin
    Result := S;
    Exit;
  end;
  Result := Copy(S, 1, J - 1);
  for J := J to Length(S) do
    if S[J] = '&' then
      Result := Result + '&&'
    else
      Result := Result + S[J];
end;

function UnmaskAmp(const S: string): string;
var
  i: Integer;
begin
  Result := '';
  i := 1;
  while i <= Length(S) do
  begin
    if S[i] = '&' then
    begin
      if i = Length(S) then
        Result := Result + ' '
      else if S[i + 1] = '&' then
      begin
        Result := Result + '&';
        Inc(i);
      end;
    end
    else
      Result := Result + S[i];
    Inc(i);
  end;
end;

procedure TMainForm.RebuildExtraFileMenus;
var
  P: TGameProfile;
  i, J: Integer;
  S: string;
  M: TMenuItem;
begin
  if (MenuRunExtraFile = nil) or (PopupRunExtraFile = nil) then Exit;
  while MenuRunExtraFile.Count > 0 do
    MenuRunExtraFile.Items[0].Free;
  while PopupRunExtraFile.Count > 0 do
    PopupRunExtraFile.Items[0].Free;
  MenuRunExtraFile.Visible := False;
  PopupRunExtraFile.Visible := False;
  P := SelectedProfile;
  if P = nil then Exit;
  if SameText(Trim(P.ProfileMode), 'ScummVM') then Exit;
  for i := 0 to 49 do
  begin
    S := Trim(P.ExtraPrgFile[i]);
    J := Pos(';', S);
    if (S = '') or (J = 0) then Continue;
    M := TMenuItem.Create(MenuRunExtraFile);
    M.Caption := MaskAmp(Copy(S, 1, J - 1));
    M.Tag := i;
    M.OnClick := @ExtraFileClick;
    MenuRunExtraFile.Add(M);
    M := TMenuItem.Create(PopupRunExtraFile);
    M.Caption := MaskAmp(Copy(S, 1, J - 1));
    M.Tag := i;
    M.OnClick := @ExtraFileClick;
    PopupRunExtraFile.Add(M);
    MenuRunExtraFile.Visible := True;
    PopupRunExtraFile.Visible := True;
  end;
end;

procedure TMainForm.ExtraFileClick(Sender: TObject);
var
  P: TGameProfile;
  Idx, J: Integer;
  S, ExeRel, Params: string;
  Err: string;
  ExeAbs: string;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  if ProfileIsScummVM(P) then Exit;
  Idx := TMenuItem(Sender).Tag;
  if ProfileIsWindows(P) then
  begin
    RunWindowsExtraFile(P, Idx);
    Exit;
  end;
  S := Trim(P.ExtraPrgFile[Idx]);
  J := Pos(';', S);
  if J = 0 then Exit;
  ExeRel := Trim(Copy(S, J + 1, MaxInt));
  Params := P.ExtraPrgFileParameter[Idx];
  if not LaunchExtraFileProfile(P, ExeRel, Params, Err) then
    ShowMessage(Err);
end;

function TMainForm.AddDirToMenu(const ADir: string; ADataFolder: Boolean;
  AMenu1, AMenu2: TMenuItem; ALevel: Integer): Boolean;
const
  DataFiles: array[0..14] of string = ('.TXT', '.DIZ', '.1ST', '.NFO',
    '.PDF', '.INI', '.HTM', '.HTML', '.BMP', '.JPG', '.JPEG', '.PNG',
    '.GIF', '.TIF', '.TIFF');
var
  Rec: TSearchRec;
  i, Count: Integer;
  B: Boolean;
  M1, M2, M: TMenuItem;
  S: string;
  DirN: string;

  procedure AddDots(AParent1, AParent2: TMenuItem);
  var
    D1, D2: TMenuItem;
    Bmp: Graphics.TBitmap;
  begin
    D1 := TMenuItem.Create(AParent1);
    D1.Caption := '(...)';
    D1.Tag := 2;
    Bmp := LoadDialogIconBitmap('table_multiple.gif');
    if Bmp <> nil then
    begin
      D1.Bitmap.Assign(Bmp);
      Bmp.Free;
    end;
    D1.OnClick := @OpenFolderFileClick;
    AParent1.Add(D1);
    D2 := TMenuItem.Create(AParent2);
    D2.Caption := '(...)';
    D2.Tag := 2;
    Bmp := LoadDialogIconBitmap('table_multiple.gif');
    if Bmp <> nil then
    begin
      D2.Bitmap.Assign(Bmp);
      Bmp.Free;
    end;
    D2.OnClick := @OpenFolderFileClick;
    AParent2.Add(D2);
  end;

  function NewItem(AParent: TMenuItem; const ACaption: string;
    ATag: Integer; const AGif: string): TMenuItem;
  var
    Bmp: Graphics.TBitmap;
  begin
    Result := TMenuItem.Create(AParent);
    Result.Caption := ACaption;
    Result.Tag := ATag;
    Result.OnClick := @OpenFolderFileClick;
    if AGif <> '' then
    begin
      Bmp := LoadDialogIconBitmap(AGif);
      if Bmp <> nil then
      begin
        Result.Bitmap.Assign(Bmp);
        Bmp.Free;
      end;
    end;
    AParent.Add(Result);
  end;

begin
  Result := False;
  DirN := IncludeTrailingPathDelimiter(ADir);

  { subfolders (max 20 + '(...)', depth < 2) }
  Count := 0;
  if FindFirst(DirN + '*', faAnyFile, Rec) = 0 then
  try
    repeat
      if ((Rec.Attr and faDirectory) = 0) or (Rec.Name = '.') or
         (Rec.Name = '..') then Continue;
      if Count = 20 then
      begin
        AddDots(AMenu1, AMenu2);
        Break;
      end;
      M1 := NewItem(AMenu1, MaskAmp(Rec.Name), 1, 'folder.gif');
      M2 := NewItem(AMenu2, MaskAmp(Rec.Name), 1, 'folder.gif');
      if ALevel < 2 then
        Result := Result or
          AddDirToMenu(DirN + Rec.Name, ADataFolder, M1, M2, ALevel + 1)
      else
      begin
        M := NewItem(M1, '(...)', 2, 'table_multiple.gif');
        M := NewItem(M2, '(...)', 2, 'table_multiple.gif');
      end;
      Inc(Count);
    until FindNext(Rec) <> 0;
  finally
    SysUtils.FindClose(Rec);
  end;

  { files: data folder = all; program folder = documents/images only }
  Count := 0;
  if FindFirst(DirN + '*', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Attr and faDirectory) <> 0 then Continue;
      if ADataFolder then
        B := True
      else
      begin
        S := UpperCase(ExtractFileExt(Rec.Name));
        B := False;
        for i := Low(DataFiles) to High(DataFiles) do
          if S = DataFiles[i] then
          begin
            B := True;
            Break;
          end;
      end;
      if not B then Continue;
      Result := True;
      if Count = 20 then
      begin
        AddDots(AMenu1, AMenu2);
        Break;
      end;
      NewItem(AMenu1, MaskAmp(Rec.Name), 1, 'page.gif');
      NewItem(AMenu2, MaskAmp(Rec.Name), 1, 'page.gif');
      Inc(Count);
    until FindNext(Rec) <> 0;
  finally
    SysUtils.FindClose(Rec);
  end;
end;

procedure TMainForm.RebuildFolderFileMenus;
var
  P: TGameProfile;
  Dir: string;
  Added: Boolean;
begin
  if (MenuProfileOpenFileInProgramFolder = nil) or
     (PopupOpenFileInProgramFolder = nil) or
     (MenuProfileOpenFileInDataFolder = nil) or
     (PopupOpenFileInDataFolder = nil) then Exit;
  while MenuProfileOpenFileInDataFolder.Count > 0 do
    MenuProfileOpenFileInDataFolder.Items[0].Free;
  while PopupOpenFileInDataFolder.Count > 0 do
    PopupOpenFileInDataFolder.Items[0].Free;
  while MenuProfileOpenFileInProgramFolder.Count > 0 do
    MenuProfileOpenFileInProgramFolder.Items[0].Free;
  while PopupOpenFileInProgramFolder.Count > 0 do
    PopupOpenFileInProgramFolder.Items[0].Free;
  MenuProfileOpenFileInDataFolder.Enabled := False;
  PopupOpenFileInDataFolder.Enabled := False;
  MenuProfileOpenFileInProgramFolder.Enabled := False;
  PopupOpenFileInProgramFolder.Enabled := False;

  P := SelectedProfile;
  if P = nil then Exit;

  Dir := '';
  if SameText(Trim(P.ProfileMode), 'ScummVM') then
    Dir := P.ResolvePath(P.ScummVMGamePath)
  else
    Dir := ExtractFilePath(P.ResolvePath(P.GameExe));
  if (Dir <> '') and DirectoryExists(Dir) then
  begin
    Added := AddDirToMenu(Dir, False,
      MenuProfileOpenFileInProgramFolder,
      PopupOpenFileInProgramFolder, 0);
    MenuProfileOpenFileInProgramFolder.Enabled := Added;
    PopupOpenFileInProgramFolder.Enabled := Added;
  end;

  if Trim(P.DataDir) <> '' then
  begin
    Dir := P.ResolvePath(P.DataDir);
    if DirectoryExists(Dir) then
    begin
      Added := AddDirToMenu(Dir, True,
        MenuProfileOpenFileInDataFolder,
        PopupOpenFileInDataFolder, 0);
      MenuProfileOpenFileInDataFolder.Enabled := Added;
      PopupOpenFileInDataFolder.Enabled := Added;
    end;
  end;
end;

procedure TMainForm.OpenFolderFileClick(Sender: TObject);
var
  M, Root: TMenuItem;
  Rel, Dir, Full, Ext: string;
  P: TGameProfile;
  Files: TStringList;

  function IsDataRoot(AItem: TMenuItem): Boolean;
  begin
    Result := (AItem = MenuProfileOpenFileInDataFolder) or
      (AItem = PopupOpenFileInDataFolder);
  end;

begin
  M := Sender as TMenuItem;
  if (M.Tag <> 1) and (M.Tag <> 2) then Exit;
  Rel := '';
  if M.Tag = 1 then Rel := UnmaskAmp(M.Caption);
  Root := M.Parent;
  while (Root <> nil) and
        (Root <> MenuProfileOpenFileInDataFolder) and
        (Root <> PopupOpenFileInDataFolder) and
        (Root <> MenuProfileOpenFileInProgramFolder) and
        (Root <> PopupOpenFileInProgramFolder) do
  begin
    if Rel = '' then
      Rel := UnmaskAmp(Root.Caption)
    else
      Rel := UnmaskAmp(Root.Caption) + PathDelim + Rel;
    Root := Root.Parent;
  end;
  if Root = nil then Exit;

  P := SelectedProfile;
  if P = nil then Exit;
  if IsDataRoot(Root) then
  begin
    if Trim(P.DataDir) = '' then Exit;
    Dir := IncludeTrailingPathDelimiter(P.ResolvePath(P.DataDir));
  end
  else
  begin
    if SameText(Trim(P.ProfileMode), 'ScummVM') then
      Dir := IncludeTrailingPathDelimiter(P.ResolvePath(P.ScummVMGamePath))
    else
      Dir := IncludeTrailingPathDelimiter(
        ExtractFilePath(P.ResolvePath(P.GameExe)));
  end;
  if not DirectoryExists(Dir) then Exit;
  Full := Dir + Rel;

  if M.Tag = 2 then
  begin
    OpenFolderPath(Full);
    Exit;
  end;
  if DirectoryExists(Full) then
  begin
    OpenFolderPath(Full);
    Exit;
  end;

  Ext := UpperCase(ExtractFileExt(Full));
  if (Ext = '.JPG') or (Ext = '.JPEG') or (Ext = '.PNG') or
     (Ext = '.GIF') or (Ext = '.BMP') then
  begin
    Files := TStringList.Create;
    try
      Files.Add(Full);
      TViewImageForm.ShowImage(Self, Files, 0);
    finally
      Files.Free;
    end;
  end
  else if (Ext = '.TXT') or (Ext = '.NFO') or (Ext = '.DIZ') or
          (Ext = '.1ST') or (Ext = '.INI') then
  begin
    if not OpenFileInTextEditor(Full) then
      ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheFileInA', 'Could not open the file in a text editor.'));
  end
  else if (Ext = '.WAV') or (Ext = '.MP3') or (Ext = '.OGG') or
          (Ext = '.MID') or (Ext = '.MIDI') then
    PlaySoundFile(Full)
  else if (Ext = '.AVI') or (Ext = '.MPG') or (Ext = '.MPEG') or
          (Ext = '.WMV') or (Ext = '.ASF') then
    PlayVideoFile(Full)
  else
    OpenPathInShell(Full);
end;

procedure TMainForm.RebuildWWWMenus;
var
  P: TGameProfile;
  Names, Links: TStringList;
  i: Integer;
  EditCap: string;
begin
  if (MenuProfileWWW = nil) or (PopupWWW = nil) then Exit;
  P := SelectedProfile;
  Names := TStringList.Create;
  Links := TStringList.Create;
  try
    if P <> nil then
      for i := 1 to 9 do
        if Trim(P.WWWLinks[i]) <> '' then
        begin
          Names.Add(P.WWWNames[i]);
          Links.Add(P.WWWLinks[i]);
        end;
    EditCap := LangStr('Menu', 'Profile.SearchGame.EditLinks', 'Edit links');
    RebuildLinkMenu(MenuProfileWWW, Names, Links, @WWWLinkClick, True,
      EditCap, 'pencil.gif');
    RebuildLinkMenu(PopupWWW, Names, Links, @WWWLinkClick, False,
      EditCap, 'pencil.gif');
    MenuProfileWWW.Enabled := P <> nil;
    PopupWWW.Enabled := P <> nil;
  finally
    Names.Free;
    Links.Free;
  end;
end;

procedure TMainForm.RebuildSearchMenus;
var
  P: TGameProfile;
  EditCap: string;
begin
  if (MenuProfileSearchGame = nil) or (PopupSearchGame = nil) then Exit;
  if FSearchNames = nil then Exit;
  P := SelectedProfile;
  EditCap := LangStr('Menu', 'Profile.SearchGame.EditLinks', 'Edit links');
  RebuildLinkMenu(MenuProfileSearchGame, FSearchNames, FSearchLinks,
    @SearchLinkClick, False, EditCap, 'pencil.gif');
  RebuildLinkMenu(PopupSearchGame, FSearchNames, FSearchLinks,
    @SearchLinkClick, False, EditCap, 'pencil.gif');
  MenuProfileSearchGame.Enabled := P <> nil;
  PopupSearchGame.Enabled := P <> nil;
end;

procedure TMainForm.WWWLinkClick(Sender: TObject);
var
  P: TGameProfile;
  Nm, Lk: TStringList;
  i: Integer;
  S: string;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  if TMenuItem(Sender).Tag = 2 then
  begin
    Nm := TStringList.Create;
    Lk := TStringList.Create;
    try
      for i := 1 to 9 do
      begin
        Nm.Add(P.WWWNames[i]);
        Lk.Add(P.WWWLinks[i]);
      end;
      if EditLinksDialog(Self, Nm, Lk, True) then
      begin
        for i := 1 to 9 do
        begin
          P.WWWNames[i] := Nm[i - 1];
          P.WWWLinks[i] := Lk[i - 1];
        end;
        SaveProfileQuiet(P);
        RebuildWWWMenus;
      end;
    finally
      Nm.Free;
      Lk.Free;
    end;
    Exit;
  end;
  S := Trim(TMenuItem(Sender).Hint);
  if S = '' then Exit;
  if (Copy(UpperCase(S), 1, 7) <> 'HTTP://') and
     (Copy(UpperCase(S), 1, 8) <> 'HTTPS://') then
    S := 'http://' + S;
  if not OpenURL(S) then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheBrowser', 'Could not open the browser.'));
end;

procedure TMainForm.SearchLinkClick(Sender: TObject);
var
  P: TGameProfile;
begin
  P := SelectedProfile;
  if P = nil then Exit;
  if TMenuItem(Sender).Tag = 2 then
  begin
    if EditLinksDialog(Self, FSearchNames, FSearchLinks, False) then
    begin
      SaveSearchLinks(FSearchNames, FSearchLinks);
      RebuildSearchMenus;
    end;
    Exit;
  end;
  if not OpenLinkURL(TMenuItem(Sender).Hint, P.Name) then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheBrowser', 'Could not open the browser.'));
end;

procedure TMainForm.RebuildOldGamesMenu;
begin
  if MenuHelpAbandonware = nil then Exit;
  if FOldNames = nil then Exit;
  RebuildLinkMenu(MenuHelpAbandonware, FOldNames, FOldLinks,
    @OldGamesLinkClick, False,
    LangStr('Menu', 'Profile.SearchGame.EditLinks', 'Edit links'),
    'pencil.gif');
end;

procedure TMainForm.OldGamesLinkClick(Sender: TObject);
var
  S: string;
begin
  if TMenuItem(Sender).Tag = 2 then
  begin
    if EditLinksDialog(Self, FOldNames, FOldLinks, False) then
    begin
      SaveLinkFile('Links.txt', FOldNames, FOldLinks);
      RebuildOldGamesMenu;
    end;
    Exit;
  end;
  S := Trim(TMenuItem(Sender).Hint);
  if S = '' then Exit;
  if not FOldGamesInfoShown then
  begin
    FOldGamesInfoShown := True;
    ShowMessage(LangStr('Messages', 'AbandonwareInfo',
      'The website you want to open does not belong to the Laz-D-Fend project.'));
  end;
  if (Copy(UpperCase(S), 1, 7) <> 'HTTP://') and
     (Copy(UpperCase(S), 1, 8) <> 'HTTPS://') then
    S := 'http://' + S;
  if not OpenURL(S) then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheBrowser', 'Could not open the browser.'));
end;

procedure TMainForm.ScummVMGamesListClick(Sender: TObject);
var
  Descs: TStringList;
  Err: string;
  F: TForm;
  Bottom: TPanel;
  Lst: TListBox;
  Btn: TBitBtn;
begin
  Descs := TStringList.Create;
  try
    if not GetScummVMGamesDescriptions(Descs, Err) then
    begin
      ShowMessage(Err);
      Exit;
    end;
    Descs.Sort;
    F := TForm.Create(Self);
    try
      F.Caption := LangStr('Menu', 'Help.ScummVM.GamesList.Caption',
        'List of supported games');
      F.BorderStyle := bsDialog;
      F.Position := poScreenCenter;
      F.Width := 560;
      F.Height := 420;
      Bottom := TPanel.Create(F);
      Bottom.Parent := F;
      Bottom.Align := alBottom;
      Bottom.Height := 44;
      Bottom.BevelOuter := bvNone;
      Lst := TListBox.Create(F);
      Lst.Parent := F;
      Lst.Align := alClient;
      Lst.Items.Assign(Descs);
      Btn := TBitBtn.Create(F);
      Btn.Parent := Bottom;
      Btn.Align := alRight;
      Btn.BorderSpacing.Around := 7;
      Btn.Width := 104;
      Btn.Caption := LangStr('Global', 'Close', 'Close');
      Btn.ModalResult := mrOk;
      SetBtnGlyph(Btn, 'door_in.gif');
      F.ShowModal;
    finally
      F.Free;
    end;
  finally
    Descs.Free;
  end;
end;

type
  TDOSBoxOutputTestForm = class(TForm)
  private
    FGrid: TStringGrid;
    FBtnTest: TBitBtn;
    FTempDir: string;
    FProfilesParent: string;
    procedure TestClick(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    function SingleCheckImpl(const ARenderer: string;
      AFullscreen: Boolean): Boolean;
  public
    procedure BuildUI(ARenderers: TStringList);
  end;

function TDOSBoxOutputTestForm.SingleCheckImpl(const ARenderer: string;
  AFullscreen: Boolean): Boolean;
var
  P: TGameProfile;
  Err, OutFile, FoundFile: string;
  Waited: Integer;
  FS: TFileStream;
  Rec: TSearchRec;
begin
  Result := False;
  OutFile := FTempDir + 'Output.txt';
  SysUtils.DeleteFile(OutFile);
  P := TGameProfile.Create;
  try
    P.BaseDir := FProfilesParent;
    P.Output := ARenderer;
    P.Fullscreen := AFullscreen;
    P.Mounts.Add(IncludeTrailingPathDelimiter(FTempDir) + ';Drive;C;false');
    P.Autoexec := 'dir' + LineEnding + 'dir > C:\\Output.txt' +
      LineEnding + 'exit';
    if not LaunchProfile(P, Err) then Exit;
    Waited := 0;
    while DOSBoxProcessActive and (Waited < 10000) do
    begin
      Sleep(100);
      Application.ProcessMessages;
      Inc(Waited, 100);
    end;
    if DOSBoxProcessActive then
    begin
      TerminateLastDOSBoxProcess;
      Sleep(300);
    end
    else
    begin
      { DOSBox creates OUTPUT.TXT (uppercase) - on Linux that is
        a different file from Output.txt, so we search case-insensitively }
      FoundFile := '';
      if FindFirst(IncludeTrailingPathDelimiter(FTempDir) + '*',
          faAnyFile, Rec) = 0 then
      try
        repeat
          if SameText(Rec.Name, 'Output.txt') then
          begin
            FoundFile := IncludeTrailingPathDelimiter(FTempDir) + Rec.Name;
            Break;
          end;
        until FindNext(Rec) <> 0;
      finally
        SysUtils.FindClose(Rec);
      end;
      Result := FoundFile <> '';
      if Result then
        OutFile := FoundFile;
    end;
    if Result then
    begin
      FS := TFileStream.Create(OutFile, fmOpenRead);
      try
        Result := FS.Size > 0;
      finally
        FS.Free;
      end;
    end;
    SysUtils.DeleteFile(OutFile);
  finally
    P.Free;
  end;
end;

procedure TDOSBoxOutputTestForm.TestClick(Sender: TObject);
var
  r: Integer;
  B1, B2: Boolean;
begin
  FBtnTest.Enabled := False;
  try
    for r := 1 to FGrid.RowCount - 1 do
    begin
      B1 := SingleCheckImpl(FGrid.Cells[0, r], False);
      if B1 then
        FGrid.Cells[1, r] := LangStr('DOSBoxOutputTest', 'Test.Passed', 'working')
      else
        FGrid.Cells[1, r] := LangStr('DOSBoxOutputTest', 'Test.Failed', 'failed');
      B2 := SingleCheckImpl(FGrid.Cells[0, r], True);
      if B2 then
        FGrid.Cells[2, r] := LangStr('DOSBoxOutputTest', 'Test.Passed', 'working')
      else
        FGrid.Cells[2, r] := LangStr('DOSBoxOutputTest', 'Test.Failed', 'failed');
      Application.ProcessMessages;
    end;
  finally
    FBtnTest.Enabled := True;
  end;
end;

procedure TDOSBoxOutputTestForm.HelpClick(Sender: TObject);
begin
  if Owner is TMainForm then
    TMainForm(Owner).OpenHelpPage('RunDOSBoxOutputTest.html');
end;

procedure TDOSBoxOutputTestForm.BuildUI(ARenderers: TStringList);
var
  Btn: TBitBtn;
  i: Integer;
begin
  Caption := LangStr('DOSBoxOutputTest', 'Caption', 'DOSBox output methods test');
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  Width := 560;
  Height := 380;
  FTempDir := GetTempDir;
  with TLabel.Create(Self) do
  begin
    Parent := Self;
    Left := 12;
    Top := 10;
    Width := 532;
    Height := 36;
    WordWrap := True;
    Caption := LangStr('DOSBoxOutputTest', 'Info',
      'Using this function you can check which DOSBox output methods are supported by your graphics driver.');
  end;
  FGrid := TStringGrid.Create(Self);
  FGrid.Parent := Self;
  FGrid.Left := 12;
  FGrid.Top := 54;
  FGrid.Width := 532;
  FGrid.Height := 240;
  FGrid.ColCount := 3;
  FGrid.RowCount := ARenderers.Count + 1;
  FGrid.FixedRows := 1;
  FGrid.Columns[0].Width := 140;
  FGrid.Columns[1].Width := 190;
  FGrid.Columns[2].Width := 190;
  FGrid.Cells[0, 0] := LangStr('GameSetup', 'Render', 'Render');
  FGrid.Cells[1, 0] := LangStr('DOSBoxOutputTest', 'Window', 'Window');
  FGrid.Cells[2, 0] := LangStr('DOSBoxOutputTest', 'Fullscreen', 'Fullscreen');
  for i := 0 to ARenderers.Count - 1 do
  begin
    FGrid.Cells[0, i + 1] := ARenderers[i];
    FGrid.Cells[1, i + 1] := LangStr('DOSBoxOutputTest', 'Test.NotChecked', 'not checked');
    FGrid.Cells[2, i + 1] := LangStr('DOSBoxOutputTest', 'Test.NotChecked', 'not checked');
  end;
  FBtnTest := TBitBtn.Create(Self);
  FBtnTest.Parent := Self;
  FBtnTest.Left := 12;
  FBtnTest.Top := 306;
  FBtnTest.Width := 140;
  FBtnTest.Height := 30;
  FBtnTest.Caption := LangStr('DOSBoxOutputTest', 'Test.Start', 'Start test');
  FBtnTest.OnClick := @TestClick;
  SetBtnGlyph(FBtnTest, 'accept.gif');
  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 252;
  Btn.Top := 306;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Help', 'Help');
  Btn.OnClick := @HelpClick;
  SetBtnGlyph(Btn, 'icon_info.gif');
  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 440;
  Btn.Top := 306;
  Btn.Width := 104;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Close', 'Close');
  Btn.ModalResult := mrOk;
  SetBtnGlyph(Btn, 'door_in.gif');
end;

procedure TMainForm.DosBoxOutputTestClick(Sender: TObject);
var
  F: TDOSBoxOutputTestForm;
  Renderers: TStringList;
begin
  EnsureConfOpt;
  Renderers := TStringList.Create;
  try
    SplitCommaList(ConfOpt.GetList('Render'), Renderers);
    F := TDOSBoxOutputTestForm.CreateNew(Self);
    try
      F.FProfilesParent :=
        ExtractFilePath(ExcludeTrailingPathDelimiter(FProfilesDir));
      F.BuildUI(Renderers);
      F.ShowModal;
    finally
      F.Free;
    end;
  finally
    Renderers.Free;
  end;
end;

procedure TMainForm.GamesSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
var
  P: TGameProfile;
begin
  if not Selected then
  begin
    UpdateOpenFolderMenus;
    Exit;
  end;
  P := SelectedProfile;
  if P = nil then
  begin
    UpdateOpenFolderMenus;
    Exit;
  end;
  StatusBar.Panels[1].Text := P.Name + ' (' + IntToStr(P.Year) + ') - ' + P.GameExe;
  FUpdatingNotes := True;
  try
    NotesMemo.Text := P.Notes;
  finally
    FUpdatingNotes := False;
  end;
  UpdateCaptureLists;
  RebuildExtraFileMenus;
  RebuildFolderFileMenus;
  RebuildWWWMenus;
  RebuildSearchMenus;
end;

procedure TMainForm.GamesDblClick(Sender: TObject);
begin
  RunClick(Sender);
end;

procedure TMainForm.NotesExit(Sender: TObject);
var
  P: TGameProfile;
begin
  if FUpdatingNotes then Exit;
  P := SelectedProfile;
  if P <> nil then
  begin
    P.Notes := NotesMemo.Text;
    SaveProfileQuiet(P);
  end;
end;

{ Notes toolbar (oracle GameNotesToolBar: Cut/Copy/Paste/Undo) }
procedure TMainForm.NotesCutClick(Sender: TObject);
begin
  NotesMemo.CutToClipboard;
end;

procedure TMainForm.NotesCopyClick(Sender: TObject);
begin
  NotesMemo.CopyToClipboard;
end;

procedure TMainForm.NotesPasteClick(Sender: TObject);
begin
  NotesMemo.PasteFromClipboard;
end;

procedure TMainForm.NotesUndoClick(Sender: TObject);
begin
  NotesMemo.Undo;
end;

procedure TMainForm.ViewMenubarClick(Sender: TObject);
begin
  TMenuItem(Sender).Checked := not TMenuItem(Sender).Checked;
  if TMenuItem(Sender).Checked then Menu := MainMenu1 else Menu := nil;
  if PrgSetup <> nil then
  begin
    PrgSetup.ShowMainMenu := TMenuItem(Sender).Checked;
    PrgSetup.Save;
  end;
end;

procedure TMainForm.ViewToolbarClick(Sender: TObject);
begin
  TMenuItem(Sender).Checked := not TMenuItem(Sender).Checked;
  PanelTop.Visible := TMenuItem(Sender).Checked;
  if PrgSetup <> nil then
  begin
    PrgSetup.ShowToolbar := TMenuItem(Sender).Checked;
    PrgSetup.Save;
  end;
end;

procedure TMainForm.ViewTreeClick(Sender: TObject);
begin
  TMenuItem(Sender).Checked := not TMenuItem(Sender).Checked;
  PanelLeft.Visible := TMenuItem(Sender).Checked;
  SplitterLeft.Visible := TMenuItem(Sender).Checked;
  if PrgSetup <> nil then
  begin
    PrgSetup.ShowFilterTree := TMenuItem(Sender).Checked;
    PrgSetup.Save;
  end;
end;

procedure TMainForm.ViewCaptureClick(Sender: TObject);
begin
  TMenuItem(Sender).Checked := not TMenuItem(Sender).Checked;
  CapturePageControl.Visible := TMenuItem(Sender).Checked;
  SplitterHor.Visible := TMenuItem(Sender).Checked;
end;

procedure TMainForm.ViewSearchClick(Sender: TObject);
begin
  TMenuItem(Sender).Checked := not TMenuItem(Sender).Checked;
  if PrgSetup <> nil then
  begin
    PrgSetup.ShowSearchBox := TMenuItem(Sender).Checked;
    PrgSetup.Save;
  end;
  RelayoutToolbarButtons;
end;

procedure TMainForm.ViewExtraInfoClick(Sender: TObject);
begin
  PrgSetup.ShowExtraInfo := not PrgSetup.ShowExtraInfo;
  MenuViewExtraInfo.Checked := PrgSetup.ShowExtraInfo;
  ApplyGamesColumns;
  RefreshList;
end;

procedure TMainForm.ViewTooltipsClick(Sender: TObject);
begin
  PrgSetup.TooltipsInGamesList := not PrgSetup.TooltipsInGamesList;
  MenuViewTooltips.Checked := PrgSetup.TooltipsInGamesList;
  GamesListView.ShowHint := PrgSetup.TooltipsInGamesList;
end;

{ Tooltip over the list (oracle ListViewInfoTip): name, known fields,
  WWW/License, first NoteLinesInTooltips lines of the note, DataDirInfo }
procedure TMainForm.AppShowHint(var HintStr: string; var CanShow: Boolean;
  var HintInfo: THintInfo);
var
  Pt: TPoint;
  Item: TListItem;
  P: TGameProfile;
  S, WWWName, WWWVal, Lic: string;
  Lines: TStringList;
  MaxNotes, Lim, i: Integer;
begin
  if (HintInfo.HintControl <> GamesListView) or (PrgSetup = nil) or
     (not PrgSetup.TooltipsInGamesList) then Exit;
  Pt := GamesListView.ScreenToClient(HintInfo.CursorPos);
  Item := GamesListView.GetItemAt(Pt.X, Pt.Y);
  if (Item = nil) or (Item.Data = nil) then
  begin
    CanShow := False;
    Exit;
  end;
  P := TGameProfile(Item.Data);
  HintStr := P.Name;
  if P.Genre <> '' then HintStr := HintStr + LineEnding + 'Genre: ' + P.Genre;
  if P.Developer <> '' then HintStr := HintStr + LineEnding + 'Developer: ' + P.Developer;
  if P.Publisher <> '' then HintStr := HintStr + LineEnding + 'Publisher: ' + P.Publisher;
  if P.Year > 0 then HintStr := HintStr + LineEnding + 'Year: ' + IntToStr(P.Year);
  if P.Language <> '' then HintStr := HintStr + LineEnding + 'Language: ' + P.Language;
  WWWVal := P.IniReadString('ExtraInfo', 'WWW', '');
  WWWName := P.IniReadString('ExtraInfo', 'WWWName', '');
  if Trim(WWWVal) <> '' then
  begin
    if Trim(WWWName) = '' then WWWName := 'WWW';
    HintStr := HintStr + LineEnding + WWWName + ': ' + WWWVal;
  end;
  Lic := P.IniReadString('ExtraInfo', 'License', '');
  if Trim(Lic) <> '' then HintStr := HintStr + LineEnding + 'License: ' + Lic;
  MaxNotes := PrgSetup.NoteLinesInTooltips;
  if MaxNotes < 1 then MaxNotes := 1;
  if MaxNotes > 100 then MaxNotes := 100;
  if Trim(P.Notes) <> '' then
  begin
    Lines := TStringList.Create;
    try
      Lines.Text := P.Notes;
      if Lines.Count > 0 then
      begin
        HintStr := HintStr + LineEnding;
        Lim := MaxNotes;
        if Lim > Lines.Count then Lim := Lines.Count;
        for i := 0 to Lim - 1 do
          HintStr := HintStr + LineEnding + Lines[i];
      end;
    finally
      Lines.Free;
    end;
  end;
  S := Trim(P.DataDir);
  if S <> '' then
    HintStr := HintStr + LineEnding + LineEnding +
      'This game has a data folder with additional files (manuals etc.).';
  CanShow := HintStr <> '';
end;

procedure TMainForm.TreePopupSetupClick(Sender: TObject);
begin
  FSetupInitialPage := 'Games list tree';
  SetupClick(Self);
end;

procedure TMainForm.ToolbarPopupPopup(Sender: TObject);
begin
  if ToolbarPopShowMenubar <> nil then
    ToolbarPopShowMenubar.Checked :=
      (PrgSetup <> nil) and PrgSetup.ShowMainMenu;
end;

procedure TMainForm.ToolbarPopSetupButtonsClick(Sender: TObject);
begin
  FSetupInitialPage := 'Toolbar';
  SetupClick(Self);
end;

procedure TMainForm.ToolbarPopSetupIconSetClick(Sender: TObject);
begin
  FSetupInitialPage := 'User interface';
  SetupClick(Self);
end;

procedure TMainForm.ViewModeClick(Sender: TObject);
begin
  if PrgSetup = nil then Exit;
  case TMenuItem(Sender).Tag of
    0: PrgSetup.ILVS := 'SimpleListNoIcons';
    1: PrgSetup.ILVS := 'SimpleList';
    2: PrgSetup.ILVS := 'ListNoIcons';
    3: PrgSetup.ILVS := 'List';
    4: PrgSetup.ILVS := 'SmallIcons';
    5: PrgSetup.ILVS := 'Icons';
  else
    PrgSetup.ILVS := 'Screenshots';
  end;
  ApplyGamesListAppearance;
end;

{ Quick starter (oracle QuickStartFormUnit): non-modal window; clicking
  the menu item again closes it. }
procedure TMainForm.ViewQuickStarterClick(Sender: TObject);
var
  Q: TQuickStartForm;
begin
  if FQuickStartForm <> nil then
  begin
    FQuickStartForm.Close;
    FQuickStartForm := nil;
    MenuViewQuickStarter.Checked := False;
    Exit;
  end;
  Q := TQuickStartForm.Create(Self);
  Q.OnAddProfile := @QuickStartAddProfile;
  Q.OnPlayMedia := @QuickStartPlayMedia;
  Q.OnMenuCloseNotify := @QuickStartCloseNotify;
  Q.Show;
  FQuickStartForm := Q;
  MenuViewQuickStarter.Checked := True;
end;

procedure TMainForm.QuickStartAddProfile(Sender: TObject;
  const FileName: string; WindowsProfile, UseWizard: Boolean);
var
  Rel: string;
begin
  if UseWizard then
    AddWizardForFile(FileName)
  else
  begin
    Rel := MakeRelPath(FileName, PrgSetup.BaseDir);
    if WindowsProfile then
      AddProfile(Rel, 'Windows', -1)
    else
      AddProfile(Rel, '', -1);
  end;
end;

procedure TMainForm.QuickStartPlayMedia(Sender: TObject;
  const FileName: string; IsVideo: Boolean);
begin
  if IsVideo then PlayVideoFile(FileName) else PlaySoundFile(FileName);
end;

procedure TMainForm.QuickStartCloseNotify(Sender: TObject);
begin
  FQuickStartForm := nil;
  if MenuViewQuickStarter <> nil then MenuViewQuickStarter.Checked := False;
end;

procedure TMainForm.RefreshViewModeChecks;
var
  Cur: string;

  procedure Chk(AItem: TMenuItem; const AMode: string);
  begin
    if AItem <> nil then
      AItem.Checked := SameText(Cur, AMode);
  end;

begin
  if PrgSetup = nil then Exit;
  Cur := Trim(PrgSetup.ILVS);
  Chk(MenuViewSimpleListNoIcons, 'SimpleListNoIcons');
  Chk(MenuViewSimpleList, 'SimpleList');
  Chk(MenuViewListNoIcons, 'ListNoIcons');
  Chk(MenuViewReport, 'List');
  Chk(MenuViewSmallIcons, 'SmallIcons');
  Chk(MenuViewIcons, 'Icons');
  Chk(MenuViewScreenshots, 'Screenshots');
  Chk(PopupViewSimpleListNoIcons, 'SimpleListNoIcons');
  Chk(PopupViewSimpleList, 'SimpleList');
  Chk(PopupViewListNoIcons, 'ListNoIcons');
  Chk(PopupViewReport, 'List');
  Chk(PopupViewSmallIcons, 'SmallIcons');
  Chk(PopupViewIcons, 'Icons');
  Chk(PopupViewScreenshots, 'Screenshots');
end;

procedure TMainForm.RunDosBoxClick(Sender: TObject);
var
  Err: string;
begin
  if LaunchDOSBoxPlain([], Err) then
    SetStatus(LangStr('LazDFend', 'DOSBoxStarted', 'DOSBox started'))
  else
    ShowMessage(Err);
end;

procedure TMainForm.RunDosBoxKeymapperClick(Sender: TObject);
var
  Err: string;
begin
  if LaunchDOSBoxPlain(['-startmapper'], Err) then
    SetStatus(LangStr('LazDFend', 'DOSBoxKeymapperStarted', 'DOSBox keymapper started'))
  else
    ShowMessage(Err);
end;

procedure TMainForm.OpenDosBoxConfClick(Sender: TObject);
var
  Dir, F: string;
  i: Integer;
  Cands: TStringList;
begin
  Dir := ExtractFilePath(FindDOSBox);
  Cands := TStringList.Create;
  try
    Cands.Add('DOSBOX.CONF');
    Cands.Add('dosbox.conf');
    for i := 0 to Cands.Count - 1 do
    begin
      F := Dir + Cands[i];
      if FileExists(F) then
      begin
        if not OpenFileInTextEditor(F) then
          ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheDOSBoxConfigurationFile', 'Could not open the DOSBox configuration file in a text editor.'));
        Exit;
      end;
    end;
  finally
    Cands.Free;
  end;
  ShowMessage(Format(LangStr('LazDFend', 'DOSBoxConfigurationFileNotFoundIn', 'DOSBox configuration file not found in:[13][10]%s'), [Dir]));
end;

procedure TMainForm.OpenScummVMConfClick(Sender: TObject);
var
  IniFile: string;
begin
  IniFile := ScummVMDefaultIniPath;
  if (IniFile = '') or not FileExists(IniFile) then
  begin
    ShowMessage(LangStr('LazDFend', 'ScummVMConfigurationFileNotFound', 'ScummVM configuration file not found.'));
    Exit;
  end;
  if not OpenFileInTextEditor(IniFile) then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheScummVMConfigurationFile', 'Could not open the ScummVM configuration file in a text editor.'));
end;

procedure TMainForm.ViewHistoryClick(Sender: TObject);
begin
  ShowHistoryDialog(Self);
end;

procedure TMainForm.OpenGamesFolderClick(Sender: TObject);
begin
  if PrgSetup = nil then Exit;
  OpenFolderPath(MakeAbsPath(PrgSetup.GamesDir, PrgSetup.BaseDir));
end;

procedure TMainForm.MenuHelpIntroductionClick(Sender: TObject);
begin
  OpenHelpPage('Introduction.html');
end;

procedure TMainForm.MenuHelpGetGamesClick(Sender: TObject);
begin
  OpenHelpPage('HelpGetGames.html');
end;

procedure TMainForm.MenuHelpAddingGamesClick(Sender: TObject);
begin
  OpenHelpPage('Introduction2.html');
end;

procedure TMainForm.MenuHelpHomepageClick(Sender: TObject);
begin
  if not OpenURL('http://dfendreloaded.sourceforge.net/') then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheBrowser', 'Could not open the browser.'));
end;

{ Oracle Help > Forum (MenuWork 6009): opens the local help
  page HelpForum.html (contains a link to the Vogons topic), like the
  other Help items via OpenHelpPage. }
procedure TMainForm.MenuHelpForumClick(Sender: TObject);
begin
  OpenHelpPage('HelpForum.html');
end;

procedure TMainForm.HelpOpenURLClick(Sender: TObject);
var
  URL: string;
begin
  URL := '';
  case TMenuItem(Sender).Tag of
    1: URL := 'http://www.dosbox.com/wiki/';
    2: URL := 'http://www.dosbox.com/wiki/Commands';
    3: URL := 'http://www.dosbox.com/wiki/Special_Keys';
    4: URL := 'http://www.dosbox.com/';
    5: URL := 'http://www.dosbox.com/comp_list.php?letter=a';
    6: URL := 'http://pain.scene.org/service_dosbox.php';
  end;
  if (URL = '') or not OpenURL(URL) then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheBrowser', 'Could not open the browser.'));
end;

procedure TMainForm.HelpDosBoxManualClick(Sender: TObject);
var
  F: string;
begin
  F := FindProgramDir + 'DOSBoxStaging' + PathDelim + 'README';
  if FileExists(F) then
  begin
    if not OpenFileInTextEditor(F) then
      ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheDOSBoxManualIn', 'Could not open the DOSBox manual in a text editor.'));
    Exit;
  end;
  ShowMessage(Format(LangStr('LazDFend', 'DOSBoxManualNotFound', 'DOSBox manual not found:[13][10]%s'), [F]));
end;

procedure TMainForm.HelpDosBoxIntroClick(Sender: TObject);
var
  Err: string;
  Cmd: string;
begin
  Cmd := '-c';
  if TMenuItem(Sender).Tag = 2 then
    Cmd := Cmd + ' intro special'
  else
    Cmd := Cmd + ' intro';
  if not LaunchDOSBoxPlain(['-c', Copy(Cmd, 4, MaxInt)], Err) then
    ShowMessage(Err);
end;

procedure TMainForm.HelpScummVMManualClick(Sender: TObject);
var
  F: string;
begin
  F := '';
  if (PrgSetup <> nil) and (Trim(PrgSetup.ScummVMPath) <> '') then
    F := IncludeTrailingPathDelimiter(
      MakeAbsPath(PrgSetup.ScummVMPath, PrgSetup.BaseDir)) + 'Readme.txt';
  if (F <> '') and FileExists(F) then
  begin
    if not OpenFileInTextEditor(F) then
      ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheScummVMReadmeIn', 'Could not open the ScummVM readme in a text editor.'));
    Exit;
  end;
  if not OpenURL('http://www.scummvm.org/documentation.php') then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheBrowser', 'Could not open the browser.'));
end;

procedure TMainForm.HelpScummVMFAQClick(Sender: TObject);
begin
  if not OpenURL('http://www.scummvm.org/faq.php') then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheBrowser', 'Could not open the browser.'));
end;

procedure TMainForm.HelpScummVMHomepageClick(Sender: TObject);
begin
  if not OpenURL('http://www.scummvm.org/') then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheBrowser', 'Could not open the browser.'));
end;

procedure TMainForm.HelpScummVMCompatClick(Sender: TObject);
begin
  if not OpenURL('http://www.scummvm.org/compatibility.php') then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheBrowser', 'Could not open the browser.'));
end;

procedure TMainForm.StatisticsClick(Sender: TObject);
var
  St, Names: TStringList;
  i, Idx, Cnt: Integer;
  G, Tok, S: string;
  Rec: TSearchRec;
  TemplateDir, RootDir: string;

  function CountFiles(const ADir: string): Integer;
  var
    R: TSearchRec;
    E: string;
  begin
    Result := 0;
    if (ADir = '') or not DirectoryExists(ADir) then Exit;
    if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*', faAnyFile, R) = 0 then
    try
      repeat
        if (R.Name <> '.') and (R.Name <> '..') and
           ((R.Attr and faDirectory) = 0) then
        begin
          E := LowerCase(ExtractFileExt(R.Name));
          if (E = '.ico') or (E = '.png') or (E = '.jpeg') or
             (E = '.jpg') or (E = '.gif') or (E = '.bmp') then
            Inc(Result);
        end;
      until FindNext(R) <> 0;
    finally
      SysUtils.FindClose(R);
    end;
  end;

  function CountProf(const ADir: string): Integer;
  var
    R: TSearchRec;
  begin
    Result := 0;
    if (ADir = '') or not DirectoryExists(ADir) then Exit;
    if FindFirst(IncludeTrailingPathDelimiter(ADir) + '*.prof',
        faAnyFile, R) = 0 then
    try
      repeat
        if (R.Name <> '.') and (R.Name <> '..') and
           ((R.Attr and faDirectory) = 0) then Inc(Result);
      until FindNext(R) <> 0;
    finally
      SysUtils.FindClose(R);
    end;
  end;

begin
  St := TStringList.Create;
  Names := TStringList.Create;
  try
    St.Add('Laz-D-Fend ' + LazDFendVersion);
    St.Add('');
    St.Add(LangStr('StatisticsForm', 'NumberOfProfiles', 'Profiles') +
      ': ' + IntToStr(FProfiles.Count));
    RootDir := ExtractFilePath(ExcludeTrailingPathDelimiter(AutoSetupDir));
    TemplateDir := RootDir + 'Templates' + PathDelim;
    St.Add(LangStr('StatisticsForm', 'NumberOfTemplates', 'Templates') +
      ': ' + IntToStr(CountProf(TemplateDir)));
    St.Add(LangStr('StatisticsForm', 'NumberOfAutoSetupTemplates',
      'Auto setup templates') + ': ' + IntToStr(CountProf(AutoSetupDir)));
    St.Add(LangStr('StatisticsForm', 'NumberOfIcons', 'Icons') +
      ': ' + IntToStr(CountFiles(IconLibraryDir)));
    St.Add('');
    St.Add(LangStr('StatisticsForm', 'NumberOfProfilesByGenre',
      'Profiles by genre') + ':');
    for i := 0 to FProfiles.Count - 1 do
    begin
      G := Trim(TGameProfile(FProfiles[i]).Genre);
      if G = '' then Continue;
      Tok := G;
      Idx := Pos(';', G);
      if Idx > 0 then Tok := Trim(Copy(G, 1, Idx - 1));
      if Tok = '' then Continue;
      Idx := -1;
      for Idx := 0 to Names.Count - 1 do
        if SameText(Names[Idx], Tok) then
        begin
          Break;
        end;
      if (Idx < 0) or (Idx >= Names.Count) or
         (not SameText(Names[Idx], Tok)) then
        Names.AddObject(Tok, TObject(PtrInt(1)))
      else
        Names.Objects[Idx] := TObject(PtrInt(PtrInt(Names.Objects[Idx]) + 1));
    end;
    { sort names alphabetically (counters follow) }
    Idx := 0;
    while Idx < Names.Count - 1 do
    begin
      if CompareText(Names[Idx], Names[Idx + 1]) > 0 then
      begin
        S := Names[Idx];
        Names[Idx] := Names[Idx + 1];
        Names[Idx + 1] := S;
        Cnt := PtrInt(Names.Objects[Idx]);
        Names.Objects[Idx] := Names.Objects[Idx + 1];
        Names.Objects[Idx + 1] := TObject(PtrInt(Cnt));
        Idx := 0;
      end
      else
        Inc(Idx);
    end;
    for i := 0 to Names.Count - 1 do
      St.Add('  ' + Names[i] + ': ' + IntToStr(PtrInt(Names.Objects[i])));
    ShowInfoTextDialog(
      LangStr('StatisticsForm', 'Caption', 'Statistics'), St);
  finally
    Names.Free;
    St.Free;
  end;
end;

procedure TMainForm.OperationModeClick(Sender: TObject);
var
  F: TForm;
  Lbl: TLabel;
  Btn: TBitBtn;

  function MkLbl(const AText: string; ATop, AH: Integer): TLabel;
  begin
    Result := TLabel.Create(F);
    Result.Parent := F;
    Result.AutoSize := False;
    Result.Left := 12;
    Result.Top := ATop;
    Result.Width := 596;
    Result.Height := AH;
    Result.WordWrap := True;
    Result.Caption := AText;
  end;

begin
  F := TForm.Create(Self);
  try
    F.Caption := LangStr('OperationMode', 'Caption', 'Laz-D-Fend operation mode');
    F.BorderStyle := bsDialog;
    F.Position := poScreenCenter;
    F.Width := 620;
    F.Height := 260;
    MkLbl(LangStr('OperationMode', 'TopLabel',
      'Operation mode chosen during installation:') + ' ' +
      LangStr('OperationMode', 'OpMode.Portable', 'Portable mode'), 12, 20);
    MkLbl(LangStr('OperationMode', 'InfoDOSBoxRelative',
      'DOSBox and games directories are stored relative to the Laz-D-Fend folder (for portable use)'),
      40, 48);
    Lbl := MkLbl('', 100, 36);
    Lbl.Caption := LangStr('OperationMode', 'PrgDir', 'Directory for Laz-D-Fend program files') +
      ': ' + FindProgramDir;
    Lbl := MkLbl('', 142, 36);
    if PrgSetup <> nil then
      Lbl.Caption := LangStr('OperationMode', 'DataDir',
        'Directory for data files (games, profiles, settings, etc.)') +
        ': ' + PrgSetup.BaseDir;
    Btn := TBitBtn.Create(F);
    Btn.Parent := F;
    Btn.Left := 504;
    Btn.Top := 196;
    Btn.Width := 104;
    Btn.Height := 30;
    Btn.Caption := LangStr('Global', 'OK', 'OK');
    Btn.ModalResult := mrOk;
    SetBtnGlyph(Btn, 'accept.gif');
    F.ShowModal;
  finally
    F.Free;
  end;
end;

end.
