unit FileExportFormUnit;

{ File > Create conf files + File > Export (games list) -
  counterpart of oracle CreateConfFormUnit + ExportGamesListFormUnit.
  The forms are built in code (without .lfm). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, CheckLst, GameProfileUnit;

function ExportGamesListToFile(AProfiles: TList; const AFileName: string;
  AFormat: Integer): Boolean;
function ShowCreateConfDialog(AOwner: TComponent; AProfiles: TList): Boolean;
function ShowExportListDialog(AOwner: TComponent; AProfiles: TList): Boolean;

implementation

uses
  DosBoxUnit, DialogIconsUnit, LanguageSetupUnit;

function HtmlEscape(const S: string): string;
begin
  Result := StringReplace(S, '&', '&amp;', [rfReplaceAll]);
  Result := StringReplace(Result, '<', '&lt;', [rfReplaceAll]);
  Result := StringReplace(Result, '>', '&gt;', [rfReplaceAll]);
  Result := StringReplace(Result, '"', '&quot;', [rfReplaceAll]);
end;

function CsvEncode(const S: string): string;
begin
  Result := StringReplace(S, '"', '""', [rfReplaceAll]);
end;

function ProfileColumn(P: TGameProfile; ACol: Integer): string;
begin
  Result := '';
  case ACol of
    0: Result := P.Name;
    1: Result := P.Genre;
    2: Result := P.Developer;
    3: Result := P.Publisher;
    4: if P.Year > 0 then Result := IntToStr(P.Year);
    5: if P.Favorite then Result := 'Yes' else Result := 'No';
  end;
end;

function ExportGamesListToFile(AProfiles: TList; const AFileName: string;
  AFormat: Integer): Boolean;
const
  ColNames: array[0..5] of string =
    ('Name', 'Genre', 'Developer', 'Publisher', 'Year', 'Favorite');
var
  St: TStringList;
  i, j, Fmt, MaxLen: Integer;
  P: TGameProfile;
  S, Row: string;
begin
  Result := False;
  Fmt := AFormat;
  if Fmt = 0 then
  begin
    S := UpperCase(ExtractFileExt(AFileName));
    if S = '.CSV' then Fmt := 2
    else if (S = '.HTML') or (S = '.HTM') then Fmt := 3
    else if S = '.XML' then Fmt := 4
    else Fmt := 1;
  end;
  St := TStringList.Create;
  try
    case Fmt of
      2: begin { Table = CSV as in oracle }
        S := '';
        for j := 0 to 5 do
        begin
          if j > 0 then S := S + ';';
          S := S + '"' + CsvEncode(ColNames[j]) + '"';
        end;
        St.Add(S);
        for i := 0 to AProfiles.Count - 1 do
        begin
          P := TGameProfile(AProfiles[i]);
          S := '';
          for j := 0 to 5 do
          begin
            if j > 0 then S := S + ';';
            S := S + '"' + CsvEncode(ProfileColumn(P, j)) + '"';
          end;
          St.Add(S);
        end;
      end;
      3: begin { HTML }
        St.Add('<!DOCTYPE html>');
        St.Add('<html><head><meta charset="UTF-8"><title>Games list</title></head><body>');
        St.Add('<table border="1">');
        S := '<tr>';
        for j := 0 to 5 do
          S := S + '<th>' + HtmlEscape(ColNames[j]) + '</th>';
        St.Add(S + '</tr>');
        for i := 0 to AProfiles.Count - 1 do
        begin
          P := TGameProfile(AProfiles[i]);
          S := '<tr>';
          for j := 0 to 5 do
            S := S + '<td>' + HtmlEscape(ProfileColumn(P, j)) + '</td>';
          St.Add(S + '</tr>');
        end;
        St.Add('</table>');
        St.Add('</body></html>');
      end;
      4: begin { XML }
        St.Add('<?xml version="1.0" encoding="UTF-8"?>');
        St.Add('<Games>');
        for i := 0 to AProfiles.Count - 1 do
        begin
          P := TGameProfile(AProfiles[i]);
          St.Add('  <Game>');
          for j := 0 to 5 do
            St.Add('    <' + ColNames[j] + '>' +
              HtmlEscape(ProfileColumn(P, j)) + '</' + ColNames[j] + '>');
          St.Add('  </Game>');
        end;
        St.Add('</Games>');
      end;
    else { Text }
      MaxLen := 0;
      for j := 0 to 5 do
        if Length(ColNames[j]) > MaxLen then MaxLen := Length(ColNames[j]);
      for i := 0 to AProfiles.Count - 1 do
      begin
        P := TGameProfile(AProfiles[i]);
        if i > 0 then St.Add('');
        for j := 0 to 5 do
        begin
          S := ColNames[j];
          while Length(S) < MaxLen do S := S + ' ';
          St.Add(S + ' : ' + ProfileColumn(P, j));
        end;
      end;
    end;
    try
      St.SaveToFile(AFileName);
      Result := True;
    except
      Result := False;
    end;
  finally
    St.Free;
  end;
end;

{ ---------- common form builder ---------- }

type
  TFileOpsFormBase = class(TForm)
  protected
    FProfiles: TList;
    lstProfiles: TCheckListBox;
    btnOk, btnCancel: TBitBtn;
    procedure BuildCommon(const ACaption: string);
    function SelectedProfiles: TList;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

constructor TFileOpsFormBase.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  FProfiles := TList.Create;
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  Width := 520;
  Height := 430;
end;

destructor TFileOpsFormBase.Destroy;
begin
  FProfiles.Free;
  inherited Destroy;
end;

procedure TFileOpsFormBase.BuildCommon(const ACaption: string);
var
  L: TLabel;
begin
  Caption := ACaption;
  L := TLabel.Create(Self);
  L.Parent := Self;
  L.Left := 8;
  L.Top := 8;
  L.Caption := LangStr('LazDFend', 'Profiles', 'Profiles:');
  lstProfiles := TCheckListBox.Create(Self);
  lstProfiles.Parent := Self;
  lstProfiles.Left := 8;
  lstProfiles.Top := 28;
  lstProfiles.Width := 504;
  lstProfiles.Height := 200;
  btnOk := TBitBtn.Create(Self);
  btnOk.Parent := Self;
  btnOk.Left := 316;
  btnOk.Top := 360;
  btnOk.Width := 100;
  btnOk.Height := 28;
  btnOk.Caption := LangStr('Global', 'OK', 'OK');
  btnOk.ModalResult := mrOk;
  SetBtnGlyph(btnOk, 'accept.gif');
  btnCancel := TBitBtn.Create(Self);
  btnCancel.Parent := Self;
  btnCancel.Left := 424;
  btnCancel.Top := 360;
  btnCancel.Width := 92;
  btnCancel.Height := 28;
  btnCancel.Caption := LangStr('Global', 'Cancel', 'Cancel');
  btnCancel.ModalResult := mrCancel;
  SetBtnGlyph(btnCancel, 'door_in.gif');
end;

function TFileOpsFormBase.SelectedProfiles: TList;
var
  i: Integer;
begin
  Result := TList.Create;
  for i := 0 to lstProfiles.Items.Count - 1 do
    if lstProfiles.Checked[i] then
      Result.Add(lstProfiles.Items.Objects[i]);
end;

procedure FillProfileList(Form: TFileOpsFormBase; AProfiles: TList);
var
  i: Integer;
begin
  Form.FProfiles.Clear;
  for i := 0 to AProfiles.Count - 1 do
  begin
    Form.FProfiles.Add(AProfiles[i]);
    Form.lstProfiles.Items.AddObject(
      TGameProfile(AProfiles[i]).Name, TObject(AProfiles[i]));
    Form.lstProfiles.Checked[i] := True;
  end;
end;

{ ---------- Create conf files ---------- }

type
  TCreateConfForm = class(TFileOpsFormBase)
  private
    edtFolder: TEdit;
    btnBrowse: TBitBtn;
    btnAll, btnNone: TBitBtn;
    procedure BrowseClick(Sender: TObject);
    procedure AllClick(Sender: TObject);
    procedure NoneClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
  end;

constructor TCreateConfForm.Create(AOwner: TComponent);
var
  L: TLabel;
begin
  inherited Create(AOwner);
  BuildCommon('Create DOSBox conf files');
  L := TLabel.Create(Self);
  L.Parent := Self;
  L.Left := 8;
  L.Top := 236;
  L.Caption := LangStr('CreateConfForm', 'SelectFolder', 'Target folder:');
  edtFolder := TEdit.Create(Self);
  edtFolder.Parent := Self;
  edtFolder.Left := 8;
  edtFolder.Top := 254;
  edtFolder.Width := 420;
  btnBrowse := TBitBtn.Create(Self);
  btnBrowse.Parent := Self;
  btnBrowse.Left := 436;
  btnBrowse.Top := 252;
  btnBrowse.Width := 80;
  btnBrowse.Height := 28;
  btnBrowse.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  btnBrowse.OnClick := @BrowseClick;
  SetBtnGlyph(btnBrowse, 'folder_go.gif');
  btnAll := TBitBtn.Create(Self);
  btnAll.Parent := Self;
  btnAll.Left := 8;
  btnAll.Top := 292;
  btnAll.Width := 110;
  btnAll.Height := 28;
  btnAll.Caption := LangStr('Global', 'SelectAll', 'Select all');
  btnAll.OnClick := @AllClick;
  SetBtnGlyph(btnAll, 'accept.gif');
  btnNone := TBitBtn.Create(Self);
  btnNone.Parent := Self;
  btnNone.Left := 126;
  btnNone.Top := 292;
  btnNone.Width := 110;
  btnNone.Height := 28;
  btnNone.Caption := LangStr('Global', 'Unselect', 'Select none');
  btnNone.OnClick := @NoneClick;
  SetBtnGlyph(btnNone, 'delete.gif');
  btnOk.OnClick := @OkClick;
end;

procedure TCreateConfForm.BrowseClick(Sender: TObject);
var
  D: TSelectDirectoryDialog;
begin
  D := TSelectDirectoryDialog.Create(Self);
  try
    D.InitialDir := edtFolder.Text;
    if D.Execute then edtFolder.Text := D.FileName;
  finally
    D.Free;
  end;
end;

procedure TCreateConfForm.AllClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to lstProfiles.Items.Count - 1 do
    lstProfiles.Checked[i] := True;
end;

procedure TCreateConfForm.NoneClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to lstProfiles.Items.Count - 1 do
    lstProfiles.Checked[i] := False;
end;

procedure TCreateConfForm.OkClick(Sender: TObject);
var
  Sel: TList;
  Dir, BaseName, Dest, S: string;
  i, Created, Skipped: Integer;
  P: TGameProfile;
begin
  if Trim(edtFolder.Text) = '' then
  begin
    MessageDlg(LangStr('LazDFend', 'PleaseSelectATargetFolder', 'Please select a target folder.'), mtWarning, [mbOK], 0);
    Exit;
  end;
  Dir := IncludeTrailingPathDelimiter(edtFolder.Text);
  if not ForceDirectories(Dir) then
  begin
    MessageDlg(Format(LangStr('LazDFend', 'CouldNotCreateFolder2', 'Could not create folder:[13][10]%s'), [Dir]), mtError, [mbOK], 0);
    Exit;
  end;
  Sel := SelectedProfiles;
  try
    Created := 0;
    Skipped := 0;
    for i := 0 to Sel.Count - 1 do
    begin
      P := TGameProfile(Sel[i]);
      if SameText(P.IniReadString('Extra', 'ProfileMode', ''), 'ScummVM') then
      begin
        Inc(Skipped);
        Continue;
      end;
      if P.ProfileFile <> '' then
        BaseName := ChangeFileExt(ExtractFileName(P.ProfileFile), '')
      else
        BaseName := P.Name;
      Dest := Dir + BaseName + '.conf';
      if WriteProfileConf(P, Dest) then
        Inc(Created)
      else
        Inc(Skipped);
    end;
    S := '';
    if Skipped > 0 then
      S := LineEnding + IntToStr(Skipped) + ' skipped (ScummVM or errors).';
    MessageDlg(Format(LangStr('LazDFend', 'CreatedConfFileSIn', 'Created %s conf file(s) in[13][10]%s%s'), [IntToStr(Created), Dir, S]), mtInformation, [mbOK], 0);
  finally
    Sel.Free;
  end;
  ModalResult := mrOk;
end;

{ ---------- Export games list ---------- }

type
  TExportListForm = class(TFileOpsFormBase)
  private
    edtFileName: TEdit;
    cbFormat: TComboBox;
    btnBrowse: TBitBtn;
    btnAll, btnNone: TBitBtn;
    procedure BrowseClick(Sender: TObject);
    procedure AllClick(Sender: TObject);
    procedure NoneClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
  public
    constructor Create(AOwner: TComponent); override;
  end;

constructor TExportListForm.Create(AOwner: TComponent);
var
  L: TLabel;
begin
  inherited Create(AOwner);
  BuildCommon('Export games list');
  L := TLabel.Create(Self);
  L.Parent := Self;
  L.Left := 8;
  L.Top := 236;
  L.Caption := LangStr('LazDFend', 'ExportFile', 'Export file:');
  edtFileName := TEdit.Create(Self);
  edtFileName.Parent := Self;
  edtFileName.Left := 8;
  edtFileName.Top := 254;
  edtFileName.Width := 420;
  btnBrowse := TBitBtn.Create(Self);
  btnBrowse.Parent := Self;
  btnBrowse.Left := 436;
  btnBrowse.Top := 252;
  btnBrowse.Width := 80;
  btnBrowse.Height := 28;
  btnBrowse.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  btnBrowse.OnClick := @BrowseClick;
  SetBtnGlyph(btnBrowse, 'folder_page.gif');
  L := TLabel.Create(Self);
  L.Parent := Self;
  L.Left := 8;
  L.Top := 288;
  L.Caption := LangStr('Menu', 'File.Export.GamesList.Format', 'Format:');
  cbFormat := TComboBox.Create(Self);
  cbFormat.Parent := Self;
  cbFormat.Left := 8;
  cbFormat.Top := 306;
  cbFormat.Width := 200;
  cbFormat.Style := csDropDownList;
  cbFormat.Items.Add(LangStr('Menu', 'File.Export.GamesList.Format.Auto', 'Auto select format from file extension'));
  cbFormat.Items.Add(LangStr('Menu', 'File.Export.GamesList.Format.Text', 'Export as text file'));
  cbFormat.Items.Add(LangStr('Menu', 'File.Export.GamesList.Format.Table', 'Export as table'));
  cbFormat.Items.Add(LangStr('Menu', 'File.Export.GamesList.Format.HTML', 'Export as HTML file'));
  cbFormat.Items.Add(LangStr('Menu', 'File.Export.GamesList.Format.XML', 'Export as XML file'));
  cbFormat.ItemIndex := 0;
  btnAll := TBitBtn.Create(Self);
  btnAll.Parent := Self;
  btnAll.Left := 252;
  btnAll.Top := 306;
  btnAll.Width := 110;
  btnAll.Height := 28;
  btnAll.Caption := LangStr('Global', 'SelectAll', 'Select all');
  btnAll.OnClick := @AllClick;
  SetBtnGlyph(btnAll, 'accept.gif');
  btnNone := TBitBtn.Create(Self);
  btnNone.Parent := Self;
  btnNone.Left := 370;
  btnNone.Top := 306;
  btnNone.Width := 110;
  btnNone.Height := 28;
  btnNone.Caption := LangStr('Global', 'Unselect', 'Select none');
  btnNone.OnClick := @NoneClick;
  SetBtnGlyph(btnNone, 'delete.gif');
  btnOk.OnClick := @OkClick;
end;

procedure TExportListForm.BrowseClick(Sender: TObject);
var
  D: TSaveDialog;
begin
  D := TSaveDialog.Create(Self);
  try
    D.Filter := LangStr('LazDFend', 'FilterCSVHTMLXMLText', 'CSV (*.csv)|*.csv|HTML (*.html)|*.html|XML (*.xml)|*.xml|Text (*.txt)|*.txt');
    D.FileName := edtFileName.Text;
    if D.Execute then edtFileName.Text := D.FileName;
  finally
    D.Free;
  end;
end;

procedure TExportListForm.AllClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to lstProfiles.Items.Count - 1 do
    lstProfiles.Checked[i] := True;
end;

procedure TExportListForm.NoneClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to lstProfiles.Items.Count - 1 do
    lstProfiles.Checked[i] := False;
end;

procedure TExportListForm.OkClick(Sender: TObject);
var
  Sel: TList;
begin
  if Trim(edtFileName.Text) = '' then
  begin
    MessageDlg(LangStr('LazDFend', 'PleaseEnterAnExportFileName', 'Please enter an export file name.'), mtWarning, [mbOK], 0);
    Exit;
  end;
  Sel := SelectedProfiles;
  try
    if Sel.Count = 0 then
    begin
      MessageDlg(LangStr('LazDFend', 'NoProfilesSelected', 'No profiles selected.'), mtWarning, [mbOK], 0);
      Exit;
    end;
    if not ExportGamesListToFile(Sel, Trim(edtFileName.Text), cbFormat.ItemIndex) then
    begin
      MessageDlg(Format(LangStr('LazDFend', 'CouldNotSaveExportFile', 'Could not save export file:[13][10]%s'), [Trim(edtFileName.Text)]), mtError, [mbOK], 0);
      Exit;
    end;
  finally
    Sel.Free;
  end;
  ModalResult := mrOk;
end;

function ShowCreateConfDialog(AOwner: TComponent; AProfiles: TList): Boolean;
var
  F: TCreateConfForm;
begin
  F := TCreateConfForm.Create(AOwner);
  try
    FillProfileList(F, AProfiles);
    Result := F.ShowModal = mrOk;
  finally
    F.Free;
  end;
end;

function ShowExportListDialog(AOwner: TComponent; AProfiles: TList): Boolean;
var
  F: TExportListForm;
begin
  F := TExportListForm.Create(AOwner);
  try
    FillProfileList(F, AProfiles);
    Result := F.ShowModal = mrOk;
  finally
    F.Free;
  end;
end;

end.
