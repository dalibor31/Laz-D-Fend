unit CreateShortcutFormUnit;

{ Create shortcut dialog + batch form - counterpart of oracle
  CreateShortcutFormUnit / CreateShortcutsFormUnit, adapted to
  Linux .desktop shortcuts (Windows .lnk is not done, TODO G9).
  Forms are built in code, like DataReaderForm. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, CheckLst, GameProfileUnit;

type
  TCreateShortcutForm = class(TForm)
  private
    FProfile: TGameProfile;
    FEdtName: TEdit;
    FEdtComment: TEdit;
    FRadDesktop: TRadioButton;
    FRadStartmenu: TRadioButton;
    FEdtStartmenuSub: TEdit;
    FChkIcon: TCheckBox;
    procedure BuildUI;
    procedure OkClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
    procedure RadioClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    function Execute(AProfile: TGameProfile): Boolean;
  end;

  TCreateShortcutsForm = class(TForm)
  private
    FProfiles: TList;
    FCheckList: TCheckListBox;
    FEdtFolder: TEdit;
    FChkIcons: TCheckBox;
    procedure BuildUI;
    procedure BrowseClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
    function Execute(AProfiles: TList): Boolean;
  end;

function ShowCreateShortcutDialog(AOwner: TComponent;
  AProfile: TGameProfile): Boolean;
function ShowCreateShortcutsDialog(AOwner: TComponent;
  AProfiles: TList): Boolean;

implementation

uses
  ShortcutUnit, ScummVMUnit, DialogIconsUnit, LanguageSetupUnit;

function HomeDir: string;
begin
  Result := SysUtils.GetEnvironmentVariable('HOME');
  if Result = '' then
    Result := SysUtils.GetEnvironmentVariable('USERPROFILE');
end;

function DesktopDir: string;
begin
  Result := IncludeTrailingPathDelimiter(HomeDir + PathDelim + 'Desktop');
end;

function StartmenuDir: string;
begin
  Result := IncludeTrailingPathDelimiter(HomeDir + PathDelim +
    '.local' + PathDelim + 'share' + PathDelim + 'applications');
end;

{ TCreateShortcutForm }

constructor TCreateShortcutForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('CreateShortcutForm', 'Caption', 'Create shortcut');
  Width := 520;
  Height := 300;
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  BuildUI;
end;

procedure TCreateShortcutForm.BuildUI;

  function MkLabel(const ACaption: string; ATop: Integer): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := Self;
    Result.Left := 8;
    Result.Top := ATop;
    Result.Caption := ACaption;
  end;

  function MkEdit(ATop, AWidth: Integer): TEdit;
  begin
    Result := TEdit.Create(Self);
    Result.Parent := Self;
    Result.Left := 8;
    Result.Top := ATop;
    Result.Width := AWidth;
    Result.Height := 26;
  end;

  function MkBtn(const ACaption, AGif: string; ALeft: Integer;
    AHandler: TNotifyEvent): TBitBtn;
  begin
    Result := TBitBtn.Create(Self);
    Result.Parent := Self;
    Result.Left := ALeft;
    Result.Top := 232;
    Result.Width := 110;
    Result.Height := 28;
    Result.Caption := ACaption;
    SetBtnGlyph(Result, AGif);
    Result.OnClick := AHandler;
  end;

begin
  MkLabel(LangStr('CreateShortcutForm', 'LinkName', 'Link name:'), 8);
  FEdtName := MkEdit(26, 500);
  MkLabel(LangStr('CreateShortcutForm', 'LinkComment', 'Comment:'), 60);
  FEdtComment := MkEdit(78, 500);

  FRadDesktop := TRadioButton.Create(Self);
  FRadDesktop.Parent := Self;
  FRadDesktop.Left := 8;
  FRadDesktop.Top := 112;
  FRadDesktop.Width := 200;
  FRadDesktop.Height := 22;
  FRadDesktop.Caption := LangStr('CreateShortcutForm', 'Desktop', 'Desktop');
  FRadDesktop.Checked := True;
  FRadDesktop.OnClick := @RadioClick;

  FRadStartmenu := TRadioButton.Create(Self);
  FRadStartmenu.Parent := Self;
  FRadStartmenu.Left := 8;
  FRadStartmenu.Top := 136;
  FRadStartmenu.Width := 200;
  FRadStartmenu.Height := 22;
  FRadStartmenu.Caption := LangStr('CreateShortcutForm', 'Startmenu', 'Start menu (applications)');
  FRadStartmenu.OnClick := @RadioClick;

  FEdtStartmenuSub := TEdit.Create(Self);
  FEdtStartmenuSub.Parent := Self;
  FEdtStartmenuSub.Left := 216;
  FEdtStartmenuSub.Top := 134;
  FEdtStartmenuSub.Width := 292;
  FEdtStartmenuSub.Height := 24;
  FEdtStartmenuSub.Text := 'DOSBox';
  FEdtStartmenuSub.Enabled := False;

  FChkIcon := TCheckBox.Create(Self);
  FChkIcon.Parent := Self;
  FChkIcon.Left := 8;
  FChkIcon.Top := 168;
  FChkIcon.Width := 400;
  FChkIcon.Height := 22;
  FChkIcon.Caption := LangStr('CreateShortcutForm', 'UseProfileIcon', 'Use profile icon');

  MkBtn(LangStr('Global', 'OK', 'OK'), 'accept.gif', 280, @OkClick);
  MkBtn(LangStr('Global', 'Cancel', 'Cancel'), 'door_in.gif', 398, @CancelClick);
end;

procedure TCreateShortcutForm.RadioClick(Sender: TObject);
begin
  FEdtStartmenuSub.Enabled := FRadStartmenu.Checked;
end;

procedure TCreateShortcutForm.OkClick(Sender: TObject);
var
  Dir, Dest, IconFile, Err: string;
begin
  if Trim(FEdtName.Text) = '' then
  begin
    ShowMessage(LangStr('LazDFend', 'LinkNameIsEmpty', 'Link name is empty.'));
    Exit;
  end;
  if FRadDesktop.Checked then
    Dir := DesktopDir
  else
    Dir := IncludeTrailingPathDelimiter(StartmenuDir +
      FEdtStartmenuSub.Text);
  if not ForceDirectories(Dir) then
  begin
    ShowMessage(Format(LangStr('LazDFend', 'CouldNotCreateFolder', 'Could not create folder: %s'), [Dir]));
    Exit;
  end;
  Dest := Dir + MakeFileSysOKName(Trim(FEdtName.Text)) + '.desktop';
  IconFile := '';
  if FChkIcon.Checked then
    IconFile := ProfileIconAbsPath(FProfile);
  if not WriteDOSBoxShortcut(FProfile, Dest, Trim(FEdtName.Text),
      Trim(FEdtComment.Text), IconFile, False, Err) then
  begin
    ShowMessage(Err);
    Exit;
  end;
  ModalResult := mrOk;
end;

procedure TCreateShortcutForm.CancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

function TCreateShortcutForm.Execute(AProfile: TGameProfile): Boolean;
var
  IconPath: string;
begin
  FProfile := AProfile;
  FEdtName.Text := AProfile.Name;
  FEdtComment.Text := Format(LangStr('CreateShortcutForm', 'RunGameInDOSBox',
    'Run %s in DOSBox'), [AProfile.Name]);
  IconPath := ProfileIconAbsPath(AProfile);
  FChkIcon.Enabled := IconPath <> '';
  FChkIcon.Checked := IconPath <> '';
  Result := ShowModal = mrOk;
end;

{ TCreateShortcutsForm }

constructor TCreateShortcutsForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('CreateShortcuts', 'Caption', 'Create shortcuts');
  Width := 620;
  Height := 480;
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  BuildUI;
end;

procedure TCreateShortcutsForm.BuildUI;

  function MkBtn(const ACaption, AGif: string; ALeft, ATop, AWidth: Integer;
    AHandler: TNotifyEvent): TBitBtn;
  begin
    Result := TBitBtn.Create(Self);
    Result.Parent := Self;
    Result.Left := ALeft;
    Result.Top := ATop;
    Result.Width := AWidth;
    Result.Height := 28;
    Result.Caption := ACaption;
    SetBtnGlyph(Result, AGif);
    Result.OnClick := AHandler;
  end;

var
  Lbl: TLabel;
begin
  Lbl := TLabel.Create(Self);
  Lbl.Parent := Self;
  Lbl.Left := 8;
  Lbl.Top := 8;
  Lbl.Caption := LangStr('LazDFend', 'Games', 'Games:');

  FCheckList := TCheckListBox.Create(Self);
  FCheckList.Parent := Self;
  FCheckList.Left := 8;
  FCheckList.Top := 26;
  FCheckList.Width := 596;
  FCheckList.Height := 300;
  FCheckList.ItemHeight := 24;

  Lbl := TLabel.Create(Self);
  Lbl.Parent := Self;
  Lbl.Left := 8;
  Lbl.Top := 334;
  Lbl.Caption := LangStr('CreateShortcuts', 'InfoWine', 'Target folder:');

  FEdtFolder := TEdit.Create(Self);
  FEdtFolder.Parent := Self;
  FEdtFolder.Left := 8;
  FEdtFolder.Top := 352;
  FEdtFolder.Width := 496;
  FEdtFolder.Height := 26;
  FEdtFolder.Text := DesktopDir;

  MkBtn('...', 'folder_page.gif', 512, 350, 40, @BrowseClick);

  FChkIcons := TCheckBox.Create(Self);
  FChkIcons.Parent := Self;
  FChkIcons.Left := 8;
  FChkIcons.Top := 384;
  FChkIcons.Width := 300;
  FChkIcons.Height := 22;
  FChkIcons.Caption := LangStr('CreateShortcuts', 'UseProfileIcons', 'Use profile icons');
  FChkIcons.Checked := True;

  MkBtn(LangStr('Global', 'OK', 'OK'), 'accept.gif', 394, 416, 100, @OkClick);
  MkBtn(LangStr('Global', 'Cancel', 'Cancel'), 'door_in.gif', 502, 416, 100, @CancelClick);
end;

procedure TCreateShortcutsForm.BrowseClick(Sender: TObject);
var
  Dlg: TSelectDirectoryDialog;
begin
  Dlg := TSelectDirectoryDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'TargetFolder', 'Target folder');
    Dlg.InitialDir := FEdtFolder.Text;
    if Dlg.Execute then
      FEdtFolder.Text := Dlg.FileName;
  finally
    Dlg.Free;
  end;
