unit TemplateManagerFormUnit;

{ Template manager - counterpart of oracle TemplateFormUnit (simplified):
  two tabs (Templates / AutoSetup templates), Use (create profile from
  template - done by the caller), Edit (profile editor over the template),
  Add from selected profile, Delete. 'Use as default' and multiple-edit
  from the oracle are not ported (TODO G3 postponed).
  The form is built in code, like DataReaderForm. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, ComCtrls, GameProfileUnit;

type
  TTemplateManagerForm = class(TForm)
  private
    FPageControl: TPageControl;
    FTabTemplates: TTabSheet;
    FTabAutoSetup: TTabSheet;
    FListTemplates: TListBox;
    FListAutoSetup: TListBox;
    FProfilesTemplates: TList;
    FProfilesAutoSetup: TList;
    FSourceProfile: TGameProfile;
    FSourceFile: string;
    procedure BuildUI;
    procedure ReloadTemplates;
    procedure ReloadAutoSetup;
    function ActiveList: TList;
    function ActiveBox: TListBox;
    function ActiveDir: string;
    function SelectedProfile: TGameProfile;
    procedure UseClick(Sender: TObject);
    procedure EditClick(Sender: TObject);
    procedure AddClick(Sender: TObject);
    procedure DeleteClick(Sender: TObject);
    procedure CloseClick(Sender: TObject);
    procedure ListDblClick(Sender: TObject);
    procedure FillBox(ABox: TListBox; AList: TList);
  public
    TemplatesDir: string;
    ProfilesDir: string; // profiles folder (for messages/collection)
    SourceProfile: TGameProfile;
    SourceFile: string;
    SelectedTemplateFile: string;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function Execute: Boolean;
  end;

implementation

uses
  ProfileEditorFormUnit, DialogIconsUnit, AutoSetupUnit, LanguageSetupUnit;

function DefaultTemplatesDir: string;
var
  RootDir: string;
begin
  // AutoSetupDir is <root>/AutoSetup/ - Templates is next to it
  RootDir := ExtractFilePath(
    ExcludeTrailingPathDelimiter(AutoSetupDir));
  Result := RootDir + 'Templates' + PathDelim;
end;

constructor TTemplateManagerForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('TemplateForm', 'Caption', 'Templates');
  Width := 640;
  Height := 470;
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  FProfilesTemplates := TList.Create;
  FProfilesAutoSetup := TList.Create;
  TemplatesDir := DefaultTemplatesDir;
  BuildUI;
end;

destructor TTemplateManagerForm.Destroy;
begin
  FreeProfiles(FProfilesTemplates);
  FreeProfiles(FProfilesAutoSetup);
  inherited Destroy;
end;

procedure TTemplateManagerForm.BuildUI;

  function MkListBox(ATab: TTabSheet): TListBox;
  begin
    Result := TListBox.Create(Self);
    Result.Parent := ATab;
    Result.Left := 8;
    Result.Top := 8;
    Result.Width := 600;
    Result.Height := 330;
    Result.OnDblClick := @ListDblClick;
  end;

  function MkBtn(const ACaption, AGif: string; ALeft: Integer;
    AHandler: TNotifyEvent): TBitBtn;
  begin
    Result := TBitBtn.Create(Self);
    Result.Parent := Self;
    Result.Left := ALeft;
    Result.Top := 392;
    Result.Width := 118;
    Result.Height := 28;
    Result.Caption := ACaption;
    SetBtnGlyph(Result, AGif);
    Result.OnClick := AHandler;
  end;

begin
  FPageControl := TPageControl.Create(Self);
  FPageControl.Parent := Self;
  FPageControl.Left := 8;
  FPageControl.Top := 8;
  FPageControl.Width := 624;
  FPageControl.Height := 368;
  FTabTemplates := TTabSheet.Create(Self);
  FTabTemplates.PageControl := FPageControl;
  FTabTemplates.Caption := LangStr('TemplateForm', 'Caption', 'Templates');
  FListTemplates := MkListBox(FTabTemplates);
  FTabAutoSetup := TTabSheet.Create(Self);
  FTabAutoSetup.PageControl := FPageControl;
  FTabAutoSetup.Caption := LangStr('TemplateForm', 'AutoSetupCaption', 'AutoSetup templates');
  FListAutoSetup := MkListBox(FTabAutoSetup);

  MkBtn(LangStr('Global', 'Use', 'Use'), 'accept.gif', 8, @UseClick).Width := 96;
  MkBtn(LangStr('Global', 'Edit', 'Edit'), 'pencil.gif', 112, @EditClick).Width := 96;
  MkBtn(LangStr('TemplateForm', 'New.FromProfile', 'From profile'), 'page_copy.gif', 216, @AddClick).Width := 165;
  MkBtn(LangStr('Global', 'Delete', 'Delete'), 'delete.gif', 389, @DeleteClick);
  MkBtn(LangStr('Global', 'Close', 'Close'), 'door_in.gif', 507, @CloseClick);
end;

procedure TTemplateManagerForm.FillBox(ABox: TListBox; AList: TList);
var
  i: Integer;
  P: TGameProfile;
begin
  ABox.Items.BeginUpdate;
  try
    ABox.Items.Clear;
    for i := 0 to AList.Count - 1 do
    begin
      P := TGameProfile(AList[i]);
      if P.Name <> '' then
        ABox.Items.Add(P.Name)
      else
        ABox.Items.Add(ExtractFileName(P.ProfileFile));
    end;
  finally
    ABox.Items.EndUpdate;
  end;
end;

procedure TTemplateManagerForm.ReloadTemplates;
begin
  FreeProfiles(FProfilesTemplates);
  FProfilesTemplates := TList.Create;
  if TemplatesDir <> '' then
    LoadProfilesFromFolder(TemplatesDir, FProfilesTemplates);
  FillBox(FListTemplates, FProfilesTemplates);
end;

procedure TTemplateManagerForm.ReloadAutoSetup;
begin
  FreeProfiles(FProfilesAutoSetup);
  FProfilesAutoSetup := TList.Create;
  LoadProfilesFromFolder(AutoSetupDir, FProfilesAutoSetup);
  FillBox(FListAutoSetup, FProfilesAutoSetup);
end;

function TTemplateManagerForm.ActiveList: TList;
begin
  if FPageControl.ActivePageIndex = 1 then
    Result := FProfilesAutoSetup
  else
    Result := FProfilesTemplates;
end;

function TTemplateManagerForm.ActiveBox: TListBox;
begin
  if FPageControl.ActivePageIndex = 1 then
    Result := FListAutoSetup
  else
    Result := FListTemplates;
end;

function TTemplateManagerForm.ActiveDir: string;
begin
  if FPageControl.ActivePageIndex = 1 then
    Result := AutoSetupDir
  else
    Result := TemplatesDir;
end;

function TTemplateManagerForm.SelectedProfile: TGameProfile;
var
  Idx: Integer;
  L: TList;
begin
  Result := nil;
  Idx := ActiveBox.ItemIndex;
  L := ActiveList;
  if (Idx >= 0) and (Idx < L.Count) then
    Result := TGameProfile(L[Idx]);
end;

procedure TTemplateManagerForm.UseClick(Sender: TObject);
var
  P: TGameProfile;
begin
  P := SelectedProfile;
  if P = nil then
  begin
    MessageDlg(LangStr('LazDFend', 'SelectATemplateFirst', 'Select a template first.'), mtWarning, [mbOK], 0);
    Exit;
  end;
  SelectedTemplateFile := P.ProfileFile;
  ModalResult := mrOk;
end;

procedure TTemplateManagerForm.ListDblClick(Sender: TObject);
begin
  UseClick(Sender);
end;

procedure TTemplateManagerForm.EditClick(Sender: TObject);
var
  P: TGameProfile;
  F: TProfileEditorForm;
begin
  P := SelectedProfile;
  if P = nil then
  begin
    MessageDlg(LangStr('LazDFend', 'SelectATemplateFirst', 'Select a template first.'), mtWarning, [mbOK], 0);
    Exit;
  end;
  F := TProfileEditorForm.Create(Self);
  try
    F.Profile := P;
    F.Caption := Format(LangStr('LazDFend', 'Template', 'Template: %s'), [P.Name]);
    if F.ShowModal = mrOk then
      P.SaveToFile(P.ProfileFile);
  finally
    F.Free;
  end;
  if FPageControl.ActivePageIndex = 1 then
    ReloadAutoSetup
  else
    ReloadTemplates;
end;

procedure TTemplateManagerForm.AddClick(Sender: TObject);
var
  S, Dir, FileName, SafeName: string;
  CopyP: TGameProfile;
  N, i: Integer;
begin
  if (FSourceProfile = nil) and (FSourceFile = '') then
  begin
    MessageDlg(LangStr('LazDFend', 'SelectAGameInTheGamesList', 'Select a game in the games list first, then add it as a template.'),
      mtWarning, [mbOK], 0);
    Exit;
  end;
  S := '';
  if FSourceProfile <> nil then
    S := FSourceProfile.Name;
  if not InputQuery(LangStr('TemplateForm', 'New.Template', 'New template'), LangStr('LazDFend', 'Name', 'Name:'), S) then Exit;
  S := Trim(S);
  if S = '' then Exit;

  CopyP := nil;
  if FSourceFile <> '' then
  begin
    CopyP := TGameProfile.Create;
    if not CopyP.LoadFromFile(FSourceFile) then
    begin
      CopyP.Free;
      MessageDlg(LangStr('LazDFend', 'CouldNotLoadTheSelectedProfile', 'Could not load the selected profile.'), mtError, [mbOK], 0);
      Exit;
    end;
  end
  else if FSourceProfile <> nil then
    CopyP := FSourceProfile.Clone;
  if CopyP = nil then Exit;

  try
    CopyP.Name := S;
    Dir := ActiveDir;
    if not DirectoryExists(Dir) then
      ForceDirectories(Dir);
    SafeName := S;
    for i := 1 to Length(SafeName) do
      if SafeName[i] in ['\', '/', ':', '*', '?', '"', '<', '>', '|'] then
        SafeName[i] := '_';
    FileName := IncludeTrailingPathDelimiter(Dir) + SafeName + '.prof';
    N := 2;
    while FileExists(FileName) do
    begin
      FileName := IncludeTrailingPathDelimiter(Dir) + SafeName +
        ' (' + IntToStr(N) + ').prof';
      Inc(N);
    end;
    if not CopyP.SaveToFile(FileName) then
    begin
      MessageDlg(LangStr('LazDFend', 'CouldNotSaveTemplateFile', 'Could not save template file.'), mtError, [mbOK], 0);
      Exit;
    end;
  finally
    CopyP.Free;
  end;
  if FPageControl.ActivePageIndex = 1 then
    ReloadAutoSetup
  else
    ReloadTemplates;
end;

procedure TTemplateManagerForm.DeleteClick(Sender: TObject);
var
  P: TGameProfile;
begin
  P := SelectedProfile;
  if P = nil then
  begin
    MessageDlg(LangStr('LazDFend', 'SelectATemplateFirst', 'Select a template first.'), mtWarning, [mbOK], 0);
    Exit;
  end;
  if MessageDlg(LangStr('LazDFend', 'DeleteTemplate2', 'Delete template?'),
      Format(LangStr('LazDFend', 'DeleteTemplate', 'Delete template "%s" (%s)?'), [P.Name, ExtractFileName(P.ProfileFile)]),
      mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  if not SysUtils.DeleteFile(P.ProfileFile) then
  begin
    MessageDlg(LangStr('LazDFend', 'CouldNotDeleteTemplateFile', 'Could not delete template file.'), mtError, [mbOK], 0);
    Exit;
  end;
  if FPageControl.ActivePageIndex = 1 then
    ReloadAutoSetup
  else
    ReloadTemplates;
end;

procedure TTemplateManagerForm.CloseClick(Sender: TObject);
begin
  ModalResult := mrCancel;
end;

function TTemplateManagerForm.Execute: Boolean;
begin
  FSourceProfile := SourceProfile;
  FSourceFile := SourceFile;
  SelectedTemplateFile := '';
  ReloadTemplates;
  ReloadAutoSetup;
  Result := ShowModal = mrOk;
end;

end.
