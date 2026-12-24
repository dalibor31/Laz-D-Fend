unit IconManagerFormUnit;

{ Icon manager - counterpart of oracle IconManagerFormUnit (ShowIconManager):
  selection of a profile icon from the IconLibrary folder or a custom file,
  with library management (Add/Delete/Tools).
  The form is built in code, like DataReaderForm. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, Menus;

type
  TIconManagerForm = class(TForm)
  private
    FList: TListBox;
    FPreview: TImage;
    FLibraryRadio: TRadioButton;
    FCustomRadio: TRadioButton;
    FCustomEdit: TEdit;
    FBtnBrowse: TBitBtn;
    FBtnDelete: TBitBtn;
    FIconName: string;
    FDefaultCustomFolder: string;
    FFiles: TStringList; // full paths (same order as FList)
    procedure BuildUI;
    procedure ReloadList;
    procedure UpdatePreview;
    procedure ListChange(Sender: TObject);
    procedure LibraryClick(Sender: TObject);
    procedure CustomChange(Sender: TObject);
    procedure CustomBrowseClick(Sender: TObject);
    procedure AddClick(Sender: TObject);
    procedure DeleteClick(Sender: TObject);
    procedure ToolsClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
    procedure AddSingleFile;
    procedure AddFromFolder;
    procedure OpenLibraryFolder;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function Execute(var AIcon: string;
      const ADefaultCustomFolder: string): Boolean;
  end;

function ShowIconManager(AOwner: TComponent; var AIcon: string;
  const ADefaultCustomFolder: string): Boolean;

implementation

uses
  IconLibraryUnit, DialogIconsUnit, Process, LanguageSetupUnit;

constructor TIconManagerForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('Menu', 'Extras.IconManager.Caption', 'Icon manager');
  Width := 620;
  Height := 470;
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  FFiles := TStringList.Create;
  BuildUI;
end;

destructor TIconManagerForm.Destroy;
begin
  FFiles.Free;
  inherited Destroy;
end;

procedure TIconManagerForm.BuildUI;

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

  function MkLabel(const ACaption: string; ALeft, ATop: Integer): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := Self;
    Result.Left := ALeft;
    Result.Top := ATop;
    Result.Caption := ACaption;
  end;

begin
  FLibraryRadio := TRadioButton.Create(Self);
  FLibraryRadio.Parent := Self;
  FLibraryRadio.Left := 8;
  FLibraryRadio.Top := 8;
  FLibraryRadio.Width := 200;
  FLibraryRadio.Height := 22;
  FLibraryRadio.Caption := LangStr('Menu', 'Extras.IconManager.IconType.Library', 'Icon from library');
  FLibraryRadio.Checked := True;
  FLibraryRadio.OnClick := @LibraryClick;

  FList := TListBox.Create(Self);
  FList.Parent := Self;
  FList.Left := 8;
  FList.Top := 34;
  FList.Width := 380;
  FList.Height := 300;
  FList.OnClick := @ListChange;
  FList.OnDblClick := @OkClick;

  MkLabel(LangStr('SetupForm', 'IconSets.Preview', 'Preview:'), 400, 34);
  FPreview := TImage.Create(Self);
  FPreview.Parent := Self;
  FPreview.Left := 400;
  FPreview.Top := 54;
  FPreview.Width := 200;
  FPreview.Height := 200;
  FPreview.Proportional := True;
  FPreview.Stretch := True;
  FPreview.Center := True;

  FCustomRadio := TRadioButton.Create(Self);
  FCustomRadio.Parent := Self;
  FCustomRadio.Left := 8;
  FCustomRadio.Top := 342;
  FCustomRadio.Width := 200;
  FCustomRadio.Height := 22;
  FCustomRadio.AutoSize := False;
  FCustomRadio.Caption := LangStr('Menu', 'Extras.IconManager.IconType.Custom', 'Custom icon file:');
  FCustomRadio.OnClick := @LibraryClick;

  FCustomEdit := TEdit.Create(Self);
  FCustomEdit.Parent := Self;
  FCustomEdit.Left := 8;
  FCustomEdit.Top := 366;
  FCustomEdit.Width := 520;
  FCustomEdit.Height := 26;
  FCustomEdit.OnChange := @CustomChange;

  FBtnBrowse := MkBtn('', 'folder_page.gif', 536, 364, 40, @CustomBrowseClick);
  FBtnBrowse.Caption := '...';

  MkBtn(LangStr('Global', 'Add', 'Add...'), 'add.gif', 8, 402, 110, @AddClick);
  FBtnDelete := MkBtn(LangStr('Global', 'Delete', 'Delete'), 'delete.gif', 124, 402, 110, @DeleteClick);
  MkBtn(LangStr('LazDFend', 'IconManagerTools', 'Tools'), 'wrench.gif', 240, 402, 110, @ToolsClick);
  MkBtn(LangStr('Global', 'OK', 'OK'), 'accept.gif', 394, 402, 100, @OkClick);
  MkBtn(LangStr('Global', 'Cancel', 'Cancel'), 'door_in.gif', 500, 402, 100, @CancelClick);
end;

procedure TIconManagerForm.ReloadList;
var
  i: Integer;
  SelName: string;
begin
  SelName := '';
  if FList.ItemIndex >= 0 then
    SelName := FList.Items[FList.ItemIndex];
  if SelName = '' then
    SelName := ExtractFileName(Trim(FIconName));
  ForceDirectories(IconLibraryDir);
  FFiles.Free;
  FFiles := ListIconFiles(IconLibraryDir);
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    for i := 0 to FFiles.Count - 1 do
      FList.Items.Add(ExtractFileName(FFiles[i]));
  finally
    FList.Items.EndUpdate;
  end;
  if SelName <> '' then
    for i := 0 to FList.Items.Count - 1 do
      if SameText(FList.Items[i], SelName) then
      begin
        FList.ItemIndex := i;
        Break;
      end;
  FBtnDelete.Enabled := FList.ItemIndex >= 0;
  UpdatePreview;
end;

procedure TIconManagerForm.UpdatePreview;
var
  Bmp: TBitmap;
  FileName: string;
begin
  FPreview.Picture.Clear;
  FileName := '';
  if FCustomRadio.Checked then
    FileName := Trim(FCustomEdit.Text)
  else if FList.ItemIndex >= 0 then
    FileName := FFiles[FList.ItemIndex];
  if (FileName = '') or (not FileExists(FileName)) then
  begin
    FPreview.Invalidate;
    Exit;
  end;
  Bmp := LoadBitmapFromFile(FileName, 160, 160, True);
  if Bmp <> nil then
  begin
    try
      FPreview.Picture.Bitmap.Assign(Bmp);
    finally
      Bmp.Free;
    end;
  end;
  FPreview.Invalidate;
end;

procedure TIconManagerForm.ListChange(Sender: TObject);
begin
  FLibraryRadio.Checked := True;
  FBtnDelete.Enabled := FList.ItemIndex >= 0;
  UpdatePreview;
end;

procedure TIconManagerForm.LibraryClick(Sender: TObject);
begin
  { the radio state has already been set by the click }
  UpdatePreview;
end;

procedure TIconManagerForm.CustomChange(Sender: TObject);
begin
  FCustomRadio.Checked := True;
  UpdatePreview;
end;

procedure TIconManagerForm.CustomBrowseClick(Sender: TObject);
var
  Dlg: TOpenDialog;
  Dir: string;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'ChooseIconFile', 'Choose icon file');
    Dlg.Filter := LangStr('Menu', 'Extras.IconManager.Filter',
      'Icon and image files (*.ico,*.png,*.jpeg,*.jpg,*.gif,*.bmp)|*.ico;*.png;*.jpeg;*.jpg;*.gif;*.bmp|Icon files (*.ico)|*.ico|All files (*.*)|*.*');
    Dir := ExtractFilePath(Trim(FCustomEdit.Text));
    if Dir = '' then Dir := FDefaultCustomFolder;
    if Dir = '' then Dir := IconLibraryDir;
    Dlg.InitialDir := Dir;
    Dlg.FileName := Trim(FCustomEdit.Text);
    if Dlg.Execute then
    begin
      FCustomEdit.Text := Dlg.FileName;
      FCustomRadio.Checked := True;
      UpdatePreview;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TIconManagerForm.AddSingleFile;