end;

procedure TCreateShortcutsForm.OkClick(Sender: TObject);
var
  i, OkCount: Integer;
  P: TGameProfile;
  Dest, IconFile, Err, Failed: string;
  Dir: string;
begin
  Dir := IncludeTrailingPathDelimiter(Trim(FEdtFolder.Text));
  if Dir = '' then
  begin
    ShowMessage(LangStr('LazDFend', 'TargetFolderIsEmpty', 'Target folder is empty.'));
    Exit;
  end;
  if not ForceDirectories(Dir) then
  begin
    ShowMessage(Format(LangStr('LazDFend', 'CouldNotCreateFolder', 'Could not create folder: %s'), [Dir]));
    Exit;
  end;
  OkCount := 0;
  Failed := '';
  for i := 0 to FCheckList.Items.Count - 1 do
  begin
    if not FCheckList.Checked[i] then Continue;
    P := TGameProfile(FProfiles[i]);
    IconFile := '';
    if FChkIcons.Checked then
      IconFile := ProfileIconAbsPath(P);
    Dest := Dir + MakeFileSysOKName(P.Name) + '.desktop';
    if WriteDOSBoxShortcut(P, Dest, P.Name,
        Format(LangStr('CreateShortcutForm', 'RunGameInDOSBox',
          'Run %s in DOSBox'), [P.Name]), IconFile,
        ProfileIsScummVM(P), Err) then
      Inc(OkCount)
    else
    begin
      if Failed <> '' then Failed := Failed + LineEnding;
      Failed := Failed + P.Name + ': ' + Err;
    end;
  end;
  if OkCount = 0 then
    ShowMessage(Format(LangStr('LazDFend', 'NoShortcutsCreated', 'No shortcuts created.[13][10]%s'), [Failed]))
  else if Failed <> '' then
    ShowMessage(Format(LangStr('LazDFend', 'CreatedShortcutSFailures', 'Created %s shortcut(s).[13][10]Failures:[13][10]%s'), [IntToStr(OkCount), Failed]))
  else
    ShowMessage(Format(LangStr('LazDFend', 'CreatedShortcutSIn', 'Created %s shortcut(s) in %s'), [IntToStr(OkCount), Dir]));
  ModalResult := mrOk;
