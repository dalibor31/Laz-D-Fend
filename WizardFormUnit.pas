unit WizardFormUnit;

{ Wizard for adding a game - modeled after the original WizardForm
  with frames: WizardPrgFileFrame (program + setup + folders),
  WizardGameInfoFrame (name, genre, publisher, year, favorite, notes),
  WizardFinishFrame (summary + mounts).
  Here: 3 steps in a single form, auto-detection of the setup file in the same
  folder, mount C: is created from the program folder. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls, Buttons;

type
  TWizardForm = class(TForm)
    PanelHeader: TPanel;
    lblWizardTitle: TLabel;
    lblStep: TLabel;
    lblStepDesc: TLabel;
    lblGameExe: TLabel;
    edtGameExe: TEdit;
    btnBrowse: TBitBtn;
    lblSetupExe: TLabel;
    edtSetupExe: TEdit;
    btnBrowseSetup: TBitBtn;
    lblFolderInfo: TLabel;
    lblGameName: TLabel;
    edtGameName: TEdit;
    lblGenre: TLabel;
    cbGenre: TComboBox;
    lblDeveloper: TLabel;
    edtDeveloper: TEdit;
    lblPublisher: TLabel;
    edtPublisher: TEdit;
    lblYear: TLabel;
    edtYear: TEdit;
    chkFavorite: TCheckBox;
    lblNotes: TLabel;
    memoNotes: TMemo;
    memoSummary: TMemo;
    chkOpenEditor: TCheckBox;
    PanelButtons: TPanel;
    btnBack: TBitBtn;
    btnNext: TBitBtn;
    btnFinish: TBitBtn;
    btnCancel: TBitBtn;
    OpenDialogExe: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure btnNextClick(Sender: TObject);
    procedure btnBackClick(Sender: TObject);
    procedure btnFinishClick(Sender: TObject);
    procedure btnBrowseClick(Sender: TObject);
    procedure btnBrowseSetupClick(Sender: TObject);
  private
    FStep: Integer;
    FBtnInternet: TBitBtn;
    procedure InternetClick(Sender: TObject);
    procedure UpdateStep;
    procedure UpdateFolderInfo;
    function DetectedSetupFile: string;
  public
    procedure SetGameExe(const APath: string);
    function GameExeFile: string;
    function SetupExeFile: string;
    function GameName: string;
    function GameGenre: string;
    function GameDeveloper: string;
    function GamePublisher: string;
    function GameYear: Integer;
    function GameFavorite: Boolean;
    function GameNotes: string;
    function OpenEditorAfter: Boolean;
    { MainForm sets: parent of the Confs folder (BaseDir of the new profile);
      StoredCaptureDir: relative captures path when images are downloaded }
  public
    ProfilesBaseDir: string;
    StoredCaptureDir: string;
  end;

var
  WizardForm: TWizardForm;

implementation

uses
  DialogIconsUnit, PrgSetupUnit, DataReaderFormUnit, LanguageSetupUnit;

{$R *.lfm}

const
  SetupCandidates: array[0..4] of string = (
    'setup.exe', 'install.exe', 'setup.bat', 'install.bat', 'setup.com');

procedure TWizardForm.FormCreate(Sender: TObject);
begin
  { H1: labels from the language (oracle [WizardForm]/[GameSetup] keys;
    our 3-step flow is ours, StepTitles remain literals) }
  Caption := LangStr('WizardForm', 'Caption', 'Add game with wizard');
  lblWizardTitle.Caption := LangStr('LazDFend', 'WizardTitle', 'Add a new game');
  btnBrowse.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  btnBrowseSetup.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  btnFinish.Caption := LangStr('LazDFend', 'WizardButtonFinish', 'Finish');
  OpenDialogExe.Title := LangStr('Global', 'ChooseFile', 'Choose file');
  OpenDialogExe.Filter := LangStr('LazDFend', 'FilterExecutablesUpperAll',
    'Executable files (*.EXE;*.COM;*.BAT)|*.EXE;*.COM;*.BAT|All files (*.*)|*.*');
  lblGameExe.Caption := LangStr('ProfileEditorForm', 'GameEXE', 'Game executable:');
  lblSetupExe.Caption := LangStr('ProfileEditorForm', 'SetupEXE', 'Setup executable (optional):');
  lblGameName.Caption := LangStr('ProfileEditorForm', 'ProfileName', 'Name:');
  lblGenre.Caption := LangStr('GameSetup', 'Genre', 'Genre:');
  lblDeveloper.Caption := LangStr('GameSetup', 'Developer', 'Developer:');
  lblPublisher.Caption := LangStr('GameSetup', 'Publisher', 'Publisher:');
  lblYear.Caption := LangStr('GameSetup', 'Year', 'Year:');
  chkFavorite.Caption := LangStr('Menu', 'Profile.MarkAsFavorite', 'Mark as favorite');
  lblNotes.Caption := LangStr('GameSetup', 'Notes', 'Notes:');
  chkOpenEditor.Caption := LangStr('WizardForm', 'OpenProfileEditor',
    'Open profile editor after finishing the wizard');
  btnBack.Caption := LangStr('WizardForm', 'Button.Previous', '< Back');
  btnNext.Caption := LangStr('WizardForm', 'Button.Next', 'Next >');
  btnCancel.Caption := LangStr('Global', 'Cancel', 'Cancel');
  SetBtnGlyph(btnBack, 'resultset_previous.gif');
  SetBtnGlyph(btnNext, 'resultset_next.gif');
  SetBtnGlyph(btnFinish, 'accept.gif');
  SetBtnGlyph(btnCancel, 'door_in.gif');
  SetBtnGlyph(btnBrowse, 'folder_page.gif');
  SetBtnGlyph(btnBrowseSetup, 'folder_page.gif');
  FStep := 0;
  UpdateStep;
end;

function TWizardForm.DetectedSetupFile: string;
var
  Rec: TSearchRec;
  Folder, LowerName: string;
  i: Integer;
  Found: string;
begin
  Result := '';
  Folder := ExtractFilePath(Trim(edtGameExe.Text));
  if Folder = '' then Exit;
  Found := '';
  if FindFirst(Folder + '*.*', faAnyFile, Rec) = 0 then
  begin
    repeat
      if (Rec.Attr and faDirectory) = 0 then
      begin
        LowerName := LowerCase(Rec.Name);
        for i := 0 to High(SetupCandidates) do
          if LowerName = SetupCandidates[i] then
          begin
            Found := Rec.Name;
            Break;
          end;
      end;
    until (FindNext(Rec) <> 0) or (Found <> '');
    FindClose(Rec);
  end;
  Result := Found;
end;

procedure TWizardForm.UpdateFolderInfo;
var
  Folder, SetupName: string;
begin
  Folder := ExtractFilePath(Trim(edtGameExe.Text));
  if Folder = '' then
  begin
    lblFolderInfo.Caption := LangStr('LazDFend', 'NoFileChosenYet', 'No file chosen yet.');
    Exit;
  end;
  SetupName := DetectedSetupFile;
  lblFolderInfo.Caption := Format(LangStr('LazDFend', 'Folder', 'Folder: %s'), [Folder]);
  if SetupName <> '' then
    lblFolderInfo.Caption := Format(LangStr('LazDFend', 'SetupProgramFoundInTheSameFolder', '%s[13][10]Setup program found in the same folder: %s'), [lblFolderInfo.Caption, SetupName])
  else
    lblFolderInfo.Caption := Format(LangStr('LazDFend', 'NoSetupProgramFoundInThisFolder', '%s[13][10]No setup program found in this folder.'), [lblFolderInfo.Caption]);
end;

procedure TWizardForm.InternetClick(Sender: TObject);
var
  NM, GN, DV, PB, YR, NT, CaptureDir, AbsBase: string;
begin
  AbsBase := ProfilesBaseDir;
  if AbsBase = '' then AbsBase := FindProgramDir;
  StoredCaptureDir := '.\Capture\' + Trim(edtGameName.Text) + '\';
  CaptureDir := MakeAbsPath(StoredCaptureDir, AbsBase);
  if ShowTGDBDataReader(Self, Trim(edtGameName.Text), CaptureDir,
      NM, GN, DV, PB, YR, NT) then
  begin
    if NM <> '' then edtGameName.Text := NM;
    if GN <> '' then cbGenre.Text := GN;
    if DV <> '' then edtDeveloper.Text := DV;
    if PB <> '' then edtPublisher.Text := PB;
    if YR <> '' then edtYear.Text := YR;
    if NT <> '' then memoNotes.Text := NT;
    StoredCaptureDir := '.\Capture\' + Trim(edtGameName.Text) + '\';
  end
  else
    StoredCaptureDir := '';
end;

procedure TWizardForm.UpdateStep;
var
  IsStep0, IsStep1, IsStep2: Boolean;
begin
  IsStep0 := FStep = 0;
  IsStep1 := FStep = 1;
  IsStep2 := FStep = 2;
  case FStep of
    0: begin
      lblStep.Caption := LangStr('LazDFend', 'WizardStep1Title', '1. Program file');
      lblStepDesc.Caption := LangStr('LazDFend', 'WizardStep1Desc',
        'Choose the main executable file of the game (EXE, COM or BAT). The setup program in the same folder is detected automatically.');
    end;
    1: begin
      lblStep.Caption := LangStr('LazDFend', 'WizardStep2Title', '2. Game information');
      lblStepDesc.Caption := LangStr('LazDFend', 'WizardStep2Desc',
        'Enter information about the game. This is shown in the games list.');
    end;
  else
    begin
      lblStep.Caption := LangStr('LazDFend', 'WizardStep3Title', '3. Finish');
      lblStepDesc.Caption := LangStr('LazDFend', 'WizardStep3Desc',
        'Check the summary. Click Finish to create the profile. Settings can be changed later in the profile editor.');
    end;
  end;
  btnBack.Enabled := FStep > 0;
  btnNext.Enabled := FStep < 2;
  btnFinish.Enabled := IsStep2;

  lblGameExe.Visible := IsStep0;
  edtGameExe.Visible := IsStep0;
  btnBrowse.Visible := IsStep0;
  lblSetupExe.Visible := IsStep0;
  edtSetupExe.Visible := IsStep0;
  btnBrowseSetup.Visible := IsStep0;
  lblFolderInfo.Visible := IsStep0;

  if FBtnInternet <> nil then FBtnInternet.Visible := IsStep1;
  lblGameName.Visible := IsStep1;
  edtGameName.Visible := IsStep1;
  lblGenre.Visible := IsStep1;
  cbGenre.Visible := IsStep1;
  lblDeveloper.Visible := IsStep1;
  edtDeveloper.Visible := IsStep1;
  lblPublisher.Visible := IsStep1;
  edtPublisher.Visible := IsStep1;
  lblYear.Visible := IsStep1;
  edtYear.Visible := IsStep1;
  chkFavorite.Visible := IsStep1;
  lblNotes.Visible := IsStep1;
  memoNotes.Visible := IsStep1;

  memoSummary.Visible := IsStep2;
  chkOpenEditor.Visible := IsStep2;
  if IsStep2 then
  begin
    memoSummary.Clear;
    memoSummary.Lines.Add('Name: ' + edtGameName.Text);
    if cbGenre.Text <> '' then memoSummary.Lines.Add('Genre: ' + cbGenre.Text);
    if edtDeveloper.Text <> '' then memoSummary.Lines.Add('Developer: ' + edtDeveloper.Text);
    if edtPublisher.Text <> '' then memoSummary.Lines.Add('Publisher: ' + edtPublisher.Text);
    if edtYear.Text <> '' then memoSummary.Lines.Add('Year: ' + edtYear.Text);
    memoSummary.Lines.Add('');
    memoSummary.Lines.Add('Program: ' + edtGameExe.Text);
    if edtSetupExe.Text <> '' then
      memoSummary.Lines.Add('Setup: ' + edtSetupExe.Text);
    memoSummary.Lines.Add('');
    memoSummary.Lines.Add('Mount to be created:');
    memoSummary.Lines.Add('mount C "' + ExtractFilePath(Trim(edtGameExe.Text)) + '"');
  end;
end;

procedure TWizardForm.btnNextClick(Sender: TObject);
begin
  if (FStep = 0) and (Trim(edtGameExe.Text) = '') then
  begin
    ShowMessage(LangStr('LazDFend', 'PleaseChooseTheMainExecutableFileOf', 'Please choose the main executable file of the game first.'));
    Exit;
  end;
  if FStep < 2 then
  begin
    Inc(FStep);
    UpdateStep;
  end;
end;

procedure TWizardForm.btnBackClick(Sender: TObject);
begin
  if FStep > 0 then
  begin
    Dec(FStep);
    UpdateStep;
  end;
end;

procedure TWizardForm.btnFinishClick(Sender: TObject);
begin
  if Trim(edtGameExe.Text) = '' then
  begin
    ShowMessage(LangStr('LazDFend', 'PleaseChooseTheMainExecutableFileOf', 'Please choose the main executable file of the game first.'));
    Exit;
  end;
  ModalResult := mrOk;
end;

procedure TWizardForm.SetGameExe(const APath: string);
begin
  edtGameExe.Text := APath;
  if edtGameName.Text = '' then
    edtGameName.Text := ChangeFileExt(ExtractFileName(APath), '');
  if Trim(edtSetupExe.Text) = '' then
    edtSetupExe.Text := DetectedSetupFile;
  UpdateFolderInfo;
end;

procedure TWizardForm.btnBrowseClick(Sender: TObject);
begin
  if OpenDialogExe.Execute then
    SetGameExe(OpenDialogExe.FileName);
end;

procedure TWizardForm.btnBrowseSetupClick(Sender: TObject);
begin
  if OpenDialogExe.Execute then
    edtSetupExe.Text := OpenDialogExe.FileName;
end;

function TWizardForm.GameExeFile: string;
begin
  Result := Trim(edtGameExe.Text);
end;

function TWizardForm.SetupExeFile: string;
begin
  Result := Trim(edtSetupExe.Text);
  if Result = '' then Result := DetectedSetupFile;
  if (Result <> '') and (Pos(PathDelim, Result) = 0) and (Pos('/', Result) = 0) then
    Result := ExtractFilePath(Trim(edtGameExe.Text)) + Result;
end;

function TWizardForm.GameName: string;
begin
  Result := Trim(edtGameName.Text);
end;

function TWizardForm.GameGenre: string;
begin
  Result := Trim(cbGenre.Text);
end;

function TWizardForm.GameDeveloper: string;
begin
  Result := Trim(edtDeveloper.Text);
end;

function TWizardForm.GamePublisher: string;
begin
  Result := Trim(edtPublisher.Text);
end;

function TWizardForm.GameYear: Integer;
begin
  Result := StrToIntDef(Trim(edtYear.Text), 0);
end;

function TWizardForm.GameFavorite: Boolean;
begin
  Result := chkFavorite.Checked;
end;

function TWizardForm.GameNotes: string;
begin
  Result := memoNotes.Text;
end;

function TWizardForm.OpenEditorAfter: Boolean;
begin
  Result := chkOpenEditor.Checked;
end;

end.
