unit TransferFormUnit;

{ Transfer programs dialog - counterpart of oracle TransferFormUnit.pas
  (simplified for portable destinations: the target BaseDir is
  the selected folder; copy logic is in TransferCopyUnit).
  Profile selection with a checklist, Select by genre/emulation popup,
  the CopyDFR option creates a portable installation in the destination. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, CheckLst, Menus, GameProfileUnit;

function TransferGames(AOwner: TComponent; AProfiles: TList): Boolean;

implementation

uses
  PrgSetupUnit, LanguageSetupUnit, DialogIconsUnit, TransferCopyUnit, LclIntf,
  LinkFileUnit;

type
  TTransferForm = class(TForm)
  private
    FProfiles: TList;
    FLst: TCheckListBox;
    FDestEdit: TEdit;
    FCopyChk: TCheckBox;
    FGenrePopup: TPopupMenu;
    FFieldValues: array[0..4] of TStringList; { genre, developer, publisher, year, emulation }
    procedure SelectClick(Sender: TObject);
    procedure GenreButtonClick(Sender: TObject);
    procedure SelectByClick(Sender: TObject);
    procedure BrowseClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure OpenHelpPageLocal(const APageFile: string);
  public
    constructor Create(AOwner: TComponent; AProfiles: TList);
    destructor Destroy; override;
  end;

procedure TTransferForm.OpenHelpPageLocal(const APageFile: string);
var
  LangBase, HelpFolder, IndexFile: string;
begin
  LangBase := ChangeFileExt(ExtractFileName(LangCurrentFile), '');
  if LangBase = 'German' then
    HelpFolder := 'German'
  else
    HelpFolder := 'English';
  IndexFile := FindProgramDir + 'Help' + PathDelim + HelpFolder +
    PathDelim + APageFile;
  if FileExists(IndexFile) then
    if OpenURL('file://' +
        StringReplace(IndexFile, ' ', '%20', [rfReplaceAll])) then Exit;
  ShowMessage(LangStr('LazDFend', 'HelpFilesCouldNotBeOpened', 'Help files could not be opened.'));
end;

procedure BuildSelectByPopup(APopup: TPopupMenu;
  AFieldValues: array of TStringList; AHandler: TNotifyEvent);
const
  CapKeys: array[0..4] of string =
    ('Genre', 'Developer', 'Publisher', 'Year', 'EmulationType');
  CapDefs: array[0..4] of string =
    ('Genre', 'Developer', 'Publisher', 'Year', 'Emulation type');
var
  TopSel, TopUnsel, Sub, M: TMenuItem;
  f, v, i: Integer;
  Tops: array[0..1] of TMenuItem;
begin
  TopSel := TMenuItem.Create(APopup);
  TopSel.Caption := LangStr('Global', 'Select', 'Select');
  TopSel.Tag := 1;
  APopup.Items.Add(TopSel);
  TopUnsel := TMenuItem.Create(APopup);
  TopUnsel.Caption := LangStr('Global', 'Unselect', 'Unselect');
  TopUnsel.Tag := 0;
  APopup.Items.Add(TopUnsel);
  Tops[0] := TopUnsel;
  Tops[1] := TopSel;
  for f := 0 to 4 do
    for v := 0 to 1 do
    begin
      Sub := TMenuItem.Create(Tops[v]);
      Sub.Caption := LangStr('GameSetup', CapKeys[f], CapDefs[f]);
      Tops[v].Add(Sub);
      for i := 0 to AFieldValues[f].Count - 1 do
      begin
        M := TMenuItem.Create(Sub);
        M.Caption := LinkMaskAmp(AFieldValues[f][i]);
        M.Tag := f * 1000 + i;
        M.OnClick := AHandler;
        Sub.Add(M);
      end;
    end;
end;

constructor TTransferForm.Create(AOwner: TComponent; AProfiles: TList);
var
  Btn: TBitBtn;
  Lbl: TLabel;
  i, f: Integer;
  P: TGameProfile;
  Tok: string;

  procedure AddUniqueValue(AList: TStringList; const AVal: string);
  var
    j: Integer;
  begin
    if Trim(AVal) = '' then Exit;
    for j := 0 to AList.Count - 1 do
      if SameText(AList[j], AVal) then Exit;
    AList.Add(AVal);
  end;

begin
  inherited CreateNew(AOwner);
  FProfiles := AProfiles;
  Caption := LangStr('TransferForm', 'Caption',
    'Transfer programs to another Laz-D-Fend installation');
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  Width := 600;
  Height := 470;

  Lbl := TLabel.Create(Self);
  Lbl.Parent := Self;
  Lbl.Left := 12;
  Lbl.Top := 10;
  Lbl.Width := 576;
  Lbl.Height := 20;
  Lbl.Caption := LangStr('TransferForm', 'Info',
    'Please select the programs to transfer:');

  FLst := TCheckListBox.Create(Self);
  FLst.Parent := Self;
  FLst.Left := 12;
  FLst.Top := 36;
  FLst.Width := 576;
  FLst.Height := 210;
  FLst.ItemHeight := 24;
  for i := 0 to FProfiles.Count - 1 do
  begin
    FLst.Items.Add(TGameProfile(FProfiles[i]).Name);
    FLst.Checked[i] := True;
  end;

  for f := 0 to 4 do
    FFieldValues[f] := TStringList.Create;
  for i := 0 to FProfiles.Count - 1 do
  begin
    P := TGameProfile(FProfiles[i]);
    Tok := Trim(P.Genre);
    if Pos(';', Tok) > 0 then
      Tok := Trim(Copy(Tok, 1, Pos(';', Tok) - 1));
    AddUniqueValue(FFieldValues[0], Tok);
    AddUniqueValue(FFieldValues[1], Trim(P.Developer));
    AddUniqueValue(FFieldValues[2], Trim(P.Publisher));
    if P.Year > 0 then
      AddUniqueValue(FFieldValues[3], IntToStr(P.Year));
    if SameText(Trim(P.ProfileMode), 'ScummVM') then
      AddUniqueValue(FFieldValues[4], 'ScummVM')
    else if SameText(Trim(P.ProfileMode), 'Windows') then
      AddUniqueValue(FFieldValues[4], 'Windows')
    else
      AddUniqueValue(FFieldValues[4], 'DOSBox');
  end;

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 12;
  Btn.Top := 254;
  Btn.Width := 110;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'All', 'All');
  Btn.Tag := 0;
  Btn.OnClick := @SelectClick;
  SetBtnGlyph(Btn, 'accept.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 130;
  Btn.Top := 254;
  Btn.Width := 110;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'None', 'None');
  Btn.Tag := 1;
  Btn.OnClick := @SelectClick;
  SetBtnGlyph(Btn, 'delete.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 248;
  Btn.Top := 254;
  Btn.Width := 140;
  Btn.Height := 30;
  Btn.Caption := LangStr('GameSetup', 'SelectBy', 'Select by...');
  Btn.OnClick := @GenreButtonClick;
  SetBtnGlyph(Btn, 'folder_magnify.gif');

  Lbl := TLabel.Create(Self);
  Lbl.Parent := Self;
  Lbl.Left := 12;
  Lbl.Top := 300;
  Lbl.Width := 576;
  Lbl.Height := 20;
  Lbl.Caption := LangStr('TransferForm', 'DestPrgDir',
    'Program folder of the destination installation') + ':';

  FDestEdit := TEdit.Create(Self);
  FDestEdit.Parent := Self;
  FDestEdit.Left := 12;
  FDestEdit.Top := 324;
  FDestEdit.Width := 480;
  FDestEdit.Height := 26;

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 500;
  Btn.Top := 324;
  Btn.Width := 88;
  Btn.Height := 26;
  Btn.Caption := '...';
  Btn.OnClick := @BrowseClick;
  SetBtnGlyph(Btn, 'folder_page.gif');

  FCopyChk := TCheckBox.Create(Self);
  FCopyChk.Parent := Self;
  FCopyChk.Left := 12;
  FCopyChk.Top := 358;
  FCopyChk.Width := 560;
  FCopyChk.Height := 24;
  FCopyChk.Caption := LangStr('TransferForm', 'CopyDFendReloadedPrgFiles',
    'Create portable Laz-D-Fend installation in destination folder');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 12;
  Btn.Top := 392;
  Btn.Width := 90;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Help', 'Help');
  Btn.OnClick := @HelpClick;
  SetBtnGlyph(Btn, 'icon_info.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 380;
  Btn.Top := 392;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'OK', 'OK');
  Btn.OnClick := @OkClick;
  SetBtnGlyph(Btn, 'accept.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 488;
  Btn.Top := 392;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Cancel', 'Cancel');
  Btn.ModalResult := mrCancel;
  SetBtnGlyph(Btn, 'door_in.gif');

  { Select-by popup: Select/Unselect parents with submenus
    per field (genre/developer/publisher/year/emulation) }
  FGenrePopup := TPopupMenu.Create(Self);
  BuildSelectByPopup(FGenrePopup, FFieldValues, @SelectByClick);
end;

destructor TTransferForm.Destroy;
var
  f: Integer;
begin
  for f := 0 to 4 do
    FFieldValues[f].Free;
  inherited Destroy;
end;

procedure TTransferForm.SelectClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to FLst.Count - 1 do
    FLst.Checked[i] := (TComponent(Sender).Tag = 0);
end;

procedure TTransferForm.GenreButtonClick(Sender: TObject);
var
  Pt: TPoint;
  Ctl: TControl;
begin
  Ctl := Sender as TControl;
  Pt := ClientToScreen(Point(Ctl.Left, Ctl.Top + Ctl.Height));
  FGenrePopup.Popup(Pt.X, Pt.Y);
end;

procedure TTransferForm.SelectByClick(Sender: TObject);
var
  M: TMenuItem;
  TopItem: TMenuItem;
  DoSelect: Boolean;
  FieldIdx, ValIdx, i: Integer;
  P: TGameProfile;
  Want, Have: string;
begin
  M := Sender as TMenuItem;
  TopItem := M;
  while TopItem.Parent <> nil do
    TopItem := TopItem.Parent;
  DoSelect := (TopItem.Tag = 1);
  FieldIdx := M.Tag div 1000;
  ValIdx := M.Tag mod 1000;
  if (FieldIdx < 0) or (FieldIdx > 4) then Exit;
  if (ValIdx < 0) or (ValIdx >= FFieldValues[FieldIdx].Count) then Exit;
  Want := FFieldValues[FieldIdx][ValIdx];
  for i := 0 to FProfiles.Count - 1 do
  begin
    P := TGameProfile(FProfiles[i]);
    case FieldIdx of
      0:
        begin
          Have := Trim(P.Genre);
          if Pos(';', Have) > 0 then
            Have := Trim(Copy(Have, 1, Pos(';', Have) - 1));
        end;
      1: Have := Trim(P.Developer);
      2: Have := Trim(P.Publisher);
      3: Have := IntToStr(P.Year);
    else
      if SameText(Trim(P.ProfileMode), 'ScummVM') then
        Have := 'ScummVM'
      else if SameText(Trim(P.ProfileMode), 'Windows') then
        Have := 'Windows'
      else
        Have := 'DOSBox';
    end;
    if SameText(Have, Want) then
      FLst.Checked[i] := DoSelect;
  end;
end;

procedure TTransferForm.BrowseClick(Sender: TObject);
var
  D: TSelectDirectoryDialog;
begin
  D := TSelectDirectoryDialog.Create(Self);
  try
    D.Title := LangStr('Global', 'ChooseFolder', 'Choose folder');
    D.InitialDir := FDestEdit.Text;
    if D.Execute then
      FDestEdit.Text := D.FileName;
  finally
    D.Free;
  end;
end;

procedure TTransferForm.HelpClick(Sender: TObject);
begin
  OpenHelpPageLocal('ExtrasTransferProfiles.html');
end;

procedure TTransferForm.OkClick(Sender: TObject);
var
  Dest, Err: string;
  i: Integer;
  P: TGameProfile;
begin
  Dest := Trim(FDestEdit.Text);
  if Dest = '' then
  begin
    ShowMessage(LangStr('Messages', 'NoInstallationSelected',
      'No Laz-D-Fend installation selected.'));
    Exit;
  end;
  Dest := IncludeTrailingPathDelimiter(Dest);
  if FCopyChk.Checked then
  begin
    if not TransferCopyInstallation(Dest, Err) then
    begin
      ShowMessage(Err);
      Exit;
    end;
  end
  else if not FileExists(Dest + 'Settings' + PathDelim + 'LazDFend.ini') then
  begin
    ShowMessage(Format(LangStr('Messages', 'NoSetupFileFound',
      'No Laz-D-Fend setup file found at %s.'),
      [Dest + 'Settings' + PathDelim]));
    Exit;
  end;
  for i := 0 to FLst.Count - 1 do
  begin
    if not FLst.Checked[i] then Continue;
    P := TGameProfile(FProfiles[i]);
    if not TransferProfileTo(P, Dest, Err) then
    begin
      ShowMessage(Err);
      Exit;
    end;
    Application.ProcessMessages;
  end;
  ModalResult := mrOk;
end;

function TransferGames(AOwner: TComponent; AProfiles: TList): Boolean;
var
  F: TTransferForm;
begin
  F := TTransferForm.Create(AOwner, AProfiles);
  try
    Result := (F.ShowModal = mrOk);
  finally
    F.Free;
  end;
end;

end.
