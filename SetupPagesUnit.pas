unit SetupPagesUnit;

{ Stranice dijaloga Program options. Svaka stranica je TPanel koji se
  prikazuje u desnom dijelu SetupForm-e (kao frame-ovi u originalnom
  D-Fend-u), a naslov/opis se crtaju na vrhu stranice.

  Implementirane stranice: General, Directories, Security, DOSBox,
  ScummVM. Ostale stranice su placeholderi dok se ne prenesu
  odgovarajuci SetupFrame*Unit iz originala. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Controls, StdCtrls, ExtCtrls, Graphics, Dialogs, CheckLst,
  Buttons, PrgSetupUnit;

type
  TSetupPage = class(TPanel)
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
    FRecycleBin: TCheckListBox;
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
    FBundled: TCheckBox;
    FDosBoxEdit: TEdit;
    FCommandLineEdit: TEdit;
    FHideConsole: TCheckBox;
    FCenterWindow: TCheckBox;
    FDisableScreensaver: TCheckBox;
    FWaitOnError: TCheckBox;
    procedure BrowseClick(Sender: TObject);
    procedure BundledClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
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
    FButtons: TCheckListBox;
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
  DosBoxUnit, DialogIconsUnit;

{ TSetupPage }

constructor TSetupPage.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  BevelOuter := bvNone;
  Align := alClient;
  Visible := False;
  // FTitle/FDescription postavlja konkretna stranica prije inherited Create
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
  Result.Caption := 'Browse...';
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
  AddLabel('This settings page is not implemented yet.', 16, 90, 470, True, 30);
end;

{ TBasePage }

constructor TBasePage.Create(AOwner: TComponent);
begin
  FTitle := 'General';
  FDescription := 'Basic behaviour of the program window and startup.';
  inherited Create(AOwner);
  InitializePage;
end;

procedure TBasePage.BuildPage;
begin
  FMinimizeToTray := AddCheckBox('Minimize to tray area', 16, 84, 460);
  FStartWithWindows := AddCheckBox('Start with Windows', 16, 112, 460);
  FSingleInstance := AddCheckBox('Allow only one running instance', 16, 140, 460);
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
  FTitle := 'Directories';
  FDescription := 'Folders for games, captures, icons and temporary files.';
  inherited Create(AOwner);
  InitializePage;
end;

procedure TDirectoriesPage.BuildPage;
begin
  AddPathRow('Base folder (for relative paths):', 80, 0, FBaseDirEdit, @BrowseClick);
  AddPathRow('Game folder:', 130, 1, FGameDirEdit, @BrowseClick);
  AddPathRow('Additional data folder:', 180, 2, FDataDirEdit, @BrowseClick);
  AddPathRow('Default base folder for capture directories:', 230, 3, FCaptureDirEdit, @BrowseClick);
  AddLabel('If you use a subdirectory of the base folder as games folder, ' +
    'relative paths can be used and installer packages can be made from installed games.',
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
    Dlg.Title := 'Choose folder';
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
  FTitle := 'Security';
  FDescription := 'Deleting profiles and game files, and checksum verification.';
  inherited Create(AOwner);
  InitializePage;
end;

procedure TSecurityPage.BuildPage;
begin
  FAskBeforeDelete := AddCheckBox('Ask before deleting game records', 16, 78, 460);
  FDeleteOnlyInBaseDir := AddCheckBox('Never delete files outside the base folder when uninstalling games', 16, 102, 460);
  AddLabel('Prevents deleting files outside the base folder on uninstall.',
    32, 122, 450, True, 20);
  FUseChecksums := AddCheckBox('Monitor changes of the DOS program files by using checksums', 16, 148, 460);
  AddLabel('Detects imported profiles and changed program files.',
    32, 168, 450, True, 20);

  AddLabel('Move files to recycle bin when deleting:', 16, 198, 470);
  FRecycleBin := TCheckListBox.Create(Self);
  FRecycleBin.Parent := Self;
  FRecycleBin.Left := 32;
  FRecycleBin.Top := 216;
  FRecycleBin.Width := 450;
  FRecycleBin.Height := 120;
  FRecycleBin.Items.Add('Profiles and configuration files');
  FRecycleBin.Items.Add('Captured screenshots, sounds and videos');
  FRecycleBin.Items.Add('Files from game data folders');
  FRecycleBin.Items.Add('Game files when uninstalling games');
  FRecycleBin.Items.Add('Files deleted in quick starter');
  FRecycleBin.Items.Add('Temporary folders when using archive files as drives');
  FRecycleBin.Items.Add('Temporary files');

  FOfferRunAsAdmin := AddCheckBox('Offer to run DOSBox etc. as admin in profile editor', 16, 344, 460);
end;

procedure TSecurityPage.LoadSettings;
const
  { UI redoslijed -> bit pozicija u DeleteToRecycleBin stringu
    (oracle TDeleteFileType: QuickStart0 Temp1 Profile2 Uninstall3
     DataViewer4 MediaViewer5 ZipOperation6; UI lista je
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
    FRecycleBin.Checked[i] := S[UiToBit[i] + 1] = '1';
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
    if FRecycleBin.Checked[i] then S[UiToBit[i] + 1] := '1'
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
  for i := 0 to 4 do FRecycleBin.Checked[i] := True;
  for i := 5 to 6 do FRecycleBin.Checked[i] := False;
  FOfferRunAsAdmin.Checked := False;
end;

{ TDOSBoxPage }

constructor TDOSBoxPage.Create(AOwner: TComponent);
begin
  FTitle := 'DOSBox';
  FDescription := 'DOSBox emulator used to run DOS games.';
  inherited Create(AOwner);
  InitializePage;
end;

procedure TDOSBoxPage.BuildPage;
var
  B: TBitBtn;
begin
  FBundled := AddCheckBox('Use bundled DOSBox Staging (DOSBoxStaging folder)', 16, 78, 460);
  FBundled.OnClick := @BundledClick;

  AddLabel('DOSBox executable or folder (blank = bundled):', 16, 106, 470);
  FDosBoxEdit := AddEdit(16, 124, 380);
  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 404;
  B.Top := 123;
  B.Width := 80;
  B.Height := 26;
  B.Caption := 'Browse...';
  SetBtnGlyph(B, 'folder_page.gif');
  B.OnClick := @BrowseClick;

  AddLabel('Additional command line parameters when calling DOSBox:', 16, 160, 470);
  FCommandLineEdit := AddEdit(16, 178, 468);

  FHideConsole := AddCheckBox('Hide DOSBox console', 16, 212, 460);
  FCenterWindow := AddCheckBox('Center DOSBox window', 16, 236, 460);
  FDisableScreensaver := AddCheckBox('Disable screensaver when DOSBox is running', 16, 260, 460);
  FWaitOnError := AddCheckBox('Wait before closing the console if DOSBox encounters an error', 16, 284, 460);

  AddLabel('Bundled DOSBox Staging ' + BundledDOSBoxVersion +
    ' is used when the path above is empty. It is looked up in the DOSBoxStaging folder next to the program.',
    16, 314, 470, True, 44);
end;

procedure TDOSBoxPage.BundledClick(Sender: TObject);
begin
  FDosBoxEdit.Enabled := not FBundled.Checked;
end;

procedure TDOSBoxPage.BrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(nil);
  try
    Dlg.Title := 'Choose DOSBox executable';
    Dlg.Filter := 'Executable files (*.exe)|*.exe|All files (*.*)|*.*';
    Dlg.FileName := FDosBoxEdit.Text;
    if Dlg.Execute then
      FDosBoxEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TDOSBoxPage.LoadSettings;
begin
  FBundled.Checked := PrgSetup.DOSBoxLocation = '';
  FDosBoxEdit.Text := PrgSetup.DOSBoxLocation;
  FDosBoxEdit.Enabled := not FBundled.Checked;
  FCommandLineEdit.Text := PrgSetup.DOSBoxCommandLineParameters;
  FHideConsole.Checked := PrgSetup.HideDOSBoxConsole;
  FCenterWindow.Checked := PrgSetup.CenterDOSBoxWindow;
  FDisableScreensaver.Checked := PrgSetup.DisableScreensaver;
  FWaitOnError.Checked := PrgSetup.WaitOnError;
end;

procedure TDOSBoxPage.SaveSettings;
begin
  if FBundled.Checked then
    PrgSetup.DOSBoxLocation := ''
  else
    PrgSetup.DOSBoxLocation := Trim(FDosBoxEdit.Text);
  PrgSetup.DOSBoxCommandLineParameters := Trim(FCommandLineEdit.Text);
  PrgSetup.HideDOSBoxConsole := FHideConsole.Checked;
  PrgSetup.CenterDOSBoxWindow := FCenterWindow.Checked;
  PrgSetup.DisableScreensaver := FDisableScreensaver.Checked;
  PrgSetup.WaitOnError := FWaitOnError.Checked;
end;

procedure TDOSBoxPage.RestoreDefaults;
begin
  FBundled.Checked := True;
  FDosBoxEdit.Text := '';
  FDosBoxEdit.Enabled := False;
  FCommandLineEdit.Text := '';
  FHideConsole.Checked := True;
  FCenterWindow.Checked := False;
  FDisableScreensaver.Checked := False;
  FWaitOnError.Checked := True;
end;

{ TMenuBarPage }

constructor TMenuBarPage.Create(AOwner: TComponent);
begin
  FTitle := 'Menu bar';
  FDescription := 'Visible entries in the main menu bar.';
  inherited Create(AOwner);
  InitializePage;
end;

procedure TMenuBarPage.BuildPage;
begin
  FShowMainMenu := AddCheckBox('Show menubar', 16, 78, 460);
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
  FTitle := 'Toolbar';
  FDescription := 'Toolbar visibility and visible buttons.';
  inherited Create(AOwner);
  InitializePage;
end;

procedure TSetupToolbarPage.BuildPage;
begin
  FShowToolbar := AddCheckBox('Show toolbar', 16, 78, 460);
  AddLabel('Visible buttons:', 16, 108, 470);
  FButtons := TCheckListBox.Create(Self);
  FButtons.Parent := Self;
  FButtons.Left := 32;
  FButtons.Top := 126;
  FButtons.Width := 440;
  FButtons.Height := 176;
  FButtons.Items.Add('Run');
  FButtons.Items.Add('Run setup');
  FButtons.Items.Add('Add');
  FButtons.Items.Add('Edit');
  FButtons.Items.Add('Delete');
  FButtons.Items.Add('Setup');
  FButtons.Items.Add('Help');
  FButtons.Items.Add('Search box');
end;

procedure TSetupToolbarPage.LoadSettings;
begin
  FShowToolbar.Checked := PrgSetup.ShowToolbar;
  FButtons.Checked[0] := PrgSetup.ShowToolbarButtonRun;
  FButtons.Checked[1] := PrgSetup.ShowToolbarButtonRunSetup;
  FButtons.Checked[2] := PrgSetup.ShowToolbarButtonAdd;
  FButtons.Checked[3] := PrgSetup.ShowToolbarButtonEdit;
  FButtons.Checked[4] := PrgSetup.ShowToolbarButtonDelete;
  FButtons.Checked[5] := PrgSetup.ShowToolbarButtonSetup;
  FButtons.Checked[6] := PrgSetup.ShowToolbarButtonHelp;
  FButtons.Checked[7] := PrgSetup.ShowSearchBox;
end;

procedure TSetupToolbarPage.SaveSettings;
begin
  PrgSetup.ShowToolbar := FShowToolbar.Checked;
  PrgSetup.ShowToolbarButtonRun := FButtons.Checked[0];
  PrgSetup.ShowToolbarButtonRunSetup := FButtons.Checked[1];
  PrgSetup.ShowToolbarButtonAdd := FButtons.Checked[2];
  PrgSetup.ShowToolbarButtonEdit := FButtons.Checked[3];
  PrgSetup.ShowToolbarButtonDelete := FButtons.Checked[4];
  PrgSetup.ShowToolbarButtonSetup := FButtons.Checked[5];
  PrgSetup.ShowToolbarButtonHelp := FButtons.Checked[6];
  PrgSetup.ShowSearchBox := FButtons.Checked[7];
end;

procedure TSetupToolbarPage.RestoreDefaults;
begin
  FShowToolbar.Checked := True;
  FButtons.Checked[0] := True;
  FButtons.Checked[1] := False;
  FButtons.Checked[2] := True;
  FButtons.Checked[3] := True;
  FButtons.Checked[4] := True;
  FButtons.Checked[5] := True;
  FButtons.Checked[6] := True;
  FButtons.Checked[7] := True;
end;

{ TSetupGamesListPage }

constructor TSetupGamesListPage.Create(AOwner: TComponent);
begin
  FTitle := 'Games list';
  FDescription := 'Appearance of the games list.';
  inherited Create(AOwner);
  InitializePage;
end;

procedure TSetupGamesListPage.BuildPage;
begin
  AddLabel('Favorites:', 16, 80, 470);
  FFavBold := AddCheckBox('Bold', 32, 100, 120);
  FFavItalic := AddCheckBox('Italic', 160, 100, 120);
  FFavUnderline := AddCheckBox('Underline', 288, 100, 120);

  AddLabel('Other games:', 16, 136, 470);
  FNormBold := AddCheckBox('Bold', 32, 156, 120);
  FNormItalic := AddCheckBox('Italic', 160, 156, 120);
  FNormUnderline := AddCheckBox('Underline', 288, 156, 120);

  FRestoreSelected := AddCheckBox('Restore last selected profile on restart', 16, 198, 460);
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

{ TViewerPage }

constructor TViewerPage.Create(AOwner: TComponent);
begin
  FTitle := 'Viewer programs';
  FDescription := 'External programs for images, sounds and videos.';
  inherited Create(AOwner);
  InitializePage;
end;

function AddViewerRadio(AParent: TPanel; const ACaption: string;
  ALeft, ATop, ATag: Integer; AHandler: TNotifyEvent): TRadioButton;
begin
  Result := TRadioButton.Create(AParent);
  Result.Parent := AParent;
  Result.Left := ALeft;
  Result.Top := ATop;
  Result.Width := 150;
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
    D.Filter := 'Program files|*.*';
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
    B.Caption := 'Browse...';
    B.Tag := ATag;
    B.OnClick := @BrowseClick;
    SetBtnGlyph(B, 'folder_page.gif');
  end;

begin
  AddLabel('Images:', 16, 78, 470);
  FImgInternal := AddViewerRadio(Self, 'Internal', 32, 98, 0, @ModeClick);
  FImgDefault := AddViewerRadio(Self, 'Default program', 32, 120, 0, @ModeClick);
  FImgCustom := AddViewerRadio(Self, 'Custom program:', 32, 142, 0, @ModeClick);
  FImgEdit := AddEdit(190, 140, 206);
  BrowseBtn(139, 0);

  AddLabel('Sounds:', 16, 176, 470);
  FSndInternal := AddViewerRadio(Self, 'Internal', 32, 196, 1, @ModeClick);
  FSndDefault := AddViewerRadio(Self, 'Default program', 32, 218, 1, @ModeClick);
  FSndCustom := AddViewerRadio(Self, 'Custom program:', 32, 240, 1, @ModeClick);
  FSndEdit := AddEdit(190, 238, 206);
  BrowseBtn(237, 1);

  AddLabel('Videos:', 16, 274, 470);
  FVidInternal := AddViewerRadio(Self, 'Internal', 32, 294, 2, @ModeClick);
  FVidDefault := AddViewerRadio(Self, 'Default program', 32, 316, 2, @ModeClick);
  FVidCustom := AddViewerRadio(Self, 'Custom program:', 32, 338, 2, @ModeClick);
  FVidEdit := AddEdit(190, 336, 206);
  BrowseBtn(335, 2);

  FModalViewer := AddCheckBox('Modal image viewer', 16, 378, 460);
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
  FTitle := 'ScummVM';
  FDescription := 'ScummVM path and global ScummVM options.';
  inherited Create(AOwner);
  InitializePage;
end;

procedure TScummVMPage.BuildPage;
var
  B: TBitBtn;
begin
  AddLabel('ScummVM folder:', 16, 78, 470);
  FPathEdit := AddEdit(16, 96, 380);
  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 404;
  B.Top := 95;
  B.Width := 80;
  B.Height := 26;
  B.Caption := 'Browse...';
  SetBtnGlyph(B, 'folder_page.gif');
  B.OnClick := @BrowseClick;

  FMinimizeOnStart := AddCheckBox('Minimize program when ScummVM starts', 16, 134, 460);
  FRestoreWindow := AddCheckBox('Restore program window when ScummVM is closed', 16, 158, 460);
  FCenterWindow := AddCheckBox('Center ScummVM window', 16, 182, 460);
  FHideConsole := AddCheckBox('Hide ScummVM console', 16, 206, 460);

  AddLabel('Additional ScummVM command line parameters:', 16, 240, 470);
  FCommandLineEdit := AddEdit(16, 258, 468);
end;

procedure TScummVMPage.BrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(nil);
  try
    Dlg.Title := 'Choose ScummVM executable';
    Dlg.Filter := 'Executable files (*.exe)|*.exe|All files (*.*)|*.*';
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
