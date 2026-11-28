unit CreateImageFormUnit;

{ Create image dijalog - pandan oracle CreateImageUnit.pas
  (Floppy/HD tabovi). Bootable/FreeDOS nadogradnje i
  CreateProfile opcija nisu portovane (trebaju FreeDOS
  fajlove; vidi TODO). FAT checkbox: mkfs.vfat ako je
  dostupan, inace pouzdani plain fallback u
  CreateImageToolsUnit. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, ComCtrls, Spin;

{ Prikazuje dijalog; vraca putanju kreiranog fajla ili ''. }
function ShowCreateImageDialog(AOwner: TComponent): string;
{ I5 batch 15b: slika iz foldera / ekstrakcija slike u folder.
  Bootable/FreeDOS opcije i WriteToFloppy iz oracle dijaloga
  nisu portovane (odlozeno u TODO); jezgro ide preko
  ImageFromFolder/ExtractImageToFolder iz CreateImageToolsUnit. }
function ShowImageFromFolderDialog(AOwner: TComponent): Boolean;
function ShowExtractImageDialog(AOwner: TComponent): Boolean;

implementation

uses
  PrgSetupUnit, LanguageSetupUnit, DialogIconsUnit, CreateImageToolsUnit,
  LclIntf;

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
    procedure TypeChange(Sender: TObject);
    procedure DataChange(Sender: TObject);
    procedure HDSizeChange(Sender: TObject);
    procedure BrowseClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
    procedure HelpClick(Sender: TObject);
    procedure CalcFloppySize;
    procedure OpenHelpPageLocal(const APageFile: string);
  public
    constructor Create(AOwner: TComponent);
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
  ShowMessage('Help files could not be opened.');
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
    D.Filter := 'Disk images (*.img;*.ima)|*.img;*.ima|All files (*.*)|*.*';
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

procedure TCreateImageForm.OkClick(Sender: TObject);
var
  FileName: string;
  C, H, S, MB: Integer;
  Ok: Boolean;
begin
  FileName := Trim(FFileEdit.Text);
  if FileName = '' then
  begin
    ShowMessage('Please enter a file name.');
    Exit;
  end;
  if FPageControl.ActivePageIndex = 0 then
  begin
    C := StrToIntDef(Trim(FCyl.Text), 0);
    H := StrToIntDef(Trim(FHeads.Text), 0);
    S := StrToIntDef(Trim(FSPT.Text), 0);
    if (C <= 0) or (H <= 0) or (S <= 0) then
    begin
      ShowMessage('Please enter valid floppy geometry values.');
      Exit;
    end;
    Ok := DiskImageCreatorFloppy(C, H, S, FileName, FFatChk.Checked);
  end
  else
  begin
    MB := StrToIntDef(Trim(FHDSizeEdit.Text), 0);
    if (MB <= 0) or (MB > 1000) then
    begin
      ShowMessage('Please enter a valid HD image size (1-1000 MB).');
      Exit;
    end;
    Ok := DiskImageCreatorHD(MB, FileName, FFatChk.Checked);
  end;
  if not Ok then
  begin
    ShowMessage('Could not create the image file:' + LineEnding + FileName);
    Exit;
  end;
  ModalResult := mrOk;
end;

constructor TCreateImageForm.Create(AOwner: TComponent);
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

begin
  inherited CreateNew(AOwner);
  Caption := LangStr('CreateImageForm', 'Caption', 'Create image file');
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  Width := 560;
  Height := 380;

  FPageControl := TPageControl.Create(Self);
  FPageControl.Parent := Self;
  FPageControl.Left := 12;
  FPageControl.Top := 12;
  FPageControl.Width := 532;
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
  FFloppyType := MkCombo(TabF, 180, 8, @TypeChange);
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
  FFileEdit.Width := 440;
  FFileEdit.Height := 26;
  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 460;
  Btn.Top := 252;
  Btn.Width := 84;
  Btn.Height := 26;
  Btn.Caption := '...';
  Btn.OnClick := @BrowseClick;
  SetBtnGlyph(Btn, 'folder_page.gif');

  FFatChk := TCheckBox.Create(Self);
  FFatChk.Parent := Self;
  FFatChk.Left := 12;
  FFatChk.Top := 286;
  FFatChk.Width := 470;
  FFatChk.Height := 24;
  FFatChk.Caption := LangStr('CreateImageForm', 'Format',
    'Create a preformated image');
  FFatChk.Checked := DiskImageCreatorFATAvailable;
  if not FFatChk.Checked then
    FFatChk.Hint := 'mkfs.vfat/mkdosfs not found; a plain (unformatted) image will be created.';

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 12;
  Btn.Top := 322;
  Btn.Width := 90;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Help', 'Help');
  Btn.OnClick := @HelpClick;
  SetBtnGlyph(Btn, 'icon_info.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 340;
  Btn.Top := 322;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'OK', 'OK');
  Btn.OnClick := @OkClick;
  SetBtnGlyph(Btn, 'accept.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 448;
  Btn.Top := 322;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Cancel', 'Cancel');
  Btn.ModalResult := mrCancel;
  SetBtnGlyph(Btn, 'door_in.gif');

  TypeChange(Self);
  HDSizeChange(Self);
end;

function TCreateImageForm.Execute: string;
begin
  Result := '';
  if ShowModal = mrOk then
    Result := Trim(FFileEdit.Text);
end;

function ShowCreateImageDialog(AOwner: TComponent): string;
var
  F: TCreateImageForm;
begin
  F := TCreateImageForm.Create(AOwner);
  try
    Result := F.Execute;
  finally
    F.Free;
  end;
end;

{ --- I5 batch 15b: slika iz foldera / ekstrakcija slike --- }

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
  ShowMessage('Help files could not be opened.');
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
      Err := 'Could not create the image file.';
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
      Err := 'Could not extract the image contents.';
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
  Width := 560;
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
  FOpenChk.Left := 290;
  FOpenChk.Top := 136;
  FOpenChk.Width := 254;
  FOpenChk.Height := 40;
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
