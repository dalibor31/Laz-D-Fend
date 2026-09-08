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
    FKeyboardCombo: TComboBox;
    FCodepageCombo: TComboBox;
    FMapperEdit: TEdit;
    FLangCombo: TComboBox;
    FLangFiles: TStringList; // paralelno sa FLangCombo.Items: pune putanje ('' = slobodan tekst)
    FSDLCombo: TComboBox;
    FCustomMemo: TMemo;
    procedure BrowseClick(Sender: TObject);
    procedure MapperBrowseClick(Sender: TObject);
    procedure BundledClick(Sender: TObject);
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
  DosBoxUnit, DialogIconsUnit, GameProfileUnit;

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

{ Liste iz oracle GameDBUnit (DefaultValuesKeyboardLayout/Codepage),
  punjene u combo boxove kao u oracle SetupFrameDOSBoxFormUnit. }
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

{ Oracle FormShow selekcija: layout - tacno poklapanje ili poklapanje sa
  kodom u zagradama ('US' -> 'US (US)'); codepage - tacno ili prefiks
  prije zgrade ('852' -> '852 (Latin-2 ...)'). Mode 0=layout, 1=codepage. }
procedure SelectComboValue(Combo: TComboBox; const Value: string; AMode: Integer);
var
  i, P: Integer;
  T, V: string;
begin
  if Combo = nil then Exit;
  V := Trim(Value);
  Combo.ItemIndex := -1;
  for i := 0 to Combo.Items.Count - 1 do
  begin
    T := Combo.Items[i];
    if SameText(Trim(T), V) then
    begin
      Combo.ItemIndex := i;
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
          Combo.ItemIndex := i;
          Exit;
        end;
      end
      else if SameText(Trim(Copy(T, 1, P - 1)), V) then
      begin
        Combo.ItemIndex := i;
        Exit;
      end;
    end;
  end;
  Combo.Text := V;
end;

constructor TDOSBoxPage.Create(AOwner: TComponent);
begin
  FTitle := 'DOSBox';
  FDescription := 'DOSBox emulator used to run DOS games.';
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
    Result.Caption := 'Browse...';
    SetBtnGlyph(Result, 'folder_page.gif');
    Result.OnClick := AHandler;
  end;

begin
  FBundled := AddCheckBox('Use bundled DOSBox Staging (DOSBoxStaging folder)', 16, 76, 460);
  FBundled.OnClick := @BundledClick;

  AddLabel('DOSBox executable or folder (blank = bundled):', 16, 100, 470);
  FDosBoxEdit := AddEdit(16, 118, 380);
  AddBrowseBtn(117, @BrowseClick);

  AddLabel('Additional command line parameters when calling DOSBox:', 16, 146, 470);
  FCommandLineEdit := AddEdit(16, 164, 468);

  FHideConsole := AddCheckBox('Hide DOSBox console', 16, 194, 235);
  FCenterWindow := AddCheckBox('Center DOSBox window', 252, 194, 235);
  FDisableScreensaver := AddCheckBox('Disable screensaver', 16, 218, 235);
  FDisableScreensaver.Hint := 'Disable screensaver when DOSBox is running';
  FDisableScreensaver.ShowHint := True;
  FWaitOnError := AddCheckBox('Wait before closing on error', 252, 218, 235);
  FWaitOnError.Hint := 'Wait before closing the console if DOSBox encounters an error';
  FWaitOnError.ShowHint := True;

  AddLabel('Keyboard layout:', 16, 244, 228);
  FKeyboardCombo := AddCombo(16, 262, 228);
  SplitCommaList(DefaultValuesKeyboardLayout, FKeyboardCombo.Items);
  AddLabel('Codepage:', 256, 244, 228);
  FCodepageCombo := AddCombo(256, 262, 228);
  SplitCommaList(DefaultValuesCodepage, FCodepageCombo.Items);

  AddLabel('Keymapper config file:', 16, 292, 470);
  FMapperEdit := AddEdit(16, 310, 380);
  AddBrowseBtn(309, @MapperBrowseClick);

  AddLabel('DOSBox language file:', 16, 338, 228);
  FLangCombo := AddCombo(16, 356, 228);
  AddLabel('SDL videodriver:', 256, 338, 228);
  FSDLCombo := AddCombo(256, 356, 228);
  FSDLCombo.Items.Add('DirectX');
  FSDLCombo.Items.Add('WinDIB');
  FSDLCombo.Items.Add('x11');
  FSDLCombo.Items.Add('wayland');
  FSDLCombo.Items.Add('offscreen');
  FSDLCombo.Hint := 'Setting the SDL videodriver to "WinDIB" may solve keyboard problems. On Linux, DirectX/WinDIB are ignored; use e.g. x11 or wayland.';
  FSDLCombo.ShowHint := True;

  AddLabel('Custom settings (appended to the generated DOSBox conf):', 16, 388, 470);
  FCustomMemo := TMemo.Create(Self);
  FCustomMemo.Parent := Self;
  FCustomMemo.Left := 16;
  FCustomMemo.Top := 406;
  FCustomMemo.Width := 468;
  FCustomMemo.Height := 66;
  FCustomMemo.Font.Name := 'Courier New';
  FCustomMemo.ScrollBars := ssVertical;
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

