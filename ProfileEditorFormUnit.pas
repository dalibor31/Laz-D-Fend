unit ProfileEditorFormUnit;

{ Editor profila - po ugledu na originalni ModernProfileEditorForm
  (778x574, tabovi: GameInfo / Directory / DOSBox / Hardware...).
  UI faza: tabovi i polja po originalu; Load/Save mapira na TGameProfile. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, Buttons, GameProfileUnit;

type
  TProfileEditorForm = class(TForm)
    PageControl1: TPageControl;
    TabGameInfo: TTabSheet;
    TabProgram: TTabSheet;
    TabDOSBox: TTabSheet;
    TabSound: TTabSheet;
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
    lblDataDir: TLabel;
    edtDataDir: TEdit;
    btnBrowseDataDir: TBitBtn;
    lblCaptureDir: TLabel;
    edtCaptureDir: TEdit;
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
    OpenDialogExe: TOpenDialog;
    OpenDialogIcon: TOpenDialog;
    SelectDirectoryDialog1: TSelectDirectoryDialog;
    procedure FormShow(Sender: TObject);
    procedure btnOkClick(Sender: TObject);
    procedure BrowseIconClick(Sender: TObject);
    procedure BrowseGameExeClick(Sender: TObject);
    procedure BrowseSetupExeClick(Sender: TObject);
    procedure BrowseDataDirClick(Sender: TObject);
    procedure MountAddClick(Sender: TObject);
    procedure MountEditClick(Sender: TObject);
    procedure MountDeleteClick(Sender: TObject);
    procedure MountDeleteAllClick(Sender: TObject);
  private
    FProfile: TGameProfile;
    FDataDirAtLoad: string;
    FPendingGameMD5: string;
    FPendingSetupMD5: string;
    FMachineCombo: TComboBox;
    FVoodooCheck: TCheckBox;
    FKeyboardCombo: TComboBox;
    FCodepageCombo: TComboBox;
    procedure InternetClick(Sender: TObject);
    function UsedLettersExcept(AExceptIndex: Integer): string;
    procedure LoadFromProfile;
    procedure SaveToProfile;
  public
    property Profile: TGameProfile read FProfile write FProfile;
  end;

var
  ProfileEditorForm: TProfileEditorForm;

implementation

uses
  DialogIconsUnit, DosBoxUnit,
  PrgSetupUnit, DataReaderFormUnit,
  ProfileMountEditorFormUnit;

{$R *.lfm}

procedure TProfileEditorForm.InternetClick(Sender: TObject);
var
  NM, GN, DV, PB, YR, NT, CaptureDir, AbsBase, StoredCapture: string;
begin
  CaptureDir := '';
  StoredCapture := '';
  if (FProfile <> nil) and (Trim(FProfile.CaptureDir) <> '') then
    CaptureDir := FProfile.ResolvePath(FProfile.CaptureDir);
  if CaptureDir = '' then
  begin
    { novi profil / prazan captures: skidaj u Capture\<Ime>\ ispod
      BaseDir profila (kao oracle profili) i upisi tu relativnu putanju
      u edtCaptureDir, da se slike poslije vide u Screenshots tabu }
    AbsBase := '';
    if FProfile <> nil then AbsBase := FProfile.BaseDir;
    if AbsBase = '' then AbsBase := FindProgramDir;
    StoredCapture := '.\Capture\' + Trim(edtName.Text) + '\';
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
      edtCaptureDir.Text := '.\Capture\' + Trim(edtName.Text) + '\';
  end;
end;

{ Oracle FormShow selekcija (logika u GameProfileUnit.ComboIndexForValue) }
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

procedure TProfileEditorForm.FormShow(Sender: TObject);
var
  B: TBitBtn;
  Lbl: TLabel;
  StoredTmp, ActualTmp: string;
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
    B.Caption := 'Internet...';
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
    Lbl.Top := 290;
    Lbl.Caption := 'Machine:';
    FMachineCombo := TComboBox.Create(Self);
    FMachineCombo.Name := 'cbMachineEdit';
    FMachineCombo.Parent := TabDOSBox;
    FMachineCombo.Left := 205;
    FMachineCombo.Top := 286;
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
    FVoodooCheck.Top := 326;
    FVoodooCheck.Width := 360;
    FVoodooCheck.Caption := 'Enable 3dfx Voodoo (GLQuake/MiniGL games)';
    Lbl := TLabel.Create(Self);
    Lbl.Name := 'lblKeyboardEdit';
    Lbl.Parent := TabDOSBox;
    Lbl.Left := 16;
    Lbl.Top := 364;
    Lbl.Caption := 'Keyboard layout:';
    FKeyboardCombo := TComboBox.Create(Self);
    FKeyboardCombo.Name := 'cbKeyboardEdit';
    FKeyboardCombo.Parent := TabDOSBox;
    FKeyboardCombo.Left := 205;
    FKeyboardCombo.Top := 360;
    FKeyboardCombo.Width := 300;
    FKeyboardCombo.Style := csDropDown;
    SplitCommaList(DefaultValuesKeyboardLayout, FKeyboardCombo.Items);
    Lbl := TLabel.Create(Self);
    Lbl.Name := 'lblCodepageEdit';
    Lbl.Parent := TabDOSBox;
    Lbl.Left := 16;
    Lbl.Top := 396;
    Lbl.Caption := 'Codepage:';
    FCodepageCombo := TComboBox.Create(Self);
    FCodepageCombo.Name := 'cbCodepageEdit';
    FCodepageCombo.Parent := TabDOSBox;
    FCodepageCombo.Left := 205;
    FCodepageCombo.Top := 392;
    FCodepageCombo.Width := 300;
    FCodepageCombo.Style := csDropDown;
    SplitCommaList(DefaultValuesCodepage, FCodepageCombo.Items);
  end
  else
  begin
    FMachineCombo := TComboBox(FindComponent('cbMachineEdit'));
    FVoodooCheck := TCheckBox(FindComponent('chkVoodooEdit'));
    FKeyboardCombo := TComboBox(FindComponent('cbKeyboardEdit'));
    FCodepageCombo := TComboBox(FindComponent('cbCodepageEdit'));
  end;
  if FProfile <> nil then LoadFromProfile;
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
  edtDataDir.Text := FProfile.DataDir;
  if (edtDataDir.Text = '') and (FProfile.Mounts.Count > 0) then
  begin
    // importovani profili nose mount liniju (kao original), prikazi njen path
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
  FProfile.Mounts.Assign(lbMounts.Items);
  FProfile.DataDir := edtDataDir.Text;
  if (edtDataDir.Text <> FDataDirAtLoad) and (FProfile.Mounts.Count > 0) then
  begin
    // DataDir polje je mijenjano: azuriraj path prve mount linije,
    // ostatak tokena ostaje kako je bio (mount editovanje ima prednost
    // kad DataDir nije diran)
    if Pos(';', FProfile.Mounts[0]) > 0 then
      FProfile.Mounts[0] := edtDataDir.Text + Copy(FProfile.Mounts[0], Pos(';', FProfile.Mounts[0]), MaxInt)
    else
      FProfile.Mounts[0] := edtDataDir.Text + ';Drive;C;false;';
  end;
  FProfile.CaptureDir := edtCaptureDir.Text;
  FProfile.Fullscreen := chkFullscreen.Checked;
  FProfile.WindowResolution := cbWindowRes.Text;
  FProfile.FullscreenResolution := cbFullscreenRes.Text;
  FProfile.Output := cbOutput.Text;
  if FMachineCombo <> nil then FProfile.Machine := Trim(FMachineCombo.Text);
  if FVoodooCheck <> nil then FProfile.GlideEnabled := FVoodooCheck.Checked;
  if FKeyboardCombo <> nil then FProfile.KeyboardLayout := Trim(FKeyboardCombo.Text);
  if FCodepageCombo <> nil then FProfile.Codepage := Trim(FCodepageCombo.Text);
  FProfile.Core := cbCore.Text;
  FProfile.Cycles := edtCycles.Text;
  FProfile.Memory := edtMemory.Text;
  FProfile.SBType := cbSBType.Text;
  FProfile.Autoexec := memoAutoexec.Text;
  if FPendingGameMD5 <> '' then FProfile.GameExeMD5 := FPendingGameMD5;
  if FPendingSetupMD5 <> '' then FProfile.SetupExeMD5 := FPendingSetupMD5;
  { baseline checksum za nove profile (oracle CreateGameCheckSum) }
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
  if MessageDlg('Delete all mounts?', 'Do you really want to delete all drive records ?',
    mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    lbMounts.Items.Clear;
end;

procedure TProfileEditorForm.btnOkClick(Sender: TObject);
begin
  SaveToProfile;
  ModalResult := mrOk;
end;

procedure TProfileEditorForm.BrowseIconClick(Sender: TObject);
begin
  OpenDialogIcon.FileName := edtIcon.Text;
  if OpenDialogIcon.Execute then edtIcon.Text := OpenDialogIcon.FileName;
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

end.
