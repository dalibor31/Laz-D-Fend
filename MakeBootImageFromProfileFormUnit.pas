unit MakeBootImageFromProfileFormUnit;

{ Image from profile dialog - counterpart of oracle
  MakeBootImageFromProfileFormUnit.pas; the core (copying folders,
  creating a bootable FreeDOS HD image and a new profile) is in
  ImageProfileUnit.MakeBootImageFromProfileForGame. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, GameProfileUnit;

{ Dialog (Extras > Image files > Image from profile); returns a new
  unsaved profile or nil (MainForm saves it via SaveNewProfile). }
function ShowMakeBootImageFromProfileDialog(AOwner: TComponent; AProfiles: TList;
  ASelected: TGameProfile; const AProfileBaseDir: string): TGameProfile;

implementation

uses
  Controls, Graphics, Dialogs, StdCtrls, Buttons, Spin, PrgSetupUnit,
  LanguageSetupUnit, DialogIconsUnit, ImageProfileUnit, LclIntf;

type
  TMakeBootImageForm = class(TForm)
  private
    FProfiles: TList;
    FSelected: TGameProfile;
    FProfileBaseDir: string;
    FResult: TGameProfile;
    FCombo: TComboBox;
    FFreeSize: TSpinEdit;
    FMemMgrChk: TCheckBox;
    FOkBtn: TBitBtn;
    procedure FormShown(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent);
    function Execute: TGameProfile;
  end;

function ConfirmDlg(const AMsg: string): Boolean;
begin
  Result := MessageDlg(AMsg, mtWarning, [mbYes, mbNo], 0) = mrYes;
end;

function IsProfileMode(const P: TGameProfile; const Mode: string): Boolean;
begin
  Result := SameText(Trim(P.ProfileMode), Mode) or
    SameText(Trim(P.IniReadString('Extra', 'ProfileMode', '')), Mode);
end;

constructor TMakeBootImageForm.Create(AOwner: TComponent);
var
  Lbl: TLabel;
  Btn: TBitBtn;
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('ImageFromProfile', 'Caption',
    'Create image file based profile from normal profile');
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  Width := 620;
  Height := 340;
  FProfiles := nil;
  FSelected := nil;
  FResult := nil;
  FProfileBaseDir := '';

  Lbl := TLabel.Create(Self);
  Lbl.Parent := Self;
  Lbl.AutoSize := False;
  Lbl.Left := 12;
  Lbl.Top := 12;
  Lbl.Width := 590;
  Lbl.Height := 72;
  Lbl.WordWrap := True;
  Lbl.Caption := LangStr('ImageFromProfile', 'InfoLabel',
    'This function can create a bootable harddisk image from a profile. Running a game under FreeDOS from a harddisk image can solve some rare problems on games not running in DOSBox directly. (The original profile is not changed in any way. The new harddisk image based profile is created as a copy.)');

  FCombo := TComboBox.Create(Self);
  FCombo.Parent := Self;
  FCombo.Left := 12;
  FCombo.Top := 92;
  FCombo.Width := 590;
  FCombo.Height := 28;
  FCombo.Style := csDropDownList;

  Lbl := TLabel.Create(Self);
  Lbl.Parent := Self;
  Lbl.Left := 12;
  Lbl.Top := 132;
  Lbl.Width := 590;
  Lbl.Height := 20;
  Lbl.Caption := LangStr('ImageFromProfile', 'FreeSize',
    'Additional free size on harddisk image (for saving games etc.):');

  FFreeSize := TSpinEdit.Create(Self);
  FFreeSize.Parent := Self;
  FFreeSize.Left := 12;
  FFreeSize.Top := 154;
  FFreeSize.Width := 100;
  FFreeSize.Height := 26;
  FFreeSize.MinValue := 0;
  FFreeSize.MaxValue := 2000;
  FFreeSize.Value := 5;

  Lbl := TLabel.Create(Self);
  Lbl.Parent := Self;
  Lbl.Left := 122;
  Lbl.Top := 158;
  Lbl.Width := 60;
  Lbl.Height := 20;
  Lbl.Caption := LangStr('Global', 'MBytes', 'MB');

  FMemMgrChk := TCheckBox.Create(Self);
  FMemMgrChk.Parent := Self;
  FMemMgrChk.Left := 12;
  FMemMgrChk.Top := 192;
  FMemMgrChk.Width := 400;
  FMemMgrChk.Height := 22;
  FMemMgrChk.Caption := LangStr('CreateImageForm',
    'MakeDiskImageBootable.WithMemoryManager',
    'Use memory manager on disk image');
  FMemMgrChk.Checked := True;

  FOkBtn := TBitBtn.Create(Self);
  FOkBtn.Parent := Self;
  FOkBtn.Left := Width - 220;
  FOkBtn.Top := 264;
  FOkBtn.Width := 100;
  FOkBtn.Height := 30;
  FOkBtn.Caption := LangStr('Global', 'OK', 'OK');
  FOkBtn.OnClick := @OkClick;
  SetBtnGlyph(FOkBtn, 'accept.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := Width - 112;
  Btn.Top := 264;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Cancel', 'Cancel');
  Btn.ModalResult := mrCancel;
  SetBtnGlyph(Btn, 'door_in.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 12;
  Btn.Top := 264;
  Btn.Width := 90;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Help', 'Help');
  Btn.OnClick := @HelpClick;
  SetBtnGlyph(Btn, 'icon_info.gif');

  OnShow := @FormShown;
end;

procedure TMakeBootImageForm.FormShown(Sender: TObject);
var
  i, SelIdx: Integer;
  G: TGameProfile;
begin
  SelIdx := -1;
  FCombo.Items.BeginUpdate;
  try
    FCombo.Items.Clear;
    for i := 0 to FProfiles.Count - 1 do
    begin
      G := TGameProfile(FProfiles[i]);
      if IsProfileMode(G, 'ScummVM') or IsProfileMode(G, 'Windows') then
        Continue;
      if (Trim(G.AutoexecBootImage) <> '') or G.AutoexecOverridegamestart or
         G.AutoexecOverrideMount or (Trim(G.GameExe) = '') then
        Continue;
      FCombo.Items.AddObject(G.Name, G);
      if G = FSelected then SelIdx := FCombo.Items.Count - 1;
    end;
  finally
    FCombo.Items.EndUpdate;
  end;
  if SelIdx >= 0 then FCombo.ItemIndex := SelIdx
  else if FCombo.Items.Count > 0 then FCombo.ItemIndex := 0;
  FOkBtn.Enabled := FCombo.Items.Count > 0;
end;

procedure TMakeBootImageForm.HelpClick(Sender: TObject);
var
  LangBase, HelpFolder, IndexFile: string;
begin
  LangBase := ChangeFileExt(ExtractFileName(LangCurrentFile), '');
  if LangBase = 'German' then HelpFolder := 'German' else HelpFolder := 'English';
  IndexFile := FindProgramDir + 'Help' + PathDelim + HelpFolder +
    PathDelim + 'ExtrasImagesCreateFromProfile.html';
  if FileExists(IndexFile) then
    if OpenURL('file://' + StringReplace(IndexFile, ' ', '%20',
        [rfReplaceAll])) then Exit;
  ShowMessage(LangStr('LazDFend', 'HelpFilesCouldNotBeOpened', 'Help files could not be opened.'));
end;

procedure TMakeBootImageForm.OkClick(Sender: TObject);
var
  Game, NewGame: TGameProfile;
  Error: string;
begin
  if FCombo.ItemIndex < 0 then Exit;
  Game := TGameProfile(FCombo.Items.Objects[FCombo.ItemIndex]);
  if not MakeBootImageFromProfileForGame(Game, FProfileBaseDir,
    FFreeSize.Value, FMemMgrChk.Checked, @ConfirmDlg, NewGame, Error) then
  begin
    if Error <> '' then ShowMessage(Error);
    Exit;
  end;
  FResult := NewGame;
  ModalResult := mrOk;
end;

function TMakeBootImageForm.Execute: TGameProfile;
begin
  FResult := nil;
  if ShowModal <> mrOk then Result := nil
  else Result := FResult;
end;

function ShowMakeBootImageFromProfileDialog(AOwner: TComponent; AProfiles: TList;
  ASelected: TGameProfile; const AProfileBaseDir: string): TGameProfile;
var
  FreeDOSDir: string;
  F: TMakeBootImageForm;
begin
  Result := nil;
  FreeDOSDir := '';
  if PrgSetup <> nil then
    FreeDOSDir := IncludeTrailingPathDelimiter(
      MakeAbsPath(Trim(PrgSetup.PathToFREEDOS), PrgSetup.BaseDir));
  if (FreeDOSDir = '') or (not DirectoryExists(FreeDOSDir)) then
  begin
    MessageDlg(LangStr('ProfileEditorForm', 'NeedFreeDOS',
      'This feature uses the FreeDOS command line tools. The FreeDOS directory can be configured in the "DOSBox" section of the setup dialog.'),
      mtError, [mbOK], 0);
    Exit;
  end;
  F := TMakeBootImageForm.Create(AOwner);
  try
    F.FProfiles := AProfiles;
    F.FSelected := ASelected;
    F.FProfileBaseDir := AProfileBaseDir;
    Result := F.Execute;
  finally
    F.Free;
  end;
end;

end.