procedure TDOSBoxPage.MapperBrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  Dlg := TOpenDialog.Create(nil);
  try
    Dlg.Title := 'Choose keymapper config file';
    Dlg.Filter := 'Mapper files (*.map)|*.map|Text files (*.txt)|*.txt|All files (*.*)|*.*';
    Dlg.FileName := FMapperEdit.Text;
    if Dlg.Execute then
      FMapperEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

{ Lista *.lng fajlova iz foldera emulatora i DOSBoxLang podfoldera
  programa (pandanski oracle GetDOSBoxLangNamesAndFiles). }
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
    Loc := Trim(PrgSetup.DOSBoxLocation);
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
var
  Stored, Base: string;
  i: Integer;
begin
  FBundled.Checked := PrgSetup.DOSBoxLocation = '';
  FDosBoxEdit.Text := PrgSetup.DOSBoxLocation;
  FDosBoxEdit.Enabled := not FBundled.Checked;
  FCommandLineEdit.Text := PrgSetup.DOSBoxCommandLineParameters;
  FHideConsole.Checked := PrgSetup.HideDOSBoxConsole;
  FCenterWindow.Checked := PrgSetup.CenterDOSBoxWindow;
  FDisableScreensaver.Checked := PrgSetup.DisableScreensaver;
  FWaitOnError.Checked := PrgSetup.WaitOnError;

  SelectComboValue(FKeyboardCombo, PrgSetup.KeyboardLayout, 0);
  SelectComboValue(FCodepageCombo, PrgSetup.Codepage, 1);
  FMapperEdit.Text := PrgSetup.DOSBoxMapperFile;

  FillLanguageList;
  Stored := Trim(PrgSetup.DOSBoxLanguageFile);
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
    // sacuvana vrijednost nije u listi: zadrzi je kao slobodan tekst
    FLangCombo.Items.Add(ChangeFileExt(ExtractFileName(
      StringReplace(Stored, '\', '/', [rfReplaceAll])), ''));
    FLangFiles.Add(Stored);
    FLangCombo.ItemIndex := FLangCombo.Items.Count - 1;
  end;
  if FLangCombo.ItemIndex < 0 then
    FLangCombo.Text := Stored;

  SelectComboValue(FSDLCombo, PrgSetup.SDLVideodriver, 0);
  if Trim(FSDLCombo.Text) = '' then
    FSDLCombo.Text := 'DirectX';

  FCustomMemo.Text := DecodeMultiline(PrgSetup.DOSBoxCustomSettings);
end;

procedure TDOSBoxPage.SaveSettings;
var
  LangValue: string;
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

  PrgSetup.KeyboardLayout := Trim(FKeyboardCombo.Text);
  PrgSetup.Codepage := Trim(FCodepageCombo.Text);
  PrgSetup.DOSBoxMapperFile := Trim(FMapperEdit.Text);
  if (FLangCombo.ItemIndex >= 0) and (FLangCombo.ItemIndex < FLangFiles.Count) and
     (FLangFiles[FLangCombo.ItemIndex] <> '') then
    LangValue := FLangFiles[FLangCombo.ItemIndex]
  else
    LangValue := Trim(FLangCombo.Text);
  PrgSetup.DOSBoxLanguageFile := LangValue;
  PrgSetup.SDLVideodriver := Trim(FSDLCombo.Text);
  PrgSetup.DOSBoxCustomSettings := EncodeMultiline(FCustomMemo.Text);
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
