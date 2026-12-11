unit SetupFormUnit;

{ Program options - po ugledu na originalni SetupForm (709x434):
  TreeView kategorija lijevo (kao original), stranica desno.
  Stranice su u SetupPagesUnit; funkcionalne su General, Directories,
  Security, DOSBox i ScummVM, ostale su placeholderi dok se ne prenesu
  odgovarajuci SetupFrame*Unit iz originala. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, Buttons, SetupPagesUnit;


type
  TSetupForm = class(TForm)
    PanelLeft: TPanel;
    Tree: TTreeView;
    PanelRight: TPanel;
    PanelButtons: TPanel;
    btnRestoreDefaults: TBitBtn;
    btnOk: TBitBtn;
    btnCancel: TBitBtn;
    procedure FormCreate(Sender: TObject);
    procedure TreeChange(Sender: TObject; Node: TTreeNode);
    procedure btnOkClick(Sender: TObject);
    procedure btnRestoreDefaultsClick(Sender: TObject);
  private
    FInitialCategory: Integer;
    FInitialPage: string;
    FLanguageEditorMode: Integer;
    FProfilesDir: string;
    FPages: TList;
    FCurrentPage: TSetupPage;
    FTreeImages: TImageList;
    procedure LoadSetupTreeIcons;
    function SetupTreeImageIndex(const ATitle: string): Integer;
    function AddPage(AParent: TTreeNode; APage: TSetupPage): TTreeNode;
    procedure BuildPages;
    procedure ShowPage(APage: TSetupPage);
    procedure LoadAll;
    procedure SaveAll;
    procedure SetInitialCategory(AValue: Integer);
    procedure SetInitialPage(const AValue: string);
    procedure SelectFirstPage;
    function GetServiceChangedProfiles: Boolean;
    procedure SetProfilesDir(AValue: string);
    procedure OpenLanguageEditorRequest(const Mode: Integer);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property InitialCategory: Integer read FInitialCategory write SetInitialCategory;
    property InitialPage: string read FInitialPage write SetInitialPage;
    property ProfilesDir: string read FProfilesDir write SetProfilesDir;
    property ServiceChangedProfiles: Boolean read GetServiceChangedProfiles;
    property LanguageEditorMode: Integer read FLanguageEditorMode;
  end;

var
  SetupForm: TSetupForm;

implementation

uses
  DialogIconsUnit,
  PrgSetupUnit, LanguageSetupUnit;

{$R *.lfm}

constructor TSetupForm.Create(AOwner: TComponent);
begin
  FInitialCategory := -1;
  FInitialPage := '';
  FLanguageEditorMode := 0;
  FCurrentPage := nil;
  FPages := TList.Create;
  inherited Create(AOwner);
end;

destructor TSetupForm.Destroy;
begin
  FPages.Free;
  inherited Destroy;
end;

function TSetupForm.SetupTreeImageIndex(const ATitle: string): Integer;
begin
  { oracle SetupFormUnit.AddTreeNode ImageIndex po kategorijama,
    [SetupForm] sekcija Icons.ini (slot = index) }
  if SameText(ATitle, 'General') then Result := 0
  else if SameText(ATitle, 'Directories') then Result := 1
  else if SameText(ATitle, 'Language') then Result := 2
  else if SameText(ATitle, 'Games list') or SameText(ATitle, 'Columns') then Result := 3
  else if SameText(ATitle, 'DOSBox') or SameText(ATitle, 'Global DOSBox settings') or
          SameText(ATitle, 'DOSBox extended') then Result := 4
  else if SameText(ATitle, 'Security') or SameText(ATitle, 'Data privacy') then Result := 5
  else if SameText(ATitle, 'Default values') then Result := 6
  else if SameText(ATitle, 'Update / Service') or SameText(ATitle, 'Service') then Result := 7
  else if SameText(ATitle, 'Profile editor') then Result := 8
  else if SameText(ATitle, 'Wave encoder') then Result := 9
  else if SameText(ATitle, 'ScummVM') then Result := 10
  else if SameText(ATitle, 'QBasic') then Result := 11
  else if SameText(ATitle, 'User interface') then Result := 12
  else if SameText(ATitle, 'Menu bar') or SameText(ATitle, 'Toolbar') then Result := 13
  else if SameText(ATitle, 'Update') then Result := 14
  else if SameText(ATitle, 'FreeDOS') then Result := 15
  else if SameText(ATitle, 'Compression') or SameText(ATitle, 'ZIP programs') then Result := 16
  else if SameText(ATitle, 'Text editor') then Result := 17
  else if SameText(ATitle, 'Screenshots') or SameText(ATitle, 'Image scaling') or
          SameText(ATitle, 'Viewer programs') then Result := 18
  else if SameText(ATitle, 'Wine support') then Result := 19
  else if SameText(ATitle, 'Screenshot mode') then Result := 20
  else if SameText(ATitle, 'Icon mode') then Result := 21
  else if SameText(ATitle, 'Games list tree') then Result := 22
  else if SameText(ATitle, 'User interpreters') or SameText(ATitle, 'More emulators') then Result := 23
  else if SameText(ATitle, 'Automatic configuration') then Result := 24
  else if SameText(ATitle, 'Programs') then Result := 0
  else Result := -1;
end;

procedure TSetupForm.LoadSetupTreeIcons;
const
  SlotGif: array[0..24] of string = (
    'list_components.gif', 'folder.gif', 'comment.gif', 'table.gif', '',
    'lock.gif', 'table_lightning.gif', 'list_errors.gif', 'list_settings.gif',
    'sound.gif', 'scummvm.gif', 'application_xp.gif', 'list_images.gif', 'application_form.gif',
    'icon_get_world.gif', 'application_xp_terminal.gif', 'compress.gif',
    'text_allcaps.gif', 'picture.gif', 'tux.gif', 'application_view_tile.gif',
    'application_view_icons.gif', 'application_side_tree.gif', 'cog.gif', 'wand.gif');
var
  i: Integer;
  Bmp: TBitmap;
begin
  FTreeImages := TImageList.Create(Self);
  FTreeImages.Width := 16;
  FTreeImages.Height := 16;
  Tree.Images := FTreeImages;
  for i := 0 to 24 do
  begin
    Bmp := nil;
    if SlotGif[i] <> '' then
      Bmp := LoadDialogIconBitmap(SlotGif[i]);
    if (Bmp = nil) and (i = 4) then
    begin
      { slot 4 = DOSBox ikona (oracle builtin): centralni loader bira
        pravi 16x16 sloj iz dosbox.ico (direktan Draw 256px slike na
        16px bitmapu je davao pruge) }
      Bmp := LoadDialogIconBitmap('dosbox.gif');
    end;
    if Bmp = nil then
    begin
      Bmp := TBitmap.Create;
      Bmp.SetSize(16, 16);
    end;
    try
      if i = 4 then
        AddIconToImageList(FTreeImages, Bmp, IconSetImageFile('dosbox.gif'))
      else
        AddIconToImageList(FTreeImages, Bmp, IconSetImageFile(SlotGif[i]));
    finally
      Bmp.Free;
    end;
  end;
end;

procedure TSetupForm.SetProfilesDir(AValue: string);
var
  i: Integer;
begin
  FProfilesDir := AValue;
  for i := 0 to FPages.Count - 1 do
    TSetupPage(FPages[i]).ProfilesDir := AValue;
end;

function TSetupForm.GetServiceChangedProfiles: Boolean;
var
  i: Integer;
begin
  Result := False;
  for i := 0 to FPages.Count - 1 do
    if TSetupPage(FPages[i]).ServiceChangedProfiles then
    begin
      Result := True;
      Exit;
    end;
end;

function TSetupForm.AddPage(AParent: TTreeNode; APage: TSetupPage): TTreeNode;
var
  Idx: Integer;
begin
  APage.ProfilesDir := FProfilesDir;
  Result := Tree.Items.AddChildObject(AParent, APage.Title, APage);
  Idx := SetupTreeImageIndex(APage.Title);
  if Idx >= 0 then
  begin
    Result.ImageIndex := Idx;
    Result.SelectedIndex := Idx;
  end;
  FPages.Add(APage);
end;

procedure TSetupForm.BuildPages;
var
  Root, N: TTreeNode;
  LP: TLanguagePage;
begin
  Root := AddPage(nil, TBasePage.Create(Self));
  AddPage(Root, TDirectoriesPage.Create(Self));
  AddPage(Root, TSecurityPage.Create(Self));
  AddPage(Root, TDataPrivacyPage.Create(Self));
  AddPage(Root, TCompressionPage.Create(Self));
  AddPage(Root, TPlaceholderPage.Create(Self, 'Wine support',
    'Wine integration options (Linux shell scripts, mount remapping).'));
  Root.Expanded := True;

  Root := AddPage(nil, TUserInterfacePage.Create(Self));
  LP := TLanguagePage.Create(Self);
  LP.OnOpenLanguageEditor := @OpenLanguageEditorRequest;
  AddPage(Root, LP);
  AddPage(Root, TMenuBarPage.Create(Self));
  AddPage(Root, TSetupToolbarPage.Create(Self));
  N := AddPage(Root, TSetupGamesListPage.Create(Self));
  AddPage(N, TColumnsPage.Create(Self));
  AddPage(N, TScreenshotModePage.Create(Self));
  AddPage(N, TIconModePage.Create(Self));
  AddPage(Root, TTreePage.Create(Self));
  AddPage(Root, TScreenshotsPage.Create(Self));
  AddPage(Root, TImageScalingPage.Create(Self));
  Root.Expanded := True;

  Root := AddPage(nil, TPlaceholderPage.Create(Self, LangStr('SetupForm', 'ProfileEditorSheet', 'Profile editor'),
    'Which profile editor is used and its default tabs.'));
  AddPage(Root, TDefaultValuesPage.Create(Self));
  AddPage(Root, TAutomaticConfigurationPage.Create(Self));
  Root.Expanded := True;

  Root := AddPage(nil, TPlaceholderPage.Create(Self, LangStr('SetupForm', 'ProgramsSheet', 'Programs'),
    'External programs used by the program.'));
  AddPage(Root, TDOSBoxPage.Create(Self));
  N := AddPage(Root, TGlobalDOSBoxPage.Create(Self));
  AddPage(N, TDOSBoxExtPage.Create(Self));
  AddPage(Root, TFreeDOSPage.Create(Self));
  AddPage(Root, TQBasicPage.Create(Self));
  AddPage(Root, TUserInterpretersPage.Create(Self));
  AddPage(Root, TScummVMPage.Create(Self));
  AddPage(Root, TMoreEmulatorsPage.Create(Self));
  AddPage(Root, TWaveEncoderPage.Create(Self));
  AddPage(Root, TZipProgramsPage.Create(Self));
  AddPage(Root, TTextEditorPage.Create(Self));
  AddPage(Root, TViewerPage.Create(Self));
  Root.Expanded := True;

  Root := AddPage(nil, TPlaceholderPage.Create(Self, 'Update / Service',
    'Update checks, statistics, logs and service functions.'));
  AddPage(Root, TServicePage.Create(Self));
  AddPage(Root, TUpdatePage.Create(Self));
  Root.Expanded := True;
end;

procedure TSetupForm.ShowPage(APage: TSetupPage);
begin
  if APage = nil then Exit;
  if APage = FCurrentPage then Exit;
  if FCurrentPage <> nil then
    FCurrentPage.Visible := False;
  FCurrentPage := APage;
  if APage.Parent <> PanelRight then
    APage.Parent := PanelRight;
  APage.Align := alClient;
  APage.Visible := True;
end;

procedure TSetupForm.TreeChange(Sender: TObject; Node: TTreeNode);
begin
  if (Node <> nil) and (Node.Data <> nil) then
    ShowPage(TSetupPage(Node.Data));
end;

procedure TSetupForm.LoadAll;
var
  i: Integer;
begin
  for i := 0 to FPages.Count - 1 do
    TSetupPage(FPages[i]).LoadSettings;
end;

procedure TSetupForm.SaveAll;
var
  i: Integer;
begin
  for i := 0 to FPages.Count - 1 do
    TSetupPage(FPages[i]).SaveSettings;
end;

procedure TSetupForm.SelectFirstPage;
begin
  if Tree.Items.Count > 0 then
    Tree.Selected := Tree.Items[0];
end;

procedure TSetupForm.SetInitialCategory(AValue: Integer);
begin
  FInitialCategory := AValue;
  if (Tree <> nil) and (Tree.Items.Count > 0) and
     (AValue >= 0) and (AValue < Tree.Items.Count) then
    Tree.Selected := Tree.Items[AValue];
end;

procedure TSetupForm.SetInitialPage(const AValue: string);
var
  i: Integer;
  Page: TSetupPage;
begin
  FInitialPage := AValue;
  if (Tree = nil) or (AValue = '') then Exit;
  for i := 0 to Tree.Items.Count - 1 do
  begin
    Page := TSetupPage(Tree.Items[i].Data);
    if (Page <> nil) and SameText(Page.Title, AValue) then
    begin
      Tree.Selected := Tree.Items[i];
      Exit;
    end;
  end;
end;

procedure TSetupForm.FormCreate(Sender: TObject);
begin
  EnsurePrgSetup;
  btnOk.Caption := LangStr('Global', 'OK', 'OK');
  btnCancel.Caption := LangStr('Global', 'Cancel', 'Cancel');
  btnRestoreDefaults.Caption := LangStr('SetupForm', 'DefaultValueReset', 'Restore default values');
  SetBtnGlyph(btnOk, 'accept.gif');
  SetBtnGlyph(btnCancel, 'door_in.gif');
  SetBtnGlyph(btnRestoreDefaults, 'arrow_refresh.gif');
  LoadSetupTreeIcons;
  BuildPages;
  LoadAll;
  if FInitialPage <> '' then
    SetInitialPage(FInitialPage)
  else if (FInitialCategory >= 0) and (FInitialCategory < Tree.Items.Count) then
    SetInitialCategory(FInitialCategory)
  else
    SelectFirstPage;
end;

procedure TSetupForm.OpenLanguageEditorRequest(const Mode: Integer);
begin
  FLanguageEditorMode := Mode;
  btnOkClick(nil);
end;

procedure TSetupForm.btnOkClick(Sender: TObject);
begin
  SaveAll;
  if (PrgSetup <> nil) and (not PrgSetup.ShowMainMenu) and
     (not PrgSetup.ShowToolbar) then
  begin
    MessageDlg('You cannot hide both the menubar and the toolbar.',
      mtWarning, [mbOK], 0);
    Exit;
  end;
  if PrgSetup <> nil then PrgSetup.Save;
  ModalResult := mrOk;
end;

procedure TSetupForm.btnRestoreDefaultsClick(Sender: TObject);
begin
  if FCurrentPage <> nil then
    FCurrentPage.RestoreDefaults;
end;

end.
