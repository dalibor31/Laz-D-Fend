unit LanguageEditorFormUnit;

{ Language editor - counterpart of oracle LanguageEditorStartFormUnit +
  LanguageEditorFormUnit: choice of "edit current language" / "add new
  language" and a grid editor for Lang/*.ini (key / English / translation) with
  a filter for all or only untranslated entries. Saving preserves the file's
  UTF-8 or legacy code-page encoding, order and comments (LangIniFileUnit). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms;

function ShowLanguageEditorStartDialog(AOwner: TComponent;
  var LanguageFile: string; NewOnly: Boolean = False): Boolean;
procedure ShowLanguageEditorDialog(AOwner: TComponent;
  const ALanguageFile: string);

implementation

uses
  Controls, Graphics, Dialogs, StdCtrls, Buttons, Grids, ComCtrls, ExtCtrls,
  LangIniFileUnit, LanguageSetupUnit, PrgSetupUnit, DialogIconsUnit,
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

procedure CopyFileRaw(const ASource, ADest: string);
var
  Src, Dst: TFileStream;
begin
  ForceDirectories(ExtractFileDir(ADest));
  Src := TFileStream.Create(ASource, fmOpenRead or fmShareDenyNone);
  try
    Dst := TFileStream.Create(ADest, fmCreate);
    try
      Dst.CopyFrom(Src, 0);
    finally
      Dst.Free;
    end;
  finally
    Src.Free;
  end;
end;

function SanitizeLanguageName(const S: string): string;
var
  i: Integer;
begin
  Result := Trim(S);
  for i := 1 to Length(Result) do
    if Result[i] in ['\', '/', ':', '*', '?', '"', '<', '>', '|'] then
      Result[i] := '_';
end;

type
  TLanguageEditorStartForm = class(TForm)
  private
    FEditThis: TRadioButton;
    FEditNew: TRadioButton;
    FNameEdit: TEdit;
    procedure NameChange(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
  public
    LanguageFile: string;
    constructor Create(AOwner: TComponent; ANewOnly: Boolean);
  end;

constructor TLanguageEditorStartForm.Create(AOwner: TComponent; ANewOnly: Boolean);
var
  Btn: TBitBtn;
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('LanguageEditor', 'Caption', 'Language editor');
  BorderStyle := bsDialog;
  Position := poOwnerFormCenter;
  Width := 430;
  Height := 175;

  FEditThis := TRadioButton.Create(Self);
  FEditThis.Parent := Self;
  FEditThis.Left := 16;
  FEditThis.Top := 16;
  FEditThis.Width := 390;
  FEditThis.Caption := LangStr('LanguageEditor', 'Edit.ThisLanguage',
    'Edit this language');
  FEditThis.Checked := not ANewOnly;
  FEditThis.Enabled := not ANewOnly;

  FEditNew := TRadioButton.Create(Self);
  FEditNew.Parent := Self;
  FEditNew.Left := 16;
  FEditNew.Top := 48;
  FEditNew.Width := 140;
  FEditNew.Caption := LangStr('LanguageEditor', 'Edit.NewLanguage',
    'Add new language');
  FEditNew.Checked := ANewOnly;

  FNameEdit := TEdit.Create(Self);
  FNameEdit.Parent := Self;
  FNameEdit.Left := 160;
  FNameEdit.Top := 45;
  FNameEdit.Width := 240;
  FNameEdit.Height := 26;
  FNameEdit.OnChange := @NameChange;
  if ANewOnly then FNameEdit.SetFocus;

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 16;
  Btn.Top := 120;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'OK', 'OK');
  Btn.OnClick := @OkClick;
  SetBtnGlyph(Btn, 'accept.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 124;
  Btn.Top := 120;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Cancel', 'Cancel');
  Btn.ModalResult := mrCancel;
  SetBtnGlyph(Btn, 'door_in.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 232;
  Btn.Top := 120;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Help', 'Help');
  Btn.OnClick := @HelpClick;
  SetBtnGlyph(Btn, 'icon_info.gif');
  KeyPreview := True;
end;

procedure TLanguageEditorStartForm.NameChange(Sender: TObject);
begin
  if Trim(FNameEdit.Text) <> '' then
    FEditNew.Checked := True;
end;

procedure TLanguageEditorStartForm.HelpClick(Sender: TObject);
begin
  if not OpenHelpLocal('ExtrasLanguageEditor.html') then
    ShowMessage(LangStr('LazDFend', 'HelpFilesCouldNotBeOpened', 'Help files could not be opened.'));
end;

procedure TLanguageEditorStartForm.OkClick(Sender: TObject);
var
  LName, Dir, Dest, DefaultFile: string;
begin
  if FEditThis.Checked then
  begin
    LanguageFile := LangDir + LangCurrentFile;
    ModalResult := mrOk;
    Exit;
  end;
  LName := SanitizeLanguageName(FNameEdit.Text);
  if LName = '' then
  begin
    ShowMessage(LangStr('Messages', 'NoFileName', 'No filename was given.'));
    Exit;
  end;
  if not SameText(ExtractFileExt(LName), '.ini') then
    LName := LName + '.ini';
  Dir := LangDir;
  ForceDirectories(Dir);
  Dest := IncludeTrailingPathDelimiter(Dir) + LName;
  DefaultFile := IncludeTrailingPathDelimiter(Dir) + 'English.ini';
  if (not FileExists(Dest)) and FileExists(DefaultFile) then
    CopyFileRaw(DefaultFile, Dest);
  LanguageFile := Dest;
  ModalResult := mrOk;
end;

function ShowLanguageEditorStartDialog(AOwner: TComponent;
  var LanguageFile: string; NewOnly: Boolean): Boolean;
var
  F: TLanguageEditorStartForm;
begin
  LanguageFile := '';
  F := TLanguageEditorStartForm.Create(AOwner, NewOnly);
  try
    Result := F.ShowModal = mrOk;
    if Result then LanguageFile := F.LanguageFile;
  finally
    F.Free;
  end;
end;

type
  TLanguageEditorForm = class(TForm)
  private
    FEnglishFile: TLangIniFile;
    FTargetFile: TLangIniFile;
    FLanguageFile: string;
    FSectionCombo, FShowCombo: TComboBox;
    FGrid: TStringGrid;
    FStatus: TStatusBar;
    FCloseBtn: TBitBtn;
    FViewMode: Integer;
    FLoading: Boolean;
    FCurrentSection: string;
    FOriginalValues: TStringList;
    FChanged: Boolean;
    procedure BuildUI;
    procedure FillSections;
    procedure LoadSection(AIndex: Integer);
    procedure SaveCurrentSection;
    procedure SectionChange(Sender: TObject);
    procedure ShowChange(Sender: TObject);
    procedure GridDrawCell(Sender: TObject; ACol, ARow: Integer;
      Rect: TRect; State: TGridDrawState);
    procedure CloseClick(Sender: TObject);
    procedure FormResize(Sender: TObject);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure DoClose(Sender: TObject; var CloseAction: TCloseAction);
  public
    constructor Create(AOwner: TComponent; const ALanguageFile: string);
    destructor Destroy; override;
  end;

constructor TLanguageEditorForm.Create(AOwner: TComponent;
  const ALanguageFile: string);
begin
  inherited CreateNew(AOwner);
  FLoading := True;
  FLanguageFile := ALanguageFile;
  FChanged := False;
  FCurrentSection := '';
  FOriginalValues := TStringList.Create;

  FEnglishFile := TLangIniFile.Create;
  FEnglishFile.LoadFromFile(LangDir + 'English.ini');
  FTargetFile := TLangIniFile.Create;
  if not FTargetFile.LoadFromFile(FLanguageFile) then
    FTargetFile.LoadFromFile(LangDir + 'English.ini');

  BuildUI;
  if PrgSetup <> nil then
    FViewMode := PrgSetup.LanguageEditorViewMode
  else
    FViewMode := 0;
  if FViewMode < 0 then FViewMode := 0;
  if FViewMode > 1 then FViewMode := 1;
  FShowCombo.ItemIndex := FViewMode;
  FillSections;
  if FSectionCombo.Items.Count > 0 then
    FSectionCombo.ItemIndex := 0;
  FLoading := False;
  if FSectionCombo.Items.Count > 0 then
    LoadSection(0);
end;

destructor TLanguageEditorForm.Destroy;
begin
  FOriginalValues.Free;
  FTargetFile.Free;
  FEnglishFile.Free;
  inherited Destroy;
end;

procedure TLanguageEditorForm.BuildUI;
var
  Pnl: TPanel;
begin
  Caption := LangStr('LanguageEditor', 'Caption', 'Language editor') +
    ' [' + FLanguageFile + ']';
  Position := poOwnerFormCenter;
  Width := 700;
  Height := 560;

  Pnl := TPanel.Create(Self);
  Pnl.Parent := Self;
  Pnl.Align := alTop;
  Pnl.Height := 36;
  Pnl.BevelOuter := bvNone;

  FCloseBtn := TBitBtn.Create(Self);
  FCloseBtn.Parent := Pnl;
  FCloseBtn.Left := 4;
  FCloseBtn.Top := 4;
  FCloseBtn.Width := 100;
  FCloseBtn.Height := 27;
  FCloseBtn.Caption := NoAmp(LangStr('Global', 'Close', '&Close'));
  FCloseBtn.OnClick := @CloseClick;
  SetBtnGlyph(FCloseBtn, 'door_in.gif');

  FShowCombo := TComboBox.Create(Self);
  FShowCombo.Parent := Pnl;
  FShowCombo.Left := 120;
  FShowCombo.Top := 5;
  FShowCombo.Width := 215;
  FShowCombo.Height := 26;
  FShowCombo.Style := csDropDownList;
  FShowCombo.Items.Add(NoAmp(LangStr('LanguageEditor', 'Show.All',
    'Show &all entries')));
  FShowCombo.Items.Add(NoAmp(LangStr('LanguageEditor', 'Show.UntranslatedOnly',
    'Show &untranslated entries only')));
  FShowCombo.OnChange := @ShowChange;

  FSectionCombo := TComboBox.Create(Self);
  FSectionCombo.Parent := Pnl;
  FSectionCombo.Left := 350;
  FSectionCombo.Top := 5;
  FSectionCombo.Width := 320;
  FSectionCombo.Height := 26;
  FSectionCombo.Style := csDropDownList;
  FSectionCombo.Anchors := [akLeft, akTop, akRight];
  FSectionCombo.OnChange := @SectionChange;

  FStatus := TStatusBar.Create(Self);
  FStatus.Parent := Self;
  FStatus.SimplePanel := True;
  FStatus.Align := alBottom;

  FGrid := TStringGrid.Create(Self);
  FGrid.Parent := Self;
  FGrid.Align := alClient;
  FGrid.ColCount := 3;
  FGrid.RowCount := 2;
  FGrid.FixedRows := 1;
  FGrid.FixedCols := 2;
  FGrid.DefaultRowHeight := 24;
  FGrid.Options := [goFixedVertLine, goFixedHorzLine, goVertLine, goHorzLine,
    goRangeSelect, goColSizing, goEditing, goAlwaysShowEditor, goThumbTracking];
  FGrid.OnDrawCell := @GridDrawCell;
  FGrid.Cells[0, 0] := LangStr('LanguageEditor', 'Table.Identifier', 'Identifier');
  FGrid.Cells[1, 0] := LangStr('LanguageEditor', 'Table.English', 'English');
  FGrid.Cells[2, 0] := ChangeFileExt(ExtractFileName(FLanguageFile), '');

  OnResize := @FormResize;
  OnKeyDown := @FormKeyDown;
  OnClose := @DoClose;
  KeyPreview := True;
  FormResize(Self);
end;

procedure TLanguageEditorForm.FormResize(Sender: TObject);
var
  W: Integer;
begin
  if FGrid = nil then Exit;
  W := FGrid.ClientWidth - 8;
  if W < 120 then W := 120;
  FGrid.ColWidths[0] := W div 5;
  FGrid.ColWidths[1] := W * 2 div 5;
  FGrid.ColWidths[2] := W - FGrid.ColWidths[0] - FGrid.ColWidths[1];
end;

procedure TLanguageEditorForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if (Key = VK_F1) and (Shift = []) then
    if not OpenHelpLocal('ExtrasLanguageEditor.html') then
      ShowMessage(LangStr('LazDFend', 'HelpFilesCouldNotBeOpened', 'Help files could not be opened.'));
end;

procedure TLanguageEditorForm.FillSections;
var
  Sections: TStringList;
  i: Integer;
begin
  Sections := TStringList.Create;
  try
    Sections.CaseSensitive := False;
    FEnglishFile.GetSections(Sections);
    FTargetFile.GetSections(Sections);
    Sections.Sort;
    FSectionCombo.Items.BeginUpdate;
    try
      FSectionCombo.Items.Clear;
      for i := 0 to Sections.Count - 1 do
        FSectionCombo.Items.Add(Sections[i]);
    finally
      FSectionCombo.Items.EndUpdate;
    end;
  finally
    Sections.Free;
  end;
end;

procedure TLanguageEditorForm.LoadSection(AIndex: Integer);
var
  Keys, RowKeys, RowDef, RowTarget: TStringList;
  i, Untranslated, Row, J: Integer;
  Section, S, T: string;
begin
  if (AIndex < 0) or (AIndex >= FSectionCombo.Items.Count) then Exit;
  Section := FSectionCombo.Items[AIndex];
  FCurrentSection := Section;
  FGrid.EditorMode := False;
  FOriginalValues.Clear;
  RowKeys := TStringList.Create;
  RowDef := TStringList.Create;
  RowTarget := TStringList.Create;
  Keys := TStringList.Create;
  try
    Keys.CaseSensitive := False;
    FEnglishFile.GetSectionKeys(Section, Keys);
    FTargetFile.GetSectionKeys(Section, Keys);
    Untranslated := 0;
    for i := 0 to Keys.Count - 1 do
    begin
      S := FEnglishFile.ReadString(Section, Keys[i], '');
      if SameText(Section, 'Author') and SameText(Keys[i], 'Name') then
        S := LangStr('Global', 'NotSet', 'Not set');
      if FTargetFile.HasKey(Section, Keys[i]) then
        T := FTargetFile.ReadString(Section, Keys[i], S)
      else
        T := S;
      if S = T then Inc(Untranslated);
      if (FViewMode = 0) or (S <> T) then
      begin
        RowKeys.Add(Keys[i]);
        RowDef.Add(S);
        RowTarget.Add(T);
      end;
    end;

    FGrid.RowCount := RowKeys.Count + 1;
    if FGrid.RowCount < 2 then FGrid.RowCount := 2;
    for i := 0 to FGrid.RowCount - 1 do
      for J := 0 to 2 do
        FGrid.Cells[J, i] := '';
    FGrid.Cells[0, 0] := LangStr('LanguageEditor', 'Table.Identifier', 'Identifier');
    FGrid.Cells[1, 0] := LangStr('LanguageEditor', 'Table.English', 'English');
    FGrid.Cells[2, 0] := ChangeFileExt(ExtractFileName(FLanguageFile), '');
    for i := 0 to RowKeys.Count - 1 do
    begin
      Row := i + 1;
      FGrid.Cells[0, Row] := RowKeys[i];
      FGrid.Cells[1, Row] := RowDef[i];
      FGrid.Cells[2, Row] := RowTarget[i];
    end;
    for i := 0 to RowTarget.Count - 1 do
      FOriginalValues.Add(RowTarget[i]);
    FGrid.Enabled := RowKeys.Count > 0;

    if Untranslated = 0 then
      FStatus.SimpleText := LangStr('LanguageEditor', 'Info.AllTranslated',
        'All strings in this section seem to be translated.')
    else if Untranslated = 1 then
      FStatus.SimpleText := LangStr('LanguageEditor', 'Info.OneTranslationMissing',
        'There is one string in this section which may not be translated.')
    else
      FStatus.SimpleText := Format(LangStr('LanguageEditor',
        'Info.TranslationsMissing',
        'There are %d strings in this section which may not be translated.'),
        [Untranslated]);
  finally
    Keys.Free;
    RowTarget.Free;
    RowDef.Free;
    RowKeys.Free;
  end;
  FGrid.Invalidate;
end;

procedure TLanguageEditorForm.SaveCurrentSection;
var
  Row, i: Integer;
  Key, NewVal, OldVal: string;
  AnyChange: Boolean;
begin
  if FCurrentSection = '' then Exit;
  if FGrid.EditorMode then FGrid.EditorMode := False;
  AnyChange := False;
  for Row := 1 to FGrid.RowCount - 1 do
  begin
    Key := FGrid.Cells[0, Row];
    if Key = '' then Continue;
    NewVal := FGrid.Cells[2, Row];
    OldVal := '';
    i := Row - 1;
    if (i >= 0) and (i < FOriginalValues.Count) then
      OldVal := FOriginalValues[i];
    if NewVal <> OldVal then
    begin
      FTargetFile.WriteString(FCurrentSection, Key, NewVal);
      if i < FOriginalValues.Count then
        FOriginalValues[i] := NewVal;
      AnyChange := True;
    end;
  end;
  if AnyChange then
  begin
    FChanged := True;
    FTargetFile.SaveToFile(FLanguageFile);
  end;
end;

procedure TLanguageEditorForm.SectionChange(Sender: TObject);
begin
  if FLoading then Exit;
  SaveCurrentSection;
  LoadSection(FSectionCombo.ItemIndex);
end;

procedure TLanguageEditorForm.ShowChange(Sender: TObject);
begin
  if FLoading then Exit;
  FViewMode := FShowCombo.ItemIndex;
  SaveCurrentSection;
  LoadSection(FSectionCombo.ItemIndex);
end;

procedure TLanguageEditorForm.GridDrawCell(Sender: TObject; ACol, ARow: Integer;
  Rect: TRect; State: TGridDrawState);
var
  OldFontColor: TColor;
  OldBrushColor: TColor;
  OldBrushStyle: TBrushStyle;
begin
  if (ARow > 0) and (ACol < 2) then
  begin
    { Hardcoded light background must always use dark text: under a dark
      desktop theme the grid font would otherwise be white on light grey. }
    OldFontColor := FGrid.Canvas.Font.Color;
    OldBrushColor := FGrid.Canvas.Brush.Color;
    OldBrushStyle := FGrid.Canvas.Brush.Style;
    try
      FGrid.Canvas.Brush.Style := bsSolid;
      FGrid.Canvas.Brush.Color := $F7F7F7;
      FGrid.Canvas.FillRect(Rect);
      FGrid.Canvas.Font.Color := clBlack;
      FGrid.Canvas.TextRect(Rect, Rect.Left + 2, Rect.Top + 2,
        FGrid.Cells[ACol, ARow]);
    finally
      FGrid.Canvas.Font.Color := OldFontColor;
      FGrid.Canvas.Brush.Color := OldBrushColor;
      FGrid.Canvas.Brush.Style := OldBrushStyle;
    end;
  end;
end;

procedure TLanguageEditorForm.CloseClick(Sender: TObject);
begin
  SaveCurrentSection;
  ModalResult := mrCancel;
  Close;
end;

procedure TLanguageEditorForm.DoClose(Sender: TObject;
  var CloseAction: TCloseAction);
begin
  SaveCurrentSection;
  if PrgSetup <> nil then
  begin
    PrgSetup.LanguageEditorViewMode := FViewMode;
    try
      PrgSetup.Save;
    except
    end;
  end;
end;

procedure ShowLanguageEditorDialog(AOwner: TComponent;
  const ALanguageFile: string);
var
  F: TLanguageEditorForm;
begin
  F := TLanguageEditorForm.Create(AOwner, ALanguageFile);
  try
    F.ShowModal;
  finally
    F.Free;
  end;
end;

end.