var
  Dlg: TOpenDialog;
  Dest, S: string;
  MS: TMemoryStream;
begin
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'AddIconToLibrary', 'Add icon to library');
    Dlg.Filter := LangStr('Menu', 'Extras.IconManager.Filter',
      'Icon and image files (*.ico,*.png,*.jpeg,*.jpg,*.gif,*.bmp)|*.ico;*.png;*.jpeg;*.jpg;*.gif;*.bmp|Icon files (*.ico)|*.ico|All files (*.*)|*.*');
    Dlg.InitialDir := FDefaultCustomFolder;
    if not Dlg.Execute then Exit;
    Dest := IconLibraryDir + ExtractFileName(Dlg.FileName);
    MS := TMemoryStream.Create;
    try
      try
        MS.LoadFromFile(Dlg.FileName);
        MS.SaveToFile(Dest); // oracle single-add: overwrite
      except
        on E: Exception do
        begin
          MessageDlg(Format(LangStr('LazDFend', 'CouldNotCopyFile', 'Could not copy file: %s'), [E.Message]), mtError, [mbOK], 0);
          Exit;
        end;
      end;
    finally
      MS.Free;
    end;
    S := ExtractFileName(Dlg.FileName);
    FIconName := S;
    ReloadList;
    FLibraryRadio.Checked := True;
    UpdatePreview;
  finally
    Dlg.Free;
  end;
end;

procedure TIconManagerForm.AddFromFolder;
var
  Dlg: TSelectDirectoryDialog;
  Copied: Integer;
