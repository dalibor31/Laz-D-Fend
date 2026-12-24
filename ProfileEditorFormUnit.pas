unit ProfileEditorFormUnit;

{ Profile editor - modeled after the original ModernProfileEditorForm
  (778x574, tabs: GameInfo / Directory / DOSBox / Hardware...).
  UI phase: tabs and fields per the original; Load/Save maps to TGameProfile. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, Buttons, Spin, GameProfileUnit;

type
  TProfileEditorForm = class(TForm)
    PageControl1: TPageControl;
    TabGameInfo: TTabSheet;
    TabProgram: TTabSheet;
    TabDOSBox: TTabSheet;
    TabSound: TTabSheet;
    TabScummVM: TTabSheet;
    TabDOSBoxExt: TTabSheet;
    TabAutoexec: TTabSheet;
    lblName: TLabel;
    lblGenre: TLabel;
    lblDeveloper: TLabel;
    lblPublisher: TLabel;
    lblYear: TLabel;
    lblIcon: TLabel;
    edtIcon: TEdit;
    btnBrowseIcon: TBitBtn;
    edtName: TEdit;
    cbGenre: TComboBox;
    edtDeveloper: TEdit;
    edtPublisher: TEdit;
    edtYear: TEdit;
    chkFavorite: TCheckBox;
    lblNotes: TLabel;
    memoNotes: TMemo;
    lblGameExe: TLabel;
    edtGameExe: TEdit;
    btnBrowseGameExe: TBitBtn;
    lblGameParams: TLabel;
    edtGameParams: TEdit;
    lblSetupExe: TLabel;
    edtSetupExe: TEdit;
    btnBrowseSetupExe: TBitBtn;
    lblSetupParams: TLabel;
    edtSetupParams: TEdit;
    lblDataDir: TLabel;
    edtDataDir: TEdit;
    btnBrowseDataDir: TBitBtn;
    lblCaptureDir: TLabel;
    edtCaptureDir: TEdit;
    btnExtraExeFiles: TBitBtn;
    chkFullscreen: TCheckBox;
    lblWindowRes: TLabel;
    cbWindowRes: TComboBox;
    lblFullscreenRes: TLabel;
    cbFullscreenRes: TComboBox;
    lblOutput: TLabel;
    cbOutput: TComboBox;
    lblCore: TLabel;
    cbCore: TComboBox;
    lblCycles: TLabel;
    edtCycles: TEdit;
    lblMemory: TLabel;
    edtMemory: TEdit;
    lblSBType: TLabel;
    cbSBType: TComboBox;
    lblOPLMode: TLabel;
    cbOPLMode: TComboBox;
    lblMIDIDevice: TLabel;
    cbMIDIDevice: TComboBox;
    lblAutoexec: TLabel;
    memoAutoexec: TMemo;
    lblMounts: TLabel;
    lbMounts: TListBox;
    btnMountAdd: TBitBtn;
    btnMountEdit: TBitBtn;
    btnMountDelete: TBitBtn;
    btnMountDeleteAll: TBitBtn;
    PanelButtons: TPanel;
    btnOk: TBitBtn;
    btnCancel: TBitBtn;
    edtSvmGameName: TEdit;
    edtSvmGamePath: TEdit;
    btnSvmGamePath: TBitBtn;
    edtSvmGameZip: TEdit;
    btnSvmGameZip: TBitBtn;
    cbSvmPlatform: TComboBox;
    cbSvmLanguage: TComboBox;
    edtSvmSavePath: TEdit;
    btnSvmSavePath: TBitBtn;
    edtSvmExtraPath: TEdit;
    btnSvmExtraPath: TBitBtn;
    spinSvmAutosave: TSpinEdit;
    spinSvmTalkSpeed: TSpinEdit;
    edtSvmParams: TEdit;
    chkSvmSubtitles: TCheckBox;
    chkSvmConfirmExit: TCheckBox;
    chkSvmAltIntro: TCheckBox;
    chkSvmObjectLabels: TCheckBox;
    chkSvmReverseStereo: TCheckBox;
    chkSvmMusicMute: TCheckBox;
    chkSvmSFXMute: TCheckBox;
    cbSvmFilter: TComboBox;
    cbSvmRenderMode: TComboBox;
    spinSvmMusicVol: TSpinEdit;
    spinSvmSpeechVol: TSpinEdit;
    spinSvmSFXVol: TSpinEdit;
    spinSvmMIDIGain: TSpinEdit;
    cbSvmSampleRate: TComboBox;
    cbSvmMusicDriver: TComboBox;
    spinSvmWalkspeed: TSpinEdit;
    spinSvmGFXDetails: TSpinEdit;
    spinSvmCDROM: TSpinEdit;
    spinSvmJoystick: TSpinEdit;
    chkSvmNativeMT32: TCheckBox;
    chkSvmEnableGS: TCheckBox;
    chkSvmMultiMIDI: TCheckBox;
    chkSvmSpeechMute: TCheckBox;
    cbExtChipset: TComboBox;
    cbExtVideoRam: TComboBox;
    edtExtPixelShader: TEdit;
    cbExtTextMode: TComboBox;
    chkExtInnova: TCheckBox;
    spinExtInnovaRate: TSpinEdit;
    edtExtInnovaBase: TEdit;
    spinExtInnovaQuality: TSpinEdit;
    chkExtPrinter: TCheckBox;
    spinExtPrinterDPI: TSpinEdit;
    spinExtPrinterW: TSpinEdit;
    spinExtPrinterH: TSpinEdit;
    cbExtPrinterOut: TComboBox;
    chkExtPrinterMulti: TCheckBox;
    chkExtNE2000: TCheckBox;
    edtExtNE2000Base: TEdit;
    spinExtNE2000IRQ: TSpinEdit;
    edtExtNE2000MAC: TEdit;
    edtExtNE2000Real: TEdit;
    OpenDialogExe: TOpenDialog;
    OpenDialogIcon: TOpenDialog;
    SelectDirectoryDialog1: TSelectDirectoryDialog;
    procedure WrapTabInScrollBox(ATab: TTabSheet; const AName: string);
    procedure SetCaptionByName(const AName, AText: string);
    procedure FormShow(Sender: TObject);
    procedure btnOkClick(Sender: TObject);
    procedure BrowseIconClick(Sender: TObject);
    procedure BrowseGameExeClick(Sender: TObject);
    procedure BrowseSetupExeClick(Sender: TObject);
    procedure BrowseDataDirClick(Sender: TObject);
    procedure ExtraExeFilesClick(Sender: TObject);
    procedure SvmDirBrowseClick(Sender: TObject);
    procedure SvmFileBrowseClick(Sender: TObject);
    procedure MountAddClick(Sender: TObject);
    procedure MountEditClick(Sender: TObject);
    procedure MountDeleteClick(Sender: TObject);
    procedure MountDeleteAllClick(Sender: TObject);
  private
    FProfile: TGameProfile;
    FPresetScummVM: Boolean;
    FPresetWindows: Boolean;
    FNewProfileName: string;
    FNewExeFile: string;
    FDataDirAtLoad: string;
    FPendingGameMD5: string;
    FPendingSetupMD5: string;
    FMachineCombo: TComboBox;
    FVoodooCheck: TCheckBox;
    FKeyboardCombo: TComboBox;
    FCodepageCombo: TComboBox;
    FMapperEdit: TEdit;
    FLangCombo: TComboBox;
    FLangFiles: TStringList; // parallel to FLangCombo.Items: full paths ('' = free text)
    FCustomMemo: TMemo;
    procedure InternetClick(Sender: TObject);
    procedure MapperBrowseClick(Sender: TObject);
    procedure CustomClearClick(Sender: TObject);
    procedure CustomLoadClick(Sender: TObject);
    procedure CustomSaveClick(Sender: TObject);
    procedure EditorDestroy(Sender: TObject);
    procedure FillLanguageList;
    procedure SelectStoredLanguage(const Stored: string);
    function UsedLettersExcept(AExceptIndex: Integer): string;
    procedure LoadFromProfile;
    procedure SaveToProfile;
  public
    property Profile: TGameProfile read FProfile write FProfile;
    property PresetScummVM: Boolean read FPresetScummVM write FPresetScummVM;
    property PresetWindows: Boolean read FPresetWindows write FPresetWindows;
    property NewProfileName: string read FNewProfileName write FNewProfileName;
    property NewExeFile: string read FNewExeFile write FNewExeFile;
  end;

var
  ProfileEditorForm: TProfileEditorForm;

implementation

uses
  DialogIconsUnit, DosBoxUnit,
  PrgSetupUnit, DataReaderFormUnit,
  ProfileMountEditorFormUnit, ConfOptUnit, IconManagerFormUnit,
  LanguageSetupUnit, ExtraExeEditFormUnit;

{$R *.lfm}

procedure TProfileEditorForm.InternetClick(Sender: TObject);
var
  NM, GN, DV, PB, YR, NT, CaptureDir, AbsBase, StoredCapture: string;
  NC: Integer;
begin
  CaptureDir := '';
  StoredCapture := '';
  if (FProfile <> nil) and (Trim(FProfile.CaptureDir) <> '') then
    CaptureDir := FProfile.ResolvePath(FProfile.CaptureDir);
  if CaptureDir = '' then
  begin
    { new profile / empty captures: download to Capture\<Name>\ under the
      profile's BaseDir (like oracle profiles) and write that relative path
      into edtCaptureDir, so images later show up in the Screenshots tab }
    AbsBase := '';
    if FProfile <> nil then AbsBase := FProfile.BaseDir;
    if AbsBase = '' then AbsBase := FindProgramDir;
    StoredCapture := '.\Capture\' + Trim(edtName.Text) + '\';
    { IgnoreDirectoryCollisions (oracle GenerateScreenshotFolderName):
      while the folder exists, append a number to the end of the name }
    if PrgSetup <> nil then
    begin
      NC := 0;
      while (not PrgSetup.IgnoreDirectoryCollisions) and
            DirectoryExists(MakeAbsPath(StoredCapture, AbsBase)) do
      begin
        Inc(NC);
        StoredCapture := '.\Capture\' + Trim(edtName.Text) +
          IntToStr(NC) + '\';
      end;
    end;
    CaptureDir := MakeAbsPath(StoredCapture, AbsBase);
  end;
  if ShowTGDBDataReader(Self, Trim(edtName.Text), CaptureDir,
      NM, GN, DV, PB, YR, NT) then
  begin
    if NM <> '' then edtName.Text := NM;
    if GN <> '' then cbGenre.Text := GN;
    if DV <> '' then edtDeveloper.Text := DV;
    if PB <> '' then edtPublisher.Text := PB;
    if YR <> '' then edtYear.Text := YR;
    if NT <> '' then memoNotes.Text := NT;
    if (StoredCapture <> '') and (Trim(edtCaptureDir.Text) = '') then
      if NM = '' then
        edtCaptureDir.Text := StoredCapture
      else
        edtCaptureDir.Text := '.\Capture\' + Trim(edtName.Text) + '\';
  end;
end;

{ Oracle FormShow selection (logic in GameProfileUnit.ComboIndexForValue) }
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

{ Tall tabs (DOSBox, ScummVM) get a vertical scrollbox
  instead of being clipped to the tab height; called once at the end of
  FormShow (after all controls are created), guard by name }
procedure TProfileEditorForm.WrapTabInScrollBox(ATab: TTabSheet;
  const AName: string);
var
  SB: TScrollBox;
  i: Integer;
begin
  if (ATab = nil) or (FindComponent(AName) <> nil) then Exit;
  SB := TScrollBox.Create(Self);
  SB.Name := AName;
  SB.Parent := ATab;
  SB.Align := alClient;
  SB.BorderStyle := bsNone;
  SB.AutoScroll := True;
  for i := ATab.ControlCount - 1 downto 0 do
    if ATab.Controls[i] <> SB then
      ATab.Controls[i].Parent := SB;
end;

procedure TProfileEditorForm.SetCaptionByName(const AName, AText: string);
var
  C: TComponent;
begin
  C := FindComponent(AName);
  if C is TLabel then TLabel(C).Caption := AText
  else if C is TCheckBox then TCheckBox(C).Caption := AText;
end;

procedure TProfileEditorForm.FormShow(Sender: TObject);
var
  B: TBitBtn;
  Lbl: TLabel;
  StoredTmp, ActualTmp: string;

  procedure AddExtLabel(const AName, ACaption: string; AX, AY: Integer);
  var
    L: TLabel;
  begin
    L := TLabel.Create(Self);
    L.Name := AName;
    L.Parent := TabDOSBoxExt;
    L.Left := AX;
    L.Top := AY;
    L.Caption := ACaption;
  end;

  function AddExtEdit(const AName: string; AX, AY, AW: Integer): TEdit;
  begin
    Result := TEdit.Create(Self);
    Result.Name := AName;
    Result.Parent := TabDOSBoxExt;
    Result.Left := AX;
    Result.Top := AY;
    Result.Width := AW;
    Result.Height := 24;
  end;

  function AddExtSpin(const AName: string; AX, AY, AMin, AMax: Integer): TSpinEdit;
  begin
    Result := TSpinEdit.Create(Self);
    Result.Name := AName;
    Result.Parent := TabDOSBoxExt;
    Result.Left := AX;
    Result.Top := AY;
    Result.Width := 90;
    Result.Height := 24;
    Result.MinValue := AMin;
    Result.MaxValue := AMax;
  end;

  function AddExtCombo(const AName: string; AX, AY, AW: Integer): TComboBox;
  begin
    Result := TComboBox.Create(Self);
    Result.Name := AName;
    Result.Parent := TabDOSBoxExt;
    Result.Left := AX;
    Result.Top := AY;
    Result.Width := AW;
    Result.Height := 24;
    Result.Style := csDropDown;
  end;

  function AddExtCheck(const AName, ACaption: string;
    AX, AY: Integer): TCheckBox;
  begin
    Result := TCheckBox.Create(Self);
    Result.Name := AName;
    Result.Parent := TabDOSBoxExt;
    Result.Left := AX;
    Result.Top := AY;
    Result.Caption := ACaption;
  end;

begin
  if FindComponent('btnInternet') = nil then
  begin
    B := TBitBtn.Create(Self);
    B.Name := 'btnInternet';
    B.Parent := PanelButtons;
    B.Left := 8;
    B.Top := btnOk.Top;
    B.Width := 120;
    B.Height := btnOk.Height;
    B.Caption := LangStr('LazDFend', 'Internet', 'Internet...');
    B.OnClick := @InternetClick;
  end
  else
    B := TBitBtn(FindComponent('btnInternet'));
  SetBtnGlyph(B, 'page_world.gif');
  SetBtnGlyph(btnOk, 'accept.gif');
  SetBtnGlyph(btnCancel, 'door_in.gif');
  SetBtnGlyph(btnBrowseGameExe, 'folder_page.gif');
  SetBtnGlyph(btnBrowseSetupExe, 'folder_page.gif');
  SetBtnGlyph(btnBrowseDataDir, 'folder_go.gif');
  SetBtnGlyph(btnBrowseIcon, 'picture.gif');
  SetBtnGlyph(btnSvmGamePath, 'folder_go.gif');
  SetBtnGlyph(btnSvmSavePath, 'folder_go.gif');
  SetBtnGlyph(btnSvmExtraPath, 'folder_go.gif');
  SetBtnGlyph(btnSvmGameZip, 'folder_page.gif');
  SetBtnGlyph(btnMountAdd, 'add.gif');
  SetBtnGlyph(btnMountEdit, 'pencil.gif');
  SetBtnGlyph(btnMountDelete, 'delete.gif');
  SetBtnGlyph(btnMountDeleteAll, 'delete.gif');
  if FindComponent('cbMachineEdit') = nil then
  begin
    Lbl := TLabel.Create(Self);
    Lbl.Name := 'lblMachineEdit';
    Lbl.Parent := TabDOSBox;
    Lbl.Left := 16;
    Lbl.Top := 278;
    Lbl.Caption := LangStr('GameSetup', 'Video', 'Machine:');
    FMachineCombo := TComboBox.Create(Self);
    FMachineCombo.Name := 'cbMachineEdit';
    FMachineCombo.Parent := TabDOSBox;
    FMachineCombo.Left := 205;
    FMachineCombo.Top := 274;
    FMachineCombo.Width := 200;
    FMachineCombo.Items.Add('svga_s3');
    FMachineCombo.Items.Add('svga_paradise');
    FMachineCombo.Items.Add('svga_et3000');
    FMachineCombo.Items.Add('svga_et4000');
    FMachineCombo.Items.Add('vesa_oldvbe');
    FMachineCombo.Items.Add('vesa_nolfb');
    FMachineCombo.Items.Add('ega');
    FMachineCombo.Items.Add('tandy');
    FMachineCombo.Items.Add('pcjr');
    FMachineCombo.Items.Add('cga');
    FMachineCombo.Items.Add('cga_mono');
    FVoodooCheck := TCheckBox.Create(Self);
    FVoodooCheck.Name := 'chkVoodooEdit';
    FVoodooCheck.Parent := TabDOSBox;
    FVoodooCheck.Left := 16;
    FVoodooCheck.Top := 306;
    FVoodooCheck.Width := 360;
    FVoodooCheck.Caption := LangStr('LazDFend', 'Enable3dfxVoodooGLQuakeMiniGLGames', 'Enable 3dfx Voodoo (GLQuake/MiniGL games)');
    Lbl := TLabel.Create(Self);
    Lbl.Name := 'lblKeyboardEdit';
    Lbl.Parent := TabDOSBox;
    Lbl.Left := 16;
    Lbl.Top := 336;
    Lbl.Caption := LangStr('LazDFend', 'KeyboardLayout', 'Keyboard layout:');
    FKeyboardCombo := TComboBox.Create(Self);
    FKeyboardCombo.Name := 'cbKeyboardEdit';
    FKeyboardCombo.Parent := TabDOSBox;
    FKeyboardCombo.Left := 205;
    FKeyboardCombo.Top := 332;
    FKeyboardCombo.Width := 300;
    FKeyboardCombo.Style := csDropDown;
    EnsureConfOpt;
    SplitCommaList(ConfOpt.GetList('keyboardlayout'), FKeyboardCombo.Items);
    Lbl := TLabel.Create(Self);
    Lbl.Name := 'lblCodepageEdit';
    Lbl.Parent := TabDOSBox;
    Lbl.Left := 16;
    Lbl.Top := 368;
    Lbl.Caption := LangStr('LazDFend', 'Codepage', 'Codepage:');
    FCodepageCombo := TComboBox.Create(Self);
    FCodepageCombo.Name := 'cbCodepageEdit';
    FCodepageCombo.Parent := TabDOSBox;
    FCodepageCombo.Left := 205;
    FCodepageCombo.Top := 364;
    FCodepageCombo.Width := 300;
    FCodepageCombo.Style := csDropDown;
    SplitCommaList(ConfOpt.GetList('codepage'), FCodepageCombo.Items);
    Lbl := TLabel.Create(Self);
    Lbl.Name := 'lblMapperEdit';
    Lbl.Parent := TabDOSBox;
    Lbl.Left := 16;
    Lbl.Top := 400;
    Lbl.Caption := LangStr('SetupForm', 'DOSBoxKeymapper', 'Keymapper config file:');
    FMapperEdit := TEdit.Create(Self);
    FMapperEdit.Name := 'edtMapperEdit';
    FMapperEdit.Parent := TabDOSBox;
    FMapperEdit.Left := 205;
    FMapperEdit.Top := 396;
    FMapperEdit.Width := 380;
    FMapperEdit.Height := 24;
    B := TBitBtn.Create(Self);
    B.Name := 'btnMapperBrowse';
    B.Parent := TabDOSBox;
    B.Left := 593;
    B.Top := 395;
    B.Width := 80;
    B.Height := 26;
    B.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
    B.OnClick := @MapperBrowseClick;
    Lbl := TLabel.Create(Self);
    Lbl.Name := 'lblLangEdit';
    Lbl.Parent := TabDOSBox;
    Lbl.Left := 16;
    Lbl.Top := 432;
    Lbl.Caption := LangStr('SetupForm', 'DOSBoxLanguage', 'DOSBox language file:');
    FLangCombo := TComboBox.Create(Self);
    FLangCombo.Name := 'cbLangEdit';
    FLangCombo.Parent := TabDOSBox;
    FLangCombo.Left := 205;
    FLangCombo.Top := 428;
    FLangCombo.Width := 300;
    FLangCombo.Style := csDropDown;
    Lbl := TLabel.Create(Self);
    Lbl.Name := 'lblCustomEdit';
    Lbl.Parent := TabDOSBox;
    Lbl.Left := 16;
    Lbl.Top := 464;
    Lbl.Caption := LangStr('LazDFend', 'CustomSettingsAppendedToTheGeneratedConf', 'Custom settings (appended to the generated conf):');
    B := TBitBtn.Create(Self);
    B.Name := 'btnCustomClear';
    B.Parent := TabDOSBox;
    B.Left := 462;
    B.Top := 460;
    B.Width := 84;
    B.Height := 26;
    B.Caption := LangStr('Global', 'Delete', 'Delete');
    B.OnClick := @CustomClearClick;
    SetBtnGlyph(B, 'delete.gif');
    B := TBitBtn.Create(Self);
    B.Name := 'btnCustomLoad';
    B.Parent := TabDOSBox;
    B.Left := 550;
    B.Top := 460;
    B.Width := 84;
    B.Height := 26;
    B.Caption := LangStr('LazDFend', 'Load', 'Load');
    B.OnClick := @CustomLoadClick;
    SetBtnGlyph(B, 'folder_page.gif');
    B := TBitBtn.Create(Self);
    B.Name := 'btnCustomSave';
    B.Parent := TabDOSBox;
    B.Left := 638;
    B.Top := 460;
    B.Width := 84;
    B.Height := 26;
    B.Caption := LangStr('LazDFend', 'Save', 'Save');
    B.OnClick := @CustomSaveClick;
    SetBtnGlyph(B, 'page_save.gif');
    FCustomMemo := TMemo.Create(Self);
    FCustomMemo.Name := 'memoCustomEdit';
    FCustomMemo.Parent := TabDOSBox;
    FCustomMemo.Left := 16;
    FCustomMemo.Top := 488;
    FCustomMemo.Width := 700;
    FCustomMemo.Height := 64;
    FCustomMemo.Font.Name := 'Courier New';
    FCustomMemo.ScrollBars := ssVertical;
  end
  else
  begin
    FMachineCombo := TComboBox(FindComponent('cbMachineEdit'));
    FVoodooCheck := TCheckBox(FindComponent('chkVoodooEdit'));
    FKeyboardCombo := TComboBox(FindComponent('cbKeyboardEdit'));
    FCodepageCombo := TComboBox(FindComponent('cbCodepageEdit'));
    FMapperEdit := TEdit(FindComponent('edtMapperEdit'));
    FLangCombo := TComboBox(FindComponent('cbLangEdit'));
    FCustomMemo := TMemo(FindComponent('memoCustomEdit'));
  end;
  if FLangFiles = nil then
  begin
    FLangFiles := TStringList.Create;
    OnDestroy := @EditorDestroy;
  end;
  if FLangCombo <> nil then FillLanguageList;
  B := TBitBtn(FindComponent('btnMapperBrowse'));
  if B <> nil then SetBtnGlyph(B, 'folder_page.gif');
  if cbSvmFilter.Items.Count = 0 then
  begin
    EnsureConfOpt;
    SplitCommaList(ConfOpt.GetList('ScummVMFilter'), cbSvmFilter.Items);
    SplitCommaList(ConfOpt.GetList('ScummVMRenderMode'), cbSvmRenderMode.Items);
    SplitCommaList(ConfOpt.GetList('ScummVMMusicDriver'), cbSvmMusicDriver.Items);
    SplitCommaList(ConfOpt.GetList('ScummVMPlatform'), cbSvmPlatform.Items);
    SplitCommaList('en,de,fr,it,es,pt,ru,pl,nl,cz,hb,se,jp,zh,kr', cbSvmLanguage.Items);
  end;
  { DOSBox extended tab controls (D3c) }
  { Phase H: caption language (tabs and buttons; keys from oracle
    [ProfileEditorForm] section, defaults = current English) }
  TabGameInfo.Caption := LangStr('ProfileEditorForm', 'GameInfoSheet', 'Game info');
  TabProgram.Caption := LangStr('ProfileEditorForm', 'Game', 'Program');
  TabDOSBox.Caption := LangStr('ProfileEditorForm', 'GeneralSheet', 'DOSBox');
  TabScummVM.Caption := LangStr('ProfileEditorForm', 'ScummVMSheet', 'ScummVM');
  TabDOSBoxExt.Caption := LangStr('ProfileEditorForm', 'DOSBoxExtSheet', 'DOSBox extended');
  lblIcon.Caption := LangStr('LazDFend', 'ProfileEditorIconLabel', 'Icon:');
  btnBrowseIcon.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  btnBrowseGameExe.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  btnBrowseSetupExe.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  btnBrowseDataDir.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  TabAutoexec.Caption := LangStr('LazDFend', 'ProfileEditorMountingAutoexecSheet',
    'Mounting / Autoexec');
  btnOk.Caption := LangStr('Global', 'OK', 'OK');
  btnCancel.Caption := LangStr('Global', 'Cancel', 'Cancel');
  btnMountAdd.Caption := LangStr('ProfileEditorForm', 'Mounting.Add', 'Add...');
  btnMountEdit.Caption := LangStr('ProfileEditorForm', 'Mounting.Edit', 'Edit...');
  btnMountDelete.Caption := LangStr('ProfileEditorForm', 'Mounting.Del', 'Delete');
  btnMountDeleteAll.Caption := LangStr('ProfileEditorForm', 'Mounting.DelAll', 'Delete all');

  { H1b: field labels from language (oracle [ProfileEditorForm] +
    [GameSetup] keys; defaults = current English) }
  Caption := LangStr('ProfileEditorForm', 'Caption', 'Profile editor');
  TabSound.Caption := LangStr('ProfileEditorForm', 'SoundSheet', 'Sound');
  lblName.Caption := LangStr('ProfileEditorForm', 'ProfileName', 'Name:');
  lblGenre.Caption := LangStr('GameSetup', 'Genre', 'Genre:');
  lblDeveloper.Caption := LangStr('GameSetup', 'Developer', 'Developer:');
  lblPublisher.Caption := LangStr('GameSetup', 'Publisher', 'Publisher:');
  lblYear.Caption := LangStr('GameSetup', 'Year', 'Year:');
  chkFavorite.Caption := LangStr('Menu', 'Profile.MarkAsFavorite', 'Mark as favorite');
  lblNotes.Caption := LangStr('GameSetup', 'Notes', 'Notes:');
  lblGameExe.Caption := LangStr('ProfileEditorForm', 'GameEXE', 'Game executable:');
  lblGameParams.Caption := LangStr('ProfileEditorForm', 'GameParameters', 'Game parameters:');
  lblSetupExe.Caption := LangStr('ProfileEditorForm', 'SetupEXE', 'Setup executable:');
  lblSetupParams.Caption := LangStr('ProfileEditorForm', 'SetupParameters', 'Setup parameters:');
  lblDataDir.Caption := LangStr('GameSetup', 'DataDir', 'Data folder:');
  lblCaptureDir.Caption := LangStr('ProfileEditorForm', 'CaptureFolder', 'Capture folder:');
  btnExtraExeFiles.Caption := LangStr('ProfileEditorForm', 'ExtraExeFiles',
    'Extra program files');
  chkFullscreen.Caption := LangStr('GameSetup', 'StartFullscreen', 'Start fullscreen');
  lblWindowRes.Caption := LangStr('GameSetup', 'Resolution.Window', 'Window resolution:');
  lblFullscreenRes.Caption := LangStr('GameSetup', 'Resolution.Fullscreen', 'Fullscreen resolution:');
  lblOutput.Caption := LangStr('GameSetup', 'Render', 'Output:');
  lblCore.Caption := LangStr('GameSetup', 'Core', 'Core:');
  lblCycles.Caption := LangStr('GameSetup', 'Cycles', 'Cycles:');
  lblMemory.Caption := LangStr('GameSetup', 'Memory', 'Memory (MB):');
  lblSBType.Caption := LangStr('GameSetup', 'Sblaster', 'Sound Blaster type:');
  lblOPLMode.Caption := LangStr('GameSetup', 'Oplmode', 'OPL mode:');
  lblMIDIDevice.Caption := LangStr('ProfileEditorForm', 'Sound.MIDI.Device', 'MIDI device:');
  lblMounts.Caption := LangStr('ProfileEditorForm', 'MountingSheet', 'Mounts:');
  lblAutoexec.Caption := LangStr('ProfileEditorForm', 'Autoexec.AutoexecBat', 'Autoexec commands:');
  SetCaptionByName('lblSvmGameHdr', LangStr('ProfileEditorForm', 'ScummVM.Game', 'Game'));
  SetCaptionByName('lblSvmGameName', LangStr('ProfileEditorForm', 'ScummVM.GameName', 'Game name (id):'));
  if OpenDialogIcon <> nil then
  begin
    OpenDialogIcon.Title := LangStr('LazDFend', 'ChooseIconFile', 'Choose icon file');
    OpenDialogIcon.Filter := LangStr('LazDFend', 'FilterIconImageFilesAll',
      'Icon/image files (*.ico;*.png;*.jpg;*.bmp;*.gif)|*.ico;*.png;*.jpg;*.bmp;*.gif|All files (*.*)|*.*');
  end;
  if OpenDialogExe <> nil then
  begin
    OpenDialogExe.Title := LangStr('Global', 'ChooseFile', 'Choose file');
    OpenDialogExe.Filter := LangStr('LazDFend', 'FilterExecutablesUpperAll',
      'Executable files (*.EXE;*.COM;*.BAT)|*.EXE;*.COM;*.BAT|All files (*.*)|*.*');
  end;
  if SelectDirectoryDialog1 <> nil then
    SelectDirectoryDialog1.Title := LangStr('Global', 'ChooseFolder', 'Choose folder');

  SetCaptionByName('lblSvmGamePath', LangStr('ProfileEditorForm', 'ScummVM.GameFolder', 'Game path:'));
  SetCaptionByName('lblSvmGameZip', LangStr('LazDFend', 'ScummVMGameZipLabel', 'Zip file:'));
  SetCaptionByName('lblSvmPlatform', LangStr('ProfileEditorForm', 'ScummVM.Platform', 'Platform:'));
  SetCaptionByName('lblSvmLanguage', LangStr('ProfileEditorForm', 'ScummVM.Language', 'Language:'));
  SetCaptionByName('lblSvmSavePath', LangStr('ProfileEditorForm', 'ScummVM.SavePath', 'Save path:'));
  SetCaptionByName('lblSvmExtraPath', LangStr('ProfileEditorForm', 'ScummVM.ExtraPath', 'Extra path:'));
  SetCaptionByName('lblSvmAutosave', LangStr('ProfileEditorForm', 'ScummVM.Autosave', 'Autosave (sec):'));
  SetCaptionByName('lblSvmTalkSpeed', LangStr('ProfileEditorForm', 'ScummVM.TextSpeed', 'Talk speed:'));
  SetCaptionByName('lblSvmParams', LangStr('LazDFend', 'ScummVMGameParametersLabel', 'Parameters:'));
  SetCaptionByName('chkSvmSubtitles', LangStr('ProfileEditorForm', 'ScummVM.Subtitles', 'Subtitles'));
  SetCaptionByName('chkSvmConfirmExit', LangStr('ProfileEditorForm', 'ScummVM.ConfirmExit', 'Confirm exit'));
  SetCaptionByName('chkSvmAltIntro', LangStr('ProfileEditorForm', 'ScummVMGame.AltIntro', 'Alternate intro'));
  SetCaptionByName('chkSvmObjectLabels', LangStr('ProfileEditorForm', 'ScummVMGame.ObjectLabels', 'Object labels'));
  SetCaptionByName('chkSvmReverseStereo', LangStr('ProfileEditorForm', 'ScummVMGame.ReverseStereo', 'Reverse stereo'));
  SetCaptionByName('chkSvmMusicMute', LangStr('ProfileEditorForm', 'ScummVMGame.MusicMute', 'Music mute'));
  SetCaptionByName('chkSvmSFXMute', LangStr('ProfileEditorForm', 'ScummVMGame.SFXMute', 'SFX mute'));
  SetCaptionByName('lblSvmGraphicsHdr', LangStr('ProfileEditorForm', 'GraphicsSheet', 'Graphics'));
  SetCaptionByName('lblSvmFilter', LangStr('ProfileEditorForm', 'ScummVM.Filter', 'Filter:'));
  SetCaptionByName('lblSvmRenderMode', LangStr('ProfileEditorForm', 'ScummVM.RenderMode', 'Render mode:'));
  SetCaptionByName('lblSvmSoundHdr', LangStr('ProfileEditorForm', 'SoundSheet', 'Sound'));
  SetCaptionByName('lblSvmMusicVol', LangStr('ProfileEditorForm', 'ScummVM.MusicVolume', 'Music volume:'));
  SetCaptionByName('lblSvmSpeechVol', LangStr('ProfileEditorForm', 'ScummVM.SpeechVolume', 'Speech volume:'));
  SetCaptionByName('lblSvmSFXVol', LangStr('ProfileEditorForm', 'ScummVM.SFXVolume', 'SFX volume:'));
  SetCaptionByName('lblSvmMIDIGain', LangStr('ProfileEditorForm', 'ScummVM.MIDIGain', 'MIDI gain:'));
  SetCaptionByName('lblSvmSampleRate', LangStr('ProfileEditorForm', 'Sound.SampleRate', 'Sample rate:'));
  SetCaptionByName('lblSvmMusicDriver', LangStr('ProfileEditorForm', 'ScummVM.MusicDriver', 'Music driver:'));
  SetCaptionByName('lblSvmWalkspeed', LangStr('ProfileEditorForm', 'ScummVMGame.Walkspeed', 'Walk speed:'));
  SetCaptionByName('lblSvmGFXDetails', LangStr('ProfileEditorForm', 'ScummVMGame.GFXDetails', 'GFX details:'));
  SetCaptionByName('lblSvmCDROM', LangStr('ProfileEditorForm', 'ScummVM.AudioCDDrive', 'CD drive (-1 saves off):'));
  SetCaptionByName('lblSvmJoystick', LangStr('ProfileEditorForm', 'ScummVM.Joystick', 'Joystick (-1 saves off):'));
  SetCaptionByName('chkSvmNativeMT32', LangStr('ProfileEditorForm', 'ScummVM.NativeMT32', 'Native MT-32'));
  SetCaptionByName('chkSvmEnableGS', LangStr('ProfileEditorForm', 'ScummVM.EnableGS', 'Enable GS'));
  SetCaptionByName('chkSvmMultiMIDI', LangStr('ProfileEditorForm', 'ScummVM.MultiMIDI', 'Multi MIDI'));
  SetCaptionByName('chkSvmSpeechMute', LangStr('ProfileEditorForm', 'ScummVM.SpeechMute', 'Speech mute'));

  if FindComponent('lblExtGraphics') = nil then
  begin
    Lbl := TLabel.Create(Self);
    Lbl.Name := 'lblExtGraphics';
    Lbl.Parent := TabDOSBoxExt;
    Lbl.Left := 16;
    Lbl.Top := 12;
    Lbl.Caption := LangStr('ProfileEditorForm', 'GraphicsSheet', 'Graphics:');
    Lbl.Font.Style := [fsBold];
    AddExtLabel('lblExtChipset', LangStr('GameSetup', 'Video', 'VGA chipset:'), 16, 40);
    cbExtChipset := AddExtCombo('cbExtChipset', 280, 36, 180);
    SplitCommaList(ConfOpt.GetList('VGAChipsets'), cbExtChipset.Items);
    AddExtLabel('lblExtVideoRam', 'Video RAM:', 16, 72);
    cbExtVideoRam := AddExtCombo('cbExtVideoRam', 280, 68, 120);
    SplitCommaList(ConfOpt.GetList('VGAVideoRAM'), cbExtVideoRam.Items);
    AddExtLabel('lblExtPixelShader', LangStr('GameSetup', 'PixelShader', 'Pixel shader:'), 16, 104);
    edtExtPixelShader := AddExtEdit('edtExtPixelShader', 280, 100, 180);
    AddExtLabel('lblExtTextMode', LangStr('GameSetup', 'TextModeLines', 'Text mode lines:'), 16, 136);
    cbExtTextMode := AddExtCombo('cbExtTextMode', 280, 132, 100);
    SplitCommaList('25,28,50', cbExtTextMode.Items);
    Lbl := TLabel.Create(Self);
    Lbl.Name := 'lblExtInnovaHdr';
    Lbl.Parent := TabDOSBoxExt;
    Lbl.Left := 16;
    Lbl.Top := 172;
    Lbl.Caption := LangStr('LazDFend', 'InnovaSSI2001', 'Innova SSI-2001:');
    Lbl.Font.Style := [fsBold];
    chkExtInnova := AddExtCheck('chkExtInnova', 'Enable Innova', 16, 194);
    AddExtLabel('lblExtInnovaRate', LangStr('ProfileEditorForm', 'Sound.Innova.SampleRate', 'Sample rate:'), 16, 226);
    spinExtInnovaRate := AddExtSpin('spinExtInnovaRate', 280, 222, 0, 96000);
    AddExtLabel('lblExtInnovaBase', LangStr('ProfileEditorForm', 'Sound.Innova.BaseAddress', 'SID base:'), 16, 258);
    edtExtInnovaBase := AddExtEdit('edtExtInnovaBase', 280, 254, 120);
    AddExtLabel('lblExtInnovaQuality', LangStr('ProfileEditorForm', 'Sound.Innova.Quality', 'Quality:'), 16, 290);
    spinExtInnovaQuality := AddExtSpin('spinExtInnovaQuality', 280, 286, 0, 10);
    Lbl := TLabel.Create(Self);
    Lbl.Name := 'lblExtPrinterHdr';
    Lbl.Parent := TabDOSBoxExt;
    Lbl.Left := 500;
    Lbl.Top := 12;
    Lbl.Caption := LangStr('ProfileEditorForm', 'PrinterSheet', 'Printer:');
    Lbl.Font.Style := [fsBold];
    chkExtPrinter := AddExtCheck('chkExtPrinter', 'Enable printer emulation', 500, 36);
    AddExtLabel('lblExtPrinterDPI', 'Resolution (dpi):', 500, 68);
    spinExtPrinterDPI := AddExtSpin('spinExtPrinterDPI', 630, 64, 36, 1440);
    AddExtLabel('lblExtPrinterW', 'Paper width (mm):', 500, 100);
    spinExtPrinterW := AddExtSpin('spinExtPrinterW', 630, 96, 10, 500);
    AddExtLabel('lblExtPrinterH', 'Paper height (mm):', 500, 132);
    spinExtPrinterH := AddExtSpin('spinExtPrinterH', 630, 128, 10, 500);
    AddExtLabel('lblExtPrinterOut', 'Output format:', 500, 164);
    cbExtPrinterOut := AddExtCombo('cbExtPrinterOut', 630, 160, 140);
    SplitCommaList('ps,pdf,png,bmp,txt', cbExtPrinterOut.Items);
    chkExtPrinterMulti := AddExtCheck('chkExtPrinterMulti', 'Multi-page', 500, 196);
    Lbl := TLabel.Create(Self);
    Lbl.Name := 'lblExtNetworkHdr';
    Lbl.Parent := TabDOSBoxExt;
    Lbl.Left := 500;
    Lbl.Top := 232;
    Lbl.Caption := LangStr('ProfileEditorForm', 'NetworkSheet', 'Network:');
    Lbl.Font.Style := [fsBold];
    chkExtNE2000 := AddExtCheck('chkExtNE2000', 'Enable NE2000 adapter', 500, 254);
    AddExtLabel('lblExtNE2000Base', 'Base address:', 500, 286);
    edtExtNE2000Base := AddExtEdit('edtExtNE2000Base', 630, 282, 140);
    AddExtLabel('lblExtNE2000IRQ', 'IRQ:', 500, 318);
    spinExtNE2000IRQ := AddExtSpin('spinExtNE2000IRQ', 630, 314, 0, 15);
    AddExtLabel('lblExtNE2000MAC', 'MAC address:', 500, 350);
    edtExtNE2000MAC := AddExtEdit('edtExtNE2000MAC', 630, 346, 180);
    AddExtLabel('lblExtNE2000Real', 'Real interface:', 500, 382);
    edtExtNE2000Real := AddExtEdit('edtExtNE2000Real', 630, 378, 180);
  end
  else
  begin
    cbExtChipset := TComboBox(FindComponent('cbExtChipset'));
    cbExtVideoRam := TComboBox(FindComponent('cbExtVideoRam'));
    edtExtPixelShader := TEdit(FindComponent('edtExtPixelShader'));
    cbExtTextMode := TComboBox(FindComponent('cbExtTextMode'));
    chkExtInnova := TCheckBox(FindComponent('chkExtInnova'));
    spinExtInnovaRate := TSpinEdit(FindComponent('spinExtInnovaRate'));
    edtExtInnovaBase := TEdit(FindComponent('edtExtInnovaBase'));
    spinExtInnovaQuality := TSpinEdit(FindComponent('spinExtInnovaQuality'));
    chkExtPrinter := TCheckBox(FindComponent('chkExtPrinter'));
    spinExtPrinterDPI := TSpinEdit(FindComponent('spinExtPrinterDPI'));
    spinExtPrinterW := TSpinEdit(FindComponent('spinExtPrinterW'));
    spinExtPrinterH := TSpinEdit(FindComponent('spinExtPrinterH'));
    cbExtPrinterOut := TComboBox(FindComponent('cbExtPrinterOut'));
    chkExtPrinterMulti := TCheckBox(FindComponent('chkExtPrinterMulti'));
    chkExtNE2000 := TCheckBox(FindComponent('chkExtNE2000'));
    edtExtNE2000Base := TEdit(FindComponent('edtExtNE2000Base'));
    spinExtNE2000IRQ := TSpinEdit(FindComponent('spinExtNE2000IRQ'));
    edtExtNE2000MAC := TEdit(FindComponent('edtExtNE2000MAC'));
    edtExtNE2000Real := TEdit(FindComponent('edtExtNE2000Real'));
  end;

  if FProfile <> nil then LoadFromProfile;
  if FNewProfileName <> '' then edtName.Text := FNewProfileName;
  if FNewExeFile <> '' then edtGameExe.Text := FNewExeFile;
  if (FProfile <> nil) and (PrgSetup <> nil) and PrgSetup.ShowLastTab and
     (FProfile.LastOpenTab >= 0) and
     (FProfile.LastOpenTab < PageControl1.PageCount) then
    PageControl1.ActivePageIndex := FProfile.LastOpenTab;
  if FPresetScummVM then
    PageControl1.ActivePage := TabScummVM;
  { Oracle ModernProfileEditorForm: Windows profiles have no DOSBox/Sound/
    ScummVM/DOSBoxExt/Autoexec tabs; GameInfo and Program remain. }
  if FPresetWindows or ((FProfile <> nil) and
     SameText(Trim(FProfile.ProfileMode), 'Windows')) then
  begin
    TabDOSBox.TabVisible := False;
    TabSound.TabVisible := False;
    TabScummVM.TabVisible := False;
    TabDOSBoxExt.TabVisible := False;
    TabAutoexec.TabVisible := False;
    if TabProgram.TabVisible then
      PageControl1.ActivePage := TabProgram;
  end;
  if FPresetScummVM or ((FProfile <> nil) and
     SameText(Trim(FProfile.ProfileMode), 'ScummVM')) then
    btnExtraExeFiles.Visible := False;
  FPendingGameMD5 := '';
  FPendingSetupMD5 := '';
  if (FProfile <> nil) and (PrgSetup <> nil) and
     PrgSetup.UseChecksumsForProfiles then
  begin
    { oracle ProfileEditorOpenCheck }
    if ProfileChecksumMismatch(FProfile, False, StoredTmp, ActualTmp) then
      case ConfirmChecksumMismatch(FProfile.ResolvePath(FProfile.GameExe)) of
        0: FPendingGameMD5 := ActualTmp;
        2: begin FPendingGameMD5 := 'Off'; FPendingSetupMD5 := 'Off'; end;
      end;
    if (FPendingGameMD5 <> 'Off') and
       ProfileChecksumMismatch(FProfile, True, StoredTmp, ActualTmp) then
      case ConfirmChecksumMismatch(FProfile.ResolvePath(FProfile.SetupExe)) of
        0: FPendingSetupMD5 := ActualTmp;
        2: begin FPendingGameMD5 := 'Off'; FPendingSetupMD5 := 'Off'; end;
      end;
  end;

  WrapTabInScrollBox(TabDOSBox, 'sbTabDOSBox');
  WrapTabInScrollBox(TabScummVM, 'sbTabScummVM');
end;

procedure TProfileEditorForm.EditorDestroy(Sender: TObject);
begin
  if FLangFiles <> nil then
  begin
    FLangFiles.Free;
    FLangFiles := nil;
  end;
end;

procedure TProfileEditorForm.MapperBrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  if FMapperEdit = nil then Exit;
  Dlg := TOpenDialog.Create(Self);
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

{ List of *.lng files from the emulator folder (profile, then global, then
  bundled) and the program's DOSBoxLang subfolder - as on the setup DOSBox
  page (SetupPagesUnit.FillLanguageList). }
procedure TProfileEditorForm.FillLanguageList;
var
  Dirs: TStringList;
  i: Integer;
  Dir, Res: string;

  procedure AddDir(const D: string);
  begin
    if (D <> '') and DirectoryExists(D) and (Dirs.IndexOf(D) < 0) then
      Dirs.Add(D);
  end;

  procedure AddLocDir(const Loc: string; AProfile: TGameProfile);
  var
    R: string;
  begin
    if Trim(Loc) = '' then Exit;
    R := '';
    if AProfile <> nil then R := AProfile.ResolvePath(Loc);
    if (R = '') or (not DirectoryExists(R)) and (not FileExists(R)) then
      R := MakeAbsPath(Loc, FindProgramDir);
    if DirectoryExists(R) then
      AddDir(R)
    else if FileExists(R) then
      AddDir(ExtractFilePath(R));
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
      if FindFirst(IncludeTrailingPathDelimiter(D) + Pat, faAnyFile, R) = 0 then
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
  if (FLangCombo = nil) or (FLangFiles = nil) then Exit;
  FLangCombo.Items.Clear;
  FLangFiles.Clear;
  Dirs := TStringList.Create;
  try
    if FProfile <> nil then AddLocDir(FProfile.CustomDOSBoxDir, FProfile);
    if PrgSetup <> nil then AddLocDir(PrgSetup.DOSBoxLocation, nil);
    Dir := ExtractFilePath(BundledDOSBoxPath);
    if Dir <> '' then AddDir(Dir);
    AddDir(FindProgramDir + 'DOSBoxLang');
    for i := 0 to Dirs.Count - 1 do
      ScanDir(Dirs[i]);
  finally
    Dirs.Free;
  end;
end;

procedure TProfileEditorForm.SelectStoredLanguage(const Stored: string);
var
  i: Integer;
  Base: string;
begin
  if FLangCombo = nil then Exit;
  FLangCombo.ItemIndex := -1;
  for i := 0 to FLangFiles.Count - 1 do
    if SameText(FLangFiles[i], Stored) then
    begin
      FLangCombo.ItemIndex := i;
      Exit;
    end;
  Base := ChangeFileExt(ExtractFileName(
    StringReplace(Stored, '\', '/', [rfReplaceAll])), '');
  for i := 0 to FLangCombo.Items.Count - 1 do
    if (Base <> '') and SameText(FLangCombo.Items[i], Base) then
    begin
      FLangCombo.ItemIndex := i;
      Exit;
    end;
  if Stored <> '' then
  begin
    // saved value is not in the list: keep it as free text
    FLangCombo.Items.Add(Base);
    FLangFiles.Add(Stored);
    FLangCombo.ItemIndex := FLangCombo.Items.Count - 1;
  end
  else
    FLangCombo.Text := '';
end;

procedure TProfileEditorForm.CustomClearClick(Sender: TObject);
begin
  if FCustomMemo <> nil then FCustomMemo.Lines.Clear;
end;

procedure TProfileEditorForm.CustomLoadClick(Sender: TObject);
var
  Dlg: TOpenDialog;
begin
  if FCustomMemo = nil then Exit;
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := LangStr('ProfileEditorForm', 'CustomSets.LoadTitle', 'Load custom settings');
    Dlg.Filter := LangStr('LazDFend', 'FilterTextAll', 'Text files (*.txt)|*.txt|All files (*.*)|*.*');
    Dlg.DefaultExt := 'txt';
    if not Dlg.Execute then Exit;
    try
      FCustomMemo.Lines.LoadFromFile(Dlg.FileName);
    except
      MessageDlg(Format(LangStr('LazDFend', 'CouldNotOpenFile', 'Could not open file: %s'), [Dlg.FileName]), mtError, [mbOK], 0);
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TProfileEditorForm.CustomSaveClick(Sender: TObject);
var
  Dlg: TSaveDialog;
begin
  if FCustomMemo = nil then Exit;
  Dlg := TSaveDialog.Create(Self);
  try
    Dlg.Title := LangStr('ProfileEditorForm', 'CustomSets.SaveTitle', 'Save custom settings');
    Dlg.Filter := LangStr('LazDFend', 'FilterTextAll', 'Text files (*.txt)|*.txt|All files (*.*)|*.*');
    Dlg.DefaultExt := 'txt';
    if not Dlg.Execute then Exit;
    try
      FCustomMemo.Lines.SaveToFile(Dlg.FileName);
    except
      MessageDlg(Format(LangStr('LazDFend', 'CouldNotSaveFile', 'Could not save file: %s'), [Dlg.FileName]), mtError, [mbOK], 0);
    end;
  finally
    Dlg.Free;
  end;
end;

{ Code from parentheses ('... (2x)' -> '2x'); without parentheses return the text as is }
function ExtractParenCode(const S: string): string;
var
  P1, P2: Integer;
begin
  Result := Trim(S);
  P1 := Pos('(', Result);
  if P1 > 0 then
  begin
    P2 := Pos(')', Copy(Result, P1 + 1, MaxInt));
    if P2 > 0 then Result := Trim(Copy(Result, P1 + 1, P2 - 1));
  end;
end;

procedure TProfileEditorForm.SvmDirBrowseClick(Sender: TObject);
var
  Target: TEdit;
begin
  case TBitBtn(Sender).Tag of
    1: Target := edtSvmGamePath;
    2: Target := edtSvmSavePath;
  else
    Target := edtSvmExtraPath;
  end;
  SelectDirectoryDialog1.InitialDir := Target.Text;
  if SelectDirectoryDialog1.Execute then
    Target.Text := SelectDirectoryDialog1.FileName;
end;

procedure TProfileEditorForm.SvmFileBrowseClick(Sender: TObject);
var
  OldFilter, OldTitle: string;
begin
  OldFilter := OpenDialogExe.Filter;
  OldTitle := OpenDialogExe.Title;
  try
    OpenDialogExe.Title := LangStr('LazDFend', 'ChooseGameArchiveFile', 'Choose game archive file');
    OpenDialogExe.Filter := LangStr('LazDFend', 'FilterArchiveZipAll', 'Archive files (*.zip)|*.zip|All files (*.*)|*.*');
    OpenDialogExe.FileName := edtSvmGameZip.Text;
    if OpenDialogExe.Execute then
      edtSvmGameZip.Text := OpenDialogExe.FileName;
  finally
    OpenDialogExe.Filter := OldFilter;
    OpenDialogExe.Title := OldTitle;
  end;
end;

procedure TProfileEditorForm.LoadFromProfile;
begin
  edtName.Text := FProfile.Name;
  cbGenre.Text := FProfile.Genre;
  edtDeveloper.Text := FProfile.Developer;
  edtPublisher.Text := FProfile.Publisher;
  if FProfile.Year > 0 then edtYear.Text := IntToStr(FProfile.Year) else edtYear.Text := '';
  edtIcon.Text := FProfile.Icon;
  chkFavorite.Checked := FProfile.Favorite;
  memoNotes.Text := FProfile.Notes;
  edtGameExe.Text := FProfile.GameExe;
  edtGameParams.Text := FProfile.GameParameters;
  edtSetupExe.Text := FProfile.SetupExe;
  edtSetupParams.Text := FProfile.SetupParameters;
  edtDataDir.Text := FProfile.DataDir;
  if (edtDataDir.Text = '') and (FProfile.Mounts.Count > 0) then
  begin
    // imported profiles carry a mount line (like original), show its path
    edtDataDir.Text := Copy(FProfile.Mounts[0], 1, Pos(';', FProfile.Mounts[0]) - 1);
    if Pos(';', FProfile.Mounts[0]) = 0 then
      edtDataDir.Text := FProfile.Mounts[0];
  end;
  lbMounts.Items.Assign(FProfile.Mounts);
  FDataDirAtLoad := edtDataDir.Text;
  edtCaptureDir.Text := FProfile.CaptureDir;
  chkFullscreen.Checked := FProfile.Fullscreen;
  cbWindowRes.Text := FProfile.WindowResolution;
  cbFullscreenRes.Text := FProfile.FullscreenResolution;
  cbOutput.Text := FProfile.Output;
  if FMachineCombo <> nil then FMachineCombo.Text := FProfile.Machine;
  if FVoodooCheck <> nil then FVoodooCheck.Checked := FProfile.GlideEnabled;
  if FKeyboardCombo <> nil then SelectComboValue(FKeyboardCombo, FProfile.KeyboardLayout, 0);
  if FCodepageCombo <> nil then SelectComboValue(FCodepageCombo, FProfile.Codepage, 1);
  if FMapperEdit <> nil then FMapperEdit.Text := FProfile.CustomKeyMappingFile;
  if FLangCombo <> nil then SelectStoredLanguage(FProfile.CustomDOSBoxLanguage);
  if FCustomMemo <> nil then FCustomMemo.Text := FProfile.CustomSettings;
  edtSvmGameName.Text := FProfile.ScummVMGameName;
  edtSvmGamePath.Text := FProfile.ScummVMGamePath;
  edtSvmGameZip.Text := FProfile.ScummVMGameZipFile;
  SelectComboValue(cbSvmPlatform, FProfile.ScummVMPlatform, 0);
  SelectComboValue(cbSvmLanguage, FProfile.ScummVMLanguage, 0);
  edtSvmSavePath.Text := FProfile.ScummVMSavePath;
  edtSvmExtraPath.Text := FProfile.ScummVMExtraPath;
  spinSvmAutosave.Value := FProfile.ScummVMAutosave;
  spinSvmTalkSpeed.Value := FProfile.ScummVMTalkSpeed;
  edtSvmParams.Text := FProfile.ScummVMParameters;
  chkSvmSubtitles.Checked := FProfile.ScummVMSubtitles;
  chkSvmConfirmExit.Checked := FProfile.ScummVMConfirmExit;
  chkSvmAltIntro.Checked := FProfile.ScummVMAltIntro;
  chkSvmObjectLabels.Checked := FProfile.ScummVMObjectLabels;
  chkSvmReverseStereo.Checked := FProfile.ScummVMReverseStereo;
  chkSvmMusicMute.Checked := FProfile.ScummVMMusicMute;
  chkSvmSFXMute.Checked := FProfile.ScummVMSFXMute;
  SelectComboValue(cbSvmFilter, FProfile.ScummVMFilter, 0);
  SelectComboValue(cbSvmRenderMode, FProfile.ScummVMRenderMode, 0);
  spinSvmMusicVol.Value := FProfile.ScummVMMusicVolume;
  spinSvmSpeechVol.Value := FProfile.ScummVMSpeechVolume;
  spinSvmSFXVol.Value := FProfile.ScummVMSFXVolume;
  spinSvmMIDIGain.Value := FProfile.ScummVMMIDIGain;
  case FProfile.ScummVMSampleRate of
    11025: cbSvmSampleRate.ItemIndex := 0;
    44100: cbSvmSampleRate.ItemIndex := 2;
  else
    cbSvmSampleRate.ItemIndex := 1; // 22050 and everything else (oracle Sound frame)
  end;
  SelectComboValue(cbSvmMusicDriver, FProfile.ScummVMMusicDriver, 0);
  spinSvmWalkspeed.Value := FProfile.ScummVMWalkspeed;
  spinSvmGFXDetails.Value := FProfile.ScummVMGFXDetails;
  spinSvmCDROM.Value := FProfile.ScummVMCDROM;
  spinSvmJoystick.Value := FProfile.ScummVMJoystickNum;
  chkSvmNativeMT32.Checked := FProfile.ScummVMNativeMT32;
  chkSvmEnableGS.Checked := FProfile.ScummVMEnableGS;
  chkSvmMultiMIDI.Checked := FProfile.ScummVMMultiMIDI;
  chkSvmSpeechMute.Checked := FProfile.ScummVMSpeechMute;
  if cbExtChipset <> nil then
  begin
    SelectComboValue(cbExtChipset, FProfile.VGAChipset, 0);
    cbExtVideoRam.Text := IntToStr(FProfile.VideoRam);
    edtExtPixelShader.Text := FProfile.PixelShader;
    cbExtTextMode.Text := IntToStr(FProfile.TextModeLines);
    chkExtInnova.Checked := FProfile.InnovaEnabled;
    spinExtInnovaRate.Value := FProfile.InnovaRate;
    edtExtInnovaBase.Text := FProfile.InnovaBase;
    spinExtInnovaQuality.Value := FProfile.InnovaQuality;
    chkExtPrinter.Checked := FProfile.PrinterEnabled;
    spinExtPrinterDPI.Value := FProfile.PrinterResolution;
    spinExtPrinterW.Value := FProfile.PaperWidth;
    spinExtPrinterH.Value := FProfile.PaperHeight;
    SelectComboValue(cbExtPrinterOut, FProfile.PrinterOutput, 0);
    chkExtPrinterMulti.Checked := FProfile.PrinterMultipage;
    chkExtNE2000.Checked := FProfile.NE2000Enabled;
    edtExtNE2000Base.Text := FProfile.NE2000Base;
    spinExtNE2000IRQ.Value := FProfile.NE2000IRQ;
    edtExtNE2000MAC.Text := FProfile.NE2000MAC;
    edtExtNE2000Real.Text := FProfile.NE2000RealInterface;
  end;
  cbCore.Text := FProfile.Core;
  edtCycles.Text := FProfile.Cycles;
  edtMemory.Text := FProfile.Memory;
  cbSBType.Text := FProfile.SBType;
  memoAutoexec.Text := FProfile.Autoexec;
end;

procedure TProfileEditorForm.SaveToProfile;
begin
  if FProfile = nil then Exit;
  FProfile.Name := edtName.Text;
  FProfile.Genre := cbGenre.Text;
  FProfile.Developer := edtDeveloper.Text;
  FProfile.Publisher := edtPublisher.Text;
  FProfile.Year := StrToIntDef(edtYear.Text, 0);
  FProfile.Icon := edtIcon.Text;
  FProfile.Favorite := chkFavorite.Checked;
  FProfile.Notes := memoNotes.Text;
  FProfile.GameExe := edtGameExe.Text;
  FProfile.GameParameters := edtGameParams.Text;
  FProfile.SetupExe := edtSetupExe.Text;
  FProfile.SetupParameters := edtSetupParams.Text;
  FProfile.Mounts.Assign(lbMounts.Items);
  FProfile.DataDir := edtDataDir.Text;
  if (edtDataDir.Text <> FDataDirAtLoad) and (FProfile.Mounts.Count > 0) then
  begin
    // DataDir field was changed: update the path of the first mount line,
    // the rest of the tokens stays as it was (mount editing takes precedence
    // when DataDir was not touched)
    if Pos(';', FProfile.Mounts[0]) > 0 then
      FProfile.Mounts[0] := edtDataDir.Text + Copy(FProfile.Mounts[0], Pos(';', FProfile.Mounts[0]), MaxInt)
    else
      FProfile.Mounts[0] := edtDataDir.Text + ';Drive;C;false;';
  end;
  FProfile.CaptureDir := edtCaptureDir.Text;
  if (PrgSetup <> nil) and PrgSetup.AlwaysSetScreenshotFolderAutomatically and
     (Trim(FProfile.CaptureDir) = '') and (Trim(FProfile.Name) <> '') then
    FProfile.CaptureDir := '.\Capture\' + Trim(FProfile.Name) + '\';
  FProfile.Fullscreen := chkFullscreen.Checked;
  FProfile.WindowResolution := cbWindowRes.Text;
  FProfile.FullscreenResolution := cbFullscreenRes.Text;
  FProfile.Output := cbOutput.Text;
  if FMachineCombo <> nil then FProfile.Machine := Trim(FMachineCombo.Text);
  if FVoodooCheck <> nil then FProfile.GlideEnabled := FVoodooCheck.Checked;
  if FKeyboardCombo <> nil then FProfile.KeyboardLayout := Trim(FKeyboardCombo.Text);
  if FCodepageCombo <> nil then FProfile.Codepage := Trim(FCodepageCombo.Text);
  if FMapperEdit <> nil then FProfile.CustomKeyMappingFile := Trim(FMapperEdit.Text);
  if FLangCombo <> nil then
  begin
    if (FLangCombo.ItemIndex >= 0) and (FLangCombo.ItemIndex < FLangFiles.Count) and
       (FLangFiles[FLangCombo.ItemIndex] <> '') then
      FProfile.CustomDOSBoxLanguage := FLangFiles[FLangCombo.ItemIndex]
    else
      FProfile.CustomDOSBoxLanguage := Trim(FLangCombo.Text);
  end;
  if FCustomMemo <> nil then FProfile.CustomSettings := FCustomMemo.Text;
  FProfile.LastOpenTab := PageControl1.ActivePageIndex;
  FProfile.ScummVMGameName := Trim(edtSvmGameName.Text);
  FProfile.ScummVMGamePath := Trim(edtSvmGamePath.Text);
  FProfile.ScummVMGameZipFile := Trim(edtSvmGameZip.Text);
  if SameText(Trim(cbSvmPlatform.Text), 'auto') then
    FProfile.ScummVMPlatform := ''
  else
    FProfile.ScummVMPlatform := Trim(cbSvmPlatform.Text);
  if SameText(Trim(cbSvmLanguage.Text), 'default') then
    FProfile.ScummVMLanguage := ''
  else
    FProfile.ScummVMLanguage := LowerCase(Trim(cbSvmLanguage.Text));
  FProfile.ScummVMSavePath := Trim(edtSvmSavePath.Text);
  FProfile.ScummVMExtraPath := Trim(edtSvmExtraPath.Text);
  FProfile.ScummVMAutosave := spinSvmAutosave.Value;
  FProfile.ScummVMTalkSpeed := spinSvmTalkSpeed.Value;
  FProfile.ScummVMParameters := edtSvmParams.Text;
  FProfile.ScummVMSubtitles := chkSvmSubtitles.Checked;
  FProfile.ScummVMConfirmExit := chkSvmConfirmExit.Checked;
  FProfile.ScummVMAltIntro := chkSvmAltIntro.Checked;
  FProfile.ScummVMObjectLabels := chkSvmObjectLabels.Checked;
  FProfile.ScummVMReverseStereo := chkSvmReverseStereo.Checked;
  FProfile.ScummVMMusicMute := chkSvmMusicMute.Checked;
  FProfile.ScummVMSFXMute := chkSvmSFXMute.Checked;
  if Pos('(', cbSvmFilter.Text) = 0 then
    FProfile.ScummVMFilter := ''
  else
    FProfile.ScummVMFilter := ExtractParenCode(cbSvmFilter.Text);
  FProfile.ScummVMRenderMode := ExtractParenCode(cbSvmRenderMode.Text);
  FProfile.ScummVMMusicVolume := spinSvmMusicVol.Value;
  FProfile.ScummVMSpeechVolume := spinSvmSpeechVol.Value;
  FProfile.ScummVMSFXVolume := spinSvmSFXVol.Value;
  FProfile.ScummVMMIDIGain := spinSvmMIDIGain.Value;
  case cbSvmSampleRate.ItemIndex of
    0: FProfile.ScummVMSampleRate := 11025;
    2: FProfile.ScummVMSampleRate := 44100;
  else
    FProfile.ScummVMSampleRate := 22050;
  end;
  FProfile.ScummVMMusicDriver := ExtractParenCode(cbSvmMusicDriver.Text);
  FProfile.ScummVMWalkspeed := spinSvmWalkspeed.Value;
  FProfile.ScummVMGFXDetails := spinSvmGFXDetails.Value;
  FProfile.ScummVMCDROM := spinSvmCDROM.Value;
  FProfile.ScummVMJoystickNum := spinSvmJoystick.Value;
  FProfile.ScummVMNativeMT32 := chkSvmNativeMT32.Checked;
  FProfile.ScummVMEnableGS := chkSvmEnableGS.Checked;
  FProfile.ScummVMMultiMIDI := chkSvmMultiMIDI.Checked;
  FProfile.ScummVMSpeechMute := chkSvmSpeechMute.Checked;
  if cbExtChipset <> nil then
  begin
    FProfile.VGAChipset := Trim(cbExtChipset.Text);
    FProfile.VideoRam := StrToIntDef(Trim(cbExtVideoRam.Text), 2048);
    FProfile.PixelShader := Trim(edtExtPixelShader.Text);
    FProfile.TextModeLines := StrToIntDef(Trim(cbExtTextMode.Text), 25);
    FProfile.InnovaEnabled := chkExtInnova.Checked;
    FProfile.InnovaRate := spinExtInnovaRate.Value;
    FProfile.InnovaBase := Trim(edtExtInnovaBase.Text);
    FProfile.InnovaQuality := spinExtInnovaQuality.Value;
    FProfile.PrinterEnabled := chkExtPrinter.Checked;
    FProfile.PrinterResolution := spinExtPrinterDPI.Value;
    FProfile.PaperWidth := spinExtPrinterW.Value;
    FProfile.PaperHeight := spinExtPrinterH.Value;
    FProfile.PrinterOutput := Trim(cbExtPrinterOut.Text);
    FProfile.PrinterMultipage := chkExtPrinterMulti.Checked;
    FProfile.NE2000Enabled := chkExtNE2000.Checked;
    FProfile.NE2000Base := Trim(edtExtNE2000Base.Text);
    FProfile.NE2000IRQ := spinExtNE2000IRQ.Value;
    FProfile.NE2000MAC := Trim(edtExtNE2000MAC.Text);
    FProfile.NE2000RealInterface := Trim(edtExtNE2000Real.Text);
  end;
  FProfile.Core := cbCore.Text;
  FProfile.Cycles := edtCycles.Text;
  FProfile.Memory := edtMemory.Text;
  FProfile.SBType := cbSBType.Text;
  FProfile.Autoexec := memoAutoexec.Text;
  if FPendingGameMD5 <> '' then FProfile.GameExeMD5 := FPendingGameMD5;
  if FPendingSetupMD5 <> '' then FProfile.SetupExeMD5 := FPendingSetupMD5;
  { baseline checksum for new profiles (oracle CreateGameCheckSum) }
  if FProfile.GameExeMD5 = '' then
    FProfile.GameExeMD5 := FileMD5Hex(FProfile.ResolvePath(FProfile.GameExe));
  if FProfile.SetupExeMD5 = '' then
    FProfile.SetupExeMD5 := FileMD5Hex(FProfile.ResolvePath(FProfile.SetupExe));
end;

function TProfileEditorForm.UsedLettersExcept(AExceptIndex: Integer): string;
var
  i, P1, P2: Integer;
  S: string;
begin
  Result := '';
  for i := 0 to lbMounts.Items.Count - 1 do
  begin
    if i = AExceptIndex then Continue;
    S := lbMounts.Items[i];
    P1 := Pos(';', S);
    if P1 = 0 then Continue;
    S := Copy(S, P1 + 1, MaxInt);
    P2 := Pos(';', S);
    if P2 = 0 then Continue;
    Result := Result + Trim(Copy(S, P2 + 1, Pos(';', Copy(S, P2 + 1, MaxInt)) - 1));
  end;
end;

procedure TProfileEditorForm.MountAddClick(Sender: TObject);
var
  NewMount: string;
begin
  if TProfileMountEditorForm.EditMount(Self, '', UsedLettersExcept(-1), NewMount) then
    lbMounts.Items.Add(NewMount);
end;

procedure TProfileEditorForm.MountEditClick(Sender: TObject);
var
  Edited: string;
begin
  if lbMounts.ItemIndex < 0 then Exit;
  if TProfileMountEditorForm.EditMount(Self, lbMounts.Items[lbMounts.ItemIndex],
    UsedLettersExcept(lbMounts.ItemIndex), Edited) then
    lbMounts.Items[lbMounts.ItemIndex] := Edited;
end;

procedure TProfileEditorForm.MountDeleteClick(Sender: TObject);
begin
  if lbMounts.ItemIndex >= 0 then
    lbMounts.Items.Delete(lbMounts.ItemIndex);
end;

procedure TProfileEditorForm.MountDeleteAllClick(Sender: TObject);
begin
  if lbMounts.Items.Count = 0 then Exit;
  if MessageDlg(LangStr('LazDFend', 'DeleteAllMounts', 'Delete all mounts?'), LangStr('ProfileEditorForm', 'Mounting.DeleteAllMessage', 'Do you really want to delete all drive records ?'),
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    lbMounts.Items.Clear;
end;

procedure TProfileEditorForm.btnOkClick(Sender: TObject);
begin
  SaveToProfile;
  ModalResult := mrOk;
end;

procedure TProfileEditorForm.BrowseIconClick(Sender: TObject);
var
  S: string;
begin
  { G4: Icon Manager (oracle editor browse path) instead of a raw
    file dialog }
  S := edtIcon.Text;
  if ShowIconManager(Self, S,
      ExtractFilePath(FProfile.ResolvePath(FProfile.DataDir))) then
    edtIcon.Text := S;
end;

procedure TProfileEditorForm.BrowseGameExeClick(Sender: TObject);
begin
  OpenDialogExe.FileName := edtGameExe.Text;
  if OpenDialogExe.Execute then edtGameExe.Text := OpenDialogExe.FileName;
end;

procedure TProfileEditorForm.BrowseSetupExeClick(Sender: TObject);
begin
  OpenDialogExe.FileName := edtSetupExe.Text;
  if OpenDialogExe.Execute then edtSetupExe.Text := OpenDialogExe.FileName;
end;

procedure TProfileEditorForm.BrowseDataDirClick(Sender: TObject);
begin
  SelectDirectoryDialog1.InitialDir := edtDataDir.Text;
  if SelectDirectoryDialog1.Execute then edtDataDir.Text := SelectDirectoryDialog1.FileName;
end;

procedure TProfileEditorForm.ExtraExeFilesClick(Sender: TObject);
var
  ExeFiles, Params: TStringList;
  i: Integer;
  WindowsMode: Boolean;
begin
  if FProfile = nil then Exit;
  WindowsMode := FPresetWindows or
    SameText(Trim(FProfile.ProfileMode), 'Windows');
  ExeFiles := TStringList.Create;
  Params := TStringList.Create;
  try
    for i := 0 to 49 do
      if Trim(FProfile.ExtraPrgFile[i]) <> '' then
      begin
        ExeFiles.Add(Trim(FProfile.ExtraPrgFile[i]));
        Params.Add(FProfile.ExtraPrgFileParameter[i]);
      end;
    if not ShowExtraExeEditDialog(Self, ExeFiles, Params, WindowsMode,
      edtGameExe.Text, edtSetupExe.Text) then Exit;
    for i := 0 to 49 do
    begin
      if (i < ExeFiles.Count) and (i < Params.Count) then
      begin
        FProfile.ExtraPrgFile[i] := ExeFiles[i];
        FProfile.ExtraPrgFileParameter[i] := Params[i];
      end
      else
      begin
        FProfile.ExtraPrgFile[i] := '';
        FProfile.ExtraPrgFileParameter[i] := '';
      end;
    end;
  finally
    ExeFiles.Free;
    Params.Free;
  end;
end;

end.
