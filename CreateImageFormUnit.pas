unit CreateImageFormUnit;

{ Create image dialog - counterpart of oracle CreateImageUnit.pas
  (Floppy/HD tabs): format/FAT, bootable + FreeDOS upgrades
  (keyboard/mouse/memory manager/disk tools/editor/DosZip)
  and CreateProfile checkbox (new profile for a boot image via
  NewProfileFromImageCreator). WriteToFloppy and ISO/Expand/
  BuildImage dialogs are not ported (deferred to TODO). FAT:
  mkfs.vfat if available, otherwise our deterministic FAT
  formatter from CreateImageToolsUnit. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, ComCtrls, Spin, GameProfileUnit;

var
  { Oracle NewProfileFromImageCreator: profile created from the dialog
    (CreateProfile checkbox); the main form saves it and adds it to the list. }
  NewProfileFromImageCreator: TGameProfile = nil;

{ Shows the dialog; returns the path of the created file or ''.
  AProfileBaseDir = folder relative to which relative paths of the
  new profile are calculated (in our case the parent of the Confs folder). }
function ShowCreateImageDialog(AOwner: TComponent;
  const AProfileBaseDir: string = ''): string;
{ I5 batch 15b: image from folder / image extraction to folder.
  WriteToFloppy from the oracle dialog is not ported (deferred to
  TODO); the core goes via ImageFromFolder/ExtractImageToFolder
  from CreateImageToolsUnit. }
function ShowImageFromFolderDialog(AOwner: TComponent): Boolean;
function ShowExtractImageDialog(AOwner: TComponent): Boolean;

implementation

uses
  PrgSetupUnit, LanguageSetupUnit, DialogIconsUnit, CreateImageToolsUnit,
  DosBoxUnit, LclIntf;

type
  TCreateImageForm = class(TForm)
  private
    FPageControl: TPageControl;
    FFloppyType: TComboBox;
    FCyl, FHeads, FSPT: TComboBox;
    FFloppySizeLbl: TLabel;
    FHDSizeEdit: TEdit;
    FHDGeoLbl: TLabel;
    FFileEdit: TEdit;
    FFatChk: TCheckBox;
    FMakeBootableChk: TCheckBox;
    FKeyboardChk: TCheckBox;
    FMouseChk: TCheckBox;
    FMemMgrChk: TCheckBox;
    FDiskToolsChk: TCheckBox;
    FEditChk: TCheckBox;
    FDoszipChk: TCheckBox;
    FCreateProfileChk: TCheckBox;
    FNeedFreeDOSLbl: TLabel;
    FProfileBaseDir: string;
    procedure TypeChange(Sender: TObject);
    procedure DataChange(Sender: TObject);
    procedure HDSizeChange(Sender: TObject);
    procedure BrowseClick(Sender: TObject);
    procedure FormatChange(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure CalcFloppySize;
    procedure OpenHelpPageLocal(const APageFile: string);
  public
    constructor Create(AOwner: TComponent; const AProfileBaseDir: string);
    function Execute: string;
  end;

const
  FloppyCylinders: array[0..7] of Integer = (40, 40, 40, 40, 80, 80, 80, 80);
  FloppyHeads: array[0..7] of Integer = (1, 1, 2, 2, 2, 2, 2, 2);
  FloppySPT: array[0..7] of Integer = (8, 9, 8, 9, 9, 15, 18, 36);
  FloppyTypeNames: array[0..8] of string = (
    '5,25" single-sided, double density (DD)',
    '5,25" single-sided, double density (DD)',
    '5,25" double-sided, double density (DD)',
    '5,25" double-sided, double density (DD)',
    '3,5" double-sided, double density (DD)',
    '5,25" double-sided, high-density (HD)',
    '3,5" double-sided, high-density (HD)',
    '3,5" double-sided, extended density (ED)',
    'Custom format');

procedure TCreateImageForm.OpenHelpPageLocal(const APageFile: string);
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

procedure TCreateImageForm.CalcFloppySize;
var
  C, H, S: Integer;
begin
  C := StrToIntDef(Trim(FCyl.Text), 0);
  H := StrToIntDef(Trim(FHeads.Text), 0);
  S := StrToIntDef(Trim(FSPT.Text), 0);
  if (C > 0) and (H > 0) and (S > 0) then
    FFloppySizeLbl.Caption :=
      LangStr('CreateImageForm', 'Floppy.Imagesize', 'Image size') +
      ': ' + IntToStr(C * H * S * 512 div 1024) + ' KB'
  else
    FFloppySizeLbl.Caption :=
      LangStr('CreateImageForm', 'Floppy.Imagesize', 'Image size') + ': ?';
end;

procedure TCreateImageForm.TypeChange(Sender: TObject);
var
  Idx: Integer;
begin
  Idx := FFloppyType.ItemIndex;
  if (Idx < 0) or (Idx > 7) then Exit;
  FCyl.Text := IntToStr(FloppyCylinders[Idx]);
  FHeads.Text := IntToStr(FloppyHeads[Idx]);
  FSPT.Text := IntToStr(FloppySPT[Idx]);
  CalcFloppySize;
end;

procedure TCreateImageForm.DataChange(Sender: TObject);
var
  C, H, S, i: Integer;
begin
  C := StrToIntDef(Trim(FCyl.Text), 0);
  H := StrToIntDef(Trim(FHeads.Text), 0);
  S := StrToIntDef(Trim(FSPT.Text), 0);
  FFloppyType.ItemIndex := -1;
  for i := 0 to 7 do
    if (FloppyCylinders[i] = C) and (FloppyHeads[i] = H) and
       (FloppySPT[i] = S) then
    begin
      FFloppyType.ItemIndex := i;
      Break;
    end;
  CalcFloppySize;
end;

procedure TCreateImageForm.HDSizeChange(Sender: TObject);
var
  MB: Integer;
begin
  MB := StrToIntDef(Trim(FHDSizeEdit.Text), 0);
  if MB > 0 then
    FHDGeoLbl.Caption := LangStr('CreateImageForm', 'HD.Geometry',
      'Drive geometry') + ': ' + HDGeometryText(MB)
  else
    FHDGeoLbl.Caption := LangStr('CreateImageForm', 'HD.Geometry',
      'Drive geometry') + ': ?';
end;

procedure TCreateImageForm.BrowseClick(Sender: TObject);
var
  D: TSaveDialog;
begin
  D := TSaveDialog.Create(Self);
  try
    D.Title := LangStr('CreateImageForm', 'Filename', 'Filename');
    D.Filter := LangStr('LazDFend', 'FilterDiskImages', 'Disk images (*.img;*.ima)|*.img;*.ima|All files (*.*)|*.*');
    D.FileName := FFileEdit.Text;
    if D.Execute then
      FFileEdit.Text := D.FileName;
  finally
    D.Free;
  end;
end;

procedure TCreateImageForm.HelpClick(Sender: TObject);
begin
  OpenHelpPageLocal('ExtrasImagesCreateImage.html');
end;

procedure TCreateImageForm.FormatChange(Sender: TObject);
begin
  FMakeBootableChk.Enabled := FFatChk.Checked;
  FDiskToolsChk.Enabled := FFatChk.Checked;
  FEditChk.Enabled := FFatChk.Checked;
  FDoszipChk.Enabled := FFatChk.Checked and DosZipAvailable;
  FKeyboardChk.Enabled := FMakeBootableChk.Enabled and FMakeBootableChk.Checked;
  FMouseChk.Enabled := FMakeBootableChk.Enabled and FMakeBootableChk.Checked;
  FMemMgrChk.Enabled := FMakeBootableChk.Enabled and FMakeBootableChk.Checked;
  FCreateProfileChk.Enabled := FMakeBootableChk.Enabled and FMakeBootableChk.Checked;
end;

procedure TCreateImageForm.OkClick(Sender: TObject);
var
  FileName, AbsFile, BaseDir, S: string;
  C, H, SPT, MB, Needed, Available: Integer;
  IsHD, Ok: Boolean;
  Upgrades: TDiskImageCreatorUpgrades;
begin
  FileName := Trim(FFileEdit.Text);
  if FileName = '' then
  begin
    ShowMessage(LangStr('Messages', 'NoFileName', 'No filename was given.'));
    Exit;
  end;
  if ExtractFileExt(FileName) = '' then
    FileName := FileName + '.img';
  BaseDir := '';
  if PrgSetup <> nil then BaseDir := PrgSetup.BaseDir;
  AbsFile := MakeAbsPath(FileName, BaseDir);
  if FileExists(AbsFile) then
  begin
    if MessageDlg(Format(LangStr('Messages', 'ConfirmationOverwriteFile',
        'There is already a file named %s. Do you want to overwrite the existing file ?'),
        [AbsFile]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
    if not SysUtils.DeleteFile(AbsFile) then
    begin
      ShowMessage(Format(LangStr('LazDFend', 'CouldNotDeleteTheExistingFile', 'Could not delete the existing file:[13][10]%s'), [AbsFile]));
      Exit;
    end;
  end;

  IsHD := FPageControl.ActivePageIndex = 1;
  C := 80; H := 2; SPT := 18; MB := 0;
  if not IsHD then
  begin
    C := StrToIntDef(Trim(FCyl.Text), 0);
    H := StrToIntDef(Trim(FHeads.Text), 0);
    SPT := StrToIntDef(Trim(FSPT.Text), 0);
    if (C <= 0) or (H <= 0) or (SPT <= 0) then
    begin
      ShowMessage(LangStr('LazDFend', 'PleaseEnterValidFloppyGeometryValues', 'Please enter valid floppy geometry values.'));
      Exit;
    end;
  end
  else
  begin
    MB := StrToIntDef(Trim(FHDSizeEdit.Text), 0);
    if (MB <= 0) or (MB > 1000) then
    begin
      ShowMessage(LangStr('LazDFend', 'PleaseEnterAValidHDImageSize', 'Please enter a valid HD image size (1-1000 MB).'));
      Exit;
    end;
  end;

  Upgrades := [];
  if FFatChk.Checked then
  begin
    if FMakeBootableChk.Checked then Include(Upgrades, dicuMakeBootable);
    if FKeyboardChk.Enabled and FKeyboardChk.Checked then
      Include(Upgrades, dicuKeyboardDriver);
    if FMouseChk.Enabled and FMouseChk.Checked then
      Include(Upgrades, dicuMouseDriver);
    if FMemMgrChk.Enabled and FMemMgrChk.Checked then
      Include(Upgrades, dicuMemoryManager);
    if FDiskToolsChk.Enabled and FDiskToolsChk.Checked then
      Include(Upgrades, dicuDiskTools);
    if FEditChk.Enabled and FEditChk.Checked then
      Include(Upgrades, dicuEditor);
    if FDoszipChk.Enabled and FDoszipChk.Checked then
      Include(Upgrades, dicuDoszip);
    if FD11ToolsAvailable then Include(Upgrades, dicuUseFD11Tools);
    if Upgrades <> [] then
    begin
      Needed := DiskImageCreatorUpgradeSize(IsHD, Upgrades);
      if IsHD then Available := MB * 1024 * 1024
      else Available := 512 * C * H * SPT;
      if Needed > Available then
      begin
        ShowMessage(Format(LangStr('ImageFromFolder', 'NotEnoughSpace',
          'There is not enough space on the disk image to copy the selected files. (%d kb are needed, but only %d kb available.)'),
          [Needed div 1024, Available div 1024]));
        Exit;
      end;
    end;
  end;

  if not IsHD then
    Ok := DiskImageCreatorFloppy(C, H, SPT, AbsFile, FFatChk.Checked)
  else
    Ok := DiskImageCreatorHD(MB, AbsFile, FFatChk.Checked);
  if not Ok then
  begin
    ShowMessage(Format(LangStr('LazDFend', 'CouldNotCreateTheImageFile', 'Could not create the image file:[13][10]%s'), [AbsFile]));
    Exit;
  end;

  if Upgrades <> [] then
    if not DiskImageCreatorUpgrade(AbsFile, IsHD, Upgrades, nil, nil, nil,
      nil, C, H, SPT) then
    begin
      ShowMessage(Format(LangStr('LazDFend', 'CouldNotApplyTheRequestedOptionsTo', 'Could not apply the requested options to the image file:[13][10]%s'), [AbsFile]));
      Exit;
    end;

  if FCreateProfileChk.Enabled and FCreateProfileChk.Checked then
  begin
    S := Format(LangStr('CreateImageForm', 'CreateProfile.Name.Template',
      'Profile for booting %s'), [ExtractFileName(AbsFile)]);
    if InputQuery(LangStr('CreateImageForm', 'CreateProfile.Name.Caption',
        'DOSBox profile for booting the image'),
      LangStr('CreateImageForm', 'CreateProfile.Name.Prompt',
        'Name for the profile'), S) then
      NewProfileFromImageCreator :=
        CreateProfileForImage(AbsFile, S, FProfileBaseDir, IsHD);
  end;
  ModalResult := mrOk;
end;

constructor TCreateImageForm.Create(AOwner: TComponent;
  const AProfileBaseDir: string);
var
  TabF, TabH: TTabSheet;
  Btn: TBitBtn;
  Lbl: TLabel;
  i: Integer;

  function MkLabel(const ACaption: string; ALeft, ATop: Integer;
    AParent: TWinControl): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := AParent;
    Result.Left := ALeft;
    Result.Top := ATop;
    Result.Width := 200;
    Result.Height := 20;
    Result.Caption := ACaption;
  end;

  function MkCombo(AParent: TWinControl; ALeft, ATop: Integer;
    AHandler: TNotifyEvent): TComboBox;
  begin
    Result := TComboBox.Create(Self);
    Result.Parent := AParent;
    Result.Left := ALeft;
    Result.Top := ATop;
    Result.Width := 150;
    Result.Height := 26;
    Result.OnChange := AHandler;
  end;

  function MkCheck(const ACaption: string; ALeft, ATop, AWidth: Integer;
    AHandler: TNotifyEvent): TCheckBox;
  begin
    Result := TCheckBox.Create(Self);
    Result.Parent := Self;
    Result.AutoSize := False;
    Result.Left := ALeft;
    Result.Top := ATop;
    Result.Width := AWidth;
    Result.Height := 22;
    Result.Caption := ACaption;
    Result.OnChange := AHandler;
  end;

begin
  FProfileBaseDir := AProfileBaseDir;
  if FProfileBaseDir = '' then
  begin
    if PrgSetup <> nil then FProfileBaseDir := PrgSetup.BaseDir
    else FProfileBaseDir := FindProgramDir;
  end;

  inherited CreateNew(AOwner);
  Caption := LangStr('CreateImageForm', 'Caption', 'Create image file');
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  Width := 700;
  Height := 550;

  FPageControl := TPageControl.Create(Self);
  FPageControl.Parent := Self;
  FPageControl.Left := 12;
  FPageControl.Top := 12;
  FPageControl.Width := 664;
  FPageControl.Height := 210;

  TabF := TTabSheet.Create(Self);
  TabF.PageControl := FPageControl;
  TabF.Caption := LangStr('ProfileMountingForm', 'FloppyImageSheet',
    'Floppy image');
  TabH := TTabSheet.Create(Self);
  TabH.PageControl := FPageControl;
  TabH.Caption := LangStr('ProfileMountingForm', 'ImageSheet',
    'Hard disk image');

  MkLabel(LangStr('CreateImageForm', 'Floppy.ImageType', 'Disk type') + ':',
    12, 12, TabF);
  FFloppyType := MkCombo(TabF, 180, 8, nil);
  FFloppyType.Width := 320;
  for i := 0 to 8 do
    FFloppyType.Items.Add(FloppyTypeNames[i]);
  FFloppyType.ItemIndex := 6;

  MkLabel(LangStr('CreateImageForm', 'Floppy.Tracks', 'Tracks') + ':', 12, 52, TabF);
  FCyl := MkCombo(TabF, 180, 48, @DataChange);
  FCyl.Items.Add('40');
  FCyl.Items.Add('80');
  MkLabel(LangStr('CreateImageForm', 'Floppy.Heads', 'Heads') + ':', 12, 92, TabF);
  FHeads := MkCombo(TabF, 180, 88, @DataChange);
  FHeads.Items.Add('1');
  FHeads.Items.Add('2');
  MkLabel(LangStr('CreateImageForm', 'Floppy.SPT', 'Sectors per track') + ':', 12, 132, TabF);
  FSPT := MkCombo(TabF, 180, 128, @DataChange);
  FSPT.Items.Add('8');
  FSPT.Items.Add('9');
  FSPT.Items.Add('15');
  FSPT.Items.Add('18');
  FSPT.Items.Add('36');
  FFloppySizeLbl := MkLabel('', 12, 168, TabF);
  FFloppySizeLbl.Width := 400;

  MkLabel(LangStr('CreateImageForm', 'HD.Imagesize', 'Image size (in MB)') + ':',
    12, 12, TabH);
  FHDSizeEdit := TEdit.Create(Self);
  FHDSizeEdit.Parent := TabH;
  FHDSizeEdit.Left := 180;
  FHDSizeEdit.Top := 8;
  FHDSizeEdit.Width := 150;
  FHDSizeEdit.Height := 26;
  FHDSizeEdit.Text := '100';
  FHDSizeEdit.OnChange := @HDSizeChange;
  FHDGeoLbl := MkLabel('', 12, 52, TabH);
  FHDGeoLbl.Width := 400;

  Lbl := MkLabel(LangStr('CreateImageForm', 'Filename', 'Filename') + ':',
    12, 232, Self);
  Lbl.Width := 100;
  FFileEdit := TEdit.Create(Self);
  FFileEdit.Parent := Self;
  FFileEdit.Left := 12;
  FFileEdit.Top := 252;
  FFileEdit.Width := 580;
  FFileEdit.Height := 26;
  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 600;
  Btn.Top := 252;
  Btn.Width := 84;
  Btn.Height := 26;
  Btn.Caption := '...';
  Btn.OnClick := @BrowseClick;
  SetBtnGlyph(Btn, 'folder_page.gif');

  FFatChk := TCheckBox.Create(Self);
  FFatChk.Parent := Self;
  FFatChk.AutoSize := False;
  FFatChk.Left := 12;
  FFatChk.Top := 286;
  FFatChk.Width := 650;
  FFatChk.Height := 24;
  FFatChk.Caption := LangStr('CreateImageForm', 'Format',
    'Create a preformated image');
  FFatChk.Checked := True;
  FFatChk.OnChange := @FormatChange;

  FMakeBootableChk := MkCheck(LangStr('CreateImageForm',
    'MakeDiskImageBootable', 'Make image bootable'),
    12, 314, 650, nil);
  FMakeBootableChk.Checked := True;

  FKeyboardChk := MkCheck(LangStr('CreateImageForm',
    'MakeDiskImageBootable.WithKeyboardDriver',
    'Use DOSBox default keyboard layout'), 24, 340, 350, nil);
  FKeyboardChk.Checked := True;
  FMouseChk := MkCheck(LangStr('CreateImageForm',
    'MakeDiskImageBootable.WithMouseDriver', 'Include mouse driver'),
    24, 364, 350, nil);
  FMouseChk.Checked := True;
  FMemMgrChk := MkCheck(LangStr('CreateImageForm',
    'MakeDiskImageBootable.WithMemoryManager',
    'Use memory manager on disk image'), 24, 388, 350, nil);
  FMemMgrChk.Checked := True;

  FDiskToolsChk := MkCheck(LangStr('CreateImageForm',
    'MakeDiskImageBootable.WithDiskUtilities',
    'Add disk management utilities'), 400, 340, 280, nil);
  FDiskToolsChk.Checked := True;
  FEditChk := MkCheck(LangStr('CreateImageForm',
    'MakeDiskImageBootable.WithEdit', 'Add text editor'),
    400, 364, 280, nil);
  FEditChk.Checked := True;
  FDoszipChk := MkCheck(LangStr('CreateImageForm',
    'MakeDiskImageBootable.WithDosZip', 'Add DosZip file manager'),
    400, 388, 280, nil);
  FDoszipChk.Checked := True;

  FCreateProfileChk := MkCheck(LangStr('CreateImageForm', 'CreateProfile',
    'Create DOSBox profile for booting the image'),
    24, 414, 650, nil);

  FNeedFreeDOSLbl := TLabel.Create(Self);
  FNeedFreeDOSLbl.Parent := Self;
  FNeedFreeDOSLbl.AutoSize := False;
  FNeedFreeDOSLbl.Left := 24;
  FNeedFreeDOSLbl.Top := 440;
  FNeedFreeDOSLbl.Width := 650;
  FNeedFreeDOSLbl.Height := 46;
  FNeedFreeDOSLbl.WordWrap := True;
  FNeedFreeDOSLbl.Caption := LangStr('ProfileEditorForm', 'NeedFreeDOS',
    'This feature uses the FreeDOS command line tools. The FreeDOS directory can be configured in the "DOSBox" section of the setup dialog.');
  if (PrgSetup <> nil) and DirectoryExists(IncludeTrailingPathDelimiter(
      MakeAbsPath(Trim(PrgSetup.PathToFREEDOS), PrgSetup.BaseDir))) then
    FNeedFreeDOSLbl.Font.Color := clGrayText
  else
    FNeedFreeDOSLbl.Font.Color := clRed;

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 12;
  Btn.Top := 496;
  Btn.Width := 90;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Help', 'Help');
  Btn.OnClick := @HelpClick;
  SetBtnGlyph(Btn, 'icon_info.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 480;
  Btn.Top := 496;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'OK', 'OK');
  Btn.OnClick := @OkClick;
  SetBtnGlyph(Btn, 'accept.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 588;
  Btn.Top := 496;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Cancel', 'Cancel');
  Btn.ModalResult := mrCancel;
  SetBtnGlyph(Btn, 'door_in.gif');

  { We attach handlers only after all controls are created: LCL calls
    OnChange immediately when setting Checked/ItemIndex, which previously
    caused an Access Violation in FormatChange/TypeChange. }
  FFloppyType.OnChange := @TypeChange;
  FMakeBootableChk.OnChange := @FormatChange;
  TypeChange(Self);
  HDSizeChange(Self);
  FormatChange(Self);
end;

function TCreateImageForm.Execute: string;
begin
  Result := '';
  if ShowModal = mrOk then
    Result := Trim(FFileEdit.Text);
end;

function ShowCreateImageDialog(AOwner: TComponent;
  const AProfileBaseDir: string): string;
var
  F: TCreateImageForm;
begin
  NewProfileFromImageCreator := nil;
  F := TCreateImageForm.Create(AOwner, AProfileBaseDir);
  try
    Result := F.Execute;
  finally
    F.Free;
  end;
end;

{ --- I5 batch 15b: image from folder / image extraction --- }

procedure ImgOpenHelp(const APageFile: string);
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

function ImgMkLabel(AParent: TWinControl; const ACaption: string;
  ALeft, ATop, AWidth: Integer): TLabel;
begin
  Result := TLabel.Create(AParent);
  Result.Parent := AParent;
  Result.Left := ALeft;
  Result.Top := ATop;
  Result.Width := AWidth;
  Result.Height := 20;
  Result.Caption := ACaption;
end;

procedure ImgMkEditBrowse(AParent: TWinControl; ALeft, ATop: Integer;
  var AEdit: TEdit; AHandler: TNotifyEvent);
var
  Btn: TBitBtn;
begin
  AEdit := TEdit.Create(AParent);
  AEdit.Parent := AParent;
  AEdit.Left := ALeft;
  AEdit.Top := ATop;
  AEdit.Width := 440;
  AEdit.Height := 26;
  Btn := TBitBtn.Create(AParent);
  Btn.Parent := AParent;
  Btn.Left := ALeft + 448;
  Btn.Top := ATop;
  Btn.Width := 84;
  Btn.Height := 26;
  Btn.Caption := '...';
  Btn.OnClick := AHandler;
  SetBtnGlyph(Btn, 'folder_page.gif');
end;

procedure ImgMkBottomButtons(AForm: TForm; ATop: Integer;
  AHelpClick, AOkClick: TNotifyEvent);
var
  Btn: TBitBtn;
begin
  Btn := TBitBtn.Create(AForm);
  Btn.Parent := AForm;
  Btn.Left := 12;
  Btn.Top := ATop;
  Btn.Width := 90;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Help', 'Help');
  Btn.OnClick := AHelpClick;
  SetBtnGlyph(Btn, 'icon_info.gif');

  Btn := TBitBtn.Create(AForm);
  Btn.Parent := AForm;
  Btn.Left := AForm.Width - 220;
  Btn.Top := ATop;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'OK', 'OK');
  Btn.OnClick := AOkClick;
  SetBtnGlyph(Btn, 'accept.gif');

  Btn := TBitBtn.Create(AForm);
  Btn.Parent := AForm;
  Btn.Left := AForm.Width - 112;
  Btn.Top := ATop;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Cancel', 'Cancel');
  Btn.ModalResult := mrCancel;
  SetBtnGlyph(Btn, 'door_in.gif');
end;

function ImgBaseDir: string;
begin
  Result := '';
  if PrgSetup <> nil then
    Result := PrgSetup.BaseDir;
end;

procedure ImgBrowseFolder(AEdit: TEdit; const ATitle: string);
var
  D: TSelectDirectoryDialog;
  S: string;
begin
  S := Trim(AEdit.Text);
  if S = '' then
    S := ImgBaseDir
  else
    S := MakeAbsPath(S, ImgBaseDir);
  D := TSelectDirectoryDialog.Create(AEdit);
  try
    D.Title := ATitle;
    D.InitialDir := S;
    if D.Execute then
      AEdit.Text := D.FileName;
  finally
    D.Free;
  end;
end;

type
  TImageFromFolderForm = class(TForm)
  private
    FFolderEdit, FFileEdit: TEdit;
    FTypeGroup: TRadioGroup;
    FFreeLabel: TLabel;
    FFreeEdit: TSpinEdit;
    procedure FolderBrowse(Sender: TObject);
    procedure FileBrowse(Sender: TObject);
    procedure TypeChange(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent);
    function Execute: Boolean;
  end;

procedure TImageFromFolderForm.FolderBrowse(Sender: TObject);
begin
  ImgBrowseFolder(FFolderEdit,
    LangStr('ExtractImage', 'DestinationFolder.DialogTitle',
      'Choose a destination folder'));
end;

procedure TImageFromFolderForm.FileBrowse(Sender: TObject);
var
  D: TSaveDialog;
begin
  D := TSaveDialog.Create(Self);
  try
    D.Title := LangStr('ImageFromFolder', 'SaveDialogTitle',
      'Image file to create');
    D.Filter := LangStr('ImageFromFolder', 'SaveDialogFilter',
      'Image files (*.img)|*.img|All files (*.*)|*.*');
    D.FileName := Trim(FFileEdit.Text);
    if D.Execute then
      FFileEdit.Text := D.FileName;
  finally
    D.Free;
  end;
end;

procedure TImageFromFolderForm.TypeChange(Sender: TObject);
var
  IsHD: Boolean;
begin
  IsHD := FTypeGroup.ItemIndex = 1;
  FFreeLabel.Visible := IsHD;
  FFreeEdit.Visible := IsHD;
end;

procedure TImageFromFolderForm.HelpClick(Sender: TObject);
begin
  ImgOpenHelp('ExtrasImagesCreateFromFolder.html');
end;

procedure TImageFromFolderForm.OkClick(Sender: TObject);
var
  Dir, FileName, Err: string;
begin
  Dir := Trim(FFolderEdit.Text);
  if Dir = '' then
  begin
    ShowMessage(LangStr('Messages', 'NoFolderName',
      'No folder name was given.'));
    Exit;
  end;
  Dir := IncludeTrailingPathDelimiter(MakeAbsPath(Dir, ImgBaseDir));
  if not DirectoryExists(Dir) then
  begin
    ShowMessage(Format(LangStr('Messages', 'MessageDirectoryNotFound',
      'The directory %s does not exist.'), [Dir]));
    Exit;
  end;
  FileName := Trim(FFileEdit.Text);
  if FileName = '' then
  begin
    ShowMessage(LangStr('Messages', 'NoFileName',
      'No filename was given.'));
    Exit;
  end;
  if ExtractFileExt(FileName) = '' then
    FileName := FileName + '.img';
  FileName := MakeAbsPath(FileName, ImgBaseDir);
  if not ImageFromFolder(Dir, FileName, FTypeGroup.ItemIndex = 1,
      FFreeEdit.Value, Err) then
  begin
    if Err = '' then
      Err := LangStr('LazDFend', 'CreateImageCouldNotCreateImage', 'Could not create the image file.');
    ShowMessage(Err);
    Exit;
  end;
  ModalResult := mrOk;
end;

constructor TImageFromFolderForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('ImageFromFolder', 'Caption',
    'Create image file from folder content');
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  Width := 560;
  Height := 360;

  ImgMkLabel(Self,
    LangStr('ImageFromFolder', 'SourceFolder', 'Source folder') + ':',
    12, 12, 300);
  ImgMkEditBrowse(Self, 12, 32, FFolderEdit, @FolderBrowse);

  ImgMkLabel(Self,
    LangStr('ImageFromFolder', 'ImageFile', 'Image file') + ':',
    12, 68, 300);
  ImgMkEditBrowse(Self, 12, 88, FFileEdit, @FileBrowse);

  FTypeGroup := TRadioGroup.Create(Self);
  FTypeGroup.Parent := Self;
  FTypeGroup.Left := 12;
  FTypeGroup.Top := 128;
  FTypeGroup.Width := 260;
  FTypeGroup.Height := 84;
  FTypeGroup.Caption := LangStr('ImageFromFolder', 'ImageType',
    'Image type');
  FTypeGroup.Items.Add(LangStr('ImageFromFolder', 'ImageType.Floppy',
    'Floppy disk image'));
  FTypeGroup.Items.Add(LangStr('ImageFromFolder', 'ImageType.Harddisk',
    'Harddisk image'));
  FTypeGroup.ItemIndex := 0;
  FTypeGroup.OnClick := @TypeChange;

  FFreeLabel := ImgMkLabel(Self,
    LangStr('ImageFromFolder', 'AdditionalFreeSpace',
      'Additional free space (in MB)') + ':',
    290, 136, 250);
  FFreeEdit := TSpinEdit.Create(Self);
  FFreeEdit.Parent := Self;
  FFreeEdit.Left := 290;
  FFreeEdit.Top := 160;
  FFreeEdit.Width := 120;
  FFreeEdit.Height := 26;
  FFreeEdit.MinValue := 0;
  FFreeEdit.MaxValue := 500;
  FFreeEdit.Value := 5;

  ImgMkBottomButtons(Self, 312, @HelpClick, @OkClick);
  TypeChange(Self);
end;

function TImageFromFolderForm.Execute: Boolean;
begin
  Result := ShowModal = mrOk;
end;

type
  TExtractImageForm = class(TForm)
  private
    FFileEdit, FFolderEdit: TEdit;
    FTypeGroup: TRadioGroup;
    FOpenChk: TCheckBox;
    procedure FileBrowse(Sender: TObject);
    procedure FolderBrowse(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent);
    function Execute: Boolean;
  end;

procedure TExtractImageForm.FileBrowse(Sender: TObject);
var
  D: TOpenDialog;
  Ext: string;
  Sz: Int64;
  FS: TFileStream;
begin
  D := TOpenDialog.Create(Self);
  try
    D.Title := LangStr('ExtractImage', 'ImageFile.DialogTitle',
      'Select a image file');
    D.Filter := LangStr('ExtractImage', 'ImageFile.DialogFilter',
      'All images (*.img,*.ima,*.iso,*.cue)|*.img;*.ima;*.iso;*.cue|All files (*.*)|*.*');
    D.FileName := Trim(FFileEdit.Text);
    if D.Execute then
    begin
      FFileEdit.Text := D.FileName;
      Ext := UpperCase(ExtractFileExt(D.FileName));
      if (Ext = '.ISO') or (Ext = '.CUE') or (Ext = '.BIN') then
        FTypeGroup.ItemIndex := 2
      else
      begin
        Sz := 0;
        FS := nil;
        try
          FS := TFileStream.Create(D.FileName, fmOpenRead);
          Sz := FS.Size;
        except
          Sz := 0;
        end;
        FS.Free;
        if Sz >= 5 * 1024 * 1024 then
          FTypeGroup.ItemIndex := 1
        else
          FTypeGroup.ItemIndex := 0;
      end;
    end;
  finally
    D.Free;
  end;
end;

procedure TExtractImageForm.FolderBrowse(Sender: TObject);
begin
  ImgBrowseFolder(FFolderEdit,
    LangStr('ExtractImage', 'DestinationFolder.DialogTitle',
      'Choose a destination folder'));
end;

procedure TExtractImageForm.HelpClick(Sender: TObject);
begin
  ImgOpenHelp('ExtrasImagesExtractToFolder.html');
end;

procedure TExtractImageForm.OkClick(Sender: TObject);
var
  FileName, Dir, Err: string;
begin
  FileName := Trim(FFileEdit.Text);
  if FileName = '' then
  begin
    ShowMessage(LangStr('Messages', 'NoFileName',
      'No filename was given.'));
    Exit;
  end;
  FileName := MakeAbsPath(FileName, ImgBaseDir);
  if not FileExists(FileName) then
  begin
    ShowMessage(Format(LangStr('Messages', 'FileNotFound',
      'The file %s does not exist.'), [FileName]));
    Exit;
  end;
  Dir := Trim(FFolderEdit.Text);
  if Dir = '' then
  begin
    ShowMessage(LangStr('Messages', 'NoFolderName',
      'No folder name was given.'));
    Exit;
  end;
  Dir := IncludeTrailingPathDelimiter(MakeAbsPath(Dir, ImgBaseDir));
  if not ForceDirectories(Dir) then
  begin
    ShowMessage(Format(LangStr('Messages', 'CouldNotCreateDir',
      'Could not create folder %s.'), [Dir]));
    Exit;
  end;
  if not ExtractImageToFolder(FileName, Dir, FTypeGroup.ItemIndex, Err) then
  begin
    if Err = '' then
      Err := LangStr('LazDFend', 'CreateImageCouldNotExtractContents', 'Could not extract the image contents.');
    ShowMessage(Err);
    Exit;
  end;
  ModalResult := mrOk;
end;

constructor TExtractImageForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('ExtractImage', 'Caption',
    'Extract image file to folder');
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  Width := 640;
  Height := 380;

  ImgMkLabel(Self,
    LangStr('ExtractImage', 'ImageFile', 'Image file') + ':',
    12, 12, 300);
  ImgMkEditBrowse(Self, 12, 32, FFileEdit, @FileBrowse);

  ImgMkLabel(Self,
    LangStr('ExtractImage', 'DestinationFolder',
      'Destination folder') + ':',
    12, 68, 300);
  ImgMkEditBrowse(Self, 12, 88, FFolderEdit, @FolderBrowse);

  FTypeGroup := TRadioGroup.Create(Self);
  FTypeGroup.Parent := Self;
  FTypeGroup.Left := 12;
  FTypeGroup.Top := 128;
  FTypeGroup.Width := 260;
  FTypeGroup.Height := 104;
  FTypeGroup.Caption := LangStr('ExtractImage', 'ImageType',
    'Image type');
  FTypeGroup.Items.Add(LangStr('ExtractImage', 'ImageType.Floppy',
    'floppy image'));
  FTypeGroup.Items.Add(LangStr('ExtractImage', 'ImageType.HD',
    'harddisk image'));
  FTypeGroup.Items.Add(LangStr('ExtractImage', 'ImageType.CD',
    'CD image'));
  FTypeGroup.ItemIndex := 0;

  FOpenChk := TCheckBox.Create(Self);
  FOpenChk.Parent := Self;
  FOpenChk.AutoSize := False;
  FOpenChk.Left := 290;
  FOpenChk.Top := 136;
  FOpenChk.Width := 330;
  FOpenChk.Height := 30;
  FOpenChk.Caption := LangStr('ExtractImage',
    'OpenDestinationFolderAfterUnpacking',
    'Open destination folder after unpacking files');

  ImgMkBottomButtons(Self, 332, @HelpClick, @OkClick);
end;

function TExtractImageForm.Execute: Boolean;
var
  Dir: string;
begin
  Result := ShowModal = mrOk;
  if Result and FOpenChk.Checked then
  begin
    Dir := IncludeTrailingPathDelimiter(
      MakeAbsPath(Trim(FFolderEdit.Text), ImgBaseDir));
    OpenURL('file://' +
      StringReplace(Dir, ' ', '%20', [rfReplaceAll]));
  end;
end;

function ShowImageFromFolderDialog(AOwner: TComponent): Boolean;
var
  F: TImageFromFolderForm;
begin
  F := TImageFromFolderForm.Create(AOwner);
  try
    Result := F.Execute;
  finally
    F.Free;
  end;
end;

function ShowExtractImageDialog(AOwner: TComponent): Boolean;
var
  F: TExtractImageForm;
begin
  F := TExtractImageForm.Create(AOwner);
  try
    Result := F.Execute;
  finally
    F.Free;
  end;
end;

end.
