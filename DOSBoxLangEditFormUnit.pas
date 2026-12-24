unit DOSBoxLangEditFormUnit;

{ DOSBox language editor - counterpart of oracle DOSBoxLangStartFormUnit +
  DOSBoxLangEditFormUnit: selection of a new (from template) or existing
  .lng file and editor of :KEY entries in a memo field. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms;

function ShowDOSBoxLangStartDialog(AOwner: TComponent;
  var LoadFileName, SaveFileName: string): Boolean;
function ShowDOSBoxLangEditDialog(AOwner: TComponent;
  const ALoadDOSBoxLangFile, ASaveDOSBoxLangFile: string): Boolean;

implementation

uses
  Controls, Graphics, Dialogs, StdCtrls, Buttons, ExtCtrls,
  LanguageSetupUnit, PrgSetupUnit, DOSBoxLangTools, DialogIconsUnit,
  LclIntf, LCLType;

function NoAmp(const S: string): string;
begin
  Result := StringReplace(S, '&', '', [rfReplaceAll]);
end;

function OpenHelpLocal(const APageFile: string): Boolean;
var
  LangBase, HelpFolder, FileName: string;
begin
  LangBase := ChangeFileExt(ExtractFileName(LangCurrentFile), '');
  if LangBase = 'German' then HelpFolder := 'German' else HelpFolder := 'English';
  FileName := FindProgramDir + 'Help' + PathDelim + HelpFolder +
    PathDelim + APageFile;
  Result := False;
  if FileExists(FileName) then
    Result := OpenURL('file://' + StringReplace(FileName, ' ', '%20',
      [rfReplaceAll]));
end;

function SanitizeName(const S: string): string;
var
  i: Integer;
begin
  Result := Trim(S);
  for i := 1 to Length(Result) do
    if Result[i] in ['\', '/', ':', '*', '?', '"', '<', '>', '|'] then
      Result[i] := '_';
end;

type
  TDOSBoxLangStartForm = class(TForm)
  private
    FNewRadio, FEditRadio: TRadioButton;
    FNewNameEdit: TEdit;
    FNewCombo, FEditCombo: TComboBox;
    FSortedFiles: TStringList;
    procedure NewChange(Sender: TObject);
    procedure EditChange(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
  public
    LoadFileName, SaveFileName: string;
    NoFiles: Boolean;
    constructor Create(AOwner: TComponent);
    destructor Destroy; override;
  end;

constructor TDOSBoxLangStartForm.Create(AOwner: TComponent);
var
  Lbl: TLabel;
  Btn: TBitBtn;
  Names, Files, SortedNames: TStringList;
  i: Integer;
  Loc, CurLang: string;
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('DOSBoxLanguageEditor', 'Caption',
    'DOSBox language editor');
  BorderStyle := bsDialog;
  Position := poOwnerFormCenter;
  Width := 430;
  Height := 285;
  LoadFileName := '';
  SaveFileName := '';
  NoFiles := False;
  FSortedFiles := TStringList.Create;

  Names := TStringList.Create;
  Files := TStringList.Create;
  SortedNames := TStringList.Create;
  try
    Loc := '';
    if (PrgSetup <> nil) and (PrgSetup.DOSBoxSettingsCount > 0) then
      Loc := Trim(PrgSetup.DOSBoxSettings[0].Location);
    GetDOSBoxLangNamesAndFiles(Loc, Names, Files, False);
    if Names.Count = 0 then
    begin
      NoFiles := True;
      MessageDlg(LangStr('DOSBoxLanguageEditor', 'Start.NoFiles',
        'There is no DOSBox language file in the DOSBox program directory which could be edited or used as a template for a new language file.'),
        mtError, [mbOK], 0);
      Exit;
    end;
    for i := 0 to Names.Count - 1 do
      SortedNames.AddObject(Names[i], TObject(PtrInt(i)));
    SortedNames.CaseSensitive := False;
    SortedNames.Sort;

    FNewRadio := TRadioButton.Create(Self);
    FNewRadio.Parent := Self;
    FNewRadio.Left := 12;
    FNewRadio.Top := 12;
    FNewRadio.Width := 400;
    FNewRadio.Caption := LangStr('DOSBoxLanguageEditor', 'Start.New',
      'Start new DOSBox language file');
    FNewRadio.OnChange := @NewChange;

    Lbl := TLabel.Create(Self);
    Lbl.Parent := Self;
    Lbl.Left := 24;
    Lbl.Top := 40;
    Lbl.Caption := LangStr('DOSBoxLanguageEditor', 'Start.New.Name',
      'Filename (without extension)');
    FNewNameEdit := TEdit.Create(Self);
    FNewNameEdit.Parent := Self;
    FNewNameEdit.Left := 24;
    FNewNameEdit.Top := 60;
    FNewNameEdit.Width := 170;
    FNewNameEdit.Height := 26;
    FNewNameEdit.OnChange := @NewChange;

    Lbl := TLabel.Create(Self);
    Lbl.Parent := Self;
    Lbl.Left := 24;
    Lbl.Top := 94;
    Lbl.Caption := LangStr('DOSBoxLanguageEditor', 'Start.New.Template',
      'Language file to copy from');
    FNewCombo := TComboBox.Create(Self);
    FNewCombo.Parent := Self;
    FNewCombo.Left := 24;
    FNewCombo.Top := 114;
    FNewCombo.Width := 370;
    FNewCombo.Height := 26;
    FNewCombo.Style := csDropDownList;
    FNewCombo.OnChange := @NewChange;

    FEditRadio := TRadioButton.Create(Self);
    FEditRadio.Parent := Self;
    FEditRadio.Left := 12;
    FEditRadio.Top := 158;
    FEditRadio.Width := 400;
    FEditRadio.Caption := LangStr('DOSBoxLanguageEditor', 'Start.Edit',
      'Edit existing language file');
    FEditRadio.Checked := True;
    FEditRadio.OnChange := @EditChange;

    FEditCombo := TComboBox.Create(Self);
    FEditCombo.Parent := Self;
    FEditCombo.Left := 24;
    FEditCombo.Top := 180;
    FEditCombo.Width := 370;
    FEditCombo.Height := 26;
    FEditCombo.Style := csDropDownList;
    FEditCombo.OnChange := @EditChange;

    for i := 0 to SortedNames.Count - 1 do
    begin
      FNewCombo.Items.Add(SortedNames[i]);
      FEditCombo.Items.Add(SortedNames[i]);
      FSortedFiles.Add(Files[PtrInt(SortedNames.Objects[i])]);
    end;
    if FNewCombo.Items.Count > 0 then
    begin
      FNewCombo.ItemIndex := 0;
      FEditCombo.ItemIndex := 0;
    end;

    // preselect language configured for DOSBox-0
    CurLang := '';
    if (PrgSetup <> nil) and (PrgSetup.DOSBoxSettingsCount > 0) then
      CurLang := ExtractFileName(Trim(PrgSetup.DOSBoxSettings[0].LanguageFile));
    if CurLang <> '' then
      for i := 0 to FSortedFiles.Count - 1 do
        if SameText(ExtractFileName(FSortedFiles[i]), CurLang) then
        begin
          FEditCombo.ItemIndex := i;
          FNewCombo.ItemIndex := i;
          Break;
        end;

    Btn := TBitBtn.Create(Self);
    Btn.Parent := Self;
    Btn.Left := 12;
    Btn.Top := 230;
    Btn.Width := 100;
    Btn.Height := 30;
    Btn.Caption := LangStr('Global', 'OK', 'OK');
    Btn.OnClick := @OkClick;
    SetBtnGlyph(Btn, 'accept.gif');

    Btn := TBitBtn.Create(Self);
    Btn.Parent := Self;
    Btn.Left := 120;
    Btn.Top := 230;
    Btn.Width := 100;
    Btn.Height := 30;
    Btn.Caption := LangStr('Global', 'Cancel', 'Cancel');
    Btn.ModalResult := mrCancel;
    SetBtnGlyph(Btn, 'door_in.gif');

    Btn := TBitBtn.Create(Self);
    Btn.Parent := Self;
    Btn.Left := 228;
    Btn.Top := 230;
    Btn.Width := 100;
    Btn.Height := 30;
    Btn.Caption := LangStr('Global', 'Help', 'Help');
    Btn.OnClick := @HelpClick;
    SetBtnGlyph(Btn, 'icon_info.gif');

  finally
    SortedNames.Free;
    Files.Free;
    Names.Free;
  end;
  KeyPreview := True;
end;

destructor TDOSBoxLangStartForm.Destroy;
begin
  FSortedFiles.Free;
  inherited Destroy;
end;

procedure TDOSBoxLangStartForm.NewChange(Sender: TObject);
begin
  if FNewRadio <> nil then
    if (Sender = FNewNameEdit) or (Sender = FNewCombo) then
      FNewRadio.Checked := True;
end;

procedure TDOSBoxLangStartForm.EditChange(Sender: TObject);
begin
  if (FEditRadio <> nil) and (Sender = FEditCombo) then
    FEditRadio.Checked := True;
end;

procedure TDOSBoxLangStartForm.HelpClick(Sender: TObject);
begin
  if not OpenHelpLocal('ExtrasLanguageEditorDOSBox.html') then
    ShowMessage(LangStr('LazDFend', 'HelpFilesCouldNotBeOpened', 'Help files could not be opened.'));
end;

procedure TDOSBoxLangStartForm.OkClick(Sender: TObject);
var
  LName: string;
  Dir: string;
begin
  if (FNewCombo.Items.Count = 0) or (FSortedFiles.Count = 0) then Exit;
  if FNewRadio.Checked or (not FEditRadio.Checked and
     (Trim(FNewNameEdit.Text) <> '')) then
  begin
    LName := SanitizeName(FNewNameEdit.Text);
    if LName = '' then
    begin
      MessageDlg(LangStr('DOSBoxLanguageEditor', 'Start.NoName',
        'No name for the new language file was given.'),
        mtError, [mbOK], 0);
      Exit;
    end;
    if not SameText(ExtractFileExt(LName), '.lng') then LName := LName + '.lng';
    if FNewCombo.ItemIndex < 0 then FNewCombo.ItemIndex := 0;
    LoadFileName := FSortedFiles[FNewCombo.ItemIndex];
    Dir := FindProgramDir + 'DOSBoxLang';
    ForceDirectories(Dir);
    SaveFileName := IncludeTrailingPathDelimiter(Dir) + LName;
  end else
  begin
    if FEditCombo.ItemIndex < 0 then FEditCombo.ItemIndex := 0;
    LoadFileName := FSortedFiles[FEditCombo.ItemIndex];
    SaveFileName := LoadFileName;
  end;
  ModalResult := mrOk;
end;

function ShowDOSBoxLangStartDialog(AOwner: TComponent;
  var LoadFileName, SaveFileName: string): Boolean;
var
  F: TDOSBoxLangStartForm;
begin
  LoadFileName := '';
  SaveFileName := '';
  F := TDOSBoxLangStartForm.Create(AOwner);
  try
    if F.NoFiles then
    begin
      Result := False;
      Exit;
    end;
    Result := F.ShowModal = mrOk;
    if Result then
    begin
      LoadFileName := F.LoadFileName;
      SaveFileName := F.SaveFileName;
    end;
  finally
    F.Free;
  end;
end;

type
  TDOSBoxLangEditForm = class(TForm)
  private
    FCombo: TComboBox;
    FMemo: TMemo;
    FLastIndex: Integer;
    FChanged: Boolean;
    procedure ComboChange(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure CloseQuery(Sender: TObject; var CanClose: Boolean);
    procedure CommitCurrent;
  public
    LangIDStrings, LangValueStrings: TStringList;
    constructor Create(AOwner: TComponent);
    destructor Destroy; override;
  end;

function MemoToInternal(const S: string): string;
begin
  Result := StringReplace(S, #13#10, #13, [rfReplaceAll]);
  Result := StringReplace(Result, #10, #13, [rfReplaceAll]);
  Result := StringReplace(Result, #13#10, #13, [rfReplaceAll]);
end;

function InternalToMemo(const S: string): string;
begin
  Result := StringReplace(S, #13, LineEnding, [rfReplaceAll]);
end;

constructor TDOSBoxLangEditForm.Create(AOwner: TComponent);
var
  Pnl: TPanel;
  Lbl: TLabel;
  Btn: TBitBtn;
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('DOSBoxLanguageEditor', 'Caption',
    'DOSBox language editor');
  Position := poOwnerFormCenter;
  Width := 650;
  Height := 430;
  Constraints.MinWidth := 400;
  Constraints.MinHeight := 260;
  LangIDStrings := TStringList.Create;
  LangValueStrings := TStringList.Create;
  FLastIndex := -1;
  FChanged := False;

  Pnl := TPanel.Create(Self);
  Pnl.Parent := Self;
  Pnl.Align := alTop;
  Pnl.Height := 66;
  Pnl.BevelOuter := bvNone;

  Lbl := TLabel.Create(Self);
  Lbl.Parent := Pnl;
  Lbl.Left := 8;
  Lbl.Top := 10;
  Lbl.Width := 400;
  Lbl.Caption := LangStr('DOSBoxLanguageEditor', 'Key',
    'Name of the language string');

  FCombo := TComboBox.Create(Self);
  FCombo.Parent := Pnl;
  FCombo.Left := 8;
  FCombo.Top := 32;
  FCombo.Width := 420;
  FCombo.Height := 26;
  FCombo.Style := csDropDownList;
  FCombo.Anchors := [akLeft, akTop, akRight];
  FCombo.OnChange := @ComboChange;

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Pnl;
  Btn.Left := 440;
  Btn.Top := 4;
  Btn.Width := 190;
  Btn.Height := 27;
  Btn.Anchors := [akTop, akRight];
  Btn.Caption := NoAmp(LangStr('DOSBoxLanguageEditor', 'Button.Save',
    'Save && Close'));
  Btn.OnClick := @OkClick;
  SetBtnGlyph(Btn, 'accept.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Pnl;
  Btn.Left := 440;
  Btn.Top := 34;
  Btn.Width := 190;
  Btn.Height := 27;
  Btn.Anchors := [akTop, akRight];
  Btn.Caption := NoAmp(LangStr('DOSBoxLanguageEditor', 'Button.Cancel',
    'Discard changes and close'));
  Btn.OnClick := @CancelClick;
  SetBtnGlyph(Btn, 'door_in.gif');

  FMemo := TMemo.Create(Self);
  FMemo.Parent := Self;
  FMemo.Align := alClient;
  FMemo.ScrollBars := ssBoth;
  FMemo.WordWrap := False;
  FMemo.Font.Name := 'Monospace';
  FMemo.Font.Size := 10;

  OnKeyDown := @FormKeyDown;
  OnCloseQuery := @CloseQuery;
  KeyPreview := True;
end;

destructor TDOSBoxLangEditForm.Destroy;
begin
  LangValueStrings.Free;
  LangIDStrings.Free;
  inherited Destroy;
end;

procedure TDOSBoxLangEditForm.CommitCurrent;
var
  Idx: Integer;
  S, T: string;
begin
  if (FLastIndex < 0) or (FLastIndex >= FCombo.Items.Count) then Exit;
  Idx := PtrInt(FCombo.Items.Objects[FLastIndex]);
  if (Idx < 0) or (Idx >= LangValueStrings.Count) then Exit;
  T := LangValueStrings[Idx];
  S := MemoToInternal(FMemo.Text);
  if (S <> '') and (T <> '') and (S[Length(S)] = #13) and
     (T[Length(T)] <> #13) then
    SetLength(S, Length(S) - 1);
  if (S <> '') and (T <> '') and (S[1] = #13) and (T[1] <> #13) then
    S := Copy(S, 2, MaxInt);
  if S <> T then
  begin
    FChanged := True;
    LangValueStrings[Idx] := S;
  end;
end;

procedure TDOSBoxLangEditForm.ComboChange(Sender: TObject);
var
  Idx: Integer;
begin
  if FLastIndex >= 0 then
    CommitCurrent;
  FLastIndex := FCombo.ItemIndex;
  if FLastIndex < 0 then Exit;
  Idx := PtrInt(FCombo.Items.Objects[FLastIndex]);
  if (Idx >= 0) and (Idx < LangValueStrings.Count) then
    FMemo.Text := InternalToMemo(LangValueStrings[Idx]);
end;

procedure TDOSBoxLangEditForm.OkClick(Sender: TObject);
begin
  CommitCurrent;
  ModalResult := mrOk;
  Close;
end;

procedure TDOSBoxLangEditForm.CancelClick(Sender: TObject);
begin
  CommitCurrent;
  ModalResult := mrCancel;
  Close;
end;

procedure TDOSBoxLangEditForm.CloseQuery(Sender: TObject;
  var CanClose: Boolean);
begin
  CommitCurrent;
  if FChanged and (ModalResult <> mrOk) then
    if MessageDlg(LangStr('DOSBoxLanguageEditor',
        'Button.Cancel.Confirmation',
        'Do you really want to close the editor discarding the changes?'),
        mtConfirmation, [mbYes, mbNo], 0) <> mrYes then
    begin
      ModalResult := mrNone;
      CanClose := False;
    end;
end;

procedure TDOSBoxLangEditForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_F1) and (Shift = []) then
    if not OpenHelpLocal('ExtrasLanguageEditorDOSBox.html') then
      ShowMessage(LangStr('LazDFend', 'HelpFilesCouldNotBeOpened', 'Help files could not be opened.'));
end;

function ShowDOSBoxLangEditDialog(AOwner: TComponent;
  const ALoadDOSBoxLangFile, ASaveDOSBoxLangFile: string): Boolean;
var
  F: TDOSBoxLangEditForm;
  i: Integer;
begin
  Result := False;
  if ALoadDOSBoxLangFile = '' then
  begin
    MessageDlg(LangStr('LazDFend', 'NoDOSBoxLanguageTemplateFileIsAvailable', 'No DOSBox language template file is available.'),
      mtError, [mbOK], 0);
    Exit;
  end;
  F := TDOSBoxLangEditForm.Create(AOwner);
  try
    if not LoadDOSBoxLangFile(ALoadDOSBoxLangFile, F.LangIDStrings,
      F.LangValueStrings) then
    begin
      MessageDlg(Format(LangStr('Messages', 'CouldNotFindFile',
        'The file %s does not exist.'), [ALoadDOSBoxLangFile]),
        mtError, [mbOK], 0);
      Exit;
    end;
    F.FCombo.Items.BeginUpdate;
    try
      F.FCombo.Items.Clear;
      for i := 0 to F.LangIDStrings.Count - 1 do
        if Trim(F.LangIDStrings[i]) <> '' then
          F.FCombo.Items.AddObject(F.LangIDStrings[i], TObject(PtrInt(i)));
    finally
      F.FCombo.Items.EndUpdate;
    end;
    if F.FCombo.Items.Count > 0 then
    begin
      F.FCombo.ItemIndex := 0;
      F.ComboChange(nil);
    end;
    Result := F.ShowModal = mrOk;
    if Result then
      if not SaveDOSBoxLangFile(ASaveDOSBoxLangFile, F.LangIDStrings,
        F.LangValueStrings) then
      begin
        MessageDlg(Format(LangStr('Messages', 'CouldNotSaveFile',
          'Could not write to file %s.'), [ASaveDOSBoxLangFile]),
          mtError, [mbOK], 0);
        Result := False;
      end;
  finally
    F.Free;
  end;
end;

end.