begin
  Dlg := TSelectDirectoryDialog.Create(Self);
  try
    Dlg.Title := LangStr('LazDFend', 'AddIconsFromFolderRecursiveIco', 'Add icons from folder (recursive, .ico)');
    Dlg.InitialDir := FDefaultCustomFolder;
    if not Dlg.Execute then Exit;
    Copied := CopyIconsFromFolder(Dlg.FileName, IconLibraryDir);
    ReloadList;
    FList.ItemIndex := -1;
    MessageDlg(Format(LangStr('LazDFend', 'CopiedIconSToTheLibrary', 'Copied %s icon(s) to the library.'), [IntToStr(Copied)]),
      mtInformation, [mbOK], 0);
  finally
    Dlg.Free;
  end;
end;

procedure TIconManagerForm.AddClick(Sender: TObject);
begin
  if MessageDlg(LangStr('LazDFend', 'AddIconsFromAFolderRecursiveIco', 'Add icons from a folder (recursive .ico)?'),
      LangStr('LazDFend', 'YesAddFromFolderNoAddA', 'Yes = add from folder, No = add a single file.'),
      mtConfirmation, [mbYes, mbNo], 0) = mrYes then
    AddFromFolder
  else
    AddSingleFile;
end;

procedure TIconManagerForm.DeleteClick(Sender: TObject);
var
  F: string;
begin
  if FList.ItemIndex < 0 then Exit;
  F := FFiles[FList.ItemIndex];
  if MessageDlg(LangStr('LazDFend', 'DeleteIcon', 'Delete icon?'),
      Format(LangStr('LazDFend', 'DeleteFromTheLibrary', 'Delete "%s" from the library?'), [ExtractFileName(F)]),
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  if not SysUtils.DeleteFile(F) then
  begin
    MessageDlg(LangStr('LazDFend', 'CouldNotDeleteIconFile', 'Could not delete icon file.'), mtError, [mbOK], 0);
    Exit;
  end;
  FIconName := '';
  ReloadList;
end;

procedure TIconManagerForm.OpenLibraryFolder;
var
  Proc: TProcess;
begin
  Proc := TProcess.Create(nil);
  try
    Proc.Executable := 'xdg-open';
    Proc.Parameters.Add(IconLibraryDir);
    Proc.Execute;
  except
    ShowMessage(LangStr('LazDFend', 'OpeningTheFolderIsNotSupportedOn', 'Opening the folder is not supported on this system.'));
  end;
  Proc.Free;
end;

procedure TIconManagerForm.ToolsClick(Sender: TObject);
var
  Choice: Integer;
begin
  Choice := MessageDlg(LangStr('LazDFend', 'ToolsYesOpenLibraryFolderNoRename', 'Tools: Yes = open library folder, No = rename extensions to lowercase'),
    mtConfirmation, [mbYes, mbNo, mbCancel], 0);
  case Choice of
    mrYes: OpenLibraryFolder;
    mrNo:
      begin
        RenameIconExtensions(IconLibraryDir, False);
        ReloadList;
      end;
    mrCancel:
      begin
        if MessageDlg(LangStr('LazDFend', 'RenameExtensionsToUPPERCASEInsteadOfLowercase', 'Rename extensions to UPPERCASE instead of lowercase?'),
            mtConfirmation, [mbYes, mbNo], 0) = mrYes then
        begin
          RenameIconExtensions(IconLibraryDir, True);
          ReloadList;
        end;
      end;
  end;
end;

procedure TIconManagerForm.OkClick(Sender: TObject);
begin
  if FLibraryRadio.Checked then
  begin
    if FList.ItemIndex >= 0 then
      FIconName := FList.Items[FList.ItemIndex]
    else
      FIconName := '';
  end
  else
    FIconName := Trim(FCustomEdit.Text);
  ModalResult := mrOk;
end;

procedure TIconManagerForm.CancelClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

function TIconManagerForm.Execute(var AIcon: string;
  const ADefaultCustomFolder: string): Boolean;
begin
  FIconName := Trim(AIcon);
  FDefaultCustomFolder := ADefaultCustomFolder;
  ReloadList;
  if ExtractFilePath(FIconName) = '' then
  begin
    FLibraryRadio.Checked := True;
    if FList.ItemIndex < 0 then
      FBtnDelete.Enabled := False;
  end
  else
  begin
    FCustomRadio.Checked := True;
    FCustomEdit.Text := FIconName;
  end;
  Result := ShowModal = mrOk;
  if Result then
    AIcon := FIconName;
end;

function ShowIconManager(AOwner: TComponent; var AIcon: string;
  const ADefaultCustomFolder: string): Boolean;
var
  F: TIconManagerForm;
begin
  F := TIconManagerForm.Create(AOwner);
  try
    Result := F.Execute(AIcon, ADefaultCustomFolder);
  finally
    F.Free;
  end;
end;

end.
