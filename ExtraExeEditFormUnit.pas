unit ExtraExeEditFormUnit;

{ Dialog for extra program files of a profile (oracle
  ExtraExeEditFormUnit): table Description / File / Parameters, file selection and
  returning into [Extra] ExtraExe<N> = 'Description;Path' + ExtraParameter<N>.
  The form is built in code (like DataReader/PackageManager). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms;

function ShowExtraExeEditDialog(AOwner: TComponent;
  AExeFiles, AParameters: TStringList; AWindowsMode: Boolean;
  const AGameExe, AGameSetup: string): Boolean;

implementation

uses
  Controls, StdCtrls, Buttons, Grids, Dialogs, ExtCtrls,
  PrgSetupUnit, LanguageSetupUnit, DialogIconsUnit;

type
  TExtraExeEditForm = class(TForm)
  private
    FGrid: TStringGrid;
    FInfo: TLabel;
    FSelectBtn: TBitBtn;
    FOkBtn: TBitBtn;
    FCancelBtn: TBitBtn;
    FExeFiles: TStringList;
    FParameters: TStringList;
    FWindowsMode: Boolean;
    FGameExe: string;
    FGameSetup: string;
    procedure BuildUI;
    procedure FillGrid;
    procedure Collect;
    procedure SelectClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
  public
    constructor CreateFor(AOwner: TComponent;
      AExeFiles, AParameters: TStringList; AWindowsMode: Boolean;
      const AGameExe, AGameSetup: string);
  end;

constructor TExtraExeEditForm.CreateFor(AOwner: TComponent;
  AExeFiles, AParameters: TStringList; AWindowsMode: Boolean;
  const AGameExe, AGameSetup: string);
begin
  inherited CreateNew(AOwner);
  FExeFiles := AExeFiles;
  FParameters := AParameters;
  FWindowsMode := AWindowsMode;
  FGameExe := AGameExe;
  FGameSetup := AGameSetup;
  Caption := LangStr('ExtraExeEdit', 'Caption', 'Edit extra program files');
  Width := 680;
  Height := 448;
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  BuildUI;
  FillGrid;
end;

procedure TExtraExeEditForm.BuildUI;
var
  Bottom: TPanel;
begin
  Bottom := TPanel.Create(Self);
  Bottom.Parent := Self;
  Bottom.Align := alBottom;
  Bottom.Height := 104;
  Bottom.BevelOuter := bvNone;

  FInfo := TLabel.Create(Self);
  FInfo.Parent := Bottom;
  FInfo.Left := 8;
  FInfo.Top := 8;
  FInfo.Width := 656;
  FInfo.Height := 58;
  FInfo.AutoSize := False;
  FInfo.WordWrap := True;
  FInfo.Anchors := [akLeft, akTop, akRight];
  FInfo.Caption := LangStr('ExtraExeEdit', 'Info',
    'The program files defined in this dialog are offered to start via the context menu of the profile.');

  FSelectBtn := TBitBtn.Create(Self);
  FSelectBtn.Parent := Bottom;
  FSelectBtn.Left := 8;
  FSelectBtn.Top := 72;
  FSelectBtn.Width := 190;
  FSelectBtn.Caption := LangStr('ExtraExeEdit', 'FileName.Select',
    'Select program file');
  FSelectBtn.OnClick := @SelectClick;
  SetBtnGlyph(FSelectBtn, 'folder_page.gif');

  FOkBtn := TBitBtn.Create(Self);
  FOkBtn.Parent := Bottom;
  FOkBtn.Left := 470;
  FOkBtn.Top := 72;
  FOkBtn.Width := 90;
  FOkBtn.Caption := LangStr('Global', 'OK', 'OK');
  FOkBtn.ModalResult := mrOk;
  FOkBtn.OnClick := @OkClick;
  SetBtnGlyph(FOkBtn, 'accept.gif');

  FCancelBtn := TBitBtn.Create(Self);
  FCancelBtn.Parent := Bottom;
  FCancelBtn.Left := 566;
  FCancelBtn.Top := 72;
  FCancelBtn.Width := 90;
  FCancelBtn.Caption := LangStr('Global', 'Cancel', 'Cancel');
  FCancelBtn.ModalResult := mrCancel;
  SetBtnGlyph(FCancelBtn, 'door_in.gif');

  FGrid := TStringGrid.Create(Self);
  FGrid.Parent := Self;
  FGrid.Align := alClient;
  FGrid.BorderSpacing.Around := 4;
  FGrid.FixedRows := 1;
  FGrid.FixedCols := 0;
  FGrid.RowCount := 51;
  FGrid.ColCount := 3;
  FGrid.Options := FGrid.Options + [goEditing, goTabs];
  FGrid.ColWidths[0] := 180;
  FGrid.ColWidths[1] := 300;
  FGrid.ColWidths[2] := 150;
  FGrid.Cells[0, 0] := LangStr('ExtraExeEdit', 'Description', 'Description');
  FGrid.Cells[1, 0] := LangStr('ExtraExeEdit', 'FileName', 'Filename');
  FGrid.Cells[2, 0] := LangStr('ExtraExeEdit', 'Parameters', 'Parameters');
end;

procedure TExtraExeEditForm.FillGrid;
var
  i, K: Integer;
  S: string;
begin
  for i := 0 to 49 do
  begin
    if i < FExeFiles.Count then S := Trim(FExeFiles[i]) else S := '';
    if S = '' then Continue;
    K := Pos(';', S);
    if K = 0 then Continue;
    FGrid.Cells[0, i + 1] := Trim(Copy(S, 1, K - 1));
    FGrid.Cells[1, i + 1] := Trim(Copy(S, K + 1, MaxInt));
    if i < FParameters.Count then
      FGrid.Cells[2, i + 1] := FParameters[i];
  end;
end;

procedure TExtraExeEditForm.Collect;
var
  i: Integer;
  S, T: string;
begin
  FExeFiles.Clear;
  FParameters.Clear;
  for i := 1 to FGrid.RowCount - 1 do
  begin
    S := Trim(FGrid.Cells[0, i]);
    T := Trim(FGrid.Cells[1, i]);
    if (S <> '') and (T <> '') then
    begin
      FExeFiles.Add(S + ';' + T);
      FParameters.Add(FGrid.Cells[2, i]);
    end;
  end;
end;

procedure TExtraExeEditForm.SelectClick(Sender: TObject);
var
  Dlg: TOpenDialog;
  S: string;
begin
  if FGrid.Row < 1 then Exit;
  Dlg := TOpenDialog.Create(Self);
  try
    Dlg.Title := LangStr('ExtraExeEdit', 'FileName.Select', 'Select program file');
    if FWindowsMode then
      Dlg.Filter := LangStr('LazDFend', 'FilterProgramsExeComBat',
        'Programs (*.exe;*.com;*.bat)|*.exe;*.com;*.bat|All files (*.*)|*.*')
    else
      Dlg.Filter := LangStr('LazDFend', 'FilterAllExecutables',
        'All executables (*.exe, *.com, *.bat)|*.exe;*.com;*.bat|All files (*.*)|*.*');
    Dlg.DefaultExt := 'exe';
    S := Trim(FGrid.Cells[1, FGrid.Row]);
    if S <> '' then
      Dlg.InitialDir := ExtractFilePath(MakeAbsPath(S, PrgSetup.BaseDir))
    else if Trim(FGameExe) <> '' then
      Dlg.InitialDir := ExtractFilePath(MakeAbsPath(FGameExe, PrgSetup.BaseDir))
    else if Trim(FGameSetup) <> '' then
      Dlg.InitialDir := ExtractFilePath(MakeAbsPath(FGameSetup, PrgSetup.BaseDir))
    else if PrgSetup.GamesDir <> '' then
      Dlg.InitialDir := PrgSetup.GamesDir
    else
      Dlg.InitialDir := PrgSetup.BaseDir;
    if Dlg.Execute then
    begin
      S := MakeRelPath(Dlg.FileName, PrgSetup.BaseDir);
      if S = '' then S := Dlg.FileName;
      FGrid.Cells[1, FGrid.Row] := S;
    end;
  finally
    Dlg.Free;
  end;
end;

procedure TExtraExeEditForm.OkClick(Sender: TObject);
begin
  Collect;
  ModalResult := mrOk;
end;

function ShowExtraExeEditDialog(AOwner: TComponent;
  AExeFiles, AParameters: TStringList; AWindowsMode: Boolean;
  const AGameExe, AGameSetup: string): Boolean;
var
  F: TExtraExeEditForm;
begin
  F := TExtraExeEditForm.CreateFor(AOwner, AExeFiles, AParameters,
    AWindowsMode, AGameExe, AGameSetup);
  try
    Result := F.ShowModal = mrOk;
  finally
    F.Free;
  end;
end;

end.
