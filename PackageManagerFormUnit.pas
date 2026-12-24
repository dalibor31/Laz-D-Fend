unit PackageManagerFormUnit;

{ Package manager - counterpart of oracle PackageManagerFormUnit
  (simplified to local packages: online repositories and
  PackageDB lists from oracle were not carried over). Manages .zip
  packages in a folder: Install / Create from selected profile /
  Delete. The form is built in code, like DataReaderForm. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, GameProfileUnit;

type
  TPackageManagerForm = class(TForm)
  private
    FFolderEdit: TEdit;
    FList: TListBox;
    FStatus: TLabel;
    FProfilesDir: string;
    FBaseDir: string;
    FSourceProfile: TGameProfile;
    FInstalled: TList;
    procedure BuildUI;
    procedure RefreshList;
    procedure BrowseClick(Sender: TObject);
    procedure RefreshClick(Sender: TObject);
    procedure InstallClick(Sender: TObject);
    procedure CreateClick(Sender: TObject);
    procedure DeleteClick(Sender: TObject);
    procedure CloseClick(Sender: TObject);
    procedure ListDblClick(Sender: TObject);
    procedure SetStatus(const S: string);
  public
    constructor Create(AOwner: TComponent); override;
    function Execute(const AProfilesDir, ABaseDir: string;
      ASourceProfile: TGameProfile; AInstalled: TList): Boolean;
  end;

function ShowPackageManager(AOwner: TComponent;
  const AProfilesDir, ABaseDir: string;
  ASourceProfile: TGameProfile; AInstalled: TList): Boolean;

implementation

uses
  DialogIconsUnit, PackageUnit, ShortcutUnit, LanguageSetupUnit;

constructor TPackageManagerForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('PackageManager', 'Caption', 'Packages manager');
  Width := 620;
  Height := 460;
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  BuildUI;
end;

procedure TPackageManagerForm.BuildUI;

  function MkLabel(const ACaption: string; ATop: Integer): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := Self;
    Result.Left := 8;
    Result.Top := ATop;
    Result.Caption := ACaption;
  end;

  function MkBtn(const ACaption, AGif: string; ALeft: Integer;
    AHandler: TNotifyEvent): TBitBtn;
  begin
    Result := TBitBtn.Create(Self);
    Result.Parent := Self;
    Result.Left := ALeft;
    Result.Top := 392;
    Result.Width := 130;
    Result.Height := 28;
    Result.Caption := ACaption;
    SetBtnGlyph(Result, AGif);
    Result.OnClick := AHandler;
  end;

var
  B: TBitBtn;
begin
  MkLabel(LangStr('LazDFend', 'PackagesFolder', 'Packages folder') + ':', 8);
  FFolderEdit := TEdit.Create(Self);
  FFolderEdit.Parent := Self;
  FFolderEdit.Left := 8;
  FFolderEdit.Top := 26;
  FFolderEdit.Width := 440;
  FFolderEdit.Height := 26;

  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 456;
  B.Top := 24;
  B.Width := 76;
  B.Height := 28;
  B.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  SetBtnGlyph(B, 'folder_page.gif');
  B.OnClick := @BrowseClick;

  B := TBitBtn.Create(Self);
  B.Parent := Self;
  B.Left := 540;
  B.Top := 24;
  B.Width := 72;
  B.Height := 28;
  B.Caption := LangStr('LazDFend', 'Refresh', 'Refresh');
  SetBtnGlyph(B, 'arrow_refresh.gif');
  B.OnClick := @RefreshClick;

  MkLabel(LangStr('LazDFend', 'PackageManagerPackagesLabel', 'Packages:'), 60);
  FList := TListBox.Create(Self);
  FList.Parent := Self;
  FList.Left := 8;
  FList.Top := 78;
  FList.Width := 604;
  FList.Height := 290;
  FList.OnDblClick := @ListDblClick;

  FStatus := MkLabel('', 372);
  FStatus.Width := 600;

  MkBtn(LangStr('LazDFend', 'PackageManagerInstallButton', 'Install'), 'accept.gif', 8, @InstallClick);
  MkBtn(LangStr('LazDFend', 'PackageManagerCreateFromProfile', 'Create from profile'), 'add.gif', 144, @CreateClick).Width := 150;
  MkBtn(LangStr('Global', 'Delete', 'Delete'), 'delete.gif', 300, @DeleteClick);
  MkBtn(LangStr('Global', 'Close', 'Close'), 'door_in.gif', 482, @CloseClick);
end;

procedure TPackageManagerForm.SetStatus(const S: string);
begin
  FStatus.Caption := S;
  Application.ProcessMessages;
end;

procedure TPackageManagerForm.RefreshList;
var
  Rec: TSearchRec;
  Base: string;
  Names: TStringList;
  i: Integer;
begin
  Base := IncludeTrailingPathDelimiter(Trim(FFolderEdit.Text));
  Names := TStringList.Create;
  try
    if (Base <> '') and DirectoryExists(Base) then
    begin
      if FindFirst(Base + '*.zip', faAnyFile, Rec) = 0 then
      try
        repeat
          if (Rec.Attr and faDirectory) = 0 then
            Names.Add(Rec.Name);
        until FindNext(Rec) <> 0;
      finally
        FindClose(Rec);
      end;
    end;
    Names.Sort;
    FList.Items.BeginUpdate;
    try
      FList.Items.Clear;
      for i := 0 to Names.Count - 1 do
        FList.Items.Add(Names[i]);
    finally
      FList.Items.EndUpdate;
    end;
    if FList.Items.Count > 0 then
      FList.ItemIndex := 0;
    SetStatus(Format(LangStr('LazDFend', 'PackageSIn', '%s package(s) in %s'), [IntToStr(Names.Count), Base]));
  finally
    Names.Free;
  end;
end;

procedure TPackageManagerForm.BrowseClick(Sender: TObject);
var
  Dlg: TSelectDirectoryDialog;
begin
  Dlg := TSelectDirectoryDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'PackagesFolder', 'Packages folder');
    Dlg.InitialDir := FFolderEdit.Text;
    if Dlg.Execute then
    begin
      FFolderEdit.Text := Dlg.FileName;
      RefreshList;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TPackageManagerForm.RefreshClick(Sender: TObject);
