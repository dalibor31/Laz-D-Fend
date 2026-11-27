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
  Buttons, ComCtrls;

{ Prikazuje dijalog; vraca putanju kreiranog fajla ili ''. }
function ShowCreateImageDialog(AOwner: TComponent): string;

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

end.
