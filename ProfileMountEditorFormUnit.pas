unit ProfileMountEditorFormUnit;

{ Editor for a single mount - modeled after the original ProfileMountEditorForm
  with frames per type (Drive / Floppy drive / CDROM drive /
  Floppy image / CDROM image / HD image). Here a single dialog with
  dynamic fields per type. The result is a mount string of the same format
  parsed by DosBoxUnit.BuildMountData:
    path($path2...);TYPE;Letter;IO;Label;FreeSpace/Size }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls, Buttons;

type
  TProfileMountEditorForm = class(TForm)
    lblType: TLabel;
    cbType: TComboBox;
    lblPath: TLabel;
    edtPath: TEdit;
    btnBrowsePath: TBitBtn;
    lbFiles: TListBox;
    btnAddFiles: TBitBtn;
    btnRemoveFile: TBitBtn;
    lblLetter: TLabel;
    cbLetter: TComboBox;
    lblWarn: TLabel;
    lblIO: TLabel;
    cbIO: TComboBox;
    lblLabel: TLabel;
    edtLabel: TEdit;
    lblFree: TLabel;
    edtFree: TEdit;
    lblSize: TLabel;
    edtSize: TEdit;
    PanelButtons: TPanel;
    btnOk: TBitBtn;
    btnCancel: TBitBtn;
    OpenDialogMulti: TOpenDialog;
    SelectDirectoryDialog1: TSelectDirectoryDialog;
    procedure FormCreate(Sender: TObject);
    procedure cbTypeChange(Sender: TObject);
    procedure cbLetterChange(Sender: TObject);
    procedure btnOkClick(Sender: TObject);
    procedure BrowsePathClick(Sender: TObject);
    procedure AddFilesClick(Sender: TObject);
    procedure RemoveFileClick(Sender: TObject);
  private
    FUsedLetters: string;
    FResultMount: string;
    function TypeIndex: Integer;
    function IsImageType: Boolean;
    procedure UpdateVisibility;
    procedure CheckLetterUsed;
    function BuildMountString: string;
    procedure ParseMountString(const S: string);
  public
    constructor Create(AOwner: TComponent); override;
    property UsedLetters: string read FUsedLetters write FUsedLetters;
    property MountString: string write ParseMountString;
    property ResultMount: string read FResultMount;
    class function EditMount(AOwner: TComponent; const AMount, AUsedLetters: string;
      out AResult: string): Boolean;
  end;

var
  ProfileMountEditorForm: TProfileMountEditorForm;

implementation

uses
  DialogIconsUnit, LanguageSetupUnit;

{$R *.lfm}

const
  TypeCaptions: array[0..5] of string = (
    'Folder as hard disk', 'Folder as floppy', 'CD drive',
    'Floppy image', 'CD image', 'Hard disk image');
  TypeSheetKeys: array[0..5] of string = (
    'FolderSheet', 'FloppySheet', 'CDROMSheet',
    'FloppyImageSheet', 'CDROMImageSheet', 'ImageSheet');
  TypeKeys: array[0..5] of string = (
    'Drive', 'Floppy', 'CDROM', 'FloppyImage', 'CDROMImage', 'Image');
  DefaultLetters: array[0..5] of string = ('C', 'A', 'D', '0', 'D', '2');

constructor TProfileMountEditorForm.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
end;

procedure TProfileMountEditorForm.FormCreate(Sender: TObject);
var
  i: Integer;
begin
  SetBtnGlyph(btnOk, 'accept.gif');
  SetBtnGlyph(btnCancel, 'door_in.gif');
  SetBtnGlyph(btnBrowsePath, 'folder_page.gif');
  SetBtnGlyph(btnAddFiles, 'page_white_add.gif');
  SetBtnGlyph(btnRemoveFile, 'delete.gif');
  Caption := LangStr('ProfileMountingForm', 'Caption', 'Edit drive');
  btnOk.Caption := LangStr('Global', 'OK', 'OK');
  btnCancel.Caption := LangStr('Global', 'Cancel', 'Cancel');
  lblType.Caption := LangStr('LazDFend', 'ProfileMountTypeLabel', 'Type:');
  OpenDialogMulti.Title := LangStr('LazDFend', 'ChooseImageFiles', 'Choose image file(s)');
  SelectDirectoryDialog1.Title := LangStr('LazDFend', 'ChooseFolderForMounting', 'Choose folder for mounting');
  btnBrowsePath.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  btnAddFiles.Caption := LangStr('LazDFend', 'ProfileMountingAddFiles', 'Add files...');
  btnRemoveFile.Caption := LangStr('LazDFend', 'ProfileMountingRemove', 'Remove');
  lblWarn.Caption := LangStr('LazDFend', 'ProfileMountingDriveLetterInUse',
    'Drive letter already in use!');
  lblLetter.Caption := LangStr('ProfileMountingForm', 'Letter', 'Drive letter:');
  lblIO.Caption := LangStr('ProfileEditorForm', 'Mounting.IOControl', 'I/O Control:');
  lblLabel.Caption := LangStr('ProfileMountingForm', 'Label', 'Drive label:');
  lblFree.Caption := LangStr('ProfileMountingForm', 'FreeSpace', 'Free virtual harddisk space (MB):');
  lblSize.Caption := LangStr('ProfileMountingForm', 'Geometry', 'Drive geometry (size):');
  for i := 0 to 5 do
    cbType.Items.Add(LangStr('ProfileMountingForm', TypeSheetKeys[i], TypeCaptions[i]));
  cbType.ItemIndex := 0;
  UpdateVisibility;