end;

procedure TCreateShortcutsForm.CancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

function TCreateShortcutsForm.Execute(AProfiles: TList): Boolean;
var
  i: Integer;
begin
  FProfiles := AProfiles;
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

{ global }

function ShowCreateShortcutDialog(AOwner: TComponent;
  AProfile: TGameProfile): Boolean;
var
  F: TCreateShortcutForm;
begin
  Result := False;
  if AProfile = nil then Exit;
  if ProfileIsScummVM(AProfile) then
  begin
    ShowMessage(LangStr('LazDFend', 'LinuxShortcutsAreNotAvailableForScummVM', 'Linux shortcuts are not available for ScummVM profiles.'));
    Exit;
  end;
{$IFDEF WINDOWS}
  ShowMessage(LangStr('LazDFend', 'LinuxShortcutsDesktopAreOnlyCreatedOn', 'Linux shortcuts (.desktop) are only created on Linux in this build.'));
  Exit;
{$ELSE}
  F := TCreateShortcutForm.Create(AOwner);
  try
    Result := F.Execute(AProfile);
  finally
    F.Free;
  end;
{$ENDIF}
end;

function ShowCreateShortcutsDialog(AOwner: TComponent;
  AProfiles: TList): Boolean;
var
  F: TCreateShortcutsForm;
begin
  Result := False;
  if (AProfiles = nil) or (AProfiles.Count = 0) then Exit;
{$IFDEF WINDOWS}
  ShowMessage(LangStr('LazDFend', 'LinuxShortcutsDesktopAreOnlyCreatedOn', 'Linux shortcuts (.desktop) are only created on Linux in this build.'));
{$ELSE}
  F := TCreateShortcutsForm.Create(AOwner);
  try
    Result := F.Execute(AProfiles);
  finally
    F.Free;
  end;
{$ENDIF}
end;

end.