begin
  RefreshList;
end;

procedure TPackageManagerForm.InstallClick(Sender: TObject);
var
  ZipPath, Err: string;
  P: TGameProfile;
begin
  if FList.ItemIndex < 0 then
  begin
    ShowMessage(LangStr('LazDFend', 'SelectAPackageFirst', 'Select a package first.'));
    Exit;
  end;
  ZipPath := IncludeTrailingPathDelimiter(Trim(FFolderEdit.Text)) +
    FList.Items[FList.ItemIndex];
  SetStatus(Format(LangStr('LazDFend', 'Installing', 'Installing %s...'), [FList.Items[FList.ItemIndex]]));
  P := InstallGamePackage(ZipPath, FProfilesDir, FBaseDir, Err);
  if P = nil then
  begin
    ShowMessage(Format(LangStr('LazDFend', 'InstallFailed', 'Install failed: %s'), [Err]));
    SetStatus(Format(LangStr('LazDFend', 'InstallFailed', 'Install failed: %s'), [Err]));
    Exit;
  end;
  if FInstalled <> nil then
    FInstalled.Add(P)
  else
    P.Free;
  SetStatus(Format(LangStr('LazDFend', 'Installed', 'Installed: %s'), [P.Name]));
end;

procedure TPackageManagerForm.ListDblClick(Sender: TObject);
begin
  InstallClick(Sender);
end;

procedure TPackageManagerForm.CreateClick(Sender: TObject);
var
  Dlg: TSaveDialog;
  Err: string;
begin
  if FSourceProfile = nil then
  begin
    ShowMessage(LangStr('LazDFend', 'SelectAGameInTheGamesList2', 'Select a game in the games list first, then create a package from it.'));
    Exit;
  end;
  Dlg := TSaveDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'CreatePackage', 'Create package');
    Dlg.Filter := LangStr('LazDFend', 'FilterZIPPackages', 'ZIP packages (*.zip)|*.zip');
    Dlg.DefaultExt := 'zip';
    Dlg.InitialDir := Trim(FFolderEdit.Text);
    Dlg.FileName := MakeFileSysOKName(FSourceProfile.Name) + '.zip';
    if not Dlg.Execute then Exit;
    SetStatus(LangStr('LazDFend', 'CreatingPackage', 'Creating package...'));
    if CreateGamePackage(FSourceProfile, Dlg.FileName, Err) then
    begin
      SetStatus(Format(LangStr('LazDFend', 'PackageCreated', 'Package created: %s'), [Dlg.FileName]));
      RefreshList;
    end
    else
      ShowMessage(Format(LangStr('LazDFend', 'CreatingPackageFailed', 'Creating package failed: %s'), [Err]));
  finally
    Dlg.Free;
  end;
end;

procedure TPackageManagerForm.DeleteClick(Sender: TObject);
var
  ZipPath: string;
begin
  if FList.ItemIndex < 0 then
  begin
    ShowMessage(LangStr('LazDFend', 'SelectAPackageFirst', 'Select a package first.'));
    Exit;
  end;
  ZipPath := IncludeTrailingPathDelimiter(Trim(FFolderEdit.Text)) +
    FList.Items[FList.ItemIndex];
  if MessageDlg(LangStr('LazDFend', 'DeletePackage', 'Delete package?'),
      Format(LangStr('LazDFend', 'DeletePackageFile', 'Delete package file "%s"?'), [FList.Items[FList.ItemIndex]]),
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  if not SysUtils.DeleteFile(ZipPath) then
  begin
    ShowMessage(LangStr('LazDFend', 'CouldNotDeletePackageFile', 'Could not delete package file.'));
    Exit;
  end;
  RefreshList;
end;

procedure TPackageManagerForm.CloseClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

function TPackageManagerForm.Execute(const AProfilesDir,
  ABaseDir: string; ASourceProfile: TGameProfile;
  AInstalled: TList): Boolean;
begin
  FProfilesDir := AProfilesDir;
  FBaseDir := ABaseDir;
  FSourceProfile := ASourceProfile;
  FInstalled := AInstalled;
  FFolderEdit.Text := IncludeTrailingPathDelimiter(ABaseDir) + 'Packages' + PathDelim;
  RefreshList;
  Result := ShowModal = mrOk;
end;

function ShowPackageManager(AOwner: TComponent;
  const AProfilesDir, ABaseDir: string;
  ASourceProfile: TGameProfile; AInstalled: TList): Boolean;
var
  F: TPackageManagerForm;
begin
  F := TPackageManagerForm.Create(AOwner);
  try
    Result := F.Execute(AProfilesDir, ABaseDir, ASourceProfile, AInstalled);
  finally
    F.Free;
  end;
end;

end.
