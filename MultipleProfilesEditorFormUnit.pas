unit MultipleProfilesEditorFormUnit;

{ Multiple profiles editor - counterpart of oracle
  MultipleProfilesEditorFormUnit (ShowMultipleProfilesEditorDialog),
  simplified to the typed fields of our model: tab 1 is a
  checklist of profiles, tab 2 are registry rows (checkbox + combo/
  edit); OK applies the checked values to the selected profiles.
  Passthrough fields (cpu/mixer sections etc.) and TemplateMode from
  oracle were not carried over.
  The form is built in code, like DataReaderForm. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, ComCtrls, CheckLst, GameProfileUnit;

type
  TMultiFieldKind = (mfCombo, mfEdit, mfYesNo);

  TMultiFieldDef = record
    Caption: string;
    Kind: TMultiFieldKind;
    FieldId: Integer;
    ComboSection: string; // ConfOpt section for combo items ('' = none)
  end;

  TMultiRow = record
    Def: TMultiFieldDef;
    Chk: TCheckBox;
    Combo: TComboBox; // used for mfCombo and mfYesNo
    Edit: TEdit;      // used for mfEdit
  end;

  TMultipleProfilesEditorForm = class(TForm)
  private
    FPageControl: TPageControl;
    FTabProfiles: TTabSheet;
    FTabSettings: TTabSheet;
    FCheckList: TCheckListBox;
    FScroll: TScrollBox;
    FRows: array of TMultiRow;
    FProfiles: TList;
    FChanged: TList;
    procedure BuildUI;
    procedure BuildRows;
    procedure SelectAllClick(Sender: TObject);
    procedure SelectNoneClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
    function RowValue(const ARow: TMultiRow): string;
    procedure ApplyToProfile(P: TGameProfile;
      const ADef: TMultiFieldDef; const AValue: string);
  public
    ChangedProfiles: TList;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function Execute(AProfiles: TList): Boolean;
  end;

implementation

uses
  DialogIconsUnit, ConfOptUnit, LanguageSetupUnit;

const
  FieldGenre = 1;
  FieldDeveloper = 2;
  FieldPublisher = 3;
  FieldYear = 4;
  FieldFavorite = 5;
  FieldMachine = 6;
  FieldCore = 7;
  FieldCycles = 8;
  FieldMemory = 9;
  FieldSBType = 10;
  FieldFullscreen = 11;
  FieldWindowResolution = 12;
  FieldFullscreenResolution = 13;
  FieldOutput = 14;
  FieldKeyboardLayout = 15;
  FieldCodepage = 16;
  FieldGlideEnabled = 17;
  FieldVGAChipset = 18;
  FieldVideoRam = 19;
  FieldScummVMPlatform = 20;
  FieldScummVMFilter = 21;
  FieldScummVMRenderMode = 22;
  FieldScummVMMusicDriver = 23;

constructor TMultipleProfilesEditorForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('ChangeProfilesForm', 'Caption', 'Edit multiple profiles');
  Width := 660;
  Height := 560;
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  FChanged := TList.Create;
  ChangedProfiles := FChanged;
  BuildUI;
end;

destructor TMultipleProfilesEditorForm.Destroy;
begin
  FChanged.Free;
  inherited Destroy;
end;

procedure TMultipleProfilesEditorForm.BuildUI;

  function MkBtn(const ACaption, AGif: string; ALeft: Integer;
    AParent: TWinControl; ATop: Integer): TBitBtn;
  begin
    Result := TBitBtn.Create(Self);
    Result.Parent := AParent;
    Result.Left := ALeft;
    Result.Top := ATop;
    Result.Width := 110;
    Result.Height := 28;
    Result.Caption := ACaption;
    SetBtnGlyph(Result, AGif);
  end;

var
  B: TBitBtn;
begin
  FPageControl := TPageControl.Create(Self);
  FPageControl.Parent := Self;
  FPageControl.Left := 8;
  FPageControl.Top := 8;
  FPageControl.Width := 644;
  FPageControl.Height := 470;
  FTabProfiles := TTabSheet.Create(Self);
  FTabProfiles.PageControl := FPageControl;
  FTabProfiles.Caption := LangStr('ChangeProfilesForm', 'SelectGamesSheet', 'Profiles');

  FCheckList := TCheckListBox.Create(Self);
  FCheckList.Parent := FTabProfiles;
  FCheckList.Left := 8;
  FCheckList.Top := 8;
  FCheckList.Width := 620;
  FCheckList.Height := 400;
  FCheckList.ItemHeight := 24;

  B := MkBtn(LangStr('Global', 'SelectAll', 'Select all'), 'accept.gif', 8, FTabProfiles, 416);
  B.OnClick := @SelectAllClick;
  B := MkBtn(LangStr('Global', 'Unselect', 'Select none'), 'cancel.gif', 124, FTabProfiles, 416);
  B.OnClick := @SelectNoneClick;

  FTabSettings := TTabSheet.Create(Self);
  FTabSettings.PageControl := FPageControl;
  FTabSettings.Caption := LangStr('ChangeProfilesForm', 'EditProfileSheet', 'Settings');

  FScroll := TScrollBox.Create(Self);
  FScroll.Parent := FTabSettings;
  FScroll.Left := 0;
  FScroll.Top := 0;
  FScroll.Width := 640;
  FScroll.Height := 462;
  FScroll.BorderStyle := bsNone;

  MkBtn(LangStr('Global', 'OK', 'OK'), 'accept.gif', 428, Self, 490).OnClick := @OkClick;
  MkBtn(LangStr('Global', 'Cancel', 'Cancel'), 'door_in.gif', 544, Self, 490).OnClick := @CancelClick;

  BuildRows;
end;

procedure TMultipleProfilesEditorForm.BuildRows;

  procedure AddDef(const ACaption: string; AKind: TMultiFieldKind;
    AFieldId: Integer; const ASection: string);
  var
    Idx: Integer;
    Y: Integer;
    Row: TMultiRow;
  begin
    Idx := Length(FRows);
    SetLength(FRows, Idx + 1);
    Row.Def.Caption := ACaption;
    Row.Def.Kind := AKind;
    Row.Def.FieldId := AFieldId;
    Row.Def.ComboSection := ASection;
    Row.Chk := TCheckBox.Create(Self);
    Row.Chk.Parent := FScroll;
    Y := 8 + Idx * 32;
    Row.Chk.Left := 8;
    Row.Chk.Top := Y;
    Row.Chk.Width := 260;
    Row.Chk.Height := 22;
    Row.Chk.Caption := ACaption;
    Row.Combo := nil;
    Row.Edit := nil;
    case AKind of
      mfCombo, mfYesNo:
        begin
          Row.Combo := TComboBox.Create(Self);
          Row.Combo.Parent := FScroll;
          Row.Combo.Left := 276;
          Row.Combo.Top := Y;
          Row.Combo.Width := 300;
          Row.Combo.Height := 24;
          if AKind = mfYesNo then
          begin
            Row.Combo.Style := csDropDownList;
            Row.Combo.Items.Add(StringReplace(
              LangStr('Global', 'Yes', 'Yes'), '&', '', [rfReplaceAll]));
            Row.Combo.Items.Add(StringReplace(
              LangStr('Global', 'No', 'No'), '&', '', [rfReplaceAll]));
          end
          else
          begin
            Row.Combo.Style := csDropDown;
            if ASection <> '' then
            begin
              EnsureConfOpt;
              SplitCommaList(ConfOpt.GetList(ASection), Row.Combo.Items);
            end;
          end;
        end;
      mfEdit:
        begin
          Row.Edit := TEdit.Create(Self);
          Row.Edit.Parent := FScroll;
          Row.Edit.Left := 276;
          Row.Edit.Top := Y;
          Row.Edit.Width := 300;
          Row.Edit.Height := 24;
        end;
    end;
    FRows[Idx] := Row;
  end;

begin
  AddDef('Genre', mfEdit, FieldGenre, '');
  AddDef('Developer', mfEdit, FieldDeveloper, '');
  AddDef('Publisher', mfEdit, FieldPublisher, '');
  AddDef('Year', mfEdit, FieldYear, '');
  AddDef('Favorite', mfYesNo, FieldFavorite, '');
  AddDef('Machine', mfCombo, FieldMachine, 'video');
  AddDef('CPU core', mfCombo, FieldCore, 'core');
  AddDef('Cycles', mfCombo, FieldCycles, 'cycles');
  AddDef('Memory (MB)', mfCombo, FieldMemory, 'memory');
  AddDef('SoundBlaster type', mfCombo, FieldSBType, 'sblaster');
  AddDef('Fullscreen', mfYesNo, FieldFullscreen, '');
  AddDef('Window resolution', mfCombo, FieldWindowResolution, 'resolutionWindow');
  AddDef('Fullscreen resolution', mfCombo, FieldFullscreenResolution, 'resolution');
  AddDef('Output', mfEdit, FieldOutput, '');
  AddDef('Keyboard layout', mfCombo, FieldKeyboardLayout, 'keyboardlayout');
  AddDef('Codepage', mfCombo, FieldCodepage, 'codepage');
  AddDef('Glide/voodoo emulation', mfYesNo, FieldGlideEnabled, '');
  AddDef('VGA chipset', mfCombo, FieldVGAChipset, 'VGAChipsets');
  AddDef('Video RAM', mfCombo, FieldVideoRam, 'VGAVideoRAM');
  AddDef('ScummVM platform', mfCombo, FieldScummVMPlatform, 'ScummVMPlatform');
  AddDef('ScummVM filter', mfCombo, FieldScummVMFilter, 'ScummVMFilter');
  AddDef('ScummVM render mode', mfCombo, FieldScummVMRenderMode, 'ScummVMRenderMode');
  AddDef('ScummVM music driver', mfCombo, FieldScummVMMusicDriver, 'ScummVMMusicDriver');
end;

procedure TMultipleProfilesEditorForm.SelectAllClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to FCheckList.Items.Count - 1 do
    FCheckList.Checked[i] := True;
end;

procedure TMultipleProfilesEditorForm.SelectNoneClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to FCheckList.Items.Count - 1 do
    FCheckList.Checked[i] := False;
end;

function TMultipleProfilesEditorForm.RowValue(
  const ARow: TMultiRow): string;
begin
  Result := '';
  case ARow.Def.Kind of
    mfCombo:
      Result := Trim(ARow.Combo.Text);
    mfYesNo:
      begin
        if ARow.Combo.ItemIndex = 0 then Result := 'Yes'
        else if ARow.Combo.ItemIndex = 1 then Result := 'No';
      end;
    mfEdit:
      Result := Trim(ARow.Edit.Text);
  end;
end;

procedure TMultipleProfilesEditorForm.ApplyToProfile(P: TGameProfile;
  const ADef: TMultiFieldDef; const AValue: string);
var
  IntVal: Integer;
begin
  case ADef.FieldId of
    FieldGenre: P.Genre := AValue;
    FieldDeveloper: P.Developer := AValue;
    FieldPublisher: P.Publisher := AValue;
    FieldYear:
      begin
        IntVal := 0;
        TryStrToInt(AValue, IntVal);
        P.Year := IntVal;
      end;
    FieldFavorite: P.Favorite := SameText(AValue, 'Yes');
    FieldMachine: P.Machine := AValue;
    FieldCore: P.Core := AValue;
    FieldCycles: P.Cycles := AValue;
    FieldMemory: P.Memory := AValue;
    FieldSBType: P.SBType := AValue;
    FieldFullscreen: P.Fullscreen := SameText(AValue, 'Yes');
    FieldWindowResolution: P.WindowResolution := AValue;
    FieldFullscreenResolution: P.FullscreenResolution := AValue;
    FieldOutput: P.Output := AValue;
    FieldKeyboardLayout: P.KeyboardLayout := AValue;
    FieldCodepage: P.Codepage := AValue;
    FieldGlideEnabled: P.GlideEnabled := SameText(AValue, 'Yes');
    FieldVGAChipset: P.VGAChipset := AValue;
    FieldVideoRam:
      begin
        IntVal := 0;
        TryStrToInt(AValue, IntVal);
        P.VideoRam := IntVal;
      end;
    FieldScummVMPlatform: P.ScummVMPlatform := AValue;
    FieldScummVMFilter: P.ScummVMFilter := AValue;
    FieldScummVMRenderMode: P.ScummVMRenderMode := AValue;
    FieldScummVMMusicDriver: P.ScummVMMusicDriver := AValue;
  end;
end;

procedure TMultipleProfilesEditorForm.OkClick(Sender: TObject);
var
  i, j: Integer;
  AnyProfile, AnySetting: Boolean;
  P: TGameProfile;
  V: string;
begin
  AnyProfile := False;
  for i := 0 to FCheckList.Items.Count - 1 do
    if FCheckList.Checked[i] then
    begin
      AnyProfile := True;
      Break;
    end;
  if not AnyProfile then
  begin
    MessageDlg(LangStr('LazDFend', 'SelectAtLeastOneProfileOnThe', 'Select at least one profile on the Profiles tab.'),
      mtWarning, [mbOK], 0);
    Exit;
  end;
  AnySetting := False;
  for j := 0 to High(FRows) do
    if FRows[j].Chk.Checked then
    begin
      AnySetting := True;
      Break;
    end;
  if not AnySetting then
  begin
    MessageDlg(LangStr('LazDFend', 'CheckAtLeastOneSettingOnThe', 'Check at least one setting on the Settings tab.'),
      mtWarning, [mbOK], 0);
    Exit;
  end;

  FChanged.Clear;
  for i := 0 to FCheckList.Items.Count - 1 do
  begin
    if not FCheckList.Checked[i] then Continue;
    P := TGameProfile(FProfiles[i]);
    for j := 0 to High(FRows) do
    begin
      if not FRows[j].Chk.Checked then Continue;
      V := RowValue(FRows[j]);
      { An empty value (edit/combo empty, YesNo not selected)
        means 'do not change' }
      if V = '' then Continue;
      ApplyToProfile(P, FRows[j].Def, V);
    end;
    FChanged.Add(P);
  end;
  ModalResult := mrOk;
end;

procedure TMultipleProfilesEditorForm.CancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

function TMultipleProfilesEditorForm.Execute(AProfiles: TList): Boolean;
var
  i: Integer;
begin
  FProfiles := AProfiles;
  FChanged.Clear;
  FCheckList.Items.BeginUpdate;
  try
    FCheckList.Items.Clear;
    for i := 0 to AProfiles.Count - 1 do
      FCheckList.Items.Add(TGameProfile(AProfiles[i]).Name);
  finally
    FCheckList.Items.EndUpdate;
  end;
  Result := ShowModal = mrOk;
end;

end.
