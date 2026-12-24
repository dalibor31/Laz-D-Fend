unit FirstRunWizardFormUnit;

{ First run wizard - counterpart of oracle FirstRunWizardFormUnit
  (ShowFirstRunWizardDialog), adapted to our model:
  DOSBox (bundled/custom), DOSBox language (DOSBoxLang/*.lng),
  auto-update checkbox. The program language combo is a disabled
  placeholder until Phase H (language) arrives.
  The form is built in code, like DataReaderForm. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons;

type
  TFirstRunWizardForm = class(TForm)
  private
    FProgLangCombo: TComboBox;
    FDOSBoxCombo: TComboBox;
    FDOSBoxEdit: TEdit;
    FDOSBoxBrowse: TBitBtn;
    FDOSBoxLangCombo: TComboBox;
    FUpdatesChk: TCheckBox;
    FDOSBoxLangFiles: TStringList;
    FProgLangFiles: TStringList; // parallel to combo items ('' = default)
    procedure BuildUI;
    procedure DOSBoxComboChange(Sender: TObject);
    procedure DOSBoxBrowseClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
    procedure FillProgramLanguages;
    procedure FillDOSBoxLanguages;
    procedure ApplySettings;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function Execute: Boolean;
  end;

function ShowFirstRunWizardDialog(AOwner: TComponent): Boolean;

implementation

uses
  PrgSetupUnit, DosBoxUnit, DialogIconsUnit, LanguageSetupUnit;

constructor TFirstRunWizardForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('FirstRunWizard', 'Caption', 'First run');
  Width := 560;
  Height := 360;
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  FDOSBoxLangFiles := TStringList.Create;
  FProgLangFiles := TStringList.Create;
  BuildUI;
end;

destructor TFirstRunWizardForm.Destroy;
begin
  FDOSBoxLangFiles.Free;
  FProgLangFiles.Free;
  inherited Destroy;
end;

procedure TFirstRunWizardForm.BuildUI;

  function MkLabel(const ACaption: string; ATop: Integer;
    ABold: Boolean = False): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := Self;
    Result.Left := 12;
    Result.Top := ATop;
    Result.Caption := ACaption;
    if ABold then
      Result.Font.Style := [fsBold];
  end;

  function MkBtn(const ACaption, AGif: string; ALeft: Integer;
    AHandler: TNotifyEvent): TBitBtn;
  begin
    Result := TBitBtn.Create(Self);
    Result.Parent := Self;
    Result.Left := ALeft;
    Result.Top := 300;
    Result.Width := 110;
    Result.Height := 28;
    Result.Caption := ACaption;
    SetBtnGlyph(Result, AGif);
    Result.OnClick := AHandler;
  end;

var
  Lbl: TLabel;
begin
  Lbl := MkLabel(LangStr('LazDFend', 'FirstRunWizardWelcome',
    'Welcome! Please check the basic settings for first use.'), 12);
  Lbl.Width := 530;
  Lbl.WordWrap := True;

  MkLabel(LangStr('FirstRunWizard', 'ProgramLanguage', 'Program language:'), 48, True);
  FProgLangCombo := TComboBox.Create(Self);
  FProgLangCombo.Parent := Self;
  FProgLangCombo.Left := 12;
  FProgLangCombo.Top := 66;
  FProgLangCombo.Width := 380;
  FProgLangCombo.Height := 26;
  FProgLangCombo.Style := csDropDownList;
  FillProgramLanguages;

  MkLabel(LangStr('FirstRunWizard', 'DOSBoxFolder', 'DOSBox:'), 118, True);
  FDOSBoxCombo := TComboBox.Create(Self);
  FDOSBoxCombo.Parent := Self;
  FDOSBoxCombo.Left := 12;
  FDOSBoxCombo.Top := 136;
  FDOSBoxCombo.Width := 380;
  FDOSBoxCombo.Height := 26;
  FDOSBoxCombo.Style := csDropDownList;
  FDOSBoxCombo.Items.Add(LangStr('LazDFend', 'FirstRunWizardBundledDOSBox',
    'Bundled DOSBox (DOSBoxStaging)'));
  FDOSBoxCombo.Items.Add(LangStr('LazDFend', 'FirstRunWizardCustomDOSBox',
    'Custom DOSBox folder...'));
  FDOSBoxCombo.OnChange := @DOSBoxComboChange;

  FDOSBoxEdit := TEdit.Create(Self);
  FDOSBoxEdit.Parent := Self;
  FDOSBoxEdit.Left := 12;
  FDOSBoxEdit.Top := 166;
  FDOSBoxEdit.Width := 460;
  FDOSBoxEdit.Height := 26;

  FDOSBoxBrowse := TBitBtn.Create(Self);
  FDOSBoxBrowse.Parent := Self;
  FDOSBoxBrowse.Left := 478;
  FDOSBoxBrowse.Top := 164;
  FDOSBoxBrowse.Width := 36;
  FDOSBoxBrowse.Height := 28;
  FDOSBoxBrowse.Caption := '...';
  FDOSBoxBrowse.OnClick := @DOSBoxBrowseClick;

  MkLabel(LangStr('FirstRunWizard', 'DOSBoxLanguage', 'DOSBox language:'), 200, True);
  FDOSBoxLangCombo := TComboBox.Create(Self);
  FDOSBoxLangCombo.Parent := Self;
  FDOSBoxLangCombo.Left := 12;
  FDOSBoxLangCombo.Top := 218;
  FDOSBoxLangCombo.Width := 380;
  FDOSBoxLangCombo.Height := 26;
  FDOSBoxLangCombo.Style := csDropDownList;

  FUpdatesChk := TCheckBox.Create(Self);
  FUpdatesChk.Parent := Self;
  FUpdatesChk.Left := 12;
  FUpdatesChk.Top := 254;
  FUpdatesChk.Width := 460;
  FUpdatesChk.Height := 22;
  FUpdatesChk.Caption := LangStr('FirstRunWizard', 'AutoUpdate', 'Check for updates automatically');
  FUpdatesChk.Checked := True;

  MkBtn(LangStr('Global', 'OK', 'OK'), 'accept.gif', 328, @OkClick);
  MkBtn(LangStr('Global', 'Cancel', 'Cancel'), 'door_in.gif', 444, @CancelClick);
end;

procedure TFirstRunWizardForm.DOSBoxComboChange(Sender: TObject);
var
  Custom: Boolean;
begin
  Custom := FDOSBoxCombo.ItemIndex = 1;
  FDOSBoxEdit.Enabled := Custom;
  FDOSBoxBrowse.Enabled := Custom;
end;

procedure TFirstRunWizardForm.DOSBoxBrowseClick(Sender: TObject);
var
  Dlg: TSelectDirectoryDialog;
begin
  Dlg := TSelectDirectoryDialog.Create(Self);
  try
    Dlg.Title := LangStr('SetupForm', 'DOSBoxDir', 'DOSBox folder');
    Dlg.InitialDir := FDOSBoxEdit.Text;
    if Dlg.Execute then
      FDOSBoxEdit.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TFirstRunWizardForm.FillDOSBoxLanguages;
var
  Rec: TSearchRec;
  Dir, LangFile: string;
  i: Integer;
begin
  FDOSBoxLangCombo.Items.Clear;
  FDOSBoxLangFiles.Clear;
  FDOSBoxLangCombo.Items.Add('(' + LangStr('Global', 'Default', 'Default') + ')');
  FDOSBoxLangFiles.Add('');
  Dir := IncludeTrailingPathDelimiter(FindProgramDir) + 'DOSBoxLang' + PathDelim;
  if FindFirst(Dir + '*.lng', faAnyFile, Rec) = 0 then
  try
    repeat
      if (Rec.Attr and faDirectory) = 0 then
      begin
        FDOSBoxLangCombo.Items.Add(ChangeFileExt(Rec.Name, ''));
        FDOSBoxLangFiles.Add(Rec.Name);
      end;
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
  LangFile := '';
  if (PrgSetup <> nil) and (PrgSetup.DOSBoxSettingsCount > 0) then
    LangFile := PrgSetup.DOSBoxSettings[0].LanguageFile;
  FDOSBoxLangCombo.ItemIndex := 0;
  for i := 0 to FDOSBoxLangFiles.Count - 1 do
    if SameText(FDOSBoxLangFiles[i], LangFile) then
    begin
      FDOSBoxLangCombo.ItemIndex := i;
      Break;
    end;
  if LangFile = '' then
    for i := 0 to FDOSBoxLangFiles.Count - 1 do
      if SameText(FDOSBoxLangFiles[i], 'English.lng') then
      begin
        FDOSBoxLangCombo.ItemIndex := i;
        Break;
      end;
end;

procedure TFirstRunWizardForm.ApplySettings;
var
  LangFile: string;
begin
  if PrgSetup = nil then Exit;
  { oracle FormClose semantics }
  if (FProgLangCombo.ItemIndex >= 0) and
     (FProgLangCombo.ItemIndex < FProgLangFiles.Count) then
    PrgSetup.LanguageFile := FProgLangFiles[FProgLangCombo.ItemIndex];
  if FDOSBoxCombo.ItemIndex = 1 then
    PrgSetup.DOSBoxLocation := Trim(FDOSBoxEdit.Text)
  else
    PrgSetup.DOSBoxLocation := '';
  LangFile := '';
  if (FDOSBoxLangCombo.ItemIndex >= 0) and
     (FDOSBoxLangCombo.ItemIndex < FDOSBoxLangFiles.Count) then
    LangFile := FDOSBoxLangFiles[FDOSBoxLangCombo.ItemIndex];
  if PrgSetup.DOSBoxSettingsCount > 0 then
    PrgSetup.DOSBoxSettings[0].LanguageFile := LangFile;
  PrgSetup.VersionSpecificUpdateCheck := True;
  if FUpdatesChk.Checked then
  begin
    PrgSetup.CheckForUpdates := 1;
    PrgSetup.DataReaderCheckForUpdates := 2;
  end
  else
  begin
    PrgSetup.CheckForUpdates := 0;
    PrgSetup.DataReaderCheckForUpdates := 0;
  end;
  PrgSetup.PackageListsCheckForUpdates := 0;
  PrgSetup.CheatsDBCheckForUpdates := 0;
end;

procedure TFirstRunWizardForm.OkClick(Sender: TObject);
begin
  ApplySettings;
  ModalResult := mrOk;
end;

procedure TFirstRunWizardForm.CancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

procedure TFirstRunWizardForm.FillProgramLanguages;
var
  i, Idx: Integer;
begin
  FProgLangFiles.Free;
  FProgLangFiles := LangListFiles;
  FProgLangCombo.Items.Clear;
  for i := 0 to FProgLangFiles.Count - 1 do
    FProgLangCombo.Items.Add(LangDisplayName(FProgLangFiles[i]));
  Idx := FProgLangFiles.IndexOf(LangCurrentFile);
  if (PrgSetup <> nil) and PrgSetup.FirstRun and
     SameText(LangCurrentFile, 'English.ini') then
    Idx := FProgLangFiles.IndexOf(LangDetectSystemFile);
  if Idx < 0 then Idx := FProgLangFiles.IndexOf('English.ini');
  if Idx < 0 then Idx := 0;
  if FProgLangFiles.Count > 0 then
    FProgLangCombo.ItemIndex := Idx;
end;

function TFirstRunWizardForm.Execute: Boolean;
var
  Bundled, Found: string;
  i: Integer;
begin
  FillDOSBoxLanguages;
  { DOSBox selection: bundled if it exists, otherwise system/custom }
  FDOSBoxEdit.Text := '';
  FDOSBoxCombo.ItemIndex := 0;
  if PrgSetup <> nil then
  begin
    if Trim(PrgSetup.DOSBoxLocation) <> '' then
    begin
      FDOSBoxCombo.ItemIndex := 1;
      FDOSBoxEdit.Text := PrgSetup.DOSBoxLocation;
    end
    else
    begin
      Bundled := BundledDOSBoxPath;
      Found := FindDOSBox;
      if (Bundled = '') and (Found <> '') then
      begin
        FDOSBoxCombo.ItemIndex := 1;
        FDOSBoxEdit.Text := ExtractFilePath(Found);
      end
      else if Bundled <> '' then
        FDOSBoxEdit.Text := IncludeTrailingPathDelimiter(
          ExpandFileName(ExtractFilePath(Bundled)));
    end;
  end;
  DOSBoxComboChange(Self);
  Result := ShowModal = mrOk;
end;

function ShowFirstRunWizardDialog(AOwner: TComponent): Boolean;
var
  F: TFirstRunWizardForm;
begin
  F := TFirstRunWizardForm.Create(AOwner);
  try
    Result := F.Execute;
  finally
    F.Free;
  end;
end;

end.