end;

function TProfileMountEditorForm.TypeIndex: Integer;
begin
  Result := cbType.ItemIndex;
  if Result < 0 then Result := 0;
end;

function TProfileMountEditorForm.IsImageType: Boolean;
begin
  Result := TypeIndex >= 3;
end;

procedure TProfileMountEditorForm.UpdateVisibility;
var
  Idx: Integer;
  c: Char;
begin
  Idx := TypeIndex;
  lbFiles.Visible := IsImageType;
  btnAddFiles.Visible := IsImageType;
  btnRemoveFile.Visible := IsImageType;
  edtPath.Visible := not IsImageType;
  btnBrowsePath.Visible := not IsImageType;
  lblPath.Caption := LangStr('ProfileMountingForm', 'Folder', 'Folder:');
  if IsImageType then
    lblPath.Caption := LangStr('ProfileMountingForm', 'File', 'Image files:');
  lblIO.Visible := Idx = 2;
  cbIO.Visible := Idx = 2;
  lblLabel.Visible := Idx = 2;
  edtLabel.Visible := Idx = 2;
  lblFree.Visible := Idx = 0;
  edtFree.Visible := Idx = 0;
  lblSize.Visible := Idx = 5;
  edtSize.Visible := Idx = 5;
  // letters per type
  cbLetter.Items.Clear;
  if Idx = 3 then
  begin
    cbLetter.Items.Add('0');
    cbLetter.Items.Add('1');
    cbLetter.Items.Add('A');
    cbLetter.Items.Add('B');
  end
  else if Idx = 5 then
  begin
    cbLetter.Items.Add('2');
    cbLetter.Items.Add('3');
    cbLetter.Items.Add('C');
    cbLetter.Items.Add('D');
  end
  else
  begin
    for c := 'A' to 'Z' do
      cbLetter.Items.Add(c);
  end;
  cbLetter.ItemIndex := cbLetter.Items.IndexOf(DefaultLetters[Idx]);
  CheckLetterUsed;
end;

procedure TProfileMountEditorForm.CheckLetterUsed;
var
  L: string;
begin
  L := Trim(cbLetter.Text);
  lblWarn.Visible := (L <> '') and (Pos(LowerCase(L), LowerCase(FUsedLetters)) > 0);
end;

procedure TProfileMountEditorForm.cbTypeChange(Sender: TObject);
begin
  UpdateVisibility;
end;

procedure TProfileMountEditorForm.cbLetterChange(Sender: TObject);
begin
  CheckLetterUsed;
end;

procedure TProfileMountEditorForm.ParseMountString(const S: string);
var
  St: TStringList;
  i, Idx: Integer;
  TypeUpper, P: string;
begin
  if Trim(S) = '' then Exit;
  St := TStringList.Create;
  try
    St.Text := StringReplace(Trim(S), ';', LineEnding, [rfReplaceAll]);
    while St.Count < 6 do St.Add('');
    TypeUpper := UpperCase(Trim(St[1]));
    Idx := 0;
    for i := 0 to 5 do
      if UpperCase(TypeKeys[i]) = TypeUpper then Idx := i;
    cbType.ItemIndex := Idx;
    UpdateVisibility;
    if IsImageType then
    begin
      lbFiles.Items.Clear;
      P := Trim(St[0]);
      while P <> '' do
      begin
        i := Pos('$', P);
        if i = 0 then
        begin
          lbFiles.Items.Add(P);
          P := '';
        end
        else
        begin
          lbFiles.Items.Add(Trim(Copy(P, 1, i - 1)));
          P := Trim(Copy(P, i + 1, MaxInt));
        end;
      end;
      if lbFiles.Items.Count > 0 then lbFiles.ItemIndex := 0;
    end
    else
      edtPath.Text := Trim(St[0]);
    if cbLetter.Items.IndexOf(Trim(St[2])) >= 0 then
      cbLetter.ItemIndex := cbLetter.Items.IndexOf(Trim(St[2]))
    else
      cbLetter.Text := Trim(St[2]);
    if Trim(St[3]) <> '' then
    begin
      if cbIO.Items.IndexOf(Trim(St[3])) >= 0 then
        cbIO.ItemIndex := cbIO.Items.IndexOf(Trim(St[3]))
      else
        cbIO.Text := Trim(St[3]);
    end;
    edtLabel.Text := Trim(St[4]);
    if Idx = 0 then edtFree.Text := Trim(St[5]);
    if Idx = 5 then edtSize.Text := Trim(St[5]);
    CheckLetterUsed;
  finally
    St.Free;
  end;
