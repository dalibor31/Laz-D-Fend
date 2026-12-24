unit SetupPagesUnit;

{ Pages of the Program options dialog. Each page is a TPanel displayed
  in the right part of SetupForm (like frames in the original
  D-Fend), while the title/description are drawn at the top of the page.

  Implemented pages: General, Directories, Security, DOSBox,
  ScummVM. Other pages are placeholders until the corresponding
  SetupFrame*Unit are ported from the original. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, StdCtrls, ExtCtrls, Graphics, Dialogs, CheckLst,
  Buttons, Spin, IniFiles, Forms, PrgSetupUnit;

type
  TLanguageEditorModeEvent = procedure(const Mode: Integer) of object;

  TSetupPage = class(TScrollBox)
  private
    FTitle: string;
    FDescription: string;
  protected
    procedure BuildPage; virtual;
    procedure InitializePage;
    function AddLabel(const ACaption: string; ALeft, ATop, AWidth: Integer;
      AWrap: Boolean = False; AHeight: Integer = 0): TLabel;
    function AddCheckBox(const ACaption: string; ALeft, ATop, AWidth: Integer): TCheckBox;
    function AddEdit(ALeft, ATop, AWidth: Integer): TEdit;
    function AddPathRow(const ACaption: string; ATop, ATag: Integer;
      out AEdit: TEdit; AOnBrowse: TNotifyEvent): TBitBtn;
  public
    { Sets up SetupForm before display; used by the Service page }
    ProfilesDir: string;
    ServiceChangedProfiles: Boolean;
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; virtual;
    procedure SaveSettings; virtual;
    procedure RestoreDefaults; virtual;
    property Title: string read FTitle;
    property Description: string read FDescription;
  end;

  TPlaceholderPage = class(TSetupPage)
  public
    constructor Create(AOwner: TComponent; const ATitle, ADescription: string); overload;
  protected
    procedure BuildPage; override;
  end;

  TBasePage = class(TSetupPage)
  private
    FMinimizeToTray: TCheckBox;
    FStartWithWindows: TCheckBox;
    FSingleInstance: TCheckBox;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TDirectoriesPage = class(TSetupPage)
  private
    FBaseDirEdit: TEdit;
    FGameDirEdit: TEdit;
    FDataDirEdit: TEdit;
    FCaptureDirEdit: TEdit;
    procedure BrowseClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TSecurityPage = class(TSetupPage)
  private
    FAskBeforeDelete: TCheckBox;
    FDeleteOnlyInBaseDir: TCheckBox;
    FUseChecksums: TCheckBox;
    FRecycleBinPanel: TPanel;
    FRecycleBin: array[0..6] of TCheckBox;
    FOfferRunAsAdmin: TCheckBox;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TDOSBoxPage = class(TSetupPage)
  private
    FInstallCombo: TComboBox;
    FBtnAddInst: TBitBtn;
    FBtnDelInst: TBitBtn;
    FBtnRenameInst: TBitBtn;
    FCurrentIndex: Integer;
    FDosBoxEdit: TEdit;
    FCommandLineEdit: TEdit;
    FHideConsole: TCheckBox;
    FCenterWindow: TCheckBox;
    FDisableScreensaver: TCheckBox;
    FWaitOnError: TCheckBox;
    FCycleHotkeys: TCheckBox;
    FKeyboardCombo: TComboBox;
    FCodepageCombo: TComboBox;
    FMapperEdit: TEdit;
    FLangCombo: TComboBox;
    FLangFiles: TStringList; // parallel to FLangCombo.Items: full paths ('' = free text)
    FSDLCombo: TComboBox;
    FCustomMemo: TMemo;
    procedure BrowseClick(Sender: TObject);
    procedure MapperBrowseClick(Sender: TObject);
    procedure InstallComboChange(Sender: TObject);
    procedure AddInstallClick(Sender: TObject);
    procedure DelInstallClick(Sender: TObject);
    procedure RenameInstallClick(Sender: TObject);
    procedure LoadSettingIntoControls(ASetting: TDOSBoxSetting);
    procedure SaveControlsToSetting(ASetting: TDOSBoxSetting);
    procedure RebuildInstallCombo(ASelect: Integer);
    procedure FillLanguageList;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TMenuBarPage = class(TSetupPage)
  private
    FShowMainMenu: TCheckBox;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TSetupToolbarPage = class(TSetupPage)
  private
    FShowToolbar: TCheckBox;
    FShowCaptions: TCheckBox;
    FFontSize: TSpinEdit;
    FAddFuncCombo: TComboBox;
    FToolbarImageChk: TCheckBox;
    FToolbarImageEdit: TEdit;
    FButtons: array[0..7] of TCheckBox;
    FButtonsPanel: TPanel;
    procedure ToolbarImageBrowseClick(Sender: TObject);
    procedure ToolbarImageChkClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TSetupGamesListPage = class(TSetupPage)
  private
    FFavBold: TCheckBox;
    FFavItalic: TCheckBox;
    FFavUnderline: TCheckBox;
    FNormBold: TCheckBox;
    FNormItalic: TCheckBox;
    FNormUnderline: TCheckBox;
    FRestoreSelected: TCheckBox;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TUserInterfacePage = class(TSetupPage)
  private
    FStartSizeCombo: TComboBox;
    FIconSets: TListBox;
    FIconSetNames: TStringList;
    FIconSetAuthors: TStringList;
    FAuthorLabel: TLabel;
    FPreviewImage: TImage;
    FListSize, FShotSize, FTreeSize, FToolbarSize: TSpinEdit;
    FListFontColorBtn, FListBgBtn: TBitBtn;
    FShotFontColorBtn, FShotBgBtn: TBitBtn;
    FTreeFontColorBtn, FTreeBgBtn: TBitBtn;
    FToolbarBgBtn: TBitBtn;
    procedure IconSetClick(Sender: TObject);
    procedure ColorBtnClick(Sender: TObject);
    procedure UpdateIconSetPreview;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TColumnsPage = class(TSetupPage)
  private
    FColChecks: array[0..7] of TCheckBox;
    FColNrs: array[0..7] of Integer;
    FColPanel: TPanel;
    FRowCount: Integer;
    FSelectedRow: Integer;
    FUpBtn: TBitBtn;
    FDownBtn: TBitBtn;
    FStoreWidths: TCheckBox;
    FGridLines: TCheckBox;
    FTooltipsChk: TCheckBox;
    FNoteLinesSpin: TSpinEdit;
    procedure RowClick(Sender: TObject);
    procedure RefreshRowHighlight;
    procedure UpClick(Sender: TObject);
    procedure DownClick(Sender: TObject);
    procedure MoveSelected(ADelta: Integer);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TTreePage = class(TSetupPage)
  private
    FRestoreFilter: TCheckBox;
    FDefaultGroupsPanel: TPanel;
    FDefaultGroups: array[1..8] of TCheckBox;
    FUserGroupsMemo: TMemo;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TScreenshotsPage = class(TSetupPage)
  private
    FPreviewHeight: TSpinEdit;
    FRestoreCategory: TCheckBox;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TScreenshotModePage = class(TSetupPage)
  private
    FWidthEdit: TSpinEdit;
    FHeightEdit: TSpinEdit;
    FUseFirst: TCheckBox;
    FUseNrEdit: TSpinEdit;
    procedure UseFirstClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TImageScalingPage = class(TSetupPage)
  private
    FScalerCombo: TComboBox;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TIconModePage = class(TSetupPage)
  private
    FIconSizeGroup: TRadioGroup;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TDOSBoxExtPage = class(TSetupPage)
  private
    FChkMultiFloppy: TCheckBox;
    FChkPhysFS: TCheckBox;
    FChkTextMode: TCheckBox;
    FChkGlide: TCheckBox;
    FChkVGA: TCheckBox;
    FChkPixelShader: TCheckBox;
    FChkInnova: TCheckBox;
    FChkPrinter: TCheckBox;
    FChkNe2000: TCheckBox;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TGlobalDOSBoxPage = class(TSetupPage)
  private
    FChkMinimize: TCheckBox;
    FChkRestore: TCheckBox;
    FChkShortNames: TCheckBox;
    FChkShortWarnings: TCheckBox;
    FChkCreateConf: TCheckBox;
    FTimeoutSpin: TSpinEdit;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TFreeDOSPage = class(TSetupPage)
  private
    FPathEdit: TEdit;
    procedure DirBrowseClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TQBasicPage = class(TSetupPage)
  private
    FPathEdit: TEdit;
    FParamsEdit: TEdit;
    procedure FileBrowseClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TDataPrivacyPage = class(TSetupPage)
  private
    FStoreChk: TCheckBox;
    procedure ShowHistoryClick(Sender: TObject);
    procedure DeleteHistoryClick(Sender: TObject);
    procedure OpenHistoryFileClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TCompressionPage = class(TSetupPage)
  private
    FRadioGroup: TRadioGroup;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TTextEditorPage = class(TSetupPage)
  private
    FPathEdit: TEdit;
    FFallbackCheck: TCheckBox;
    FFixWrapCheck: TCheckBox;
    procedure FileBrowseClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TWaveEncoderPage = class(TSetupPage)
  private
    FMp3Edit: TEdit;
    FOggEdit: TEdit;
    FMp3ParamsEdit: TEdit;
    FOggParamsEdit: TEdit;
    procedure FileBrowseClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TZipProgramsPage = class(TSetupPage)
  private
    FSelectCombo: TComboBox;
    FBtnAdd: TBitBtn;
    FBtnDel: TBitBtn;
    FBtnUp: TBitBtn;
    FBtnDown: TBitBtn;
    FFileNameEdit: TEdit;
    FExtensionsEdit: TEdit;
    FExtractEdit: TEdit;
    FCreateEdit: TEdit;
    FUpdateEdit: TEdit;
    FTrailingChk: TCheckBox;
    FCurrentIndex: Integer;
    procedure SelectChange(Sender: TObject);
    procedure AddClick(Sender: TObject);
    procedure DelClick(Sender: TObject);
    procedure UpClick(Sender: TObject);
    procedure DownClick(Sender: TObject);
    procedure FileBrowseClick(Sender: TObject);
    procedure RebuildCombo(ASelect: Integer);
    procedure LoadPackerIntoControls(APacker: TPackerSetting);
    procedure SaveControlsToPacker(APacker: TPackerSetting);
    procedure SetControlsEnabled(AEnabled: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TUserInterpretersPage = class(TSetupPage)
  private
    FSelectCombo: TComboBox;
    FBtnAdd: TBitBtn;
    FBtnDel: TBitBtn;
    FBtnUp: TBitBtn;
    FBtnDown: TBitBtn;
    FProgramEdit: TEdit;
    FParamsEdit: TEdit;
    FExtensionsEdit: TEdit;
    FCurrentIndex: Integer;
    procedure SelectChange(Sender: TObject);
    procedure AddClick(Sender: TObject);
    procedure DelClick(Sender: TObject);
    procedure UpClick(Sender: TObject);
    procedure DownClick(Sender: TObject);
    procedure FileBrowseClick(Sender: TObject);
    procedure RebuildCombo(ASelect: Integer);
    procedure LoadRowIntoEdits;
    procedure SyncEditsToLists;
    procedure SetControlsEnabled(AEnabled: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TMoreEmulatorsPage = class(TSetupPage)
  private
    FSelectCombo: TComboBox;
    FBtnAdd: TBitBtn;
    FBtnDel: TBitBtn;
    FBtnUp: TBitBtn;
    FBtnDown: TBitBtn;
    FNameEdit: TEdit;
    FProgramEdit: TEdit;
    FParamsEdit: TEdit;
    FExtensionsEdit: TEdit;
    FCurrentIndex: Integer;
    procedure SelectChange(Sender: TObject);
    procedure AddClick(Sender: TObject);
    procedure DelClick(Sender: TObject);
    procedure UpClick(Sender: TObject);
    procedure DownClick(Sender: TObject);
    procedure FileBrowseClick(Sender: TObject);
    procedure RebuildCombo(ASelect: Integer);
    procedure LoadRowIntoEdits;
    procedure SyncEditsToLists;
    procedure SetControlsEnabled(AEnabled: Boolean);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TServicePage = class(TSetupPage)
  private
    FStatus: TLabel;
    procedure BtnClick(Sender: TObject);
    function RequireProfilesDir: Boolean;
  public
    constructor Create(AOwner: TComponent); override;
  protected
    procedure BuildPage; override;
  end;

  TUpdatePage = class(TSetupPage)
  private
    FVersionSpecificChk: TCheckBox;
    FProgramCombo: TComboBox;
    FDataReaderCombo: TComboBox;
    FPackagesCombo: TComboBox;
    FCheatsCombo: TComboBox;
    FStatus: TLabel;
    procedure UpdateClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TDefaultValuesPage = class(TSetupPage)
  private
    FCombo: TComboBox;
    FMemo: TMemo;
    FLists: TList; // TStringList per section (oracle page order)
    FSections: TStringList;
    FCurrent: Integer;
    procedure ComboChange(Sender: TObject);
    procedure ResetThisClick(Sender: TObject);
    procedure ResetAllClick(Sender: TObject);
    procedure FlushMemoToCurrent;
    procedure ShowCurrentInMemo;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TAutomaticConfigurationPage = class(TSetupPage)
  private
    FRadioAuto: array[0..2] of TRadioButton;
    FInstallerMemo: TMemo;
    FArchiveMemo: TMemo;
    FZipImportChk: TCheckBox;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TLanguagePage = class(TSetupPage)
  private
    FProgLangCombo: TComboBox;
    FInstallerCombo: TComboBox;
    FFiles: TStringList;
    FOnOpenLanguageEditor: TLanguageEditorModeEvent;
    procedure OpenLanguageEditorClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
    property OnOpenLanguageEditor: TLanguageEditorModeEvent
      read FOnOpenLanguageEditor write FOnOpenLanguageEditor;
  protected
    procedure BuildPage; override;
  end;

  TViewerPage = class(TSetupPage)
  private
    FImgInternal, FImgDefault, FImgCustom: TRadioButton;
    FSndInternal, FSndDefault, FSndCustom: TRadioButton;
    FVidInternal, FVidDefault, FVidCustom: TRadioButton;
    FImgEdit, FSndEdit, FVidEdit: TEdit;
    FModalViewer: TCheckBox;
    procedure ModeClick(Sender: TObject);
    procedure BrowseClick(Sender: TObject);
    procedure SyncEnabled;
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

  TScummVMPage = class(TSetupPage)
  private
    FPathEdit: TEdit;
    FCommandLineEdit: TEdit;
    FMinimizeOnStart: TCheckBox;
    FRestoreWindow: TCheckBox;
    FCenterWindow: TCheckBox;
    FHideConsole: TCheckBox;
    procedure BrowseClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    procedure LoadSettings; override;
    procedure SaveSettings; override;
    procedure RestoreDefaults; override;
  protected
    procedure BuildPage; override;
  end;

implementation

uses
  DosBoxUnit, DialogIconsUnit, GameProfileUnit, ServiceActionsUnit,
  ProgramUpdateCheckUnit, ConfOptUnit, LanguageSetupUnit, HistoryUnit,
  HistoryFormUnit, IntfGraphics, GraphType, FPImage;

{ TSetupPage }

constructor TSetupPage.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  BorderStyle := bsNone;
  { Content that does not fit in the panel (larger theme fonts) scrolls
    instead of being clipped; a vertical scrollbar appears as needed }
  AutoScroll := True;
  Align := alClient;
  Visible := False;
  // FTitle/FDescription are set by the concrete page before inherited Create
end;

procedure TSetupPage.InitializePage;
var
  L: TLabel;
begin
  L := TLabel.Create(Self);
  L.Parent := Self;
  L.Left := 16;
  L.Top := 12;
  L.AutoSize := True;
  L.Font.Size := 12;
  L.Font.Style := [fsBold];
  L.ParentFont := False;
  L.Caption := FTitle;

  L := TLabel.Create(Self);
  L.Parent := Self;
  L.Left := 16;
  L.Top := 40;
  L.Width := 470;
  L.Height := 34;
  L.AutoSize := False;
  L.WordWrap := True;
  L.Caption := FDescription;

  BuildPage;
end;

procedure TSetupPage.BuildPage;
begin
end;

function TSetupPage.AddLabel(const ACaption: string; ALeft, ATop, AWidth: Integer;
  AWrap: Boolean; AHeight: Integer): TLabel;
begin
  Result := TLabel.Create(Self);
  Result.Parent := Self;
  Result.Left := ALeft;
  Result.Top := ATop;
  Result.Caption := ACaption;
  if AWrap then
  begin
    Result.AutoSize := False;
    Result.WordWrap := True;
    Result.Width := AWidth;
    Result.Height := AHeight;
  end;
end;

function TSetupPage.AddCheckBox(const ACaption: string; ALeft, ATop,
  AWidth: Integer): TCheckBox;
begin
  Result := TCheckBox.Create(Self);
  Result.Parent := Self;
  Result.Left := ALeft;
  Result.Top := ATop;
  Result.Width := AWidth;
  Result.Caption := ACaption;
end;

function TSetupPage.AddEdit(ALeft, ATop, AWidth: Integer): TEdit;
begin
  Result := TEdit.Create(Self);
  Result.Parent := Self;
  Result.Left := ALeft;
  Result.Top := ATop;
  Result.Width := AWidth;
  Result.Height := 24;
end;

function TSetupPage.AddPathRow(const ACaption: string; ATop, ATag: Integer;
  out AEdit: TEdit; AOnBrowse: TNotifyEvent): TBitBtn;
begin
  AddLabel(ACaption, 16, ATop, 470);
  AEdit := AddEdit(16, ATop + 18, 380);
  Result := TBitBtn.Create(Self);
  Result.Parent := Self;
  Result.Left := 404;
  Result.Top := ATop + 17;
  Result.Width := 80;
  Result.Height := 26;
  Result.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  SetBtnGlyph(Result, 'folder_page.gif');
  Result.Tag := ATag;
  Result.OnClick := AOnBrowse;
end;

procedure TSetupPage.LoadSettings;
begin
end;

procedure TSetupPage.SaveSettings;
begin
end;

procedure TSetupPage.RestoreDefaults;
begin
end;

{ TPlaceholderPage }

constructor TPlaceholderPage.Create(AOwner: TComponent; const ATitle,
  ADescription: string);
begin
  FTitle := ATitle;
  FDescription := ADescription;
  inherited Create(AOwner);
  InitializePage;
end;

procedure TPlaceholderPage.BuildPage;
begin
  AddLabel(LangStr('LazDFend', 'ThisSettingsPageIsNotImplementedYet', 'This settings page is not implemented yet.'), 16, 90, 470, True, 30);
end;

{ TBasePage }

constructor TBasePage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'GeneralSheet', 'General');
  FDescription := LangStr('LazDFend', 'SetupDescGeneral',
    'Basic behaviour of the program window and startup.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TBasePage.BuildPage;
begin
  FMinimizeToTray := AddCheckBox(LangStr('SetupForm', 'MinimizeToTray', 'Minimize to tray area'), 16, 84, 468);
  FStartWithWindows := AddCheckBox(LangStr('SetupForm', 'StartWithWindows', 'Start with Windows'), 16, 112, 468);
  FSingleInstance := AddCheckBox(LangStr('SetupForm', 'SingleInstanceOnly', 'Allow only one running instance'), 16, 140, 468);
end;

procedure TBasePage.LoadSettings;
begin
  FMinimizeToTray.Checked := PrgSetup.MinimizeToTray;
  FStartWithWindows.Checked := PrgSetup.StartWithWindows;
  FSingleInstance.Checked := PrgSetup.SingleInstance;
end;

procedure TBasePage.SaveSettings;
begin
  PrgSetup.MinimizeToTray := FMinimizeToTray.Checked;
  PrgSetup.StartWithWindows := FStartWithWindows.Checked;
  PrgSetup.SingleInstance := FSingleInstance.Checked;
end;

procedure TBasePage.RestoreDefaults;
begin
  FMinimizeToTray.Checked := False;
  FStartWithWindows.Checked := False;
  FSingleInstance.Checked := True;
end;

{ TDirectoriesPage }

constructor TDirectoriesPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'DirectoriesSheet', 'Directories');
  FDescription := LangStr('LazDFend', 'SetupDescDirectories',
    'Folders for games, captures, icons and temporary files.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TDirectoriesPage.BuildPage;
begin
  AddPathRow(LangStr('SetupForm', 'BaseDir', 'Base folder (for relative paths):'), 80, 0, FBaseDirEdit, @BrowseClick);
  AddPathRow(LangStr('SetupForm', 'GameDir', 'Game folder:'), 130, 1, FGameDirEdit, @BrowseClick);
  AddPathRow(LangStr('SetupForm', 'DataDir', 'Additional data folder:'), 180, 2, FDataDirEdit, @BrowseClick);
  AddPathRow(LangStr('SetupForm', 'CaptureDir', 'Default base folder for capture directories:'), 230, 3, FCaptureDirEdit, @BrowseClick);
  AddLabel(LangStr('SetupForm', 'DirectoriesInfo',
    'If you use a subdirectory of the base folder as games folder, relative paths can be used and installer packages can be made from installed games.'),
    16, 288, 470, True, 60);
end;

procedure TDirectoriesPage.BrowseClick(Sender: TObject);
var
  Dlg: TSelectDirectoryDialog;
  Edit: TEdit;
  StartDir: string;
begin
  case (Sender as TBitBtn).Tag of
    0: Edit := FBaseDirEdit;
    1: Edit := FGameDirEdit;
    2: Edit := FDataDirEdit;
  else
    Edit := FCaptureDirEdit;
  end;
  StartDir := Edit.Text;
  if StartDir = '' then StartDir := FBaseDirEdit.Text;
  Dlg := TSelectDirectoryDialog.Create(nil);
  try
    Dlg.Title := LangStr('Global', 'ChooseFolder', 'Choose folder');
    Dlg.InitialDir := StartDir;
    if Dlg.Execute then
      Edit.Text := IncludeTrailingPathDelimiter(Dlg.FileName);
  finally
    Dlg.Free;
  end;
end;

procedure TDirectoriesPage.LoadSettings;
begin
  FBaseDirEdit.Text := PrgSetup.BaseDir;
  FGameDirEdit.Text := PrgSetup.GamesDir;
  FDataDirEdit.Text := PrgSetup.DefaultDataDir;
  FCaptureDirEdit.Text := MakeAbsPath(PrgSetup.CaptureDefaultPath, PrgSetup.BaseDir);
end;

procedure TDirectoriesPage.SaveSettings;
begin
  PrgSetup.BaseDir := Trim(FBaseDirEdit.Text);
  PrgSetup.GamesDir := Trim(FGameDirEdit.Text);
  PrgSetup.DefaultDataDir := Trim(FDataDirEdit.Text);
  PrgSetup.CaptureDefaultPath := MakeRelPath(Trim(FCaptureDirEdit.Text), PrgSetup.BaseDir);
end;

procedure TDirectoriesPage.RestoreDefaults;
begin
  FBaseDirEdit.Text := ExtractFilePath(ExpandFileName(PrgSetup.FileName));
  FGameDirEdit.Text := IncludeTrailingPathDelimiter(FBaseDirEdit.Text) + 'VirtualHD' + PathDelim;
  FDataDirEdit.Text := IncludeTrailingPathDelimiter(FBaseDirEdit.Text) + 'GameData' + PathDelim;
  FCaptureDirEdit.Text := IncludeTrailingPathDelimiter(FBaseDirEdit.Text) + 'Capture' + PathDelim;
end;

{ TSecurityPage }

constructor TSecurityPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'SecuritySheet', 'Security');
  FDescription := LangStr('LazDFend', 'SetupDescSecurity',
    'Deleting profiles and game files, and checksum verification.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TSecurityPage.BuildPage;
const
  RecycleCaptions: array[0..6] of string = (
    'Profiles and configuration files',
    'Captured screenshots, sounds and videos',
    'Files from game data folders',
    'Game files when uninstalling games',
    'Files deleted in quick starter',
    'Temporary folders when using archive files as drives',
    'Temporary files');
  RecycleKeys: array[0..6] of string = (
    'DeleteToRecycleBin.Profiles',
    'DeleteToRecycleBin.MediaViewer',
    'DeleteToRecycleBin.DataViewer',
    'DeleteToRecycleBin.Uninstall',
    'DeleteToRecycleBin.QuickStart',
    'DeleteToRecycleBin.ZipOperation',
    'DeleteToRecycleBin.Temp');
var
  i: Integer;
  C: TCheckBox;
begin
  FAskBeforeDelete := AddCheckBox(LangStr('SetupForm', 'AskBeforeDelete',
    'Ask before deleting game records'), 16, 78, 470);
  FAskBeforeDelete.Height := 22;

  FDeleteOnlyInBaseDir := AddCheckBox(LangStr('SetupForm',
    'DeleteOnlyInBaseDir',
    'Never delete files outside the base folder when uninstalling games'),
    16, 104, 468);
  FDeleteOnlyInBaseDir.Height := 22;
  AddLabel(LangStr('SetupForm', 'DeleteOnlyInBaseDir.Info',
    'This option ensures that, when uninstalling incorrectly configured games, no files outside the base folder will be deleted.'),
    32, 128, 450, True, 40);

  FUseChecksums := AddCheckBox(LangStr('SetupForm', 'UseChecksums',
    'Monitor changes of the DOS program files by using checksums'),
    16, 172, 468);
  FUseChecksums.Height := 22;
  AddLabel(LangStr('SetupForm', 'UseChecksums.Info',
    'A checksum is calculated for the program file and (if available) for the setup file. With these checksums the program can detect whether an imported profile was made for this speciffic game and whether the program files of the game have changed.'),
    32, 196, 450, True, 76);

  AddLabel(LangStr('SetupForm', 'DeleteToRecycleBin',
    'Move files to recycle bin when deleting:'), 16, 274, 470, True, 20);
  { Real TCheckBox controls in the panel instead of TCheckListBox: the GTK2
    listbox glyph/drawing can clip or overlap the text with the checkbox. }
  FRecycleBinPanel := TPanel.Create(Self);
  FRecycleBinPanel.Parent := Self;
  FRecycleBinPanel.Left := 32;
  FRecycleBinPanel.Top := 296;
  FRecycleBinPanel.Width := 450;
  FRecycleBinPanel.Height := 164;
  FRecycleBinPanel.BevelOuter := bvLowered;
  FRecycleBinPanel.BevelInner := bvNone;
  for i := 0 to 6 do
  begin
    C := TCheckBox.Create(Self);
    C.Parent := FRecycleBinPanel;
    C.Left := 8;
    C.Top := 4 + i * 22;
    C.Width := 430;
    C.Height := 22;
    C.Caption := LangStr('SetupForm', RecycleKeys[i], RecycleCaptions[i]);
    FRecycleBin[i] := C;
  end;

  FOfferRunAsAdmin := AddCheckBox(LangStr('SetupForm', 'OfferRunAsAdmin',
    'Offer to run DOSBox etc. as admin in profile editor'), 16, 464, 468);
  FOfferRunAsAdmin.Height := 22;
end;

procedure TSecurityPage.LoadSettings;
const
  { UI order -> bit position in the DeleteToRecycleBin string
    (oracle TDeleteFileType: QuickStart0 Temp1 Profile2 Uninstall3
     DataViewer4 MediaViewer5 ZipOperation6; the UI list is
     Profile, MediaViewer, DataViewer, Uninstall, QuickStart, Zip, Temp) }
  UiToBit: array[0..6] of Integer = (2, 5, 4, 3, 0, 6, 1);
var
  S: string;
  i: Integer;
begin
  FAskBeforeDelete.Checked := PrgSetup.AskBeforeDelete;
  FDeleteOnlyInBaseDir.Checked := PrgSetup.DeleteOnlyInBaseDir;
  FUseChecksums.Checked := PrgSetup.UseChecksumsForProfiles;
  S := Copy(PrgSetup.DeleteToRecycleBin, 1, 7);
  S := S + Copy('1011110', Length(S) + 1, MaxInt);
  for i := 0 to 6 do
    FRecycleBin[i].Checked := S[UiToBit[i] + 1] = '1';
  FOfferRunAsAdmin.Checked := PrgSetup.OfferRunAsAdmin;
end;

procedure TSecurityPage.SaveSettings;
const
  UiToBit: array[0..6] of Integer = (2, 5, 4, 3, 0, 6, 1);
var
  S: string;
  i: Integer;
begin
  PrgSetup.AskBeforeDelete := FAskBeforeDelete.Checked;
  PrgSetup.DeleteOnlyInBaseDir := FDeleteOnlyInBaseDir.Checked;
  PrgSetup.UseChecksumsForProfiles := FUseChecksums.Checked;
  S := '1011110';
  for i := 0 to 6 do
    if FRecycleBin[i].Checked then S[UiToBit[i] + 1] := '1'
    else S[UiToBit[i] + 1] := '0';
  PrgSetup.DeleteToRecycleBin := S;
  PrgSetup.OfferRunAsAdmin := FOfferRunAsAdmin.Checked;
end;

procedure TSecurityPage.RestoreDefaults;
var
  i: Integer;
begin
  FAskBeforeDelete.Checked := True;
  FDeleteOnlyInBaseDir.Checked := True;
  FUseChecksums.Checked := True;
  for i := 0 to 4 do FRecycleBin[i].Checked := True;
  for i := 5 to 6 do FRecycleBin[i].Checked := False;
  FOfferRunAsAdmin.Checked := False;
end;

{ TDOSBoxPage }


{ Oracle FormShow selection (logic in GameProfileUnit.ComboIndexForValue):
  layout - exact match or code in parentheses; codepage - exact match or
  prefix before the parenthesis. Mode 0=layout, 1=codepage. }
procedure SelectComboValue(Combo: TComboBox; const Value: string; AMode: Integer);
var
  Idx: Integer;
begin
  if Combo = nil then Exit;
  Idx := ComboIndexForValue(Combo.Items, Value, AMode);
  if Idx >= 0 then
    Combo.ItemIndex := Idx
  else
    Combo.Text := Trim(Value);
end;

constructor TDOSBoxPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'DOSBoxSheet', 'DOSBox');
  FDescription := LangStr('LazDFend', 'SetupDescDOSBox',
    'DOSBox emulator used to run DOS games.');
  FLangFiles := TStringList.Create;
  inherited Create(AOwner);
  InitializePage;
end;

destructor TDOSBoxPage.Destroy;
begin
  FLangFiles.Free;
  inherited Destroy;
end;

procedure TDOSBoxPage.BuildPage;
var
  B: TBitBtn;

  function AddCombo(ALeft, ATop, AWidth: Integer): TComboBox;
  begin
    Result := TComboBox.Create(Self);
    Result.Parent := Self;
    Result.Left := ALeft;
    Result.Top := ATop;
    Result.Width := AWidth;
    Result.Height := 26;
    Result.Style := csDropDown;
  end;

  function AddBrowseBtn(ATop: Integer; AHandler: TNotifyEvent): TBitBtn;
  begin
    Result := TBitBtn.Create(Self);
    Result.Parent := Self;
    Result.Left := 404;
    Result.Top := ATop;
    Result.Width := 80;
    Result.Height := 26;
    Result.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
    SetBtnGlyph(Result, 'folder_page.gif');
    Result.OnClick := AHandler;
  end;

begin
  AddLabel(LangStr('SetupForm', 'DOSBoxInstallation', 'DOSBox installation:'), 16, 76, 220);
  FInstallCombo := TComboBox.Create(Self);
  FInstallCombo.Parent := Self;
  FInstallCombo.Left := 16;
  FInstallCombo.Top := 94;
  FInstallCombo.Width := 188;
  FInstallCombo.Height := 26;
  FInstallCombo.Style := csDropDownList;
  FInstallCombo.OnChange := @InstallComboChange;
  FBtnAddInst := TBitBtn.Create(Self);
  FBtnAddInst.Parent := Self;
  FBtnAddInst.Left := 208;
  FBtnAddInst.Top := 93;
  FBtnAddInst.Width := 64;
  FBtnAddInst.Height := 26;
  FBtnAddInst.Caption := LangStr('LazDFend', 'Add', 'Add');
  SetBtnGlyph(FBtnAddInst, 'add.gif');
  FBtnAddInst.OnClick := @AddInstallClick;
  FBtnDelInst := TBitBtn.Create(Self);
  FBtnDelInst.Parent := Self;
  FBtnDelInst.Left := 276;
  FBtnDelInst.Top := 93;
  FBtnDelInst.Width := 76;
  FBtnDelInst.Height := 26;
  FBtnDelInst.Caption := LangStr('Global', 'Delete', 'Delete');
  SetBtnGlyph(FBtnDelInst, 'delete.gif');
  FBtnDelInst.OnClick := @DelInstallClick;
  FBtnRenameInst := TBitBtn.Create(Self);
  FBtnRenameInst.Parent := Self;
  FBtnRenameInst.Left := 356;
  FBtnRenameInst.Top := 93;
  FBtnRenameInst.Width := 92;
  FBtnRenameInst.Height := 26;
  FBtnRenameInst.Caption := LangStr('QuickStarter', 'Menu.Rename', 'Rename');
  SetBtnGlyph(FBtnRenameInst, 'pencil.gif');
  FBtnRenameInst.OnClick := @RenameInstallClick;

  AddLabel(LangStr('LazDFend', 'DOSBoxExecutableOrFolderBlankBundled', 'DOSBox executable or folder (blank = bundled):'), 16, 128, 470);
  FDosBoxEdit := AddEdit(16, 146, 380);
  AddBrowseBtn(145, @BrowseClick);

  AddLabel(LangStr('SetupForm', 'DOSBoxCommandLineParameters', 'Additional command line parameters when calling DOSBox:'), 16, 174, 470);
  FCommandLineEdit := AddEdit(16, 192, 470);

  { full width one below the other: caption translations can
    be too long for a two-column layout }
  FHideConsole := AddCheckBox(LangStr('SetupForm', 'HideDOSBoxConsole', 'Hide DOSBox console'), 16, 222, 470);
  FCenterWindow := AddCheckBox(LangStr('SetupForm', 'CenterDOSBoxWindow', 'Center DOSBox window'), 16, 246, 470);
  FDisableScreensaver := AddCheckBox(LangStr('SetupForm', 'DOSBoxDisableScreensaver', 'Disable screensaver'), 16, 270, 470);
  FDisableScreensaver.Hint := LangStr('SetupForm', 'DOSBoxDisableScreensaver', 'Disable screensaver when DOSBox is running');
  FDisableScreensaver.ShowHint := True;
  FWaitOnError := AddCheckBox(LangStr('SetupForm', 'DOSBoxWaitOnError', 'Wait before closing on error'), 16, 294, 470);
  FWaitOnError.Hint := LangStr('SetupForm', 'DOSBoxWaitOnError',
    'Wait before closing the console if DOSBox encounters an error');
  FWaitOnError.ShowHint := True;
  FCycleHotkeys := AddCheckBox(LangStr('LazDFend', 'CPUSpeedHotkeysCtrlF11F12', 'CPU speed hotkeys (Ctrl+F11/F12)'), 16, 318, 470);
  FCycleHotkeys.Hint := LangStr('LazDFend', 'AllowChangingCPUSpeedWithCtrlF11', 'Allow changing CPU speed with Ctrl+F11/F12 in DOSBox. Off by default so the keys do not clash with system shortcuts; speed is set by the profile Cycles value.');
  FCycleHotkeys.ShowHint := True;

  AddLabel(LangStr('LazDFend', 'KeyboardLayout', 'Keyboard layout:'), 16, 344, 228);
  FKeyboardCombo := AddCombo(16, 362, 228);
  SplitCommaList(DefaultValuesKeyboardLayout, FKeyboardCombo.Items);
  AddLabel(LangStr('LazDFend', 'Codepage', 'Codepage:'), 256, 344, 228);
  FCodepageCombo := AddCombo(256, 362, 228);
  SplitCommaList(DefaultValuesCodepage, FCodepageCombo.Items);

  AddLabel(LangStr('SetupForm', 'DOSBoxKeymapper', 'Keymapper config file:'), 16, 390, 470);
  FMapperEdit := AddEdit(16, 408, 380);
  AddBrowseBtn(407, @MapperBrowseClick);

  AddLabel(LangStr('SetupForm', 'DOSBoxLanguage', 'DOSBox language file:'), 16, 436, 228);
  FLangCombo := AddCombo(16, 454, 228);
  AddLabel(LangStr('SetupForm', 'DOSBoxVideoDriver', 'SDL videodriver:'), 256, 436, 228);
  FSDLCombo := AddCombo(256, 454, 228);
  FSDLCombo.Items.Add('DirectX');
  FSDLCombo.Items.Add('WinDIB');
  FSDLCombo.Items.Add('x11');
  FSDLCombo.Items.Add('wayland');
  FSDLCombo.Items.Add('offscreen');
  FSDLCombo.Hint := LangStr('LazDFend', 'SettingTheSDLVideodriverToWinDIBMay', 'Setting the SDL videodriver to "WinDIB" may solve keyboard problems. On Linux, DirectX/WinDIB are ignored; use e.g. x11 or wayland.');
  FSDLCombo.ShowHint := True;

  AddLabel(LangStr('LazDFend', 'CustomSettingsAppendedToTheGeneratedDOSBox', 'Custom settings (appended to the generated DOSBox conf):'), 16, 486, 470);
  FCustomMemo := TMemo.Create(Self);
  FCustomMemo.Parent := Self;
  FCustomMemo.Left := 16;
  FCustomMemo.Top := 504;
  FCustomMemo.Width := 470;
  FCustomMemo.Height := 50;
  FCustomMemo.Font.Name := 'Courier New';
  FCustomMemo.ScrollBars := ssVertical;
end;

procedure TDOSBoxPage.RebuildInstallCombo(ASelect: Integer);
var
  i: Integer;
begin
  FInstallCombo.Items.Clear;
  FInstallCombo.Items.Add(LangStr('Global', 'Default', 'Default'));
  for i := 1 to PrgSetup.DOSBoxSettingsCount - 1 do
    FInstallCombo.Items.Add(PrgSetup.DOSBoxSettings[i].Name);
  if ASelect < 0 then ASelect := 0;
  if ASelect >= FInstallCombo.Items.Count then
    ASelect := FInstallCombo.Items.Count - 1;
  FInstallCombo.ItemIndex := ASelect;
  FCurrentIndex := ASelect;
  FBtnDelInst.Enabled := ASelect > 0;
  FBtnRenameInst.Enabled := ASelect > 0;
end;

procedure TDOSBoxPage.InstallComboChange(Sender: TObject);
begin
  if FInstallCombo.ItemIndex < 0 then Exit;
  if FCurrentIndex >= 0 then
    SaveControlsToSetting(PrgSetup.DOSBoxSettings[FCurrentIndex]);
  FCurrentIndex := FInstallCombo.ItemIndex;
  FBtnDelInst.Enabled := FCurrentIndex > 0;
  FBtnRenameInst.Enabled := FCurrentIndex > 0;
  LoadSettingIntoControls(PrgSetup.DOSBoxSettings[FCurrentIndex]);
end;

procedure TDOSBoxPage.AddInstallClick(Sender: TObject);
var
  S: string;
begin
  if not InputQuery(LangStr('LazDFend', 'NewDOSBoxInstallation', 'New DOSBox installation'), LangStr('LazDFend', 'Name', 'Name:'), S) then Exit;
  S := Trim(S);
  if S = '' then Exit;
  if FCurrentIndex >= 0 then
    SaveControlsToSetting(PrgSetup.DOSBoxSettings[FCurrentIndex]);
  RebuildInstallCombo(PrgSetup.AddDOSBoxSetting(S));
  LoadSettingIntoControls(PrgSetup.DOSBoxSettings[FCurrentIndex]);
end;

procedure TDOSBoxPage.DelInstallClick(Sender: TObject);
begin
  if FCurrentIndex <= 0 then Exit;
  if MessageDlg(LangStr('LazDFend', 'DeleteDOSBoxInstallation', 'Delete DOSBox installation?'),
      Format(LangStr('LazDFend', 'DeleteInstallation', 'Delete installation "%s"?'), [PrgSetup.DOSBoxSettings[FCurrentIndex].Name]),
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  PrgSetup.DeleteDOSBoxSetting(FCurrentIndex);
  RebuildInstallCombo(0);
  LoadSettingIntoControls(PrgSetup.DOSBoxSettings[0]);
end;

procedure TDOSBoxPage.RenameInstallClick(Sender: TObject);
var
  S: string;
begin
  if FCurrentIndex <= 0 then Exit;
  S := PrgSetup.DOSBoxSettings[FCurrentIndex].Name;
  if not InputQuery(LangStr('LazDFend', 'RenameDOSBoxInstallation', 'Rename DOSBox installation'), LangStr('LazDFend', 'Name', 'Name:'), S) then Exit;
  S := Trim(S);
  if S = '' then Exit;
  PrgSetup.DOSBoxSettings[FCurrentIndex].Name := S;
  RebuildInstallCombo(FCurrentIndex);
end;

procedure TDOSBoxPage.BrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(nil);
  try
    Dlg.Title := LangStr('LazDFend', 'ChooseDOSBoxExecutable', 'Choose DOSBox executable');
    Dlg.Filter := LangStr('LazDFend', 'FilterExecutablesAll', 'Executable files (*.exe)|*.exe|All files (*.*)|*.*');
    Dlg.FileName := FDosBoxEdit.Text;
    if Dlg.Execute then
      FDosBoxEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TDOSBoxPage.MapperBrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(nil);
  try
    Dlg.Title := LangStr('SetupForm', 'DOSBoxKeymapper.Title', 'Choose keymapper config file');
    Dlg.Filter := LangStr('LazDFend', 'FilterMapperTextAll', 'Mapper files (*.map)|*.map|Text files (*.txt)|*.txt|All files (*.*)|*.*');
    Dlg.FileName := FMapperEdit.Text;
    if Dlg.Execute then
      FMapperEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

{ List of *.lng files from the emulator folder and the program's
  DOSBoxLang subfolder (oracle counterpart GetDOSBoxLangNamesAndFiles). }
procedure TDOSBoxPage.FillLanguageList;
var
  Dirs: TStringList;
  Rec: TSearchRec;
  i: Integer;
  Dir, Loc, Res: string;

  procedure AddDir(const D: string);
  begin
    if (D <> '') and DirectoryExists(D) and (Dirs.IndexOf(D) < 0) then
      Dirs.Add(D);
  end;

  procedure ScanDir(const D: string);
  var
    R: TSearchRec;
    K: Integer;
    Full, Pat: string;
  begin
    for K := 0 to 1 do
    begin
      if K = 0 then Pat := '*.lng' else Pat := '*.LNG';
      if FindFirst(IncludeTrailingPathDelimiter(D) + Pat,
        faAnyFile, R) = 0 then
      try
        repeat
          Full := IncludeTrailingPathDelimiter(D) + R.Name;
          if FLangFiles.IndexOf(Full) < 0 then
          begin
            FLangFiles.Add(Full);
            FLangCombo.Items.Add(ChangeFileExt(R.Name, ''));
          end;
        until FindNext(R) <> 0;
      finally
        FindClose(R);
      end;
    end;
  end;

begin
  FLangCombo.Items.Clear;
  FLangFiles.Clear;
  Dirs := TStringList.Create;
  try
    Loc := '';
    if (FCurrentIndex >= 0) and
       (FCurrentIndex < PrgSetup.DOSBoxSettingsCount) then
      Loc := Trim(PrgSetup.DOSBoxSettings[FCurrentIndex].Location);
    if Loc <> '' then
    begin
      Res := MakeAbsPath(Loc, FindProgramDir);
      if DirectoryExists(Res) then
        AddDir(Res)
      else if FileExists(Res) then
        AddDir(ExtractFilePath(Res));
    end;
    Dir := ExtractFilePath(BundledDOSBoxPath);
    if Dir <> '' then AddDir(Dir);
    AddDir(FindProgramDir + 'DOSBoxLang');
    for i := 0 to Dirs.Count - 1 do
      ScanDir(Dirs[i]);
  finally
    Dirs.Free;
  end;
end;

procedure TDOSBoxPage.LoadSettings;
begin
  RebuildInstallCombo(0);
  LoadSettingIntoControls(PrgSetup.DOSBoxSettings[0]);
end;

procedure TDOSBoxPage.LoadSettingIntoControls(ASetting: TDOSBoxSetting);
var
  Stored, Base: string;
  i: Integer;
begin
  if ASetting = nil then Exit;
  FDosBoxEdit.Text := ASetting.Location;
  FCommandLineEdit.Text := ASetting.CommandLineParameters;
  FHideConsole.Checked := ASetting.HideConsole;
  FCenterWindow.Checked := ASetting.CenterWindow;
  FDisableScreensaver.Checked := ASetting.DisableScreensaver;
  FWaitOnError.Checked := ASetting.WaitOnError;
  FCycleHotkeys.Checked := ASetting.CycleHotkeys;

  SelectComboValue(FKeyboardCombo, ASetting.KeyboardLayout, 0);
  if (FKeyboardCombo.Text = '') and (FKeyboardCombo.Items.Count > 0) then
    FKeyboardCombo.ItemIndex := 0;
  SelectComboValue(FCodepageCombo, ASetting.Codepage, 1);
  if (FCodepageCombo.Text = '') and (FCodepageCombo.Items.Count > 0) then
    FCodepageCombo.ItemIndex := 0;
  FMapperEdit.Text := ASetting.MapperFile;

  FillLanguageList;
  Stored := Trim(ASetting.LanguageFile);
  FLangCombo.ItemIndex := -1;
  for i := 0 to FLangFiles.Count - 1 do
    if SameText(FLangFiles[i], Stored) then
    begin
      FLangCombo.ItemIndex := i;
      Break;
    end;
  if FLangCombo.ItemIndex < 0 then
  begin
    Base := ChangeFileExt(ExtractFileName(
      StringReplace(Stored, '\', '/', [rfReplaceAll])), '');
    for i := 0 to FLangCombo.Items.Count - 1 do
      if SameText(FLangCombo.Items[i], Base) and (Base <> '') then
      begin
        FLangCombo.ItemIndex := i;
        Break;
      end;
  end;
  if (FLangCombo.ItemIndex < 0) and (Stored <> '') then
  begin
    // saved value is not in the list: keep it as free text
    FLangCombo.Items.Add(ChangeFileExt(ExtractFileName(
      StringReplace(Stored, '\', '/', [rfReplaceAll])), ''));
    FLangFiles.Add(Stored);
    FLangCombo.ItemIndex := FLangCombo.Items.Count - 1;
  end;
  if FLangCombo.ItemIndex < 0 then
    FLangCombo.Text := Stored;

  SelectComboValue(FSDLCombo, ASetting.SDLVideodriver, 0);
  if Trim(FSDLCombo.Text) = '' then
    FSDLCombo.Text := 'DirectX';

  FCustomMemo.Text := DecodeMultiline(ASetting.CustomSettings);
end;

procedure TDOSBoxPage.SaveSettings;
begin
  if (FCurrentIndex >= 0) and (FCurrentIndex < PrgSetup.DOSBoxSettingsCount) then
    SaveControlsToSetting(PrgSetup.DOSBoxSettings[FCurrentIndex]);
end;

procedure TDOSBoxPage.SaveControlsToSetting(ASetting: TDOSBoxSetting);
var
  LangValue: string;
begin
  if ASetting = nil then Exit;
  ASetting.Location := Trim(FDosBoxEdit.Text);
  ASetting.CommandLineParameters := Trim(FCommandLineEdit.Text);
  ASetting.HideConsole := FHideConsole.Checked;
  ASetting.CenterWindow := FCenterWindow.Checked;
  ASetting.DisableScreensaver := FDisableScreensaver.Checked;
  ASetting.WaitOnError := FWaitOnError.Checked;
  ASetting.CycleHotkeys := FCycleHotkeys.Checked;

  ASetting.KeyboardLayout := Trim(FKeyboardCombo.Text);
  ASetting.Codepage := Trim(FCodepageCombo.Text);
  ASetting.MapperFile := Trim(FMapperEdit.Text);
  if (FLangCombo.ItemIndex >= 0) and (FLangCombo.ItemIndex < FLangFiles.Count) and
     (FLangFiles[FLangCombo.ItemIndex] <> '') then
    LangValue := FLangFiles[FLangCombo.ItemIndex]
  else
    LangValue := Trim(FLangCombo.Text);
  ASetting.LanguageFile := LangValue;
  ASetting.SDLVideodriver := Trim(FSDLCombo.Text);
  ASetting.CustomSettings := EncodeMultiline(FCustomMemo.Text);
end;

procedure TDOSBoxPage.RestoreDefaults;
begin
  FDosBoxEdit.Text := '';
  FCommandLineEdit.Text := '';
  FHideConsole.Checked := True;
  FCenterWindow.Checked := False;
  FDisableScreensaver.Checked := False;
  FWaitOnError.Checked := True;
  FCycleHotkeys.Checked := False;
  if FKeyboardCombo.Items.Count > 0 then FKeyboardCombo.ItemIndex := 0;
  if FCodepageCombo.Items.Count > 0 then FCodepageCombo.ItemIndex := 0;
  FMapperEdit.Text := '.\mapper.map';
  if FLangCombo.Items.Count > 0 then
    FLangCombo.ItemIndex := 0
  else
    FLangCombo.Text := '';
  FSDLCombo.Text := 'DirectX';
  FCustomMemo.Lines.Clear;
end;

{ TMenuBarPage }

constructor TMenuBarPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetMenuBar', 'Menu bar');
  FDescription := LangStr('LazDFend', 'SetupDescMenuBar',
    'Visible entries in the main menu bar.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TMenuBarPage.BuildPage;
begin
  FShowMainMenu := AddCheckBox(LangStr('Menu', 'View.ShowMenubar', 'Show menubar'), 16, 78, 468);
end;

procedure TMenuBarPage.LoadSettings;
begin
  FShowMainMenu.Checked := PrgSetup.ShowMainMenu;
end;

procedure TMenuBarPage.SaveSettings;
begin
  PrgSetup.ShowMainMenu := FShowMainMenu.Checked;
end;

procedure TMenuBarPage.RestoreDefaults;
begin
  FShowMainMenu.Checked := True;
end;

{ TSetupToolbarPage }

constructor TSetupToolbarPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetToolbar', 'Toolbar');
  FDescription := LangStr('LazDFend', 'SetupDescToolbar',
    'Toolbar visibility and visible buttons.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TSetupToolbarPage.BuildPage;
var
  B: TBitBtn;

  procedure AddBtnCheck(AIndex: Integer; const ACaption: string);
  begin
    FButtons[AIndex] := TCheckBox.Create(Self);
    FButtons[AIndex].Parent := FButtonsPanel;
    FButtons[AIndex].Left := 8;
    FButtons[AIndex].Top := 6 + AIndex * 26;
    FButtons[AIndex].Width := 420;
    FButtons[AIndex].Height := 24;
    FButtons[AIndex].Caption := ACaption;
  end;

begin
  FShowToolbar := AddCheckBox(LangStr('SetupForm', 'Toolbar.Visible', 'Show toolbar'), 16, 78, 468);
  AddLabel(LangStr('SetupForm', 'Toolbar.VisibleButtons', 'Visible buttons:'), 16, 108, 470);
  { Real TCheckBox controls instead of TCheckListBox: the glyph is
    always drawn in full (the theme listbox glyph can clip it) }
  FButtonsPanel := TPanel.Create(Self);
  FButtonsPanel.Parent := Self;
  FButtonsPanel.Left := 32;
  FButtonsPanel.Top := 126;
  FButtonsPanel.Width := 440;
  FButtonsPanel.Height := 216;
  FButtonsPanel.BevelOuter := bvLowered;
  FButtonsPanel.BevelInner := bvNone;
  { order as oracle ButtonsListBox (SetupFrameToolbarUnit) }
  AddBtnCheck(0, 'Close');
  AddBtnCheck(1, 'Run');
  AddBtnCheck(2, 'Run setup');
  AddBtnCheck(3, 'Add');
  AddBtnCheck(4, 'Edit');
  AddBtnCheck(5, 'Delete');
  AddBtnCheck(6, 'Search box');
  AddBtnCheck(7, 'Help');
  FShowCaptions := AddCheckBox(LangStr('SetupForm', 'Toolbar.CaptionsVisible', 'Show captions'), 16, 348, 468);
  AddLabel(LangStr('SetupForm', 'Font.Size', 'Font size:'), 16, 374, 120);
  FFontSize := TSpinEdit.Create(Self);
  FFontSize.Parent := Self;
  FFontSize.Left := 116;
  FFontSize.Top := 370;
  FFontSize.Width := 70;
  FFontSize.Height := 24;
  FFontSize.MinValue := 0;
  FFontSize.MaxValue := 72;
  AddLabel(LangStr('SetupForm', 'AddButtonFunction', 'Add button function:'), 16, 402, 180);
  FAddFuncCombo := TComboBox.Create(Self);
  FAddFuncCombo.Parent := Self;
  FAddFuncCombo.Left := 220;
  FAddFuncCombo.Top := 398;
  FAddFuncCombo.Width := 220;
  FAddFuncCombo.Height := 26;
  FAddFuncCombo.Style := csDropDownList;
  FAddFuncCombo.Items.Add(LangStr('SetupForm', 'AddButtonFunction.Add', 'Add dialog'));
  FAddFuncCombo.Items.Add(LangStr('SetupForm', 'AddButtonFunction.Wizard', 'Wizard'));
  FAddFuncCombo.Items.Add(LangStr('SetupForm', 'AddButtonFunction.Menu', 'Selection menu'));
  FToolbarImageChk := AddCheckBox(LangStr('SetupForm', 'BackgroundColor.Image', 'Background image file:'), 16, 434, 468);
  FToolbarImageChk.OnClick := @ToolbarImageChkClick;
  FToolbarImageEdit := AddEdit(16, 458, 360);
  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 384;
  B.Top := 457;
  B.Width := 80;
  B.Height := 26;
  B.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  SetBtnGlyph(B, 'folder_page.gif');
  B.OnClick := @ToolbarImageBrowseClick;
end;

procedure TSetupToolbarPage.ToolbarImageChkClick(Sender: TObject);
begin
  FToolbarImageEdit.Enabled := FToolbarImageChk.Checked;
end;

procedure TSetupToolbarPage.ToolbarImageBrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'ChooseToolbarBackgroundImage', 'Choose toolbar background image');
    Dlg.Filter := LangStr('LazDFend', 'FilterImageFilesAll', 'Image files (*.gif;*.jpg;*.png;*.bmp)|*.gif;*.jpg;*.png;*.bmp|All files (*.*)|*.*');
    Dlg.FileName := FToolbarImageEdit.Text;
    if Dlg.Execute then
      FToolbarImageEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TSetupToolbarPage.LoadSettings;
begin
  FShowToolbar.Checked := PrgSetup.ShowToolbar;
  FButtons[0].Checked := PrgSetup.ShowToolbarButtonClose;
  FButtons[1].Checked := PrgSetup.ShowToolbarButtonRun;
  FButtons[2].Checked := PrgSetup.ShowToolbarButtonRunSetup;
  FButtons[3].Checked := PrgSetup.ShowToolbarButtonAdd;
  FButtons[4].Checked := PrgSetup.ShowToolbarButtonEdit;
  FButtons[5].Checked := PrgSetup.ShowToolbarButtonDelete;
  FButtons[6].Checked := PrgSetup.ShowSearchBox;
  FButtons[7].Checked := PrgSetup.ShowToolbarButtonHelp;
  FShowCaptions.Checked := PrgSetup.ShowToolbarCaptions;
  FFontSize.Value := PrgSetup.ToolbarFontSize;
  FAddFuncCombo.ItemIndex := PrgSetup.AddButtonFunction;
  if (FAddFuncCombo.ItemIndex < 0) or (FAddFuncCombo.ItemIndex > 2) then
    FAddFuncCombo.ItemIndex := 2;
  FToolbarImageChk.Checked := Trim(PrgSetup.ToolbarBackground) <> '';
  FToolbarImageEdit.Text := PrgSetup.ToolbarBackground;
  FToolbarImageEdit.Enabled := FToolbarImageChk.Checked;
end;

procedure TSetupToolbarPage.SaveSettings;
begin
  PrgSetup.ShowToolbar := FShowToolbar.Checked;
  PrgSetup.ShowToolbarButtonClose := FButtons[0].Checked;
  PrgSetup.ShowToolbarButtonRun := FButtons[1].Checked;
  PrgSetup.ShowToolbarButtonRunSetup := FButtons[2].Checked;
  PrgSetup.ShowToolbarButtonAdd := FButtons[3].Checked;
  PrgSetup.ShowToolbarButtonEdit := FButtons[4].Checked;
  PrgSetup.ShowToolbarButtonDelete := FButtons[5].Checked;
  PrgSetup.ShowSearchBox := FButtons[6].Checked;
  PrgSetup.ShowToolbarButtonHelp := FButtons[7].Checked;
  PrgSetup.ShowToolbarCaptions := FShowCaptions.Checked;
  PrgSetup.ToolbarFontSize := FFontSize.Value;
  if FAddFuncCombo.ItemIndex >= 0 then
    PrgSetup.AddButtonFunction := FAddFuncCombo.ItemIndex;
  if FToolbarImageChk.Checked then
    PrgSetup.ToolbarBackground := Trim(FToolbarImageEdit.Text)
  else
    PrgSetup.ToolbarBackground := '';
end;

procedure TSetupToolbarPage.RestoreDefaults;
begin
  FShowToolbar.Checked := True;
  FButtons[0].Checked := False;
  FButtons[1].Checked := True;
  FButtons[2].Checked := False;
  FButtons[3].Checked := True;
  FButtons[4].Checked := True;
  FButtons[5].Checked := True;
  FButtons[6].Checked := True;
  FButtons[7].Checked := True;
  FShowCaptions.Checked := True;
  FFontSize.Value := 9;
  FAddFuncCombo.ItemIndex := 2;
  FToolbarImageChk.Checked := False;
  FToolbarImageEdit.Text := '';
  FToolbarImageEdit.Enabled := False;
end;

{ TSetupGamesListPage }

constructor TSetupGamesListPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetGamesList', 'Games list');
  FDescription := LangStr('LazDFend', 'SetupDescGamesList',
    'Appearance of the games list.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TSetupGamesListPage.BuildPage;
begin
  AddLabel(LangStr('SetupForm', 'FontStyleForFavorites', 'Favorites:'), 16, 80, 470);
  FFavBold := AddCheckBox(LangStr('SetupForm', 'FontStyleForFavorites.Bold', 'Bold'), 32, 100, 120);
  FFavItalic := AddCheckBox(LangStr('SetupForm', 'FontStyleForFavorites.Italic', 'Italic'), 160, 100, 120);
  FFavUnderline := AddCheckBox(LangStr('SetupForm', 'FontStyleForFavorites.Underline', 'Underline'), 288, 100, 120);

  AddLabel(LangStr('SetupForm', 'FontStyleForNonFavorites', 'Other games:'), 16, 136, 470);
  FNormBold := AddCheckBox(LangStr('SetupForm', 'FontStyleForFavorites.Bold', 'Bold'), 32, 156, 120);
  FNormItalic := AddCheckBox(LangStr('SetupForm', 'FontStyleForFavorites.Italic', 'Italic'), 160, 156, 120);
  FNormUnderline := AddCheckBox(LangStr('SetupForm', 'FontStyleForFavorites.Underline', 'Underline'), 288, 156, 120);

  FRestoreSelected := AddCheckBox(LangStr('SetupForm', 'RestoreSelectedProfile', 'Restore last selected profile on restart'), 16, 198, 468);
end;

procedure TSetupGamesListPage.LoadSettings;
begin
  FFavBold.Checked := PrgSetup.FavoritesBold;
  FFavItalic.Checked := PrgSetup.FavoritesItalic;
  FFavUnderline.Checked := PrgSetup.FavoritesUnderline;
  FNormBold.Checked := PrgSetup.NonFavoritesBold;
  FNormItalic.Checked := PrgSetup.NonFavoritesItalic;
  FNormUnderline.Checked := PrgSetup.NonFavoritesUnderline;
  FRestoreSelected.Checked := PrgSetup.RestoreLastSelectedProfile;
end;

procedure TSetupGamesListPage.SaveSettings;
begin
  PrgSetup.FavoritesBold := FFavBold.Checked;
  PrgSetup.FavoritesItalic := FFavItalic.Checked;
  PrgSetup.FavoritesUnderline := FFavUnderline.Checked;
  PrgSetup.NonFavoritesBold := FNormBold.Checked;
  PrgSetup.NonFavoritesItalic := FNormItalic.Checked;
  PrgSetup.NonFavoritesUnderline := FNormUnderline.Checked;
  PrgSetup.RestoreLastSelectedProfile := FRestoreSelected.Checked;
end;

procedure TSetupGamesListPage.RestoreDefaults;
begin
  FFavBold.Checked := True;
  FFavItalic.Checked := False;
  FFavUnderline.Checked := False;
  FNormBold.Checked := False;
  FNormItalic.Checked := False;
  FNormUnderline.Checked := False;
  FRestoreSelected.Checked := False;
end;

{ TUserInterfacePage }

function StrToColorDef(const S: string; ADef: TColor): TColor;
begin
  try
    Result := StringToColor(S);
  except
    Result := ADef;
  end;
end;

procedure SetColorBtn(B: TBitBtn; const AColorName: string; ADef: TColor);
var
  C: TColor;
begin
  if B = nil then Exit;
  C := StrToColorDef(AColorName, ADef);
  B.Tag := PtrInt(C);
  B.Color := C;
end;

constructor TUserInterfacePage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'UserInterfaceSheet', 'User interface');
  FDescription := LangStr('LazDFend', 'SetupDescUserInterface',
    'Colours, fonts and general look of the interface.');
  FIconSetNames := TStringList.Create;
  FIconSetAuthors := TStringList.Create;
  inherited Create(AOwner);
  InitializePage;
end;

destructor TUserInterfacePage.Destroy;
begin
  FIconSetNames.Free;
  FIconSetAuthors.Free;
  inherited Destroy;
end;

procedure TUserInterfacePage.BuildPage;

  function AddColorBtn(AX, AY: Integer): TBitBtn;
  begin
    Result := TBitBtn.Create(Self);
    Result.Parent := Self;
    Result.Left := AX;
    Result.Top := AY;
    Result.Width := 64;
    Result.Height := 24;
    Result.Tag := PtrInt(clWindow);
    Result.Color := clWindow;
    Result.OnClick := @ColorBtnClick;
  end;

  procedure AddAppearanceGroup(const ATitle: string; AX, AY: Integer;
    AWithFontColor: Boolean;
    out ASize: TSpinEdit; out AFontBtn, ABgBtn: TBitBtn);
  var
    L: TLabel;
  begin
    L := AddLabel(ATitle, AX, AY, 230);
    L.Font.Style := [fsBold];
    AddLabel(LangStr('SetupForm', 'Font.Size', 'Font size') + ':', AX,
      AY + 21, 108);
    ASize := TSpinEdit.Create(Self);
    ASize.Parent := Self;
    ASize.Left := AX + 112;
    ASize.Top := AY + 18;
    ASize.Width := 64;
    ASize.Height := 24;
    ASize.MinValue := 0;
    ASize.MaxValue := 72;
    ASize.Value := 9;
    if AWithFontColor then
    begin
      AddLabel(LangStr('SetupForm', 'Font.Color', 'Font color') + ':', AX,
        AY + 47, 108);
      AFontBtn := AddColorBtn(AX + 112, AY + 44);
    end
    else
      AFontBtn := nil;
    AddLabel(LangStr('SetupForm', 'BackgroundColor.Color', 'Background color') +
      ':', AX, AY + 73, 108);
    ABgBtn := AddColorBtn(AX + 112, AY + 70);
  end;

begin
  AddLabel(LangStr('SetupForm', 'StartSizeLabel', 'Window size at program start:'), 16, 76, 470);
  FStartSizeCombo := TComboBox.Create(Self);
  FStartSizeCombo.Parent := Self;
  FStartSizeCombo.Left := 16;
  FStartSizeCombo.Top := 94;
  FStartSizeCombo.Width := 320;
  FStartSizeCombo.Height := 26;
  FStartSizeCombo.Style := csDropDownList;
  FStartSizeCombo.Items.Add(LangStr('SetupForm', 'StartSizeNormal', 'Default size'));
  FStartSizeCombo.Items.Add(LangStr('SetupForm', 'StartSizeLast', 'Restore window size from previous session'));
  FStartSizeCombo.Items.Add(LangStr('SetupForm', 'StartSizeMinimized', 'Start minimized'));
  FStartSizeCombo.Items.Add(LangStr('SetupForm', 'StartSizeMaximized', 'Start maximized'));
  FStartSizeCombo.Items.Add(LangStr('LazDFend', 'StartSizeFullscreen', 'Fullscreen mode without window frame'));

  AddLabel(LangStr('SetupForm', 'IconSets', 'Icon set:'), 16, 128, 240);
  FIconSets := TListBox.Create(Self);
  FIconSets.Parent := Self;
  FIconSets.Left := 16;
  FIconSets.Top := 146;
  FIconSets.Width := 240;
  FIconSets.Height := 80;
  FIconSets.OnClick := @IconSetClick;
  AddLabel(LangStr('SetupForm', 'IconSets.Preview', 'Preview:'), 272, 128, 100);
  FPreviewImage := TImage.Create(Self);
  FPreviewImage.Parent := Self;
  FPreviewImage.Left := 272;
  FPreviewImage.Top := 146;
  { oracle IconSetImage: 6 * 16 px icons in a row (GetExampleImage) }
  FPreviewImage.Width := 113;
  FPreviewImage.Height := 20;
  FPreviewImage.Stretch := False;
  AddLabel(LangStr('SetupForm', 'IconSets.Author', 'Author:'), 16, 232, 58);
  FAuthorLabel := AddLabel('', 78, 232, 220);

  AddLabel(LangStr('LazDFend', 'AppearanceFontsAndColors', 'Appearance (fonts and colors):'), 16, 258, 470);
  AddAppearanceGroup(LangStr('SetupForm', 'GamesListGUI.ListAppearance', 'Games list'), 16, 280, True,
    FListSize, FListFontColorBtn, FListBgBtn);
  AddAppearanceGroup(LangStr('SetupForm', 'GamesListGUI.TreeAppearance', 'Games tree'), 252, 280, True,
    FTreeSize, FTreeFontColorBtn, FTreeBgBtn);
  AddAppearanceGroup(LangStr('SetupForm', 'GamesListGUI.ScreenshotListAppearance', 'Screenshots list'), 16, 382, True,
    FShotSize, FShotFontColorBtn, FShotBgBtn);
  AddAppearanceGroup(LangStr('SetupForm', 'Toolbar', 'Toolbar'), 252, 382, False,
    FToolbarSize, FToolbarBgBtn, FToolbarBgBtn);
end;

procedure TUserInterfacePage.IconSetClick(Sender: TObject);
begin
  UpdateIconSetPreview;
end;

procedure TUserInterfacePage.ColorBtnClick(Sender: TObject);
var
  Dlg: TColorDialog;
  B: TBitBtn;
begin
  B := TBitBtn(Sender);
  Dlg := TColorDialog.Create(Self);
  try
    Dlg.Color := TColor(B.Tag);
    if Dlg.Execute then
    begin
      B.Tag := PtrInt(Dlg.Color);
      B.Color := Dlg.Color;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TUserInterfacePage.UpdateIconSetPreview;
const
  { oracle GetExampleImage: first 6 icons of the [Main] slot (0..5) }
  Slots: array[0..5] of string = (
    'disk.gif', 'action_go.gif', 'cog.gif', 'add.gif', 'pencil.gif',
    'delete.gif');
var
  Idx, K, X, Y: Integer;
  IconSetName: string;
  OutImg: TLazIntfImage;
  SrcImg: TLazIntfImage;
  C: TFPColor;
  OutBmp: TBitmap;
  R, G, B, A: Integer;
begin
  Idx := FIconSets.ItemIndex;
  if Idx < 0 then
  begin
    FAuthorLabel.Caption := '';
    FPreviewImage.Picture.Graphic := nil;
    Exit;
  end;
  FAuthorLabel.Caption := FIconSetAuthors[Idx];
  IconSetName := FIconSetNames[Idx];

  { TLazIntfImage.Create(w,h,[]) has no format description (SetColor is NULL);
    as in LCL: empty intf image then DataDescription from widgetset }
  OutImg := TLazIntfImage.Create(0, 0);
  try
    OutImg.DataDescription := QueryDescription([riqfRGB, riqfAlpha], 6 * 16, 16);
    for Y := 0 to 15 do
      for X := 0 to 6 * 16 - 1 do
        OutImg.Colors[X, Y] := FPColor(65535, 65535, 65535, 65535);
    for K := 0 to High(Slots) do
    begin
      SrcImg := LoadIconIntfImageForSet(IconSetName, Slots[K]);
      if SrcImg = nil then Continue;
      try
        for Y := 0 to 15 do
          for X := 0 to 15 do
          begin
            if (X >= SrcImg.Width) or (Y >= SrcImg.Height) then Continue;
            C := SrcImg.Colors[X, Y];
            A := C.alpha;
            if A = 0 then Continue;
            { transparency via white background (oracle replaces
              the transparent color with white) }
            R := (C.red * A + 65535 * (65535 - A)) div 65535;
            G := (C.green * A + 65535 * (65535 - A)) div 65535;
            B := (C.blue * A + 65535 * (65535 - A)) div 65535;
            OutImg.Colors[K * 16 + X, Y] := FPColor(R, G, B, 65535);
          end;
      finally
        SrcImg.Free;
      end;
    end;
    OutBmp := TBitmap.Create;
    try
      OutBmp.LoadFromIntfImage(OutImg);
      FPreviewImage.Picture.Bitmap.Assign(OutBmp);
    finally
      OutBmp.Free;
    end;
  finally
    OutImg.Free;
  end;
end;

procedure TUserInterfacePage.LoadSettings;
var
  Rec: TSearchRec;
  Ini: TMemIniFile;
  BaseDir, DirName, DisplayName: string;
  i: Integer;
begin
  FStartSizeCombo.ItemIndex := PrgSetup.StartWindowSize;
  if (FStartSizeCombo.ItemIndex < 0) or
     (FStartSizeCombo.ItemIndex >= FStartSizeCombo.Items.Count) then
    FStartSizeCombo.ItemIndex := 0;

  FIconSets.Items.Clear;
  FIconSetNames.Clear;
  FIconSetAuthors.Clear;
  BaseDir := FindProgramDir + 'IconSets';
  if DirectoryExists(BaseDir) and
     (FindFirst(IncludeTrailingPathDelimiter(BaseDir) + '*', faDirectory, Rec) = 0) then
  try
    repeat
      if (Rec.Name = '.') or (Rec.Name = '..') then Continue;
      DirName := Rec.Name;
      DisplayName := DirName;
      Ini := nil;
      if FileExists(IncludeTrailingPathDelimiter(BaseDir) + DirName +
          PathDelim + 'Icons.ini') then
      begin
        Ini := TMemIniFile.Create(IncludeTrailingPathDelimiter(BaseDir) +
          DirName + PathDelim + 'Icons.ini');
        DisplayName := Ini.ReadString('Information', 'Name', DirName);
      end;
      FIconSets.Items.Add(DisplayName);
      FIconSetNames.Add(DirName);
      if Ini <> nil then
      begin
        FIconSetAuthors.Add(Ini.ReadString('Information', 'Author', ''));
        Ini.Free;
      end
      else
        FIconSetAuthors.Add('');
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
  FIconSets.ItemIndex := -1;
  for i := 0 to FIconSetNames.Count - 1 do
    if SameText(FIconSetNames[i], Trim(PrgSetup.IconSet)) then
    begin
      FIconSets.ItemIndex := i;
      Break;
    end;
  if FIconSets.ItemIndex < 0 then
    for i := 0 to FIconSetNames.Count - 1 do
      if SameText(FIconSetNames[i], 'Modern') then
      begin
        FIconSets.ItemIndex := i;
        Break;
      end;
  UpdateIconSetPreview;

  FListSize.Value := PrgSetup.GamesListViewFontSize;
  FTreeSize.Value := PrgSetup.GamesTreeViewFontSize;
  FShotSize.Value := PrgSetup.ScreenshotsListViewFontSize;
  FToolbarSize.Value := PrgSetup.ToolbarFontSize;
  SetColorBtn(FListFontColorBtn, PrgSetup.GamesListViewFontColor, clWindowText);
  SetColorBtn(FListBgBtn, PrgSetup.GamesListViewBackground, clWindow);
  SetColorBtn(FTreeFontColorBtn, PrgSetup.GamesTreeViewFontColor, clWindowText);
  SetColorBtn(FTreeBgBtn, PrgSetup.GamesTreeViewBackground, clWindow);
  SetColorBtn(FShotFontColorBtn, PrgSetup.ScreenshotsListViewFontColor, clWindowText);
  SetColorBtn(FShotBgBtn, PrgSetup.ScreenshotsListViewBackground, clWindow);
  SetColorBtn(FToolbarBgBtn, PrgSetup.ToolbarBackground, clBtnFace);
end;

procedure TUserInterfacePage.SaveSettings;
begin
  if FStartSizeCombo.ItemIndex >= 0 then
    PrgSetup.StartWindowSize := FStartSizeCombo.ItemIndex;
  if (FIconSets.ItemIndex >= 0) and (FIconSets.ItemIndex < FIconSetNames.Count) then
    PrgSetup.IconSet := FIconSetNames[FIconSets.ItemIndex];
  PrgSetup.GamesListViewFontSize := FListSize.Value;
  PrgSetup.GamesTreeViewFontSize := FTreeSize.Value;
  PrgSetup.ScreenshotsListViewFontSize := FShotSize.Value;
  PrgSetup.ToolbarFontSize := FToolbarSize.Value;
  PrgSetup.GamesListViewFontColor := ColorToString(TColor(FListFontColorBtn.Tag));
  PrgSetup.GamesListViewBackground := ColorToString(TColor(FListBgBtn.Tag));
  PrgSetup.GamesTreeViewFontColor := ColorToString(TColor(FTreeFontColorBtn.Tag));
  PrgSetup.GamesTreeViewBackground := ColorToString(TColor(FTreeBgBtn.Tag));
  PrgSetup.ScreenshotsListViewFontColor := ColorToString(TColor(FShotFontColorBtn.Tag));
  PrgSetup.ScreenshotsListViewBackground := ColorToString(TColor(FShotBgBtn.Tag));
  PrgSetup.ToolbarBackground := ColorToString(TColor(FToolbarBgBtn.Tag));
end;

procedure TUserInterfacePage.RestoreDefaults;
var
  i: Integer;
begin
  FStartSizeCombo.ItemIndex := 0;
  FIconSets.ItemIndex := -1;
  for i := 0 to FIconSetNames.Count - 1 do
    if SameText(FIconSetNames[i], 'Modern') then
    begin
      FIconSets.ItemIndex := i;
      Break;
    end;
  UpdateIconSetPreview;
  FListSize.Value := 9;
  FTreeSize.Value := 9;
  FShotSize.Value := 9;
  FToolbarSize.Value := 9;
  SetColorBtn(FListFontColorBtn, 'clWindowText', clWindowText);
  SetColorBtn(FListBgBtn, 'clWindow', clWindow);
  SetColorBtn(FTreeFontColorBtn, 'clWindowText', clWindowText);
  SetColorBtn(FTreeBgBtn, 'clWindow', clWindow);
  SetColorBtn(FShotFontColorBtn, 'clWindowText', clWindowText);
  SetColorBtn(FShotBgBtn, 'clWindow', clWindow);
  SetColorBtn(FToolbarBgBtn, 'clBtnFace', clBtnFace);
end;

{ TColumnsPage }

{ Oracle column numbering (GameDBTools): 1=Setup, 2=Genre,
  3=Developer, 4=Publisher, 5=Year, 6=Language, 7=Notes,
  8=Number of starts; Name is always column 0. User columns
  (oracle Add/Del on this page) do not exist in our version. }
const
  ColumnNames: array[1..8] of string =
    ('Setup', 'Genre', 'Developer', 'Publisher', 'Year', 'Language',
     'Notes', 'Number of starts');

constructor TColumnsPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetColumns', 'Columns');
  FDescription := LangStr('LazDFend', 'SetupDescColumns',
    'Order, visibility and widths of the columns in the games list.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TColumnsPage.BuildPage;
var
  i: Integer;
begin
  AddLabel(LangStr('SetupForm', 'ListViewInfo', 'Columns (check = visible):'), 16, 78, 470);
  { Real TCheckBox controls in the panel (the theme listbox glyph can clip) }
  FColPanel := TPanel.Create(Self);
  FColPanel.Parent := Self;
  FColPanel.Left := 16;
  FColPanel.Top := 96;
  FColPanel.Width := 300;
  FColPanel.Height := 220;
  FColPanel.BevelOuter := bvLowered;
  FColPanel.BevelInner := bvNone;
  for i := 0 to 7 do
  begin
    FColChecks[i] := TCheckBox.Create(Self);
    FColChecks[i].Parent := FColPanel;
    FColChecks[i].Left := 8;
    FColChecks[i].Top := 6 + i * 26;
    FColChecks[i].Width := 284;
    FColChecks[i].Height := 24;
    FColChecks[i].Tag := i;
    FColChecks[i].OnClick := @RowClick;
    FColChecks[i].Visible := False;
  end;
  FRowCount := 0;
  FSelectedRow := -1;
  FUpBtn := TBitBtn.Create(Self);
  FUpBtn.Parent := Self;
  FUpBtn.Left := 324;
  FUpBtn.Top := 96;
  FUpBtn.Width := 80;
  FUpBtn.Height := 26;
  FUpBtn.Caption := LangStr('Keys', 'Up', 'Up');
  SetBtnGlyph(FUpBtn, 'arrow_up.gif');
  FUpBtn.OnClick := @UpClick;
  FDownBtn := TBitBtn.Create(Self);
  FDownBtn.Parent := Self;
  FDownBtn.Left := 324;
  FDownBtn.Top := 126;
  FDownBtn.Width := 80;
  FDownBtn.Height := 26;
  FDownBtn.Caption := LangStr('Keys', 'Down', 'Down');
  SetBtnGlyph(FDownBtn, 'arrow_down.gif');
  FDownBtn.OnClick := @DownClick;
  FStoreWidths := AddCheckBox(LangStr('SetupForm', 'RestoreColumnWidthsOnStart', 'Store column widths'), 16, 324, 468);
  FGridLines := AddCheckBox(LangStr('SetupForm', 'ShowGridLinesInDetailsMode', 'Grid lines in games list'), 16, 348, 468);
  FTooltipsChk := AddCheckBox(LangStr('Menu', 'View.ShowTooltips', 'Tooltips in games list'), 16, 376, 468);
  AddLabel(LangStr('SetupForm', 'NoteLinesInTooltips',
    'Maximum number of note lines in the games list:'), 16, 404, 470);
  FNoteLinesSpin := TSpinEdit.Create(Self);
  FNoteLinesSpin.Parent := Self;
  FNoteLinesSpin.Left := 16;
  FNoteLinesSpin.Top := 428;
  FNoteLinesSpin.Width := 80;
  FNoteLinesSpin.Height := 24;
  FNoteLinesSpin.MinValue := 1;
  FNoteLinesSpin.MaxValue := 100;
end;

procedure TColumnsPage.RowClick(Sender: TObject);
begin
  FSelectedRow := TCheckBox(Sender).Tag;
  RefreshRowHighlight;
end;

procedure TColumnsPage.RefreshRowHighlight;
var
  r: Integer;
begin
  for r := 0 to 7 do
    if FColChecks[r] <> nil then
    begin
      if r = FSelectedRow then
        FColChecks[r].Font.Style := [fsBold]
      else
        FColChecks[r].Font.Style := [];
    end;
end;

procedure TColumnsPage.MoveSelected(ADelta: Integer);
var
  i, j, TmpNr: Integer;
  TmpCaption: string;
  WasChecked: Boolean;
begin
  i := FSelectedRow;
  if (i < 0) or (i >= FRowCount) then Exit;
  j := i + ADelta;
  if (j < 0) or (j >= FRowCount) then Exit;
  TmpNr := FColNrs[i];
  FColNrs[i] := FColNrs[j];
  FColNrs[j] := TmpNr;
  TmpCaption := FColChecks[i].Caption;
  FColChecks[i].Caption := FColChecks[j].Caption;
  FColChecks[j].Caption := TmpCaption;
  WasChecked := FColChecks[i].Checked;
  FColChecks[i].Checked := FColChecks[j].Checked;
  FColChecks[j].Checked := WasChecked;
  FSelectedRow := j;
  RefreshRowHighlight;
end;

procedure TColumnsPage.UpClick(Sender: TObject);
begin
  MoveSelected(-1);
end;

procedure TColumnsPage.DownClick(Sender: TObject);
begin
  MoveSelected(1);
end;

procedure TColumnsPage.LoadSettings;
var
  O, V: string;
  i, Nr: Integer;
  Seen: array[1..8] of Boolean;

  procedure AddCol(ANr: Integer);
  var
    R: Integer;
  begin
    R := FRowCount;
    if R > 7 then Exit;
    FColNrs[R] := ANr;
    FColChecks[R].Caption := ColumnNames[ANr];
    if (ANr >= 1) and (ANr <= Length(V)) then
      FColChecks[R].Checked := V[ANr] <> '0'
    else
      FColChecks[R].Checked := True;
    FColChecks[R].Visible := True;
    Inc(FRowCount);
    Seen[ANr] := True;
  end;

begin
  O := PrgSetup.ColOrder;
  V := PrgSetup.ColVisible;
  for i := 1 to 8 do Seen[i] := False;
  FRowCount := 0;
  for i := 0 to 7 do FColChecks[i].Visible := False;
  for i := 1 to Length(O) do
  begin
    Nr := -1;
    if O[i] in ['1'..'9'] then
      Nr := StrToInt(O[i])
    else if O[i] in ['A'..'Z'] then
      Nr := Ord(O[i]) - Ord('A') + 10
    else if O[i] in ['a'..'z'] then
      Nr := Ord(O[i]) - Ord('a') + 10;
    if (Nr >= 1) and (Nr <= 8) and (not Seen[Nr]) then AddCol(Nr);
  end;
  for i := 1 to 8 do
    if not Seen[i] then AddCol(i);
  FSelectedRow := 0;
  RefreshRowHighlight;
  FStoreWidths.Checked := PrgSetup.StoreColWidths;
  FGridLines.Checked := PrgSetup.GridLinesInGamesList;
  FTooltipsChk.Checked := PrgSetup.TooltipsInGamesList;
  FNoteLinesSpin.Value := PrgSetup.NoteLinesInTooltips;
end;

procedure TColumnsPage.SaveSettings;
var
  i, Nr: Integer;
  NewVisible: string;
begin
  PrgSetup.ColOrder := '';
  NewVisible := '11111111';
  for i := 0 to FRowCount - 1 do
  begin
    Nr := FColNrs[i];
    if (Nr >= 1) and (Nr <= 8) then
    begin
      PrgSetup.ColOrder := PrgSetup.ColOrder + Chr(Ord('0') + Nr);
      if not FColChecks[i].Checked then
        NewVisible[Nr] := '0';
    end;
  end;
  PrgSetup.ColVisible := NewVisible;
  PrgSetup.StoreColWidths := FStoreWidths.Checked;
  PrgSetup.GridLinesInGamesList := FGridLines.Checked;
  PrgSetup.TooltipsInGamesList := FTooltipsChk.Checked;
  PrgSetup.NoteLinesInTooltips := FNoteLinesSpin.Value;
end;

procedure TColumnsPage.RestoreDefaults;
var
  i: Integer;
begin
  FRowCount := 0;
  for i := 1 to 8 do
  begin
    FColNrs[FRowCount] := i;
    FColChecks[FRowCount].Caption := ColumnNames[i];
    { oracle default ColVisible 11111100: Notes/Starts hidden }
    FColChecks[FRowCount].Checked := i <= 6;
    FColChecks[FRowCount].Visible := True;
    Inc(FRowCount);
  end;
  FSelectedRow := 0;
  RefreshRowHighlight;
  FStoreWidths.Checked := False;
  FGridLines.Checked := False;
  FTooltipsChk.Checked := True;
  FNoteLinesSpin.Value := 5;
end;

{ TTreePage }

const
  TreeGroupNames: array[1..8] of string =
    ('Genre', 'Developer', 'Publisher', 'Year', 'Language', 'License',
     'Emulation type', 'Recently played');

constructor TTreePage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetGamesListTree', 'Games list tree');
  FDescription := LangStr('LazDFend', 'SetupDescTreeView',
    'Groups in the games list tree and the filter restored on program start.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TTreePage.BuildPage;
var
  i: Integer;
  C: TCheckBox;
begin
  FRestoreFilter := AddCheckBox(LangStr('SetupForm',
    'RestoreSelectedFilter', 'Restore filter on program start'),
    16, 78, 468);
  FRestoreFilter.Height := 22;
  AddLabel(LangStr('SetupForm', 'TreeView.DefaultGroups.Label',
    'Predefined groups:'), 16, 106, 470);
  { Real TCheckBox controls in the panel instead of TCheckListBox
    (the GTK2 listbox glyph can clip/overlap text). }
  FDefaultGroupsPanel := TPanel.Create(Self);
  FDefaultGroupsPanel.Parent := Self;
  FDefaultGroupsPanel.Left := 16;
  FDefaultGroupsPanel.Top := 126;
  FDefaultGroupsPanel.Width := 300;
  FDefaultGroupsPanel.Height := 184;
  FDefaultGroupsPanel.BevelOuter := bvLowered;
  FDefaultGroupsPanel.BevelInner := bvNone;
  for i := 1 to 8 do
  begin
    C := TCheckBox.Create(Self);
    C.Parent := FDefaultGroupsPanel;
    C.Left := 8;
    C.Top := 4 + (i - 1) * 22;
    C.Width := 280;
    C.Height := 22;
    C.Caption := TreeGroupNames[i];
    FDefaultGroups[i] := C;
  end;
  AddLabel(LangStr('SetupForm', 'TreeView.UserDefinedGroups.Label',
    'User-defined groups (one profile [ExtraInfo] field name per line):'),
    16, 316, 470);
  FUserGroupsMemo := TMemo.Create(Self);
  FUserGroupsMemo.Parent := Self;
  FUserGroupsMemo.Left := 16;
  FUserGroupsMemo.Top := 338;
  FUserGroupsMemo.Width := 468;
  FUserGroupsMemo.Height := 84;
  FUserGroupsMemo.Font.Name := 'Courier New';
  FUserGroupsMemo.ScrollBars := ssVertical;
  AddLabel(LangStr('SetupForm', 'TreeView.UserDefinedGroups.InfoLabel',
    'Each line creates a tree group whose entries are the distinct values of that profile field. Font and colors for the tree are on the User interface page.'),
    16, 428, 470, True, 58);
end;

procedure TTreePage.LoadSettings;
var
  S: string;
  i: Integer;
begin
  FRestoreFilter.Checked := PrgSetup.RestoreFilter;
  S := PrgSetup.DefaultTreeFilter;
  while Length(S) < 8 do S := S + '1';
  for i := 1 to 8 do
    FDefaultGroups[i].Checked := S[i] <> '0';
  FUserGroupsMemo.Text := DecodeMultiline(PrgSetup.UserGroups);
end;

procedure TTreePage.SaveSettings;
var
  S: string;
  i: Integer;
begin
  PrgSetup.RestoreFilter := FRestoreFilter.Checked;
  S := '';
  for i := 1 to 8 do
    if FDefaultGroups[i].Checked then
      S := S + '1'
    else
      S := S + '0';
  if Length(PrgSetup.DefaultTreeFilter) > 8 then
    S := S + Copy(PrgSetup.DefaultTreeFilter, 9, MaxInt);
  PrgSetup.DefaultTreeFilter := S;
  PrgSetup.UserGroups := EncodeMultiline(FUserGroupsMemo.Text);
end;

procedure TTreePage.RestoreDefaults;
var
  i: Integer;
begin
  FRestoreFilter.Checked := True;
  for i := 1 to 8 do
    FDefaultGroups[i].Checked := True;
  FUserGroupsMemo.Lines.Clear;
end;

{ TScreenshotsPage }

constructor TScreenshotsPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetScreenshots', 'Screenshots');
  FDescription := LangStr('LazDFend', 'SetupDescScreenshots',
    'Preview size and appearance of screenshots.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TScreenshotsPage.BuildPage;
begin
  AddLabel(LangStr('SetupForm', 'ScreenshotPreviewSize', 'Screenshot preview height:'), 16, 82, 200);
  FPreviewHeight := TSpinEdit.Create(Self);
  FPreviewHeight.Parent := Self;
  FPreviewHeight.Left := 220;
  FPreviewHeight.Top := 78;
  FPreviewHeight.Width := 80;
  FPreviewHeight.Height := 24;
  FPreviewHeight.MinValue := 0;
  FPreviewHeight.MaxValue := 1000;
  FRestoreCategory := AddCheckBox(LangStr('SetupForm', 'RestoreSelectedPreviewerCategory', 'Restore last category on start'), 16, 116, 468);
  AddLabel(LangStr('LazDFend', 'FontAndColorsForTheScreenshotsList', 'Font and colors for the screenshots list are on the User interface page.'),
    16, 150, 470, True, 30);
end;

procedure TScreenshotsPage.LoadSettings;
begin
  FPreviewHeight.Value := PrgSetup.ScreenshotPreviewHeight;
  FRestoreCategory.Checked := PrgSetup.RestorePreviewerCategory;
end;

procedure TScreenshotsPage.SaveSettings;
begin
  PrgSetup.ScreenshotPreviewHeight := FPreviewHeight.Value;
  PrgSetup.RestorePreviewerCategory := FRestoreCategory.Checked;
end;

procedure TScreenshotsPage.RestoreDefaults;
begin
  FPreviewHeight.Value := 100;
  FRestoreCategory.Checked := True;
end;

{ TScreenshotModePage }

constructor TScreenshotModePage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetScreenshotMode', 'Screenshot mode');
  FDescription := LangStr('LazDFend', 'SetupDescScreenshotMode',
    'Appearance of the games list in screenshot mode.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TScreenshotModePage.BuildPage;
begin
  AddLabel(LangStr('SetupForm', 'ScreenshotsModeListViewWidth', 'Screenshot width:'), 16, 82, 200);
  FWidthEdit := TSpinEdit.Create(Self);
  FWidthEdit.Parent := Self;
  FWidthEdit.Left := 220;
  FWidthEdit.Top := 78;
  FWidthEdit.Width := 80;
  FWidthEdit.Height := 24;
  FWidthEdit.MinValue := 0;
  FWidthEdit.MaxValue := 2000;
  AddLabel(LangStr('SetupForm', 'ScreenshotsModeListViewHeight', 'Screenshot height:'), 16, 118, 200);
  FHeightEdit := TSpinEdit.Create(Self);
  FHeightEdit.Parent := Self;
  FHeightEdit.Left := 220;
  FHeightEdit.Top := 114;
  FHeightEdit.Width := 80;
  FHeightEdit.Height := 24;
  FHeightEdit.MinValue := 0;
  FHeightEdit.MaxValue := 2000;
  FUseFirst := AddCheckBox(LangStr('SetupForm', 'ScreenshotsModeListViewUseFirstScreenshot', 'Use first screenshot'), 16, 154, 468);
  FUseFirst.OnClick := @UseFirstClick;
  AddLabel(LangStr('LazDFend', 'ScreenshotNumberIfFirstIsNotUsed',
    'Screenshot number (if first is not used):'), 16, 190, 300);
  FUseNrEdit := TSpinEdit.Create(Self);
  FUseNrEdit.Parent := Self;
  FUseNrEdit.Left := 336;
  FUseNrEdit.Top := 186;
  FUseNrEdit.Width := 80;
  FUseNrEdit.Height := 24;
  FUseNrEdit.MinValue := 0;
  FUseNrEdit.MaxValue := 1000;
end;

procedure TScreenshotModePage.UseFirstClick(Sender: TObject);
begin
  FUseNrEdit.Enabled := not FUseFirst.Checked;
end;

procedure TScreenshotModePage.LoadSettings;
begin
  FWidthEdit.Value := PrgSetup.ScreenshotsGamesListWidth;
  FHeightEdit.Value := PrgSetup.ScreenshotsGamesListHeight;
  FUseFirst.Checked := PrgSetup.ScreenshotsGamesListUseFirstScreenshot;
  FUseNrEdit.Value := PrgSetup.ScreenshotsGamesListUseScreenshotNr;
  FUseNrEdit.Enabled := not FUseFirst.Checked;
end;

procedure TScreenshotModePage.SaveSettings;
begin
  PrgSetup.ScreenshotsGamesListWidth := FWidthEdit.Value;
  PrgSetup.ScreenshotsGamesListHeight := FHeightEdit.Value;
  PrgSetup.ScreenshotsGamesListUseFirstScreenshot := FUseFirst.Checked;
  PrgSetup.ScreenshotsGamesListUseScreenshotNr := FUseNrEdit.Value;
end;

procedure TScreenshotModePage.RestoreDefaults;
begin
  FWidthEdit.Value := 150;
  FHeightEdit.Value := 100;
  FUseFirst.Checked := True;
  FUseNrEdit.Value := 1;
  FUseNrEdit.Enabled := False;
end;

{ TImageScalingPage }

constructor TImageScalingPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetImageScaling', 'Image scaling');
  FDescription := LangStr('LazDFend', 'SetupDescImageScaling',
    'Image scaling filter for screenshots and previews.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TImageScalingPage.BuildPage;
var
  i: Integer;
  Names: array[0..7] of string =
    ('Off', 'Box', 'Triangle', 'Hermite', 'Bell', 'B-spline', 'Lanczos3', 'Mitchell');
begin
  AddLabel(LangStr('SetupForm', 'ImageScaling.Label', 'Algorithm used for scaling images:'), 16, 78, 470);
  FScalerCombo := TComboBox.Create(Self);
  FScalerCombo.Parent := Self;
  FScalerCombo.Left := 16;
  FScalerCombo.Top := 96;
  FScalerCombo.Width := 240;
  FScalerCombo.Height := 26;
  FScalerCombo.Style := csDropDownList;
  for i := 0 to 7 do
    FScalerCombo.Items.Add(Names[i]);
end;

procedure TImageScalingPage.LoadSettings;
begin
  case PrgSetup.ImageFilter of
    0..1: FScalerCombo.ItemIndex := PrgSetup.ImageFilter;
    2..8: FScalerCombo.ItemIndex := PrgSetup.ImageFilter - 1;
  else
    FScalerCombo.ItemIndex := 1;
  end;
end;

procedure TImageScalingPage.SaveSettings;
begin
  case FScalerCombo.ItemIndex of
    0: PrgSetup.ImageFilter := 0;
    1..7: PrgSetup.ImageFilter := FScalerCombo.ItemIndex + 1;
  else
    PrgSetup.ImageFilter := 0;
  end;
end;

procedure TImageScalingPage.RestoreDefaults;
begin
  FScalerCombo.ItemIndex := 5; // B-spline (oracle default filter 6)
end;

{ TIconModePage }

constructor TIconModePage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetIconMode', 'Icon mode');
  FDescription := LangStr('LazDFend', 'SetupDescIconMode',
    'Appearance of the games list in icon mode.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TIconModePage.BuildPage;
begin
  FIconSizeGroup := TRadioGroup.Create(Self);
  FIconSizeGroup.Parent := Self;
  FIconSizeGroup.Left := 16;
  FIconSizeGroup.Top := 78;
  FIconSizeGroup.Width := 185;
  FIconSizeGroup.Height := 122;
  FIconSizeGroup.Caption := LangStr('LazDFend', 'IconSize', 'Icon size:');
  FIconSizeGroup.Items.Add('32');
  FIconSizeGroup.Items.Add('64');
  FIconSizeGroup.Items.Add('128');
  FIconSizeGroup.Items.Add('256');
end;

procedure TIconModePage.LoadSettings;
var
  Sz: Integer;
begin
  Sz := PrgSetup.IconSize;
  if Sz < 0 then Sz := 0;
  if Sz > 256 then Sz := 256;
  case Sz of
    0..47: FIconSizeGroup.ItemIndex := 0;
    48..95: FIconSizeGroup.ItemIndex := 1;
    96..191: FIconSizeGroup.ItemIndex := 2;
  else
    FIconSizeGroup.ItemIndex := 3;
  end;
end;

procedure TIconModePage.SaveSettings;
begin
  case FIconSizeGroup.ItemIndex of
    0: PrgSetup.IconSize := 32;
    1: PrgSetup.IconSize := 64;
    2: PrgSetup.IconSize := 128;
    3: PrgSetup.IconSize := 256;
  else
    PrgSetup.IconSize := 32;
  end;
end;

procedure TIconModePage.RestoreDefaults;
begin
  FIconSizeGroup.ItemIndex := 1;
end;

{ TDOSBoxExtPage }

constructor TDOSBoxExtPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'DOSBoxCVSSheet', 'DOSBox extended');
  FDescription := LangStr('LazDFend', 'SetupDescDOSBoxExt',
    'Extended DOSBox features and CVS settings.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TDOSBoxExtPage.BuildPage;
var
  L: TLabel;
begin
  L := AddLabel(LangStr('SetupForm', 'DOSBoxCVS.MountGroup', 'Mount dialog:'), 16, 78, 300);
  L.Font.Style := [fsBold];
  FChkMultiFloppy := AddCheckBox(LangStr('SetupForm', 'DOSBoxCVS.MultipleFloppyImages', 'Allow mounting multiple floppy images'), 16, 100, 468);
  FChkPhysFS := AddCheckBox(LangStr('SetupForm', 'DOSBoxCVS.PhysFS', 'Allow PhysFS mounts'), 16, 124, 468);
  L := AddLabel(LangStr('SetupForm', 'DOSBoxCVS.GraphicsGroup', 'Graphics:'), 16, 156, 300);
  L.Font.Style := [fsBold];
  FChkTextMode := AddCheckBox(LangStr('SetupForm', 'DOSBoxCVS.ExtendedTextMode', 'Extended text mode (28/50 lines)'), 16, 178, 468);
  FChkGlide := AddCheckBox(LangStr('SetupForm', 'DOSBoxCVS.GlideEmulation', 'Glide emulation (Voodoo) settings'), 16, 202, 468);
  FChkVGA := AddCheckBox(LangStr('SetupForm', 'DOSBoxCVS.VGAChipset', 'VGA chipset settings'), 16, 226, 468);
  FChkPixelShader := AddCheckBox(LangStr('SetupForm', 'DOSBoxCVS.PixelShader', 'Pixel shader'), 16, 250, 468);
  L := AddLabel(LangStr('SetupForm', 'DOSBoxCVS.SoundGroup', 'Sound:'), 16, 282, 300);
  L.Font.Style := [fsBold];
  FChkInnova := AddCheckBox(LangStr('SetupForm', 'DOSBoxCVS.Innova', 'Innova SSI-2001'), 16, 304, 468);
  L := AddLabel(LangStr('SetupForm', 'DOSBoxCVS.PrinterGroup', 'Printer:'), 16, 336, 300);
  L.Font.Style := [fsBold];
  FChkPrinter := AddCheckBox(LangStr('SetupForm', 'DOSBoxCVS.Printer', 'Printer emulation'), 16, 358, 468);
  L := AddLabel(LangStr('SetupForm', 'DOSBoxCVS.NetworkGroup', 'Network:'), 16, 390, 300);
  L.Font.Style := [fsBold];
  FChkNe2000 := AddCheckBox(LangStr('SetupForm', 'DOSBoxCVS.NE2000', 'NE2000 network adapter'), 16, 412, 468);
end;

procedure TDOSBoxExtPage.LoadSettings;
begin
  FChkMultiFloppy.Checked := PrgSetup.AllowMultiFloppyImagesMount;
  FChkPhysFS.Checked := PrgSetup.AllowPhysFSUsage;
  FChkTextMode.Checked := PrgSetup.AllowTextModeLineChange;
  FChkGlide.Checked := PrgSetup.AllowGlideSettings;
  FChkVGA.Checked := PrgSetup.AllowVGAChipsetSettings;
  FChkPixelShader.Checked := PrgSetup.AllowPixelShader;
  FChkInnova.Checked := PrgSetup.AllowInnova;
  FChkPrinter.Checked := PrgSetup.AllowPrinterSettings;
  FChkNe2000.Checked := PrgSetup.AllowNe2000;
end;

procedure TDOSBoxExtPage.SaveSettings;
begin
  PrgSetup.AllowMultiFloppyImagesMount := FChkMultiFloppy.Checked;
  PrgSetup.AllowPhysFSUsage := FChkPhysFS.Checked;
  PrgSetup.AllowTextModeLineChange := FChkTextMode.Checked;
  PrgSetup.AllowGlideSettings := FChkGlide.Checked;
  PrgSetup.AllowVGAChipsetSettings := FChkVGA.Checked;
  PrgSetup.AllowPixelShader := FChkPixelShader.Checked;
  PrgSetup.AllowInnova := FChkInnova.Checked;
  PrgSetup.AllowPrinterSettings := FChkPrinter.Checked;
  PrgSetup.AllowNe2000 := FChkNe2000.Checked;
end;

procedure TDOSBoxExtPage.RestoreDefaults;
begin
  FChkMultiFloppy.Checked := False;
  FChkPhysFS.Checked := False;
  FChkTextMode.Checked := False;
  FChkGlide.Checked := False;
  FChkVGA.Checked := False;
  FChkPixelShader.Checked := False;
  FChkInnova.Checked := False;
  FChkPrinter.Checked := False;
  FChkNe2000.Checked := False;
end;

{ TGlobalDOSBoxPage }

constructor TGlobalDOSBoxPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'DOSBoxGlobalSheet', 'Global DOSBox settings');
  FDescription := LangStr('LazDFend', 'SetupDescGlobalDOSBox',
    'Global settings that apply to all DOSBox installations.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TGlobalDOSBoxPage.BuildPage;
begin
  FChkMinimize := AddCheckBox(LangStr('SetupForm', 'MinimizeDFend', 'Minimize Laz-D-Fend when DOSBox starts'), 16, 78, 468);
  FChkRestore := AddCheckBox(LangStr('SetupForm', 'RestoreWindowWhenDOSBoxCloses', 'Restore window when DOSBox closes'), 16, 102, 468);
  FChkShortNames := AddCheckBox(LangStr('SetupForm', 'UseShortPathNames', 'Use short folder names'), 16, 126, 468);
  FChkShortNames.Hint := LangStr('LazDFend', 'NoEffectOnLinuxHostShortNames', 'No effect on Linux (host short names are a Windows concept)');
  FChkShortNames.ShowHint := True;
  FChkShortWarnings := AddCheckBox(LangStr('SetupForm', 'ShowWrongShortNameWarnings', 'Show warnings for short folder names'), 16, 150, 468);
  FChkCreateConf := AddCheckBox(LangStr('SetupForm', 'AlwaysCreateConfFiles', 'Create conf files for profiles on save'), 16, 174, 468);
  AddLabel(LangStr('SetupForm', 'DOSBoxStartFailedTimeout', 'Show dialog to fix problems if DOSBox closes in less than this number of seconds:'),
    16, 214, 470, True, 38);
  FTimeoutSpin := TSpinEdit.Create(Self);
  FTimeoutSpin.Parent := Self;
  FTimeoutSpin.Left := 16;
  FTimeoutSpin.Top := 256;
  FTimeoutSpin.Width := 80;
  FTimeoutSpin.Height := 24;
  FTimeoutSpin.MinValue := 0;
  FTimeoutSpin.MaxValue := 120;
  AddLabel(LangStr('LazDFend', 'Seconds', 'seconds'), 104, 260, 80);
end;

procedure TGlobalDOSBoxPage.LoadSettings;
begin
  FChkMinimize.Checked := PrgSetup.MinimizeMain;
  FChkRestore.Checked := PrgSetup.RestoreWindowWhenDOSBoxCloses;
  FChkShortNames.Checked := PrgSetup.UseShortFolderNames;
  FChkShortWarnings.Checked := PrgSetup.ShowShortNameWarnings;
  FChkCreateConf.Checked := PrgSetup.CreateConfFilesForProfiles;
  FTimeoutSpin.Value := PrgSetup.DOSBoxStartFailedTimeout;
end;

procedure TGlobalDOSBoxPage.SaveSettings;
begin
  PrgSetup.MinimizeMain := FChkMinimize.Checked;
  PrgSetup.RestoreWindowWhenDOSBoxCloses := FChkRestore.Checked;
  PrgSetup.UseShortFolderNames := FChkShortNames.Checked;
  PrgSetup.ShowShortNameWarnings := FChkShortWarnings.Checked;
  PrgSetup.CreateConfFilesForProfiles := FChkCreateConf.Checked;
  PrgSetup.DOSBoxStartFailedTimeout := FTimeoutSpin.Value;
end;

procedure TGlobalDOSBoxPage.RestoreDefaults;
begin
  FChkMinimize.Checked := False;
  FChkRestore.Checked := False;
  FChkShortNames.Checked := True;
  FChkShortWarnings.Checked := True;
  FChkCreateConf.Checked := False;
  FTimeoutSpin.Value := 3;
end;

{ TFreeDOSPage }

constructor TFreeDOSPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetFreeDOS', 'FreeDOS');
  FDescription := LangStr('LazDFend', 'SetupDescFreeDOS',
    'Path to FreeDOS and FreeDOS options.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TFreeDOSPage.BuildPage;
begin
  AddPathRow(LangStr('SetupForm', 'FreeDOSDir', 'FreeDOS folder:'), 78, 0, FPathEdit, @DirBrowseClick);
  AddLabel(LangStr('SetupForm', 'FreeDOS.Info', 'The FreeDOS folder is mounted temporarily when a profile uses 4DOS or DOS32A (DOSBox only).'),
    16, 140, 470, True, 64);
end;

procedure TFreeDOSPage.DirBrowseClick(Sender: TObject);
var
  Dlg: TSelectDirectoryDialog;
begin
  Dlg := TSelectDirectoryDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'ChooseFreeDOSFolder', 'Choose FreeDOS folder');
    Dlg.InitialDir := FPathEdit.Text;
    if Dlg.Execute then
      FPathEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TFreeDOSPage.LoadSettings;
begin
  FPathEdit.Text := PrgSetup.PathToFREEDOS;
end;

procedure TFreeDOSPage.SaveSettings;
begin
  PrgSetup.PathToFREEDOS := Trim(FPathEdit.Text);
end;

procedure TFreeDOSPage.RestoreDefaults;
begin
  FPathEdit.Text := '.\VirtualHD\FREEDOS\';
end;

{ TQBasicPage }

constructor TQBasicPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'QBasicSheet', 'QBasic');
  FDescription := LangStr('LazDFend', 'SetupDescQBasic',
    'QBasic program file and parameters.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TQBasicPage.BuildPage;
begin
  AddPathRow(LangStr('SetupForm', 'QBasicProgramFile', 'QBasic program file:'), 78, 0, FPathEdit, @FileBrowseClick);
  AddLabel(LangStr('SetupForm', 'QBasicParameters', 'Parameters:'), 16, 140, 470);
  FParamsEdit := AddEdit(16, 158, 470);
end;

procedure TQBasicPage.FileBrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'ChooseQBasicProgramFile', 'Choose QBasic program file');
    Dlg.Filter := LangStr('LazDFend', 'FilterExecutablesExeComBatAll', 'Executable files (*.exe;*.com;*.bat)|*.exe;*.com;*.bat|All files (*.*)|*.*');
    Dlg.FileName := FPathEdit.Text;
    if Dlg.Execute then
      FPathEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TQBasicPage.LoadSettings;
begin
  FPathEdit.Text := PrgSetup.QBasicPath;
  FParamsEdit.Text := PrgSetup.QBasicParams;
end;

procedure TQBasicPage.SaveSettings;
begin
  PrgSetup.QBasicPath := Trim(FPathEdit.Text);
  PrgSetup.QBasicParams := Trim(FParamsEdit.Text);
end;

procedure TQBasicPage.RestoreDefaults;
begin
  FPathEdit.Text := '';
  FParamsEdit.Text := '/run %s';
end;

{ TDataPrivacyPage }

constructor TDataPrivacyPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'DataPrivacy', 'Data privacy');
  FDescription := LangStr('LazDFend', 'SetupDescDataPrivacy',
    'Options for the recorded game start history.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TDataPrivacyPage.BuildPage;
var
  B: TBitBtn;
  Lbl: TLabel;
begin
  FStoreChk := AddCheckBox(LangStr('SetupForm', 'DataPrivacy.StoreHistory',
    'Store history of started games'), 16, 78, 470);
  FStoreChk.Height := 26;
  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 16;
  B.Top := 112;
  B.Width := 220;
  B.Height := 28;
  B.Caption := LangStr('SetupForm', 'DataPrivacy.ShowHistory', 'Show recorded history');
  B.OnClick := @ShowHistoryClick;
  SetBtnGlyph(B, 'folder_page.gif');
  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 244;
  B.Top := 112;
  B.Width := 220;
  B.Height := 28;
  B.Caption := LangStr('SetupForm', 'DataPrivacy.DeleteHistory', 'Delete recorded history');
  B.OnClick := @DeleteHistoryClick;
  SetBtnGlyph(B, 'delete.gif');
  Lbl := AddLabel(LangStr('SetupForm', 'DataPrivacy.OpenHistoryFile',
    'Open history file in text editor'), 16, 152, 300);
  Lbl.Cursor := crHandPoint;
  Lbl.Font.Color := clHighlight;
  Lbl.OnClick := @OpenHistoryFileClick;
  AddLabel(LangStr('SetupForm', 'DataPrivacy.Info',
    'The recorded history information is stored locally only and is shown when opening the "View history" dialog from the "Extras" menu.'),
    16, 182, 470, True, 52);
end;

procedure TDataPrivacyPage.ShowHistoryClick(Sender: TObject);
begin
  ShowHistoryDialog(Self);
end;

procedure TDataPrivacyPage.DeleteHistoryClick(Sender: TObject);
begin
  if HistoryClear then
    ShowMessage(LangStr('SetupForm', 'DataPrivacy.DeleteHistory.Done',
      'All recorded history information have been deleted.'));
end;

procedure TDataPrivacyPage.OpenHistoryFileClick(Sender: TObject);
var
  F: string;
begin
  F := HistoryFilePath;
  if not FileExists(F) then
  begin
    ShowMessage(Format(LangStr('LazDFend', 'HistoryFileNotFound', 'History file not found:[13][10]%s'), [F]));
    Exit;
  end;
  if not OpenFileInTextEditor(F) then
    ShowMessage(LangStr('LazDFend', 'CouldNotOpenTheHistoryFileIn', 'Could not open the history file in a text editor.'));
end;

procedure TDataPrivacyPage.LoadSettings;
begin
  FStoreChk.Checked := PrgSetup.StoreHistory;
end;

procedure TDataPrivacyPage.SaveSettings;
begin
  PrgSetup.StoreHistory := FStoreChk.Checked;
end;

procedure TDataPrivacyPage.RestoreDefaults;
begin
  FStoreChk.Checked := True;
end;

{ TCompressionPage }

constructor TCompressionPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'Compression', 'Compression');
  FDescription := LangStr('LazDFend', 'SetupDescCompression',
    'Compression level for internal ZIP packages.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TCompressionPage.BuildPage;
begin
  FRadioGroup := TRadioGroup.Create(Self);
  FRadioGroup.Parent := Self;
  FRadioGroup.Left := 16;
  FRadioGroup.Top := 78;
  FRadioGroup.Width := 470;
  FRadioGroup.Height := 158;
  FRadioGroup.Caption := LangStr('SetupForm', 'Compression.Info',
    'Compression level when using archive files as DOSBox drives');
  FRadioGroup.Items.Add(LangStr('SetupForm', 'Compression.Mode.Store',
    'Store only, no compression (very fast)'));
  FRadioGroup.Items.Add(LangStr('SetupForm', 'Compression.Mode.Fast', 'Fast'));
  FRadioGroup.Items.Add(LangStr('SetupForm', 'Compression.Mode.Normal', 'Normal'));
  FRadioGroup.Items.Add(LangStr('SetupForm', 'Compression.Mode.Good',
    'Good compression'));
  FRadioGroup.Items.Add(LangStr('SetupForm', 'Compression.Mode.Maximum',
    'Maximum compression level, may be very slow'));
  AddLabel(LangStr('SetupForm', 'Compression.InfoLabel',
    'These settings will only apply to the internal packer. For external archiving programs you will have to setup the compression level via the command line parameters.'),
    16, 248, 470, True, 52);
end;

procedure TCompressionPage.LoadSettings;
begin
  FRadioGroup.ItemIndex := PrgSetup.CompressionLevel;
  if FRadioGroup.ItemIndex < 0 then FRadioGroup.ItemIndex := 0;
  if FRadioGroup.ItemIndex > 4 then FRadioGroup.ItemIndex := 4;
end;

procedure TCompressionPage.SaveSettings;
begin
  PrgSetup.CompressionLevel := FRadioGroup.ItemIndex;
end;

procedure TCompressionPage.RestoreDefaults;
begin
  FRadioGroup.ItemIndex := 3;
end;

{ TTextEditorPage }

constructor TTextEditorPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'TextEditor', 'Text editor');
  FDescription := LangStr('LazDFend', 'SetupDescTextEditor',
    'External text editor used for configuration files.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TTextEditorPage.BuildPage;
begin
  AddPathRow(LangStr('SetupForm', 'TextEditor', 'Text editor:'), 78, 0, FPathEdit, @FileBrowseClick);
  FFallbackCheck := AddCheckBox(
    LangStr('SetupForm', 'TextEditor.Default.Fallback.Short',
      'Use default text editor as fallback'),
    16, 130, 470);
  FFallbackCheck.Height := 22;
  AddLabel(LangStr('SetupForm', 'TextEditor.Default.Fallback',
    'If no default editor is registered for a given file type, the default text editor is used'),
    32, 158, 464, True, 40);
  FFixWrapCheck := AddCheckBox(
    LangStr('SetupForm', 'TextEditor.FixLineWrap',
      'Automatically fix line wrap on opening files if needed'),
    16, 208, 470);
  FFixWrapCheck.Height := 24;
end;

procedure TTextEditorPage.FileBrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'ChooseTextEditor', 'Choose text editor');
    Dlg.Filter := LangStr('LazDFend', 'FilterExecutablesAll', 'Executable files (*.exe)|*.exe|All files (*.*)|*.*');
    Dlg.FileName := FPathEdit.Text;
    if Dlg.Execute then
      FPathEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TTextEditorPage.LoadSettings;
begin
  FPathEdit.Text := PrgSetup.TextEditor;
  FFallbackCheck.Checked := PrgSetup.FileTypeFallbackForEditor;
  FFixWrapCheck.Checked := PrgSetup.AutoFixLineWrap;
end;

procedure TTextEditorPage.SaveSettings;
begin
  PrgSetup.TextEditor := Trim(FPathEdit.Text);
  PrgSetup.FileTypeFallbackForEditor := FFallbackCheck.Checked;
  PrgSetup.AutoFixLineWrap := FFixWrapCheck.Checked;
end;

procedure TTextEditorPage.RestoreDefaults;
begin
  FPathEdit.Text := '';
  FFallbackCheck.Checked := True;
  FFixWrapCheck.Checked := False;
end;

{ TWaveEncoderPage }

constructor TWaveEncoderPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetWaveEncoder', 'Wave encoder');
  FDescription := LangStr('LazDFend', 'SetupDescWaveEncoder',
    'MP3/OGG encoder used for captured sounds.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TWaveEncoderPage.BuildPage;
begin
  AddPathRow(LangStr('SetupForm', 'WaveEnc.Mp3', 'MP3 encoder:'), 78, 1, FMp3Edit, @FileBrowseClick);
  AddLabel(LangStr('SetupForm', 'WaveEnc.Mp3Parameters', 'MP3 parameters:'), 16, 140, 470);
  FMp3ParamsEdit := AddEdit(16, 158, 470);
  AddPathRow(LangStr('SetupForm', 'WaveEnc.Ogg', 'Ogg encoder:'), 190, 2, FOggEdit, @FileBrowseClick);
  AddLabel(LangStr('SetupForm', 'WaveEnc.OggParameters', 'Ogg parameters:'), 16, 252, 470);
  FOggParamsEdit := AddEdit(16, 270, 470);
end;

procedure TWaveEncoderPage.FileBrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
  Target: TEdit;
begin
  if TBitBtn(Sender).Tag = 2 then
    Target := FOggEdit
  else
    Target := FMp3Edit;
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'ChooseEncoderProgram', 'Choose encoder program');
    Dlg.Filter := LangStr('LazDFend', 'FilterExecutablesAll', 'Executable files (*.exe)|*.exe|All files (*.*)|*.*');
    Dlg.FileName := Target.Text;
    if Dlg.Execute then
      Target.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TWaveEncoderPage.LoadSettings;
begin
  FMp3Edit.Text := PrgSetup.WaveEncMp3;
  FOggEdit.Text := PrgSetup.WaveEncOgg;
  FMp3ParamsEdit.Text := PrgSetup.WaveEncMp3Parameters;
  FOggParamsEdit.Text := PrgSetup.WaveEncOggParameters;
end;

procedure TWaveEncoderPage.SaveSettings;
begin
  PrgSetup.WaveEncMp3 := Trim(FMp3Edit.Text);
  PrgSetup.WaveEncOgg := Trim(FOggEdit.Text);
  PrgSetup.WaveEncMp3Parameters := Trim(FMp3ParamsEdit.Text);
  PrgSetup.WaveEncOggParameters := Trim(FOggParamsEdit.Text);
end;

procedure TWaveEncoderPage.RestoreDefaults;
begin
  FMp3Edit.Text := '';
  FOggEdit.Text := '';
  FMp3ParamsEdit.Text := '-h -V 0 "%1" "%2"';
  FOggParamsEdit.Text := '"%1" --output="%2" --quality=10';
end;

{ TZipProgramsPage }

constructor TZipProgramsPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetZipPrograms', 'ZIP programs');
  FDescription := LangStr('LazDFend', 'SetupDescZipPrograms',
    'ZIP/7Z programs used for packages.');
  FCurrentIndex := -1;
  inherited Create(AOwner);
  InitializePage;
end;

procedure TZipProgramsPage.BuildPage;

  function AddSmallBtn(AX: Integer; const ACaption, AGif: string;
    AHandler: TNotifyEvent): TBitBtn;
  begin
    Result := TBitBtn.Create(Self);
    Result.Parent := Self;
    Result.Left := AX;
    Result.Top := 130;
    Result.Width := 80;
    Result.Height := 26;
    Result.Caption := ACaption;
    SetBtnGlyph(Result, AGif);
    Result.OnClick := AHandler;
  end;

begin
  AddLabel(LangStr('SetupForm', 'ExternalPackers.Select', 'Packer program:'), 16, 78, 300);
  FSelectCombo := TComboBox.Create(Self);
  FSelectCombo.Parent := Self;
  FSelectCombo.Left := 16;
  FSelectCombo.Top := 96;
  FSelectCombo.Width := 280;
  FSelectCombo.Height := 26;
  FSelectCombo.Style := csDropDown;
  FSelectCombo.OnChange := @SelectChange;
  FBtnAdd := AddSmallBtn(16, 'Add', 'add.gif', @AddClick);
  FBtnDel := AddSmallBtn(100, 'Delete', 'delete.gif', @DelClick);
  FBtnUp := AddSmallBtn(184, 'Up', 'arrow_up.gif', @UpClick);
  FBtnDown := AddSmallBtn(268, 'Down', 'arrow_down.gif', @DownClick);
  AddPathRow(LangStr('SetupForm', 'ExternalPackers.Filename', 'Program file:'), 162, 0, FFileNameEdit, @FileBrowseClick);
  AddLabel(LangStr('SetupForm', 'ExternalPackers.Extensions', 'File extensions handled:'), 16, 210, 470);
  FExtensionsEdit := AddEdit(16, 228, 470);
  AddLabel(LangStr('SetupForm', 'ExternalPackers.CommandExtract', 'Extract command parameters (extract archive):'), 16, 258, 470, True, 34);
  FExtractEdit := AddEdit(16, 294, 470);
  AddLabel(LangStr('SetupForm', 'ExternalPackers.CommandCreate', 'Create command parameters (create archive):'), 16, 324, 470, True, 34);
  FCreateEdit := AddEdit(16, 360, 470);
  AddLabel(LangStr('SetupForm', 'ExternalPackers.CommandAdd', 'Update command parameters (add to archive):'), 16, 390, 470, True, 36);
  FUpdateEdit := AddEdit(16, 428, 470);
  FTrailingChk := AddCheckBox(LangStr('SetupForm', 'ExternalPackers.TrailingBackslash', 'Trailing backslash on folder names'), 16, 460, 470);
  FTrailingChk.Height := 22;
end;

procedure TZipProgramsPage.SetControlsEnabled(AEnabled: Boolean);
begin
  FSelectCombo.Enabled := AEnabled;
  FBtnDel.Enabled := AEnabled;
  FBtnUp.Enabled := AEnabled;
  FBtnDown.Enabled := AEnabled;
  FFileNameEdit.Enabled := AEnabled;
  FExtensionsEdit.Enabled := AEnabled;
  FExtractEdit.Enabled := AEnabled;
  FCreateEdit.Enabled := AEnabled;
  FUpdateEdit.Enabled := AEnabled;
  FTrailingChk.Enabled := AEnabled;
end;

procedure TZipProgramsPage.LoadPackerIntoControls(APacker: TPackerSetting);
begin
  if APacker = nil then Exit;
  FSelectCombo.Text := APacker.Name;
  FFileNameEdit.Text := APacker.ZipFileName;
  FExtensionsEdit.Text := APacker.FileExtensions;
  FExtractEdit.Text := APacker.ExtractFile;
  FCreateEdit.Text := APacker.CreateFile;
  FUpdateEdit.Text := APacker.UpdateFile;
  FTrailingChk.Checked := APacker.TrailingBackslash;
end;

procedure TZipProgramsPage.SaveControlsToPacker(APacker: TPackerSetting);
begin
  if APacker = nil then Exit;
  APacker.Name := Trim(FSelectCombo.Text);
  APacker.ZipFileName := Trim(FFileNameEdit.Text);
  APacker.FileExtensions := Trim(FExtensionsEdit.Text);
  APacker.ExtractFile := Trim(FExtractEdit.Text);
  APacker.CreateFile := Trim(FCreateEdit.Text);
  APacker.UpdateFile := Trim(FUpdateEdit.Text);
  APacker.TrailingBackslash := FTrailingChk.Checked;
end;

procedure TZipProgramsPage.RebuildCombo(ASelect: Integer);
var
  i: Integer;
begin
  FSelectCombo.Items.Clear;
  for i := 0 to PrgSetup.PackerSettingsCount - 1 do
    FSelectCombo.Items.Add(PrgSetup.PackerSettings[i].Name);
  if (ASelect < 0) or (ASelect >= FSelectCombo.Items.Count) then
    ASelect := 0;
  if FSelectCombo.Items.Count = 0 then
  begin
    FCurrentIndex := -1;
    FSelectCombo.Text := '';
    SetControlsEnabled(False);
    FBtnAdd.Enabled := True;
    Exit;
  end;
  FSelectCombo.ItemIndex := ASelect;
  FCurrentIndex := ASelect;
  SetControlsEnabled(True);
  FBtnUp.Enabled := ASelect > 0;
  FBtnDown.Enabled := ASelect < FSelectCombo.Items.Count - 1;
end;

procedure TZipProgramsPage.SelectChange(Sender: TObject);
begin
  if (FCurrentIndex >= 0) and (FCurrentIndex < PrgSetup.PackerSettingsCount) then
    SaveControlsToPacker(PrgSetup.PackerSettings[FCurrentIndex]);
  FCurrentIndex := FSelectCombo.ItemIndex;
  if (FCurrentIndex >= 0) and (FCurrentIndex < PrgSetup.PackerSettingsCount) then
    LoadPackerIntoControls(PrgSetup.PackerSettings[FCurrentIndex]);
  FBtnUp.Enabled := FCurrentIndex > 0;
  FBtnDown.Enabled := (FCurrentIndex >= 0) and
    (FCurrentIndex < PrgSetup.PackerSettingsCount - 1);
end;

procedure TZipProgramsPage.AddClick(Sender: TObject);
var
  S: string;
begin
  if not InputQuery(LangStr('LazDFend', 'NewPackerProgram', 'New packer program'), LangStr('LazDFend', 'Name', 'Name:'), S) then Exit;
  S := Trim(S);
  if S = '' then Exit;
  if FCurrentIndex >= 0 then
    SaveControlsToPacker(PrgSetup.PackerSettings[FCurrentIndex]);
  RebuildCombo(PrgSetup.AddPackerSetting(S));
  LoadPackerIntoControls(PrgSetup.PackerSettings[FCurrentIndex]);
end;

procedure TZipProgramsPage.DelClick(Sender: TObject);
begin
  if FCurrentIndex < 0 then Exit;
  if MessageDlg(LangStr('LazDFend', 'DeletePackerProgram2', 'Delete packer program?'),
      Format(LangStr('LazDFend', 'DeletePackerProgram', 'Delete packer program "%s"?'), [PrgSetup.PackerSettings[FCurrentIndex].Name]),
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  PrgSetup.DeletePackerSetting(FCurrentIndex);
  RebuildCombo(0);
  if FCurrentIndex >= 0 then
    LoadPackerIntoControls(PrgSetup.PackerSettings[FCurrentIndex]);
end;

procedure TZipProgramsPage.UpClick(Sender: TObject);
begin
  if FCurrentIndex <= 0 then Exit;
  SaveControlsToPacker(PrgSetup.PackerSettings[FCurrentIndex]);
  if PrgSetup.SwapPackerSetting(FCurrentIndex, FCurrentIndex - 1) then
  begin
    RebuildCombo(FCurrentIndex - 1);
    LoadPackerIntoControls(PrgSetup.PackerSettings[FCurrentIndex]);
  end;
end;

procedure TZipProgramsPage.DownClick(Sender: TObject);
begin
  if (FCurrentIndex < 0) or
     (FCurrentIndex >= PrgSetup.PackerSettingsCount - 1) then Exit;
  SaveControlsToPacker(PrgSetup.PackerSettings[FCurrentIndex]);
  if PrgSetup.SwapPackerSetting(FCurrentIndex, FCurrentIndex + 1) then
  begin
    RebuildCombo(FCurrentIndex + 1);
    LoadPackerIntoControls(PrgSetup.PackerSettings[FCurrentIndex]);
  end;
end;

procedure TZipProgramsPage.FileBrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'ChoosePackerProgram', 'Choose packer program');
    Dlg.Filter := LangStr('LazDFend', 'FilterExecutablesAll', 'Executable files (*.exe)|*.exe|All files (*.*)|*.*');
    Dlg.FileName := FFileNameEdit.Text;
    if Dlg.Execute then
      FFileNameEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TZipProgramsPage.LoadSettings;
begin
  RebuildCombo(0);
  if FCurrentIndex >= 0 then
    LoadPackerIntoControls(PrgSetup.PackerSettings[FCurrentIndex]);
end;

procedure TZipProgramsPage.SaveSettings;
begin
  if (FCurrentIndex >= 0) and (FCurrentIndex < PrgSetup.PackerSettingsCount) then
    SaveControlsToPacker(PrgSetup.PackerSettings[FCurrentIndex]);
end;

procedure TZipProgramsPage.RestoreDefaults;
begin
  FFileNameEdit.Text := '';
  FExtensionsEdit.Text := '';
  FExtractEdit.Text := '';
  FCreateEdit.Text := '';
  FUpdateEdit.Text := '';
  FTrailingChk.Checked := True;
end;

{ TUserInterpretersPage }

constructor TUserInterpretersPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetUserInterpreters', 'User interpreters');
  FDescription := LangStr('LazDFend', 'SetupDescUserInterpreters',
    'DOSBox based user interpreters.');
  FCurrentIndex := -1;
  inherited Create(AOwner);
  InitializePage;
end;

procedure TUserInterpretersPage.BuildPage;

  function AddSmallBtn(AX: Integer; const ACaption, AGif: string;
    AHandler: TNotifyEvent): TBitBtn;
  begin
    Result := TBitBtn.Create(Self);
    Result.Parent := Self;
    Result.Left := AX;
    Result.Top := 126;
    Result.Width := 80;
    Result.Height := 26;
    Result.Caption := ACaption;
    SetBtnGlyph(Result, AGif);
    Result.OnClick := AHandler;
  end;

begin
  AddLabel(LangStr('SetupForm', 'UserDefinedInterpreters.Label', 'Interpreter program:'), 16, 78, 300);
  FSelectCombo := TComboBox.Create(Self);
  FSelectCombo.Parent := Self;
  FSelectCombo.Left := 16;
  FSelectCombo.Top := 96;
  FSelectCombo.Width := 360;
  FSelectCombo.Height := 26;
  FSelectCombo.Style := csDropDownList;
  FSelectCombo.OnChange := @SelectChange;
  FBtnAdd := AddSmallBtn(16, 'Add', 'add.gif', @AddClick);
  FBtnDel := AddSmallBtn(100, 'Delete', 'delete.gif', @DelClick);
  FBtnUp := AddSmallBtn(184, 'Up', 'arrow_up.gif', @UpClick);
  FBtnDown := AddSmallBtn(268, 'Down', 'arrow_down.gif', @DownClick);
  AddPathRow(LangStr('SetupForm', 'UserDefinedInterpreters.Program', 'Program:'), 164, 0, FProgramEdit, @FileBrowseClick);
  AddLabel(LangStr('SetupForm', 'UserDefinedInterpreters.Parameters', 'Parameters (%s = file):'), 16, 218, 470);
  FParamsEdit := AddEdit(16, 236, 470);
  AddLabel(LangStr('SetupForm', 'UserDefinedInterpreters.Extensions', 'File extensions (e.g. .bas;.py):'), 16, 272, 470);
  FExtensionsEdit := AddEdit(16, 290, 470);
end;

procedure TUserInterpretersPage.SetControlsEnabled(AEnabled: Boolean);
begin
  FSelectCombo.Enabled := AEnabled;
  FBtnDel.Enabled := AEnabled;
  FBtnUp.Enabled := AEnabled;
  FBtnDown.Enabled := AEnabled;
  FProgramEdit.Enabled := AEnabled;
  FParamsEdit.Enabled := AEnabled;
  FExtensionsEdit.Enabled := AEnabled;
end;

procedure TUserInterpretersPage.RebuildCombo(ASelect: Integer);
var
  i: Integer;
begin
  FSelectCombo.Items.Clear;
  for i := 0 to PrgSetup.DOSBoxBasedUserInterpretersPrograms.Count - 1 do
    FSelectCombo.Items.Add(PrgSetup.DOSBoxBasedUserInterpretersPrograms[i]);
  if (ASelect < 0) or (ASelect >= FSelectCombo.Items.Count) then
    ASelect := 0;
  if FSelectCombo.Items.Count = 0 then
  begin
    FCurrentIndex := -1;
    SetControlsEnabled(False);
    FBtnAdd.Enabled := True;
    Exit;
  end;
  FSelectCombo.ItemIndex := ASelect;
  FCurrentIndex := ASelect;
  SetControlsEnabled(True);
  FBtnUp.Enabled := ASelect > 0;
  FBtnDown.Enabled := ASelect < FSelectCombo.Items.Count - 1;
end;

procedure TUserInterpretersPage.LoadRowIntoEdits;
begin
  if (FCurrentIndex < 0) or
     (FCurrentIndex >= PrgSetup.DOSBoxBasedUserInterpretersPrograms.Count) then Exit;
  FProgramEdit.Text := PrgSetup.DOSBoxBasedUserInterpretersPrograms[FCurrentIndex];
  if FCurrentIndex < PrgSetup.DOSBoxBasedUserInterpretersParameters.Count then
    FParamsEdit.Text := PrgSetup.DOSBoxBasedUserInterpretersParameters[FCurrentIndex]
  else
    FParamsEdit.Text := '';
  if FCurrentIndex < PrgSetup.DOSBoxBasedUserInterpretersExtensions.Count then
    FExtensionsEdit.Text := PrgSetup.DOSBoxBasedUserInterpretersExtensions[FCurrentIndex]
  else
    FExtensionsEdit.Text := '';
end;

procedure TUserInterpretersPage.SyncEditsToLists;
var
  i, M: Integer;
begin
  if FCurrentIndex < 0 then Exit;
  M := PrgSetup.DOSBoxBasedUserInterpretersPrograms.Count;
  if PrgSetup.DOSBoxBasedUserInterpretersParameters.Count > M then
    M := PrgSetup.DOSBoxBasedUserInterpretersParameters.Count;
  if PrgSetup.DOSBoxBasedUserInterpretersExtensions.Count > M then
    M := PrgSetup.DOSBoxBasedUserInterpretersExtensions.Count;
  for i := PrgSetup.DOSBoxBasedUserInterpretersPrograms.Count to FCurrentIndex do
    PrgSetup.DOSBoxBasedUserInterpretersPrograms.Add('');
  for i := PrgSetup.DOSBoxBasedUserInterpretersParameters.Count to FCurrentIndex do
    PrgSetup.DOSBoxBasedUserInterpretersParameters.Add('');
  for i := PrgSetup.DOSBoxBasedUserInterpretersExtensions.Count to FCurrentIndex do
    PrgSetup.DOSBoxBasedUserInterpretersExtensions.Add('');
  PrgSetup.DOSBoxBasedUserInterpretersPrograms[FCurrentIndex] := Trim(FProgramEdit.Text);
  PrgSetup.DOSBoxBasedUserInterpretersParameters[FCurrentIndex] := Trim(FParamsEdit.Text);
  PrgSetup.DOSBoxBasedUserInterpretersExtensions[FCurrentIndex] := Trim(FExtensionsEdit.Text);
end;

procedure TUserInterpretersPage.SelectChange(Sender: TObject);
begin
  SyncEditsToLists;
  FCurrentIndex := FSelectCombo.ItemIndex;
  LoadRowIntoEdits;
  FBtnUp.Enabled := FCurrentIndex > 0;
  FBtnDown.Enabled := (FCurrentIndex >= 0) and
    (FCurrentIndex < PrgSetup.DOSBoxBasedUserInterpretersPrograms.Count - 1);
end;

procedure TUserInterpretersPage.AddClick(Sender: TObject);
begin
  SyncEditsToLists;
  PrgSetup.DOSBoxBasedUserInterpretersPrograms.Add('');
  PrgSetup.DOSBoxBasedUserInterpretersParameters.Add('');
  PrgSetup.DOSBoxBasedUserInterpretersExtensions.Add('');
  RebuildCombo(PrgSetup.DOSBoxBasedUserInterpretersPrograms.Count - 1);
  LoadRowIntoEdits;
  FProgramEdit.SetFocus;
end;

procedure TUserInterpretersPage.DelClick(Sender: TObject);
begin
  if FCurrentIndex < 0 then Exit;
  if MessageDlg(LangStr('LazDFend', 'DeleteInterpreter2', 'Delete interpreter?'),
      Format(LangStr('LazDFend', 'DeleteInterpreter', 'Delete interpreter "%s"?'), [FProgramEdit.Text]),
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  PrgSetup.DOSBoxBasedUserInterpretersPrograms.Delete(FCurrentIndex);
  if FCurrentIndex < PrgSetup.DOSBoxBasedUserInterpretersParameters.Count then
    PrgSetup.DOSBoxBasedUserInterpretersParameters.Delete(FCurrentIndex);
  if FCurrentIndex < PrgSetup.DOSBoxBasedUserInterpretersExtensions.Count then
    PrgSetup.DOSBoxBasedUserInterpretersExtensions.Delete(FCurrentIndex);
  RebuildCombo(FCurrentIndex);
  LoadRowIntoEdits;
end;

procedure TUserInterpretersPage.UpClick(Sender: TObject);
begin
  if FCurrentIndex <= 0 then Exit;
  SyncEditsToLists;
  PrgSetup.DOSBoxBasedUserInterpretersPrograms.Exchange(FCurrentIndex, FCurrentIndex - 1);
  if FCurrentIndex < PrgSetup.DOSBoxBasedUserInterpretersParameters.Count then
    PrgSetup.DOSBoxBasedUserInterpretersParameters.Exchange(FCurrentIndex, FCurrentIndex - 1);
  if FCurrentIndex < PrgSetup.DOSBoxBasedUserInterpretersExtensions.Count then
    PrgSetup.DOSBoxBasedUserInterpretersExtensions.Exchange(FCurrentIndex, FCurrentIndex - 1);
  RebuildCombo(FCurrentIndex - 1);
  LoadRowIntoEdits;
end;

procedure TUserInterpretersPage.DownClick(Sender: TObject);
begin
  if (FCurrentIndex < 0) or
     (FCurrentIndex >= PrgSetup.DOSBoxBasedUserInterpretersPrograms.Count - 1) then Exit;
  SyncEditsToLists;
  PrgSetup.DOSBoxBasedUserInterpretersPrograms.Exchange(FCurrentIndex, FCurrentIndex + 1);
  if FCurrentIndex < PrgSetup.DOSBoxBasedUserInterpretersParameters.Count then
    PrgSetup.DOSBoxBasedUserInterpretersParameters.Exchange(FCurrentIndex, FCurrentIndex + 1);
  if FCurrentIndex < PrgSetup.DOSBoxBasedUserInterpretersExtensions.Count then
    PrgSetup.DOSBoxBasedUserInterpretersExtensions.Exchange(FCurrentIndex, FCurrentIndex + 1);
  RebuildCombo(FCurrentIndex + 1);
  LoadRowIntoEdits;
end;

procedure TUserInterpretersPage.FileBrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'ChooseInterpreterProgram', 'Choose interpreter program');
    Dlg.Filter := LangStr('LazDFend', 'FilterExecutablesAll', 'Executable files (*.exe)|*.exe|All files (*.*)|*.*');
    Dlg.FileName := FProgramEdit.Text;
    if Dlg.Execute then
      FProgramEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TUserInterpretersPage.LoadSettings;
begin
  RebuildCombo(0);
  LoadRowIntoEdits;
end;

procedure TUserInterpretersPage.SaveSettings;
begin
  SyncEditsToLists;
end;

procedure TUserInterpretersPage.RestoreDefaults;
begin
  FProgramEdit.Text := '';
  FParamsEdit.Text := '';
  FExtensionsEdit.Text := '';
end;

{ TMoreEmulatorsPage }

constructor TMoreEmulatorsPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetMoreEmulators', 'More emulators');
  FDescription := LangStr('LazDFend', 'SetupDescMoreEmulators',
    'Windows based emulators and their parameters.');
  FCurrentIndex := -1;
  inherited Create(AOwner);
  InitializePage;
end;

procedure TMoreEmulatorsPage.BuildPage;

  function AddSmallBtn(AX: Integer; const ACaption, AGif: string;
    AHandler: TNotifyEvent): TBitBtn;
  begin
    Result := TBitBtn.Create(Self);
    Result.Parent := Self;
    Result.Left := AX;
    Result.Top := 126;
    Result.Width := 80;
    Result.Height := 26;
    Result.Caption := ACaption;
    SetBtnGlyph(Result, AGif);
    Result.OnClick := AHandler;
  end;

begin
  AddLabel(LangStr('SetupForm', 'MoreEmulators.Label', 'Emulator:'), 16, 78, 300);
  FSelectCombo := TComboBox.Create(Self);
  FSelectCombo.Parent := Self;
  FSelectCombo.Left := 16;
  FSelectCombo.Top := 96;
  FSelectCombo.Width := 360;
  FSelectCombo.Height := 26;
  FSelectCombo.Style := csDropDownList;
  FSelectCombo.OnChange := @SelectChange;
  FBtnAdd := AddSmallBtn(16, 'Add', 'add.gif', @AddClick);
  FBtnDel := AddSmallBtn(100, 'Delete', 'delete.gif', @DelClick);
  FBtnUp := AddSmallBtn(184, 'Up', 'arrow_up.gif', @UpClick);
  FBtnDown := AddSmallBtn(268, 'Down', 'arrow_down.gif', @DownClick);
  AddLabel(LangStr('SetupForm', 'MoreEmulators.Name', 'Name:'), 16, 164, 470);
  FNameEdit := AddEdit(16, 182, 470);
  AddPathRow(LangStr('SetupForm', 'MoreEmulators.Program', 'Program:'), 218, 0, FProgramEdit, @FileBrowseClick);
  AddLabel(LangStr('SetupForm', 'MoreEmulators.Parameters', 'Parameters (%s = file):'), 16, 272, 470);
  FParamsEdit := AddEdit(16, 290, 470);
  AddLabel(LangStr('SetupForm', 'MoreEmulators.Extensions', 'File extensions (e.g. .exe;.zip):'), 16, 326, 470);
  FExtensionsEdit := AddEdit(16, 344, 470);
end;

procedure TMoreEmulatorsPage.SetControlsEnabled(AEnabled: Boolean);
begin
  FSelectCombo.Enabled := AEnabled;
  FBtnDel.Enabled := AEnabled;
  FBtnUp.Enabled := AEnabled;
  FBtnDown.Enabled := AEnabled;
  FNameEdit.Enabled := AEnabled;
  FProgramEdit.Enabled := AEnabled;
  FParamsEdit.Enabled := AEnabled;
  FExtensionsEdit.Enabled := AEnabled;
end;

procedure TMoreEmulatorsPage.RebuildCombo(ASelect: Integer);
var
  i: Integer;
begin
  FSelectCombo.Items.Clear;
  for i := 0 to PrgSetup.WindowsBasedEmulatorsNames.Count - 1 do
    FSelectCombo.Items.Add(PrgSetup.WindowsBasedEmulatorsNames[i]);
  if (ASelect < 0) or (ASelect >= FSelectCombo.Items.Count) then
    ASelect := 0;
  if FSelectCombo.Items.Count = 0 then
  begin
    FCurrentIndex := -1;
    SetControlsEnabled(False);
    FBtnAdd.Enabled := True;
    Exit;
  end;
  FSelectCombo.ItemIndex := ASelect;
  FCurrentIndex := ASelect;
  SetControlsEnabled(True);
  FBtnUp.Enabled := ASelect > 0;
  FBtnDown.Enabled := ASelect < FSelectCombo.Items.Count - 1;
end;

procedure TMoreEmulatorsPage.LoadRowIntoEdits;
begin
  if (FCurrentIndex < 0) or
     (FCurrentIndex >= PrgSetup.WindowsBasedEmulatorsNames.Count) then Exit;
  FNameEdit.Text := PrgSetup.WindowsBasedEmulatorsNames[FCurrentIndex];
  if FCurrentIndex < PrgSetup.WindowsBasedEmulatorsPrograms.Count then
    FProgramEdit.Text := PrgSetup.WindowsBasedEmulatorsPrograms[FCurrentIndex]
  else
    FProgramEdit.Text := '';
  if FCurrentIndex < PrgSetup.WindowsBasedEmulatorsParameters.Count then
    FParamsEdit.Text := PrgSetup.WindowsBasedEmulatorsParameters[FCurrentIndex]
  else
    FParamsEdit.Text := '';
  if FCurrentIndex < PrgSetup.WindowsBasedEmulatorsExtensions.Count then
    FExtensionsEdit.Text := PrgSetup.WindowsBasedEmulatorsExtensions[FCurrentIndex]
  else
    FExtensionsEdit.Text := '';
end;

procedure TMoreEmulatorsPage.SyncEditsToLists;
var
  i: Integer;
begin
  if FCurrentIndex < 0 then Exit;
  for i := PrgSetup.WindowsBasedEmulatorsNames.Count to FCurrentIndex do
    PrgSetup.WindowsBasedEmulatorsNames.Add('');
  for i := PrgSetup.WindowsBasedEmulatorsPrograms.Count to FCurrentIndex do
    PrgSetup.WindowsBasedEmulatorsPrograms.Add('');
  for i := PrgSetup.WindowsBasedEmulatorsParameters.Count to FCurrentIndex do
    PrgSetup.WindowsBasedEmulatorsParameters.Add('');
  for i := PrgSetup.WindowsBasedEmulatorsExtensions.Count to FCurrentIndex do
    PrgSetup.WindowsBasedEmulatorsExtensions.Add('');
  PrgSetup.WindowsBasedEmulatorsNames[FCurrentIndex] := Trim(FNameEdit.Text);
  PrgSetup.WindowsBasedEmulatorsPrograms[FCurrentIndex] := Trim(FProgramEdit.Text);
  PrgSetup.WindowsBasedEmulatorsParameters[FCurrentIndex] := Trim(FParamsEdit.Text);
  PrgSetup.WindowsBasedEmulatorsExtensions[FCurrentIndex] := Trim(FExtensionsEdit.Text);
end;

procedure TMoreEmulatorsPage.SelectChange(Sender: TObject);
begin
  SyncEditsToLists;
  FCurrentIndex := FSelectCombo.ItemIndex;
  LoadRowIntoEdits;
  FBtnUp.Enabled := FCurrentIndex > 0;
  FBtnDown.Enabled := (FCurrentIndex >= 0) and
    (FCurrentIndex < PrgSetup.WindowsBasedEmulatorsNames.Count - 1);
end;

procedure TMoreEmulatorsPage.AddClick(Sender: TObject);
begin
  SyncEditsToLists;
  PrgSetup.WindowsBasedEmulatorsNames.Add('');
  PrgSetup.WindowsBasedEmulatorsPrograms.Add('');
  PrgSetup.WindowsBasedEmulatorsParameters.Add('');
  PrgSetup.WindowsBasedEmulatorsExtensions.Add('');
  RebuildCombo(PrgSetup.WindowsBasedEmulatorsNames.Count - 1);
  LoadRowIntoEdits;
  FNameEdit.SetFocus;
end;

procedure TMoreEmulatorsPage.DelClick(Sender: TObject);
begin
  if FCurrentIndex < 0 then Exit;
  if MessageDlg(LangStr('LazDFend', 'DeleteEmulator2', 'Delete emulator?'),
      Format(LangStr('LazDFend', 'DeleteEmulator', 'Delete emulator "%s"?'), [FNameEdit.Text]),
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  PrgSetup.WindowsBasedEmulatorsNames.Delete(FCurrentIndex);
  if FCurrentIndex < PrgSetup.WindowsBasedEmulatorsPrograms.Count then
    PrgSetup.WindowsBasedEmulatorsPrograms.Delete(FCurrentIndex);
  if FCurrentIndex < PrgSetup.WindowsBasedEmulatorsParameters.Count then
    PrgSetup.WindowsBasedEmulatorsParameters.Delete(FCurrentIndex);
  if FCurrentIndex < PrgSetup.WindowsBasedEmulatorsExtensions.Count then
    PrgSetup.WindowsBasedEmulatorsExtensions.Delete(FCurrentIndex);
  RebuildCombo(FCurrentIndex);
  LoadRowIntoEdits;
end;

procedure TMoreEmulatorsPage.UpClick(Sender: TObject);
begin
  if FCurrentIndex <= 0 then Exit;
  SyncEditsToLists;
  PrgSetup.WindowsBasedEmulatorsNames.Exchange(FCurrentIndex, FCurrentIndex - 1);
  if FCurrentIndex < PrgSetup.WindowsBasedEmulatorsPrograms.Count then
    PrgSetup.WindowsBasedEmulatorsPrograms.Exchange(FCurrentIndex, FCurrentIndex - 1);
  if FCurrentIndex < PrgSetup.WindowsBasedEmulatorsParameters.Count then
    PrgSetup.WindowsBasedEmulatorsParameters.Exchange(FCurrentIndex, FCurrentIndex - 1);
  if FCurrentIndex < PrgSetup.WindowsBasedEmulatorsExtensions.Count then
    PrgSetup.WindowsBasedEmulatorsExtensions.Exchange(FCurrentIndex, FCurrentIndex - 1);
  RebuildCombo(FCurrentIndex - 1);
  LoadRowIntoEdits;
end;

procedure TMoreEmulatorsPage.DownClick(Sender: TObject);
begin
  if (FCurrentIndex < 0) or
     (FCurrentIndex >= PrgSetup.WindowsBasedEmulatorsNames.Count - 1) then Exit;
  SyncEditsToLists;
  PrgSetup.WindowsBasedEmulatorsNames.Exchange(FCurrentIndex, FCurrentIndex + 1);
  if FCurrentIndex < PrgSetup.WindowsBasedEmulatorsPrograms.Count then
    PrgSetup.WindowsBasedEmulatorsPrograms.Exchange(FCurrentIndex, FCurrentIndex + 1);
  if FCurrentIndex < PrgSetup.WindowsBasedEmulatorsParameters.Count then
    PrgSetup.WindowsBasedEmulatorsParameters.Exchange(FCurrentIndex, FCurrentIndex + 1);
  if FCurrentIndex < PrgSetup.WindowsBasedEmulatorsExtensions.Count then
    PrgSetup.WindowsBasedEmulatorsExtensions.Exchange(FCurrentIndex, FCurrentIndex + 1);
  RebuildCombo(FCurrentIndex + 1);
  LoadRowIntoEdits;
end;

procedure TMoreEmulatorsPage.FileBrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'ChooseEmulatorProgram', 'Choose emulator program');
    Dlg.Filter := LangStr('LazDFend', 'FilterExecutablesAll', 'Executable files (*.exe)|*.exe|All files (*.*)|*.*');
    Dlg.FileName := FProgramEdit.Text;
    if Dlg.Execute then
      FProgramEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TMoreEmulatorsPage.LoadSettings;
begin
  RebuildCombo(0);
  LoadRowIntoEdits;
end;

procedure TMoreEmulatorsPage.SaveSettings;
begin
  SyncEditsToLists;
end;

procedure TMoreEmulatorsPage.RestoreDefaults;
begin
  FNameEdit.Text := '';
  FProgramEdit.Text := '';
  FParamsEdit.Text := '';
  FExtensionsEdit.Text := '';
end;

{ TServicePage }

constructor TServicePage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'ServiceSheet', 'Service');
  FDescription := LangStr('LazDFend', 'SetupDescService',
    'Maintenance actions for all profiles and caches.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TServicePage.BuildPage;

  procedure AddBtn(const ACaption: string; ATop, ATag: Integer);
  var
    B: TBitBtn;
  begin
    B := TBitBtn.Create(Self);
    B.Parent := Self;
    B.Left := 16;
    B.Top := ATop;
    B.Width := 340;
    B.Height := 28;
    B.Caption := ACaption;
    B.Tag := ATag;
    B.OnClick := @BtnClick;
  end;

begin
  AddLabel(LangStr('LazDFend', 'ActionsRunOnTheProfileFolderAnd', 'Actions run on the profile folder and program folder:'), 16, 78, 470, True, 36);
  AddBtn('Delete old files (temp, logs, unused .conf)', 120, 0);
  AddBtn('Replace absolute paths with relative paths', 156, 1);
  AddBtn('Create checksums for all games', 192, 2);
  AddBtn('Create capture folders for all games', 228, 3);
  AddBtn('Create data folders for all games', 264, 4);
  AddBtn('Clear thumbnail cache', 300, 5);
  AddLabel(LangStr('LazDFend', 'NotYetAvailableResetDOSBoxDefaultProfile', 'Not yet available: reset DOSBox default profile, rebuild default profile/templates, rename media files, reset profiles dialog.'),
    16, 344, 470, True, 52);
  FStatus := AddLabel('', 16, 404, 470, True, 36);
end;

function TServicePage.RequireProfilesDir: Boolean;
begin
  Result := (Trim(ProfilesDir) <> '') and DirectoryExists(ProfilesDir);
  if not Result then
    MessageDlg(LangStr('LazDFend', 'ProfilesFolderIsNotKnownInThis', 'Profiles folder is not known in this context.'),
      mtWarning, [mbOK], 0);
end;

procedure TServicePage.BtnClick(Sender: TObject);
var
  N: Integer;
begin
  case TBitBtn(Sender).Tag of
    0:
      begin
        if MessageDlg(LangStr('LazDFend', 'DeleteOldFiles', 'Delete old files?'),
            LangStr('LazDFend', 'DeleteTempLogUnusedFilesInThe', 'Delete temp/log/unused files in the profiles folder and program folder?'),
            mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
        N := ServiceDeleteOldFiles(ProfilesDir);
        FStatus.Caption := Format(LangStr('LazDFend', 'DeletedOldFileS', 'Deleted %s old file(s).'), [IntToStr(N)]);
      end;
    1:
      begin
        if not RequireProfilesDir then Exit;
        if MessageDlg(LangStr('LazDFend', 'ReplaceAbsolutePaths', 'Replace absolute paths?'),
            LangStr('LazDFend', 'RewriteAbsolutePathsInAllProfilesTo', 'Rewrite absolute paths in all profiles to paths relative to the program folder?'),
            mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
        if ServiceReplaceAbsoluteDirs(ProfilesDir, N) then
        begin
          if N > 0 then ServiceChangedProfiles := True;
          FStatus.Caption := Format(LangStr('LazDFend', 'UpdatedProfileS', 'Updated %s profile(s).'), [IntToStr(N)]);
        end
        else
          FStatus.Caption := LangStr('LazDFend', 'ReplaceAbsolutePathsFailed', 'Replace absolute paths failed.');
      end;
    2:
      begin
        if not RequireProfilesDir then Exit;
        if MessageDlg(LangStr('LazDFend', 'CreateChecksums', 'Create checksums?'),
            LangStr('LazDFend', 'CreateUpdateExeChecksumsForAllProfiles', 'Create/update exe checksums for all profiles?'),
            mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
        if ServiceCreateChecksums(ProfilesDir, N) then
        begin
          if N > 0 then ServiceChangedProfiles := True;
          FStatus.Caption := Format(LangStr('LazDFend', 'ChecksumsUpdatedForProfileS', 'Checksums updated for %s profile(s).'), [IntToStr(N)]);
        end
        else
          FStatus.Caption := LangStr('LazDFend', 'CreatingChecksumsFailed', 'Creating checksums failed.');
      end;
    3:
      begin
        if not RequireProfilesDir then Exit;
        if ServiceCreateFolders(ProfilesDir, True, N) then
          FStatus.Caption := Format(LangStr('LazDFend', 'CreatedCaptureFolderS', 'Created %s capture folder(s).'), [IntToStr(N)])
        else
          FStatus.Caption := LangStr('LazDFend', 'CreatingCaptureFoldersFailed', 'Creating capture folders failed.');
      end;
    4:
      begin
        if not RequireProfilesDir then Exit;
        if ServiceCreateFolders(ProfilesDir, False, N) then
          FStatus.Caption := Format(LangStr('LazDFend', 'CreatedDataFolderS', 'Created %s data folder(s).'), [IntToStr(N)])
        else
          FStatus.Caption := LangStr('LazDFend', 'CreatingDataFoldersFailed', 'Creating data folders failed.');
      end;
    5:
      begin
        N := ServiceClearThumbnailCache;
        FStatus.Caption := Format(LangStr('LazDFend', 'DeletedCachedThumbnailS', 'Deleted %s cached thumbnail(s).'), [IntToStr(N)]);
      end;
  end;
end;

{ TUpdatePage }

constructor TUpdatePage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetUpdate', 'Update');
  FDescription := LangStr('LazDFend', 'SetupDescUpdate',
    'Update check intervals and manual update search.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TUpdatePage.BuildPage;

  function AddCombo(const ACaption: string; ATop: Integer): TComboBox;
  begin
    AddLabel(ACaption, 16, ATop, 470);
    Result := TComboBox.Create(Self);
    Result.Parent := Self;
    Result.Left := 16;
    Result.Top := ATop + 18;
    Result.Width := 470;
    Result.Height := 26;
    Result.Style := csDropDownList;
  end;

var
  B: TBitBtn;
begin
  FVersionSpecificChk := AddCheckBox(
    LangStr('SetupForm', 'UpdateVersionSpecific', 'Add current version number to request URL'), 16, 78, 468);
  FProgramCombo := AddCombo(LangStr('SetupForm', 'Update.Program', 'Program update:'), 116);
  FProgramCombo.Items.Add(LangStr('SetupForm', 'Update0', 'Only manual update checks (Menu: Help|Check for updates)'));
  FProgramCombo.Items.Add(LangStr('SetupForm', 'Update1', 'Check once a week'));
  FProgramCombo.Items.Add(LangStr('SetupForm', 'Update2', 'Check once every day'));
  FProgramCombo.Items.Add(LangStr('SetupForm', 'Update3', 'Check on every program start'));
  FDataReaderCombo := AddCombo(LangStr('SetupForm', 'Update.DataReader', 'Mobygames reader configuration update:'), 178);
  FDataReaderCombo.Items.Add(LangStr('SetupForm', 'Update.DataReader0', 'On first use only to get an initial configuration file'));
  FDataReaderCombo.Items.Add(LangStr('SetupForm', 'Update.DataReader1', 'On the first use each week'));
  FDataReaderCombo.Items.Add(LangStr('SetupForm', 'Update.DataReader2', 'On the first use each day'));
  FDataReaderCombo.Items.Add(LangStr('SetupForm', 'Update.DataReader3', 'Every time I use the data reader'));
  FPackagesCombo := AddCombo(LangStr('SetupForm', 'Update.Packages', 'Package lists update:'), 240);
  FPackagesCombo.Items.Add(LangStr('SetupForm', 'Update.Packages0', 'Only manual ("Update lists" in packages manager)'));
  FPackagesCombo.Items.Add(LangStr('SetupForm', 'Update.Packages1', 'Weekly'));
  FPackagesCombo.Items.Add(LangStr('SetupForm', 'Update.Packages2', 'Daily'));
  FPackagesCombo.Items.Add(LangStr('SetupForm', 'Update.Packages3', 'Every time the package manager is opened'));
  FCheatsCombo := AddCombo(LangStr('SetupForm', 'Update.Cheats', 'Cheats data base:'), 302);
  FCheatsCombo.Items.Add(LangStr('SetupForm', 'Update.Cheats0', 'Only manual ("Search for updates" in help menu)'));
  FCheatsCombo.Items.Add(LangStr('SetupForm', 'Update.Cheats1', 'Weekly'));
  FCheatsCombo.Items.Add(LangStr('SetupForm', 'Update.Cheats2', 'Daily'));
  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 16;
  B.Top := 364;
  B.Width := 220;
  B.Height := 28;
  B.Caption := LangStr('SetupForm', 'Update.Button', 'Search for updates now');
  SetBtnGlyph(B, 'arrow_refresh.gif');
  B.OnClick := @UpdateClick;
  FStatus := AddLabel('', 16, 402, 470, True, 44);
end;

function ClampComboIndex(AValue, AMax: Integer): Integer;
begin
  Result := AValue;
  if Result < 0 then Result := 0;
  if Result > AMax then Result := AMax;
end;

procedure TUpdatePage.LoadSettings;
begin
  FVersionSpecificChk.Checked := PrgSetup.VersionSpecificUpdateCheck;
  FProgramCombo.ItemIndex := ClampComboIndex(PrgSetup.CheckForUpdates, 3);
  FDataReaderCombo.ItemIndex := ClampComboIndex(PrgSetup.DataReaderCheckForUpdates, 3);
  FPackagesCombo.ItemIndex := ClampComboIndex(PrgSetup.PackageListsCheckForUpdates, 3);
  FCheatsCombo.ItemIndex := ClampComboIndex(PrgSetup.CheatsDBCheckForUpdates, 2);
end;

procedure TUpdatePage.SaveSettings;
begin
  PrgSetup.VersionSpecificUpdateCheck := FVersionSpecificChk.Checked;
  PrgSetup.CheckForUpdates := FProgramCombo.ItemIndex;
  PrgSetup.DataReaderCheckForUpdates := FDataReaderCombo.ItemIndex;
  PrgSetup.PackageListsCheckForUpdates := FPackagesCombo.ItemIndex;
  PrgSetup.CheatsDBCheckForUpdates := FCheatsCombo.ItemIndex;
end;

procedure TUpdatePage.RestoreDefaults;
begin
  FVersionSpecificChk.Checked := True;
  FProgramCombo.ItemIndex := 0;
  FDataReaderCombo.ItemIndex := 2;
  FPackagesCombo.ItemIndex := 0;
  FCheatsCombo.ItemIndex := 0;
end;

procedure TUpdatePage.UpdateClick(Sender: TObject);
var
  FoundVer, Err: string;
  R: TUpdateResult;
begin
  { SaveSettings is called by setup OK; check saves LastUpdateCheck itself }
  R := CheckForProgramUpdate(FoundVer, Err);
  case R of
    urUpdateAvailable:
      begin
        FStatus.Caption := Format(LangStr('LazDFend', 'NewVersionAvailable', 'New version available: %s'), [FoundVer]);
        MessageDlg(Format(LangStr('LazDFend', 'ANewVersionIsAvailableCurrentVersion', 'A new version is available: %s[13][10]Current version: %s[13][10](Automatic installation is not available in this build.)'), [FoundVer, LazDFendVersion]),
          mtInformation, [mbOK], 0);
      end;
    urNoUpdatesAvailable:
      begin
        FStatus.Caption := LangStr('UpdateCheck', 'Status.NoUpdates', 'No updates available.');
        MessageDlg(LangStr('UpdateCheck', 'Status.NoUpdates', 'No updates available.'), mtInformation, [mbOK], 0);
      end;
  else
    FStatus.Caption := Err;
    MessageDlg(Err, mtError, [mbOK], 0);
  end;
end;

{ TDefaultValuesPage }

constructor TDefaultValuesPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'DefaultValueSheet', 'Default values');
  FDescription := LangStr('LazDFend', 'SetupDescDefaultValues',
    'Suggested values for profile settings (combo lists).');
  FLists := TList.Create;
  FSections := TStringList.Create;
  FCurrent := -1;
  inherited Create(AOwner);
  InitializePage;
end;

destructor TDefaultValuesPage.Destroy;
var
  i: Integer;
begin
  for i := 0 to FLists.Count - 1 do
    TStringList(FLists[i]).Free;
  FLists.Free;
  FSections.Free;
  inherited Destroy;
end;

procedure TDefaultValuesPage.BuildPage;
var
  B: TBitBtn;
begin
  AddLabel(LangStr('LazDFend', 'ValueList', 'Value list:'), 16, 78, 300);
  FCombo := TComboBox.Create(Self);
  FCombo.Parent := Self;
  FCombo.Left := 16;
  FCombo.Top := 96;
  FCombo.Width := 380;
  FCombo.Height := 26;
  FCombo.Style := csDropDownList;
  FCombo.OnChange := @ComboChange;
  AddLabel(LangStr('LazDFend', 'ValuesOnePerLine', 'Values (one per line):'), 16, 132, 470);
  FMemo := TMemo.Create(Self);
  FMemo.Parent := Self;
  FMemo.Left := 16;
  FMemo.Top := 150;
  FMemo.Width := 470;
  FMemo.Height := 248;
  FMemo.ScrollBars := ssVertical;
  FMemo.WordWrap := False;
  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 16;
  B.Top := 408;
  B.Width := 180;
  B.Height := 28;
  B.Caption := LangStr('LazDFend', 'ResetThisValue', 'Reset this value');
  SetBtnGlyph(B, 'arrow_undo.gif');
  B.OnClick := @ResetThisClick;
  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 204;
  B.Top := 408;
  B.Width := 180;
  B.Height := 28;
  B.Caption := LangStr('LazDFend', 'ResetAllValues', 'Reset all values');
  SetBtnGlyph(B, 'arrow_undo.gif');
  B.OnClick := @ResetAllClick;
  AddLabel(LangStr('LazDFend', 'ListsAreUsedAsSuggestionsInThe', 'Lists are used as suggestions in the profile editor combos.'),
    16, 444, 470, True, 30);
end;

procedure TDefaultValuesPage.FlushMemoToCurrent;
begin
  if (FCurrent < 0) or (FCurrent >= FLists.Count) then Exit;
  TStringList(FLists[FCurrent]).Assign(FMemo.Lines);
end;

procedure TDefaultValuesPage.ShowCurrentInMemo;
begin
  FMemo.Lines.Clear;
  if (FCurrent >= 0) and (FCurrent < FLists.Count) then
    FMemo.Lines.Assign(TStringList(FLists[FCurrent]));
end;

procedure TDefaultValuesPage.ComboChange(Sender: TObject);
begin
  FlushMemoToCurrent;
  FCurrent := FCombo.ItemIndex;
  ShowCurrentInMemo;
end;

procedure TDefaultValuesPage.ResetThisClick(Sender: TObject);
var
  Idx: Integer;
begin
  if FCurrent < 0 then Exit;
  Idx := ConfOpt.IndexOfSection(FSections[FCurrent]);
  if Idx < 0 then Exit;
  TStringList(FLists[FCurrent]).Clear;
  SplitCommaList(ConfOptDefaultList(Idx), TStringList(FLists[FCurrent]));
  ShowCurrentInMemo;
end;

procedure TDefaultValuesPage.ResetAllClick(Sender: TObject);
var
  i, Idx: Integer;
begin
  for i := 0 to FSections.Count - 1 do
  begin
    Idx := ConfOpt.IndexOfSection(FSections[i]);
    if Idx < 0 then Continue;
    TStringList(FLists[i]).Clear;
    SplitCommaList(ConfOptDefaultList(Idx), TStringList(FLists[i]));
  end;
  ShowCurrentInMemo;
end;

procedure TDefaultValuesPage.LoadSettings;
var
  i: Integer;
  L: TStringList;

  procedure AddEntry(const ACaption, ASection: string);
  begin
    FCombo.Items.Add(ACaption);
    FSections.Add(ASection);
    L := TStringList.Create;
    SplitCommaList(ConfOpt.GetList(ASection), L);
    FLists.Add(L);
  end;

begin
  EnsureConfOpt;
  FCombo.Items.Clear;
  FSections.Clear;
  for i := 0 to FLists.Count - 1 do
    TStringList(FLists[i]).Free;
  FLists.Clear;
  FCurrent := -1;

  AddEntry('(DOSBox) Core', 'core');
  AddEntry('(DOSBox) CPU type', 'CPUType');
  AddEntry('(DOSBox) Cycles', 'cycles');
  AddEntry('(DOSBox) Cycles down', 'CyclesDown');
  AddEntry('(DOSBox) Cycles up', 'CyclesUp');
  AddEntry('(DOSBox) Video', 'video');
  AddEntry('(DOSBox) Memory', 'memory');
  AddEntry('(DOSBox) Frameskip', 'frameskip');
  AddEntry('(DOSBox) Window resolution', 'resolutionWindow');
  AddEntry('(DOSBox) Fullscreen resolution', 'resolution');
  AddEntry('(DOSBox) Scaling', 'scale');
  AddEntry('(DOSBox) Render', 'render');
  AddEntry('(DOSBox) VGA chipset', 'VGAChipsets');
  AddEntry('(DOSBox) Video RAM', 'VGAVideoRAM');
  AddEntry('(DOSBox) Glide emulation', 'GlideEmulation');
  AddEntry('(DOSBox) Glide emulation port', 'GlideEmulationPort');
  AddEntry('(DOSBox) Glide emulation LFB', 'GlideEmulationLFB');
  AddEntry('(DOSBox) Keyboard layout', 'keyboardlayout');
  AddEntry('(DOSBox) Codepage', 'codepage');
  AddEntry('(DOSBox) Mouse sensitivity', 'MouseSensitivity');
  AddEntry('(DOSBox) Reported DOS version', 'ReportedDOSVersion');
  AddEntry('(DOSBox) Sound sample rate', 'Rate');
  AddEntry('(DOSBox) Sound block size', 'Blocksize');
  AddEntry('(DOSBox) SoundBlaster', 'sblaster');
  AddEntry('(DOSBox) SoundBlaster base', 'SBBase');
  AddEntry('(DOSBox) SoundBlaster IRQ', 'IRQ');
  AddEntry('(DOSBox) SoundBlaster DMA', 'DMA');
  AddEntry('(DOSBox) SoundBlaster HDMA', 'HDMA');
  AddEntry('(DOSBox) OPL mode', 'oplmode');
  AddEntry('(DOSBox) OPL emulation', 'SBOplEmu');
  AddEntry('(DOSBox) OPL rate', 'OPLRate');
  AddEntry('(DOSBox) GUS base', 'GUSBase');
  AddEntry('(DOSBox) GUS rate', 'GUSRate');
  AddEntry('(DOSBox) GUS IRQ', 'IRQ1');
  AddEntry('(DOSBox) GUS DMA', 'DMA1');
  AddEntry('(DOSBox) MIDI device', 'MIDIDevice');
  AddEntry('(DOSBox) MIDI type', 'MPU401');
  AddEntry('(DOSBox) MT-32 reverb mode', 'MT32ReverbMode');
  AddEntry('(DOSBox) MT-32 reverb time', 'MT32ReverbTime');
  AddEntry('(DOSBox) MT-32 reverb level', 'MT32ReverbLevel');
  AddEntry('(DOSBox) Innova sample rate', 'InnovaEmulationSampleRate');
  AddEntry('(DOSBox) Innova base address', 'InnovaEmulationBaseAddress');
  AddEntry('(DOSBox) Innova quality', 'InnovaEmulationQuality');
  AddEntry('(DOSBox) PC speaker rate', 'PCRate');
  AddEntry('(DOSBox) Tandy rate', 'TandyRate');
  AddEntry('(DOSBox) Joysticks', 'joysticks');
  AddEntry('(DOSBox) NE2000 base address', 'NE2000EmulationBaseAddress');
  AddEntry('(DOSBox) NE2000 interrupt', 'NE2000EmulationInterrupt');
  AddEntry('(ScummVM) Platform', 'ScummVMPlatform');
  AddEntry('(ScummVM) Language', 'ScummVMLanguages');
  AddEntry('(ScummVM) Render mode', 'ScummVMRenderMode');
  AddEntry('(ScummVM) Filter', 'ScummVMFilter');
  AddEntry('(ScummVM) Music driver', 'ScummVMMusicDriver');

  FCombo.ItemIndex := 0;
  FCurrent := 0;
  ShowCurrentInMemo;
end;

procedure TDefaultValuesPage.SaveSettings;
var
  i, j: Integer;
  S: string;
  L: TStringList;
begin
  FlushMemoToCurrent;
  for i := 0 to FSections.Count - 1 do
  begin
    L := TStringList(FLists[i]);
    S := '';
    for j := 0 to L.Count - 1 do
    begin
      if j > 0 then S := S + ',';
      S := S + L[j];
    end;
    ConfOpt.SetList(FSections[i], S);
  end;
  ConfOpt.Save;
end;

procedure TDefaultValuesPage.RestoreDefaults;
begin
  ResetAllClick(Self);
end;

{ TAutomaticConfigurationPage }

procedure MemoSetSemicolonList(Memo: TMemo; const AValue: string);
var
  S, Item: string;
  i: Integer;
begin
  Memo.Lines.Clear;
  S := Trim(AValue);
  while S <> '' do
  begin
    i := Pos(';', S);
    if i > 0 then
    begin
      Item := Trim(Copy(S, 1, i - 1));
      S := Trim(Copy(S, i + 1, MaxInt));
    end
    else
    begin
      Item := Trim(S);
      S := '';
    end;
    if Item <> '' then
      Memo.Lines.Add(Item);
  end;
end;

function MemoGetSemicolonList(Memo: TMemo): string;
var
  i: Integer;
  S: string;
begin
  Result := '';
  for i := 0 to Memo.Lines.Count - 1 do
  begin
    S := Trim(Memo.Lines[i]);
    if S = '' then Continue;
    if Result <> '' then Result := Result + ';';
    Result := Result + S;
  end;
end;

constructor TAutomaticConfigurationPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetAutomaticConfiguration', 'Automatic configuration');
  FDescription := LangStr('LazDFend', 'SetupDescAutoConfig',
    'Automatic game configuration (AutoSetup templates, wizard mode).');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TAutomaticConfigurationPage.BuildPage;
var
  i: Integer;
  Captions: array[0..2] of string;
begin
  Captions[0] := LangStr('WizardForm', 'WizardMode.Automatically',
    'Always setup game automatically');
  Captions[1] := LangStr('WizardForm', 'WizardMode.AutomaticallyIfAutoSetupTemplateExists',
    'Only setup game automatically if matching auto setup template exists');
  Captions[2] := LangStr('WizardForm', 'WizardMode.AlwaysAllPages',
    'Always show all setup pages of this wizard');
  AddLabel(LangStr('SetupForm', 'SetupMode', 'Wizard mode:'), 16, 78, 470);
  for i := 0 to 2 do
  begin
    FRadioAuto[i] := TRadioButton.Create(Self);
    FRadioAuto[i].Parent := Self;
    FRadioAuto[i].Left := 16;
    FRadioAuto[i].Top := 96 + i * 28;
    FRadioAuto[i].Width := 470;
    FRadioAuto[i].Height := 22;
    FRadioAuto[i].Caption := Captions[i];
    FRadioAuto[i].Height := 26;
  end;
  AddLabel(LangStr('SetupForm', 'AutomaticConfiguration.InstallerNames', 'Program file names to identify games that need to be installed:'), 16, 188, 470, True, 36);
  FInstallerMemo := TMemo.Create(Self);
  FInstallerMemo.Parent := Self;
  FInstallerMemo.Left := 16;
  FInstallerMemo.Top := 226;
  FInstallerMemo.Width := 470;
  FInstallerMemo.Height := 94;
  FInstallerMemo.ScrollBars := ssVertical;
  AddLabel(LangStr('SetupForm', 'AutomaticConfiguration.ArchiveIDFiles', 'Description files for the content of archive files:'), 16, 326, 470);
  FArchiveMemo := TMemo.Create(Self);
  FArchiveMemo.Parent := Self;
  FArchiveMemo.Left := 16;
  FArchiveMemo.Top := 348;
  FArchiveMemo.Width := 470;
  FArchiveMemo.Height := 84;
  FArchiveMemo.ScrollBars := ssVertical;
  FZipImportChk := AddCheckBox(
    LangStr('SetupForm', 'AutomaticConfiguration.ArchiveImport.NoDialog', 'Do not show dialog if identified by an auto setup template'),
    16, 438, 470);
  FZipImportChk.Height := 22;
  AddLabel(LangStr('SetupForm', 'AutomaticConfiguration.ArchiveImport', 'Archive file import (zip import dialog).'), 16, 464, 470);
end;

procedure TAutomaticConfigurationPage.LoadSettings;
var
  i, Mode: Integer;
begin
  Mode := PrgSetup.LastWizardMode;
  if (Mode < 0) or (Mode > 2) then Mode := 1;
  for i := 0 to 2 do
    FRadioAuto[i].Checked := i = Mode;
  MemoSetSemicolonList(FInstallerMemo, PrgSetup.InstallerNames);
  MemoSetSemicolonList(FArchiveMemo, PrgSetup.ArchiveIDFiles);
  FZipImportChk.Checked := PrgSetup.ImportZipWithoutDialogIfPossible;
end;

procedure TAutomaticConfigurationPage.SaveSettings;
var
  i: Integer;
begin
  PrgSetup.ImportZipWithoutDialogIfPossible := FZipImportChk.Checked;
  for i := 0 to 2 do
    if FRadioAuto[i].Checked then
      PrgSetup.LastWizardMode := i;
  PrgSetup.InstallerNames := MemoGetSemicolonList(FInstallerMemo);
  PrgSetup.ArchiveIDFiles := MemoGetSemicolonList(FArchiveMemo);
end;

procedure TAutomaticConfigurationPage.RestoreDefaults;
var
  i: Integer;
begin
  FZipImportChk.Checked := True;
  for i := 0 to 2 do
    FRadioAuto[i].Checked := i = 1;
  MemoSetSemicolonList(FInstallerMemo, 'INSTALL;SETUP;INSTHD;INST;INSTALAR;INSTALLE');
  MemoSetSemicolonList(FArchiveMemo, 'FILE_ID.DIZ');
end;

{ TLanguagePage }

constructor TLanguagePage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'LanguageSheet', 'Language');
  FDescription := LangStr('LazDFend', 'SetupDescLanguage',
    'Language of the user interface and DOSBox language files.');
  FFiles := TStringList.Create;
  inherited Create(AOwner);
  InitializePage;
end;

destructor TLanguagePage.Destroy;
begin
  FFiles.Free;
  inherited Destroy;
end;

procedure TLanguagePage.BuildPage;
var
  B: TBitBtn;
begin
  AddLabel(LangStr('SetupForm', 'ProgramLanguage', 'Program language:'), 16, 78, 470);
  FProgLangCombo := TComboBox.Create(Self);
  FProgLangCombo.Parent := Self;
  FProgLangCombo.Left := 16;
  FProgLangCombo.Top := 96;
  FProgLangCombo.Width := 380;
  FProgLangCombo.Height := 26;
  FProgLangCombo.Style := csDropDownList;
  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 16;
  B.Top := 134;
  B.Width := 220;
  B.Height := 28;
  B.Tag := 0;
  B.Caption := LangStr('SetupForm', 'ProgramLanguage.OpenEditor',
    'Open language editor');
  B.OnClick := @OpenLanguageEditorClick;
  SetBtnGlyph(B, 'page_world.gif');
  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 244;
  B.Top := 134;
  B.Width := 220;
  B.Height := 28;
  B.Tag := 1;
  B.Caption := LangStr('SetupForm', 'ProgramLanguage.OpenEditorNew',
    'Add new language');
  B.OnClick := @OpenLanguageEditorClick;
  SetBtnGlyph(B, 'page_world.gif');
  AddLabel(LangStr('LazDFend', 'TheSelectedLanguageIsAppliedToMenus', 'The selected language is applied to menus and buttons when you click OK.'),
    16, 176, 470, True, 36);
  AddLabel(LangStr('SetupForm', 'InstallerLanguage', 'Installer language:'), 16, 224, 470);
  FInstallerCombo := TComboBox.Create(Self);
  FInstallerCombo.Parent := Self;
  FInstallerCombo.Left := 16;
  FInstallerCombo.Top := 242;
  FInstallerCombo.Width := 380;
  FInstallerCombo.Height := 26;
  FInstallerCombo.Style := csDropDownList;
  { Oracle: the selection is written to the Windows registry via
    SetInstallerLanguage.exe (LCID). Native Linux/Win64 builds
    have neither NSIS installer nor registry, so the combo is locked
    with a '?' selection (oracle fallback when the registry is missing). }
  FInstallerCombo.Enabled := False;
  FInstallerCombo.Hint := LangStr('LazDFend', 'InstallerLanguageOnlyAppliesToTheWindows', 'Installer language only applies to the Windows NSIS installer; native builds have no installer language to set.');
  FInstallerCombo.ShowHint := True;
end;

procedure TLanguagePage.LoadSettings;
var
  i: Integer;
  Cur, DN: string;
begin
  FFiles.Free;
  FFiles := LangListFiles;
  FProgLangCombo.Items.Clear;
  FInstallerCombo.Items.Clear;
  for i := 0 to FFiles.Count - 1 do
  begin
    DN := LangDisplayName(FFiles[i]);
    FProgLangCombo.Items.Add(DN);
    FInstallerCombo.Items.AddObject(DN,
      TObject(PtrInt(LangNSISID(FFiles[i]))));
  end;
  FInstallerCombo.Items.AddObject('?', TObject(PtrInt(-1)));
  FInstallerCombo.ItemIndex := FInstallerCombo.Items.Count - 1;
  Cur := LangCurrentFile;
  FProgLangCombo.ItemIndex := FFiles.IndexOf(Cur);
  if FProgLangCombo.ItemIndex < 0 then
    FProgLangCombo.ItemIndex := FFiles.IndexOf('English.ini');
  if FProgLangCombo.ItemIndex < 0 then
    FProgLangCombo.ItemIndex := 0;
end;

procedure TLanguagePage.SaveSettings;
begin
  if (FProgLangCombo.ItemIndex >= 0) and
     (FProgLangCombo.ItemIndex < FFiles.Count) then
    PrgSetup.LanguageFile := FFiles[FProgLangCombo.ItemIndex];
end;

procedure TLanguagePage.RestoreDefaults;
begin
  FProgLangCombo.ItemIndex := FFiles.IndexOf('English.ini');
  if FProgLangCombo.ItemIndex < 0 then
    FProgLangCombo.ItemIndex := 0;
  if FInstallerCombo.Items.Count > 0 then
    FInstallerCombo.ItemIndex := FInstallerCombo.Items.Count - 1;
end;

procedure TLanguagePage.OpenLanguageEditorClick(Sender: TObject);
var
  Mode: Integer;
begin
  if MessageDlg(LangStr('SetupForm', 'ProgramLanguage.OpenEditorConfirmation',
    'If you continue, the setup dialog will be closed and all changed settings will be saved. The language editor will then be opened.'),
    mtConfirmation, [mbOK, mbCancel], 0) <> mrOK then Exit;
  Mode := TComponent(Sender).Tag + 1;
  if Assigned(FOnOpenLanguageEditor) then
    FOnOpenLanguageEditor(Mode);
end;

{ TViewerPage }

constructor TViewerPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('LazDFend', 'SetupSheetViewerPrograms', 'Viewer programs');
  FDescription := LangStr('LazDFend', 'SetupDescViewerPrograms',
    'External programs for images, sounds and videos.');
  inherited Create(AOwner);
  InitializePage;
end;

function AddViewerRadio(AParent: TWinControl; const ACaption: string;
  ALeft, ATop, ATag: Integer; AHandler: TNotifyEvent): TRadioButton;
begin
  Result := TRadioButton.Create(AParent);
  Result.Parent := AParent;
  Result.Left := ALeft;
  Result.Top := ATop;
  Result.Width := 150;
  Result.Height := 26;
  Result.Caption := ACaption;
  Result.Tag := ATag;
  Result.OnClick := AHandler;
end;

procedure TViewerPage.SyncEnabled;
begin
  if FSndEdit = nil then Exit;
  FImgEdit.Enabled := FImgCustom.Checked;
  FSndEdit.Enabled := FSndCustom.Checked;
  FVidEdit.Enabled := FVidCustom.Checked;
end;

procedure TViewerPage.ModeClick(Sender: TObject);
begin
  SyncEnabled;
end;

procedure TViewerPage.BrowseClick(Sender: TObject);
var
  D: TOpenDialog;
  Target: TEdit;
begin
  case (Sender as TControl).Tag of
    0: Target := FImgEdit;
    1: Target := FSndEdit;
  else
    Target := FVidEdit;
  end;
  D := TOpenDialog.Create(Self);
  try
    D.Filter := LangStr('LazDFend', 'FilterProgramFiles', 'Program files|*.*');
    D.FileName := Target.Text;
    if D.Execute then Target.Text := D.FileName;
  finally
    D.Free;
  end;
end;

procedure TViewerPage.BuildPage;

  procedure BrowseBtn(ATop, ATag: Integer);
  var
    B: TBitBtn;
  begin
    B := TBitBtn.Create(Self);
    B.Parent := Self;
    B.Left := 404;
    B.Top := ATop;
    B.Width := 80;
    B.Height := 26;
    B.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
    B.Tag := ATag;
    B.OnClick := @BrowseClick;
    SetBtnGlyph(B, 'folder_page.gif');
  end;

begin
  AddLabel(LangStr('SetupForm', 'MediaViewer.Images', 'Images:'), 16, 78, 470);
  FImgInternal := AddViewerRadio(Self, LangStr('LazDFend', 'MediaViewerInternal', 'Internal'), 32, 98, 0, @ModeClick);
  FImgDefault := AddViewerRadio(Self, LangStr('LazDFend', 'MediaViewerDefaultProgram', 'Default program'), 32, 126, 0, @ModeClick);
  FImgCustom := AddViewerRadio(Self, LangStr('LazDFend', 'MediaViewerCustomProgram', 'Custom program:'), 32, 154, 0, @ModeClick);
  FImgEdit := AddEdit(190, 152, 206);
  BrowseBtn(151, 0);

  AddLabel(LangStr('SetupForm', 'MediaViewer.Sounds', 'Sounds:'), 16, 190, 470);
  FSndInternal := AddViewerRadio(Self, LangStr('LazDFend', 'MediaViewerInternal', 'Internal'), 32, 210, 1, @ModeClick);
  FSndDefault := AddViewerRadio(Self, LangStr('LazDFend', 'MediaViewerDefaultProgram', 'Default program'), 32, 238, 1, @ModeClick);
  FSndCustom := AddViewerRadio(Self, LangStr('LazDFend', 'MediaViewerCustomProgram', 'Custom program:'), 32, 266, 1, @ModeClick);
  FSndEdit := AddEdit(190, 264, 206);
  BrowseBtn(263, 1);

  AddLabel(LangStr('SetupForm', 'MediaViewer.Videos', 'Videos:'), 16, 300, 470);
  FVidInternal := AddViewerRadio(Self, LangStr('LazDFend', 'MediaViewerInternal', 'Internal'), 32, 320, 2, @ModeClick);
  FVidDefault := AddViewerRadio(Self, LangStr('LazDFend', 'MediaViewerDefaultProgram', 'Default program'), 32, 348, 2, @ModeClick);
  FVidCustom := AddViewerRadio(Self, LangStr('LazDFend', 'MediaViewerCustomProgram', 'Custom program:'), 32, 376, 2, @ModeClick);
  FVidEdit := AddEdit(190, 374, 206);
  BrowseBtn(373, 2);

  FModalViewer := AddCheckBox(LangStr('SetupForm', 'MediaViewer.Images.Modal', 'Modal image viewer'), 16, 412, 468);
  FImgInternal.Checked := True;
  FSndInternal.Checked := True;
  FVidInternal.Checked := True;
end;

function ViewerFromStr(const V: string; R1, R2, R3: TRadioButton;
  E: TEdit): Boolean;
var
  S: string;
begin
  S := UpperCase(Trim(V));
  R1.Checked := (S = '') or (S = 'INTERNAL');
  R2.Checked := S = 'DEFAULT';
  R3.Checked := not R1.Checked and not R2.Checked;
  if R3.Checked then E.Text := MakeRelPath(V, PrgSetup.BaseDir);
  Result := True;
end;

function ViewerToStr(R1, R2, R3: TRadioButton; E: TEdit): string;
begin
  if R1.Checked then
    Result := 'Internal'
  else if R2.Checked then
    Result := 'Default'
  else
    Result := MakeRelPath(Trim(E.Text), PrgSetup.BaseDir);
end;

procedure TViewerPage.LoadSettings;
begin
  ViewerFromStr(PrgSetup.ImageViewer, FImgInternal, FImgDefault, FImgCustom, FImgEdit);
  ViewerFromStr(PrgSetup.SoundPlayer, FSndInternal, FSndDefault, FSndCustom, FSndEdit);
  ViewerFromStr(PrgSetup.VideoPlayer, FVidInternal, FVidDefault, FVidCustom, FVidEdit);
  FModalViewer.Checked := not PrgSetup.NonModalViewer;
  SyncEnabled;
end;

procedure TViewerPage.SaveSettings;
begin
  PrgSetup.ImageViewer := ViewerToStr(FImgInternal, FImgDefault, FImgCustom, FImgEdit);
  PrgSetup.SoundPlayer := ViewerToStr(FSndInternal, FSndDefault, FSndCustom, FSndEdit);
  PrgSetup.VideoPlayer := ViewerToStr(FVidInternal, FVidDefault, FVidCustom, FVidEdit);
  PrgSetup.NonModalViewer := not FModalViewer.Checked;
end;

procedure TViewerPage.RestoreDefaults;
begin
  FImgInternal.Checked := True;
  FSndInternal.Checked := True;
  FVidInternal.Checked := True;
  FModalViewer.Checked := True;
  SyncEnabled;
end;

{ TScummVMPage }

constructor TScummVMPage.Create(AOwner: TComponent);
begin
  FTitle := LangStr('SetupForm', 'ScummVMSheet', 'ScummVM');
  FDescription := LangStr('LazDFend', 'SetupDescScummVM',
    'ScummVM path and global ScummVM options.');
  inherited Create(AOwner);
  InitializePage;
end;

procedure TScummVMPage.BuildPage;
var
  B: TBitBtn;
begin
  AddLabel(LangStr('SetupForm', 'ScummVMDir', 'ScummVM folder:'), 16, 78, 470);
  FPathEdit := AddEdit(16, 96, 380);
  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 404;
  B.Top := 95;
  B.Width := 80;
  B.Height := 26;
  B.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  SetBtnGlyph(B, 'folder_page.gif');
  B.OnClick := @BrowseClick;

  FMinimizeOnStart := AddCheckBox(LangStr('SetupForm', 'MinimizeDFendOnScummVMStart', 'Minimize program when ScummVM starts'), 16, 134, 468);
  FRestoreWindow := AddCheckBox(LangStr('SetupForm', 'RestoreWindowWhenScummVMCloses', 'Restore program window when ScummVM is closed'), 16, 158, 468);
  FCenterWindow := AddCheckBox(LangStr('SetupForm', 'CenterScummVMWindow', 'Center ScummVM window'), 16, 182, 468);
  FHideConsole := AddCheckBox(LangStr('SetupForm', 'HideScummVMConsole', 'Hide ScummVM console'), 16, 206, 468);

  AddLabel(LangStr('SetupForm', 'AdditionalScummVMParameters', 'Additional ScummVM command line parameters:'), 16, 240, 470);
  FCommandLineEdit := AddEdit(16, 258, 470);
end;

procedure TScummVMPage.BrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(nil);
  try
    Dlg.Title := LangStr('LazDFend', 'ChooseScummVMExecutable', 'Choose ScummVM executable');
    Dlg.Filter := LangStr('LazDFend', 'FilterExecutablesAll', 'Executable files (*.exe)|*.exe|All files (*.*)|*.*');
    Dlg.FileName := FPathEdit.Text;
    if Dlg.Execute then
      FPathEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TScummVMPage.LoadSettings;
begin
  FPathEdit.Text := PrgSetup.ScummVMPath;
  FCommandLineEdit.Text := PrgSetup.ScummVMAdditionalCommandLine;
  FMinimizeOnStart.Checked := PrgSetup.MinimizeOnScummVMStart;
  FRestoreWindow.Checked := PrgSetup.RestoreWhenScummVMCloses;
  FCenterWindow.Checked := PrgSetup.CenterScummVMWindow;
  FHideConsole.Checked := PrgSetup.HideScummVMConsole;
end;

procedure TScummVMPage.SaveSettings;
begin
  PrgSetup.ScummVMPath := Trim(FPathEdit.Text);
  PrgSetup.ScummVMAdditionalCommandLine := Trim(FCommandLineEdit.Text);
  PrgSetup.MinimizeOnScummVMStart := FMinimizeOnStart.Checked;
  PrgSetup.RestoreWhenScummVMCloses := FRestoreWindow.Checked;
  PrgSetup.CenterScummVMWindow := FCenterWindow.Checked;
  PrgSetup.HideScummVMConsole := FHideConsole.Checked;
end;

procedure TScummVMPage.RestoreDefaults;
begin
  FPathEdit.Text := '';
  FCommandLineEdit.Text := '';
  FMinimizeOnStart.Checked := False;
  FRestoreWindow.Checked := False;
  FCenterWindow.Checked := False;
  FHideConsole.Checked := True;
end;

end.
