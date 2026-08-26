unit ProfileEditorFormUnit;

{ Editor profila - po ugledu na originalni ModernProfileEditorForm
  (778x574, tabovi: GameInfo / Directory / DOSBox / Hardware...).
  UI faza: tabovi i polja po originalu; Load/Save mapira na TGameProfile. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, GameProfileUnit;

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
    btnBrowseGameExe: TButton;
    lblGameParams: TLabel;
    edtGameParams: TEdit;
    lblSetupExe: TLabel;
    edtSetupExe: TEdit;
    btnBrowseSetupExe: TButton;
    lblDataDir: TLabel;
    edtDataDir: TEdit;
    btnBrowseDataDir: TButton;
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
    PanelButtons: TPanel;
    btnOk: TButton;
    btnCancel: TButton;
    OpenDialogExe: TOpenDialog;
    SelectDirectoryDialog1: TSelectDirectoryDialog;
    procedure FormShow(Sender: TObject);
    procedure btnOkClick(Sender: TObject);
    procedure BrowseGameExeClick(Sender: TObject);
    procedure BrowseSetupExeClick(Sender: TObject);
    procedure BrowseDataDirClick(Sender: TObject);
  private
    FProfile: TGameProfile;
    procedure LoadFromProfile;
    procedure SaveToProfile;
  public
    property Profile: TGameProfile read FProfile write FProfile;
  end;

var
  ProfileEditorForm: TProfileEditorForm;

implementation

{$R *.lfm}

procedure TProfileEditorForm.FormShow(Sender: TObject);
begin
  if FProfile <> nil then LoadFromProfile;
end;

procedure TProfileEditorForm.LoadFromProfile;
begin
  edtName.Text := FProfile.Name;
  cbGenre.Text := FProfile.Genre;
  edtDeveloper.Text := FProfile.Developer;
  edtPublisher.Text := FProfile.Publisher;
  if FProfile.Year > 0 then edtYear.Text := IntToStr(FProfile.Year) else edtYear.Text := '';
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
  edtCaptureDir.Text := FProfile.CaptureDir;
  chkFullscreen.Checked := FProfile.Fullscreen;
  cbWindowRes.Text := FProfile.WindowResolution;
  cbFullscreenRes.Text := FProfile.FullscreenResolution;
  cbOutput.Text := FProfile.Output;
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
  FProfile.Favorite := chkFavorite.Checked;
  FProfile.Notes := memoNotes.Text;
  FProfile.GameExe := edtGameExe.Text;
  FProfile.GameParameters := edtGameParams.Text;
  FProfile.SetupExe := edtSetupExe.Text;
  FProfile.DataDir := edtDataDir.Text;
  if FProfile.Mounts.Count > 0 then
  begin
    // azuriraj path prvi mount linije, ostatak tokena ostaje kako je bio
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
  FProfile.Core := cbCore.Text;
  FProfile.Cycles := edtCycles.Text;
  FProfile.Memory := edtMemory.Text;
  FProfile.SBType := cbSBType.Text;
  FProfile.Autoexec := memoAutoexec.Text;
end;

procedure TProfileEditorForm.btnOkClick(Sender: TObject);
begin
  SaveToProfile;
  ModalResult := mrOk;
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