end;

function TProfileMountEditorForm.BuildMountString: string;
var
  Tokens: TStringList;
  i: Integer;
  Paths: string;

  procedure TrimTrailing;
  begin
    while (Tokens.Count > 4) and (Trim(Tokens[Tokens.Count - 1]) = '') do
      Tokens.Delete(Tokens.Count - 1);
  end;

begin
  Tokens := TStringList.Create;
  try
    if IsImageType then
    begin
      Paths := '';
      for i := 0 to lbFiles.Items.Count - 1 do
      begin
        if Paths <> '' then Paths := Paths + '$';
        Paths := Paths + Trim(lbFiles.Items[i]);
      end;
      Tokens.Add(Paths);
    end
    else
      Tokens.Add(Trim(edtPath.Text));
    Tokens.Add(TypeKeys[TypeIndex]);
    Tokens.Add(Trim(cbLetter.Text));
    if TypeIndex = 2 then
    begin
      Tokens.Add(Trim(cbIO.Text));
      Tokens.Add(Trim(edtLabel.Text));
    end
    else if TypeIndex = 5 then
    begin
      Tokens.Add('');
      Tokens.Add('');
      Tokens.Add(Trim(edtSize.Text));
    end
    else if TypeIndex = 0 then
    begin
      Tokens.Add('false');
      Tokens.Add('');
      Tokens.Add(Trim(edtFree.Text));
    end
    else
      Tokens.Add('false');
    TrimTrailing;
    Result := '';
    for i := 0 to Tokens.Count - 1 do
    begin
      if i > 0 then Result := Result + ';';
      Result := Result + Tokens[i];
    end;
  finally
    Tokens.Free;
  end;
end;

procedure TProfileMountEditorForm.btnOkClick(Sender: TObject);
var
  MS: string;
begin
  if IsImageType then
  begin
    if lbFiles.Items.Count = 0 then
    begin
      ShowMessage(LangStr('LazDFend', 'NoImageFileSelected', 'No image file selected.'));
      Exit;
    end;
  end
  else if Trim(edtPath.Text) = '' then
  begin
    ShowMessage(LangStr('LazDFend', 'NoFolderSelected', 'No folder selected.'));
    Exit;
  end;
  if Trim(cbLetter.Text) = '' then
  begin
    ShowMessage(LangStr('LazDFend', 'NoDriveLetterSelected', 'No drive letter selected.'));
    Exit;
  end;
  FResultMount := MS;
  ModalResult := mrOk;
end;

procedure TProfileMountEditorForm.BrowsePathClick(Sender: TObject);
begin
  SelectDirectoryDialog1.InitialDir := edtPath.Text;
  if SelectDirectoryDialog1.Execute then
    edtPath.Text := SelectDirectoryDialog1.FileName;
end;

procedure TProfileMountEditorForm.AddFilesClick(Sender: TObject);
var
  i: Integer;
begin
  if OpenDialogMulti.Execute then
  begin
    for i := 0 to OpenDialogMulti.Files.Count - 1 do
      lbFiles.Items.Add(OpenDialogMulti.Files[i]);
    if lbFiles.Items.Count > 0 then lbFiles.ItemIndex := 0;
  end;
end;

procedure TProfileMountEditorForm.RemoveFileClick(Sender: TObject);
begin
  if lbFiles.ItemIndex >= 0 then
    lbFiles.Items.Delete(lbFiles.ItemIndex);
end;

class function TProfileMountEditorForm.EditMount(AOwner: TComponent;
  const AMount, AUsedLetters: string; out AResult: string): Boolean;
var
  F: TProfileMountEditorForm;
begin
  F := TProfileMountEditorForm.Create(AOwner);
  try
    F.UsedLetters := AUsedLetters;
    if AMount <> '' then F.MountString := AMount;
    Result := F.ShowModal = mrOk;
    if Result then AResult := F.ResultMount;
  finally
    F.Free;
  end;
end;

end.
