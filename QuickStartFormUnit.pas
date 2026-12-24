unit QuickStartFormUnit;

{ Quick starter - counterpart of oracle QuickStartFormUnit (simplified):
  folder tree (Games / Capture / Data / all folders), file list with
  type, run/open, create profile (normal or wizard),
  rename/delete/create folder and DOSBox run from folder.
  Simplifications compared to oracle: no drag&drop copying, no automatic
  refresh on disk changes (Update button), no template selection
  for DOSBox start, and sound/video go through a callback to the main form.
  The form is built in code. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, StdCtrls, Buttons, ComCtrls, Menus;

type
  TQSAddProfileEvent = procedure(Sender: TObject; const FileName: string;
    WindowsProfile, UseWizard: Boolean) of object;
  TQSPlayMediaEvent = procedure(Sender: TObject; const FileName: string;
    IsVideo: Boolean) of object;

  TQuickStartForm = class(TForm)
  private
    FTree: TTreeView;
    FList: TListView;
    FTypeCombo: TComboBox;
    FFullscreenCombo: TComboBox;
    FAutoCloseCombo: TComboBox;
    FStartBtn: TBitBtn;
    FUpdateBtn: TBitBtn;
    FCloseBtn: TBitBtn;
    FHelpBtn: TBitBtn;
    FTreePopup: TPopupMenu;
    FListPopup: TPopupMenu;
    FTreeModeGames: TMenuItem;
    FTreeModeCapture: TMenuItem;
    FTreeModeData: TMenuItem;
    FTreeModeFull: TMenuItem;
    FTreeRename: TMenuItem;
    FTreeDelete: TMenuItem;
    FListRun: TMenuItem;
    FListRunWithParams: TMenuItem;
    FListOpenViewer: TMenuItem;
    FListOpenEditor: TMenuItem;
    FListMakeProfile: TMenuItem;
    FListMakeProfileWizard: TMenuItem;
    FListRename: TMenuItem;
    FListDelete: TMenuItem;
    FGameDir: string;
    FCaptureDir: string;
    FDataDir: string;
    FCurrentPath: string;
    FOnAddProfile: TQSAddProfileEvent;
    FOnPlayMedia: TQSPlayMediaEvent;
    FOnMenuCloseNotify: TNotifyEvent;
    procedure BuildUI;
    procedure LoadLanguage;
    procedure LoadBounds;
    procedure SaveBounds;
    procedure FillDirs;
    procedure BuildTree;
    function AddSubfolders(const AFolder: string; AParent: TTreeNode;
      AExpandPath: string): TTreeNode;
    function PathFromNode(ANode: TTreeNode): string;
    procedure BuildList;
    procedure TreeChange(Sender: TObject; Node: TTreeNode);
    procedure TreeExpanding(Sender: TObject; Node: TTreeNode;
      var AllowExpansion: Boolean);
    procedure TreePopupPopup(Sender: TObject);
    procedure ListSelect(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure ListDblClick(Sender: TObject);
    procedure ListPopupPopup(Sender: TObject);
    procedure TypeComboChange(Sender: TObject);
    procedure ButtonWork(Sender: TObject);
    procedure MenuWork(Sender: TObject);
    procedure FormClose(Sender: TObject; var ACloseAction: TCloseAction);
    procedure FormKeyDown(Sender: TObject; var Key: Word; Shift: TShiftState);
    procedure RunSelected(AWithParameters: Boolean);
    procedure OpenDOSBox(const AFolder, AFileName, AParameters: string);
    procedure AddProfileFromSelected(UseWizard: Boolean);
    procedure OpenSelectedDefaultViewer;
    procedure OpenSelectedInEditor;
    procedure RenameSelected;
    procedure DeleteSelected;
    procedure CreateFolder;
    function SelectedFullName: string;
    function SelectedKind: Integer;
    function SelectedCanProfile: Boolean;
    function SelectedCanEdit: Boolean;
    function AllowedToModify(const APath: string): Boolean;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    property OnAddProfile: TQSAddProfileEvent read FOnAddProfile
      write FOnAddProfile;
    property OnPlayMedia: TQSPlayMediaEvent read FOnPlayMedia
      write FOnPlayMedia;
    property OnMenuCloseNotify: TNotifyEvent read FOnMenuCloseNotify
      write FOnMenuCloseNotify;
  end;

implementation

uses
  ExtCtrls, Dialogs, LclIntf, LCLType,
  PrgSetupUnit, LanguageSetupUnit, GameProfileUnit, DosBoxUnit,
  ViewImageFormUnit, DialogIconsUnit;

const
  QS_CAN_PROFILE = $100;
  QS_CAN_EDIT = $200;

type
  TQSFileKind = (qkNone, qkOpen, qkDOSBox, qkImage, qkSound, qkVideo,
    qkEditor, qkWindowsExe);
  TQSFileType = record
    Ext: string;
    NameKey: string;
    Kind: TQSFileKind;
    CanProfile: Boolean;
    CanEdit: Boolean;
  end;

const
  QuickFileTypes: array[0..37] of TQSFileType = (
    (Ext: '.COM'; NameKey: 'DOS'; Kind: qkDOSBox; CanProfile: True; CanEdit: False),
    (Ext: '.BAT'; NameKey: 'Batch'; Kind: qkDOSBox; CanProfile: True; CanEdit: True),
    (Ext: '.TXT'; NameKey: 'Text'; Kind: qkEditor; CanProfile: False; CanEdit: True),
    (Ext: '.NFO'; NameKey: 'Text'; Kind: qkEditor; CanProfile: False; CanEdit: True),
    (Ext: '.DIZ'; NameKey: 'Text'; Kind: qkEditor; CanProfile: False; CanEdit: True),
    (Ext: '.1ST'; NameKey: 'Text'; Kind: qkEditor; CanProfile: False; CanEdit: True),
    (Ext: '.INI'; NameKey: 'Configuration'; Kind: qkEditor; CanProfile: False; CanEdit: True),
    (Ext: '.CFG'; NameKey: 'Configuration'; Kind: qkEditor; CanProfile: False; CanEdit: True),
    (Ext: '.JPG'; NameKey: 'Image'; Kind: qkImage; CanProfile: False; CanEdit: False),
    (Ext: '.JPEG'; NameKey: 'Image'; Kind: qkImage; CanProfile: False; CanEdit: False),
    (Ext: '.BMP'; NameKey: 'Image'; Kind: qkImage; CanProfile: False; CanEdit: False),
    (Ext: '.PNG'; NameKey: 'Image'; Kind: qkImage; CanProfile: False; CanEdit: False),
    (Ext: '.GIF'; NameKey: 'Image'; Kind: qkImage; CanProfile: False; CanEdit: False),
    (Ext: '.ICO'; NameKey: 'Icon'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.WAV'; NameKey: 'Sound'; Kind: qkSound; CanProfile: False; CanEdit: False),
    (Ext: '.MP3'; NameKey: 'Sound'; Kind: qkSound; CanProfile: False; CanEdit: False),
    (Ext: '.OGG'; NameKey: 'Sound'; Kind: qkSound; CanProfile: False; CanEdit: False),
    (Ext: '.MID'; NameKey: 'Sound'; Kind: qkSound; CanProfile: False; CanEdit: False),
    (Ext: '.MIDI'; NameKey: 'Sound'; Kind: qkSound; CanProfile: False; CanEdit: False),
    (Ext: '.AVI'; NameKey: 'Video'; Kind: qkVideo; CanProfile: False; CanEdit: False),
    (Ext: '.MPG'; NameKey: 'Video'; Kind: qkVideo; CanProfile: False; CanEdit: False),
    (Ext: '.MPEG'; NameKey: 'Video'; Kind: qkVideo; CanProfile: False; CanEdit: False),
    (Ext: '.WMV'; NameKey: 'Video'; Kind: qkVideo; CanProfile: False; CanEdit: False),
    (Ext: '.PDF'; NameKey: 'PDF'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.HTM'; NameKey: 'HTML'; Kind: qkOpen; CanProfile: False; CanEdit: True),
    (Ext: '.HTML'; NameKey: 'HTML'; Kind: qkOpen; CanProfile: False; CanEdit: True),
    (Ext: '.RTF'; NameKey: 'RTF'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.DOC'; NameKey: 'Text'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.ZIP'; NameKey: 'Archive'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.7Z'; NameKey: 'Archive'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.RAR'; NameKey: 'Archive'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.GZ'; NameKey: 'Archive'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.TAR'; NameKey: 'Archive'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.IMG'; NameKey: 'HDImage'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.IMA'; NameKey: 'HDImage'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.ISO'; NameKey: 'CDImage'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.BIN'; NameKey: 'CDImage'; Kind: qkOpen; CanProfile: False; CanEdit: False),
    (Ext: '.CUE'; NameKey: 'CDImage'; Kind: qkOpen; CanProfile: False; CanEdit: False)
  );

function EncodeType(AKind: TQSFileKind; ACanProfile, ACanEdit: Boolean): Pointer;
var
  V: PtrInt;
begin
  V := Ord(AKind);
  if ACanProfile then V := V or QS_CAN_PROFILE;
  if ACanEdit then V := V or QS_CAN_EDIT;
  Result := Pointer(V);
end;

function KindOf(AItem: TListItem): TQSFileKind;
begin
  Result := qkNone;
  if (AItem <> nil) and (AItem.Data <> nil) then
    Result := TQSFileKind(PtrInt(AItem.Data) and $FF);
end;

function CanProfileOf(AItem: TListItem): Boolean;
begin
  Result := (AItem <> nil) and (AItem.Data <> nil) and
    ((PtrInt(AItem.Data) and QS_CAN_PROFILE) <> 0);
end;

function CanEditOf(AItem: TListItem): Boolean;
begin
  Result := (AItem <> nil) and (AItem.Data <> nil) and
    ((PtrInt(AItem.Data) and QS_CAN_EDIT) <> 0);
end;

function SizeToStr(ASize: Int64): string;
begin
  if ASize < 1024 then
    Result := IntToStr(ASize) + ' B'
  else if ASize < 1024 * 1024 then
    Result := FormatFloat('0.0', ASize / 1024) + ' KB'
  else
    Result := FormatFloat('0.0', ASize / (1024 * 1024)) + ' MB';
end;

function HasSubdirs(const AFolder: string): Boolean;
var
  Rec: TSearchRec;
  R: Integer;
begin
  Result := False;
  R := FindFirst(IncludeTrailingPathDelimiter(AFolder) + '*', faDirectory, Rec);
  if R = 0 then
  try
    repeat
      if ((Rec.Attr and faDirectory) <> 0) and (Rec.Name <> '.') and
         (Rec.Name <> '..') then
      begin
        Result := True;
        Break;
      end;
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
end;

function IsUnderBase(const APath, ABase: string): Boolean;
var
  P, B: string;
begin
  Result := False;
  if (APath = '') or (ABase = '') then Exit;
  P := IncludeTrailingPathDelimiter(ExpandFileName(APath));
  B := IncludeTrailingPathDelimiter(ExpandFileName(ABase));
  Result := Copy(P, 1, Length(B)) = B;
end;

function DeleteFolderRecursive(const AFolder: string): Boolean;
var
  Rec: TSearchRec;
  R: Integer;
begin
  Result := True;
  if not DirectoryExists(AFolder) then Exit;
  R := FindFirst(IncludeTrailingPathDelimiter(AFolder) + '*', faAnyFile, Rec);
  if R = 0 then
  try
    repeat
      if (Rec.Name = '.') or (Rec.Name = '..') then Continue;
      if (Rec.Attr and faDirectory) <> 0 then
      begin
        if not DeleteFolderRecursive(IncludeTrailingPathDelimiter(AFolder) + Rec.Name) then
          Result := False;
      end
      else if not SysUtils.DeleteFile(IncludeTrailingPathDelimiter(AFolder) + Rec.Name) then
        Result := False;
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
  if Result then Result := RemoveDir(AFolder);
end;

constructor TQuickStartForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('QuickStarter', 'Caption', 'Quick starter');
  Width := 780;
  Height := 540;
  Position := poDesigned;
  KeyPreview := True;
  OnClose := @FormClose;
  OnKeyDown := @FormKeyDown;
  FillDirs;
  BuildUI;
  LoadBounds;
  LoadLanguage;
  BuildTree;
end;

destructor TQuickStartForm.Destroy;
begin
  SaveBounds;
  inherited Destroy;
end;

procedure TQuickStartForm.FillDirs;
begin
  FGameDir := MakeAbsPath(PrgSetup.GamesDir, PrgSetup.BaseDir);
  FCaptureDir := MakeAbsPath(PrgSetup.CaptureDefaultPath, PrgSetup.BaseDir);
  FDataDir := MakeAbsPath(PrgSetup.DefaultDataDir, PrgSetup.BaseDir);
end;

procedure TQuickStartForm.LoadBounds;
begin
  if PrgSetup = nil then Exit;
  if PrgSetup.QuickStarterMaximized then
    WindowState := wsMaximized
  else
  begin
    if (PrgSetup.QuickStarterWidth > 100) then Width := PrgSetup.QuickStarterWidth;
    if (PrgSetup.QuickStarterHeight > 100) then Height := PrgSetup.QuickStarterHeight;
    if PrgSetup.QuickStarterLeft >= 0 then Left := PrgSetup.QuickStarterLeft;
    if PrgSetup.QuickStarterTop >= 0 then Top := PrgSetup.QuickStarterTop;
  end;
end;

procedure TQuickStartForm.SaveBounds;
begin
  if PrgSetup = nil then Exit;
  PrgSetup.QuickStarterMaximized := WindowState = wsMaximized;
  if WindowState <> wsMaximized then
  begin
    PrgSetup.QuickStarterLeft := Left;
    PrgSetup.QuickStarterTop := Top;
    PrgSetup.QuickStarterWidth := Width;
    PrgSetup.QuickStarterHeight := Height;
  end;
  if FFullscreenCombo <> nil then
    PrgSetup.QuickStarterDOSBoxFullscreen := FFullscreenCombo.ItemIndex = 0;
  if FAutoCloseCombo <> nil then
    PrgSetup.QuickStarterDOSBoxAutoClose := FAutoCloseCombo.ItemIndex = 0;
end;

procedure TQuickStartForm.BuildUI;
var
  TopPanel, BottomPanel, LeftPanel: TPanel;
  Splitter: TSplitter;
  Col: TListColumn;

  function NewButton(AParent: TPanel; const ACaption: string;
    ATag, ALeft: Integer; const AGif: string): TBitBtn;
  begin
    Result := TBitBtn.Create(Self);
    Result.Parent := AParent;
    Result.Caption := ACaption;
    Result.Tag := ATag;
    Result.Left := ALeft;
    Result.Top := 4;
    Result.Width := 110;
    Result.Height := 26;
    Result.OnClick := @ButtonWork;
    if AGif <> '' then SetBtnGlyph(Result, AGif);
  end;

  function NewMenuItem(AParent: TMenuItem; const ACaption: string;
    ATag: Integer; AHandler: TNotifyEvent; ARadio: Boolean = False): TMenuItem;
  begin
    Result := TMenuItem.Create(AParent);
    Result.Caption := ACaption;
    Result.Tag := ATag;
    Result.OnClick := AHandler;
    if ARadio then
    begin
      Result.RadioItem := True;
      Result.GroupIndex := 1;
    end;
    AParent.Add(Result);
  end;

var
  ViewMenu: TMenuItem;
begin
  TopPanel := TPanel.Create(Self);
  TopPanel.Parent := Self;
  TopPanel.Align := alTop;
  TopPanel.Height := 34;
  TopPanel.BevelOuter := bvNone;

  FCloseBtn := NewButton(TopPanel, 'Close', 0, 4, 'door_in.gif');
  FUpdateBtn := NewButton(TopPanel, 'Update', 1, 118, 'folder_magnify.gif');
  FStartBtn := NewButton(TopPanel, 'Run', 2, 232, 'action_go.gif');
  FStartBtn.Name := 'StartButton';
  FHelpBtn := NewButton(TopPanel, 'Help', 3, 346, 'icon_info.gif');

  FTypeCombo := TComboBox.Create(Self);
  FTypeCombo.Name := 'TypeCombo';
  FTypeCombo.Parent := TopPanel;
  FTypeCombo.Left := 466;
  FTypeCombo.Top := 5;
  FTypeCombo.Width := 300;
  FTypeCombo.Anchors := [akTop, akRight];
  FTypeCombo.Style := csDropDownList;
  FTypeCombo.OnChange := @TypeComboChange;

  BottomPanel := TPanel.Create(Self);
  BottomPanel.Parent := Self;
  BottomPanel.Align := alBottom;
  BottomPanel.Height := 40;
  BottomPanel.BevelOuter := bvNone;

  FFullscreenCombo := TComboBox.Create(Self);
  FFullscreenCombo.Parent := BottomPanel;
  FFullscreenCombo.Left := 8;
  FFullscreenCombo.Top := 8;
  FFullscreenCombo.Width := 180;
  FFullscreenCombo.Style := csDropDownList;
  FAutoCloseCombo := TComboBox.Create(Self);
  FAutoCloseCombo.Parent := BottomPanel;
  FAutoCloseCombo.Left := 200;
  FAutoCloseCombo.Top := 8;
  FAutoCloseCombo.Width := 260;
  FAutoCloseCombo.Style := csDropDownList;

  LeftPanel := TPanel.Create(Self);
  LeftPanel.Parent := Self;
  LeftPanel.Align := alLeft;
  LeftPanel.Width := 260;
  LeftPanel.BevelOuter := bvNone;

  FTree := TTreeView.Create(Self);
  FTree.Name := 'Tree';
  FTree.Parent := LeftPanel;
  FTree.Align := alClient;
  FTree.ReadOnly := True;
  FTree.HideSelection := False;
  FTree.OnChange := @TreeChange;
  FTree.OnExpanding := @TreeExpanding;

  Splitter := TSplitter.Create(Self);
  Splitter.Parent := Self;
  Splitter.Align := alLeft;
  Splitter.Width := 5;

  FList := TListView.Create(Self);
  FList.Name := 'List';
  FList.Parent := Self;
  FList.Align := alClient;
  FList.ViewStyle := vsReport;
  FList.RowSelect := True;
  FList.ReadOnly := True;
  FList.HideSelection := False;
  FList.OnSelectItem := @ListSelect;
  FList.OnDblClick := @ListDblClick;
  Col := FList.Columns.Add; Col.Caption := LangStr('ProfileEditorForm', 'Mounting.Label', 'Name'); Col.Width := 280;
  Col := FList.Columns.Add; Col.Caption := LangStr('QuickStarter', 'Columns.Size', 'Size'); Col.Width := 90;
  Col := FList.Columns.Add; Col.Caption := LangStr('ProfileEditorForm', 'Sound.SoundBlaster.Type', 'Type'); Col.Width := 180;

  FTreePopup := TPopupMenu.Create(Self);
  FTreePopup.Name := 'TreePopup';
  FTreePopup.OnPopup := @TreePopupPopup;
  ViewMenu := NewMenuItem(FTreePopup.Items, LangStr('QuickStarter', 'Menu.ViewMode', 'View mode'), 0, nil);
  FTreeModeGames := NewMenuItem(ViewMenu, 'Games folder', 11, @MenuWork, True);
  FTreeModeCapture := NewMenuItem(ViewMenu, 'Capture folder', 12, @MenuWork, True);
  FTreeModeData := NewMenuItem(ViewMenu, 'Games data folder', 13, @MenuWork, True);
  FTreeModeFull := NewMenuItem(ViewMenu, 'All folders', 14, @MenuWork, True);
  NewMenuItem(FTreePopup.Items, '-', 0, nil);
  NewMenuItem(FTreePopup.Items, LangStr('QuickStarter', 'Menu.OpenFolderInExplorer', 'Open folder in Explorer'), 15, @MenuWork);
  NewMenuItem(FTreePopup.Items, LangStr('QuickStarter', 'Menu.OpenFolderInDOSBox', 'Open folder in DOSBox'), 16, @MenuWork);
  NewMenuItem(FTreePopup.Items, '-', 0, nil);
  NewMenuItem(FTreePopup.Items, LangStr('QuickStarter', 'Menu.CreateFolder', 'Create folder...'), 19, @MenuWork);
  FTreeRename := NewMenuItem(FTreePopup.Items, 'Rename', 17, @MenuWork);
  FTreeDelete := NewMenuItem(FTreePopup.Items, 'Delete', 18, @MenuWork);

  FListPopup := TPopupMenu.Create(Self);
  FListPopup.Name := 'ListPopup';
  FListPopup.OnPopup := @ListPopupPopup;
  FListRun := NewMenuItem(FListPopup.Items, 'Run', 21, @MenuWork);
  FListRunWithParams := NewMenuItem(FListPopup.Items, 'Run with parameters...', 27, @MenuWork);
  FListOpenViewer := NewMenuItem(FListPopup.Items, 'Open in default viewer', 28, @MenuWork);
  FListOpenEditor := NewMenuItem(FListPopup.Items, 'Open in text editor', 24, @MenuWork);
  NewMenuItem(FListPopup.Items, '-', 0, nil);
  FListMakeProfile := NewMenuItem(FListPopup.Items, 'Make profile from file...', 22, @MenuWork);
  FListMakeProfileWizard := NewMenuItem(FListPopup.Items, 'Make profile from file (wizard)...', 23, @MenuWork);
  NewMenuItem(FListPopup.Items, '-', 0, nil);
  NewMenuItem(FListPopup.Items, LangStr('QuickStarter', 'Menu.CreateFolder', 'Create folder...'), 19, @MenuWork);
  FListRename := NewMenuItem(FListPopup.Items, 'Rename', 25, @MenuWork);
  FListDelete := NewMenuItem(FListPopup.Items, 'Delete', 26, @MenuWork);
  NewMenuItem(FListPopup.Items, '-', 0, nil);
  NewMenuItem(FListPopup.Items, LangStr('QuickStarter', 'Menu.OpenFolderInExplorer', 'Open folder in Explorer'), 15, @MenuWork);
  NewMenuItem(FListPopup.Items, LangStr('QuickStarter', 'Menu.OpenFolderInDOSBox', 'Open folder in DOSBox'), 16, @MenuWork);
  FTree.PopupMenu := FTreePopup;
  FList.PopupMenu := FListPopup;
end;

procedure TQuickStartForm.LoadLanguage;
begin
  Caption := LangStr('QuickStarter', 'Caption', 'Quick starter');
  FCloseBtn.Caption := LangStr('Menu', 'Button.Close', 'Close');
  FUpdateBtn.Caption := LangStr('QuickStarter', 'Update', 'Update');
  FUpdateBtn.Hint := LangStr('QuickStarter', 'Update.Hint', 'Update directory list.');
  FStartBtn.Caption := LangStr('Menu', 'Button.Run', 'Run');
  FHelpBtn.Caption := LangStr('Menu', 'Button.Help', 'Help');

  FTypeCombo.Items.Clear;
  FTypeCombo.Items.Add(LangStr('QuickStarter', 'Type.GamesDir', 'Games folder'));
  FTypeCombo.Items.Add(LangStr('QuickStarter', 'Type.CaptureDir', 'Capture folder'));
  FTypeCombo.Items.Add(LangStr('QuickStarter', 'Type.DataDir', 'Games data folder'));
  FTypeCombo.Items.Add(LangStr('QuickStarter', 'Type.Full', 'All Folders'));
  FTypeCombo.ItemIndex := 0;

  FList.Columns[0].Caption := LangStr('QuickStarter', 'Columns.Name', 'Name');
  FList.Columns[1].Caption := LangStr('QuickStarter', 'Columns.Size', 'Size');
  FList.Columns[2].Caption := LangStr('QuickStarter', 'Columns.Type', 'Type');

  FFullscreenCombo.Items.Clear;
  FFullscreenCombo.Items.Add(LangStr('QuickStarter', 'Setup.FullscreenMode', 'Fullscreen mode'));
  FFullscreenCombo.Items.Add(LangStr('QuickStarter', 'Setup.WindowMode', 'Window mode'));
  if PrgSetup.QuickStarterDOSBoxFullscreen then FFullscreenCombo.ItemIndex := 0
  else FFullscreenCombo.ItemIndex := 1;
  FAutoCloseCombo.Items.Clear;
  FAutoCloseCombo.Items.Add(LangStr('QuickStarter', 'Setup.AutoClose', 'Close DOSBox when program closes'));
  FAutoCloseCombo.Items.Add(LangStr('QuickStarter', 'Setup.NoAutoClose', 'Do not automatically close DOSBox'));
  if PrgSetup.QuickStarterDOSBoxAutoClose then FAutoCloseCombo.ItemIndex := 0
  else FAutoCloseCombo.ItemIndex := 1;

  FTreeModeGames.Caption := LangStr('QuickStarter', 'Menu.ViewMode.Games', 'Games folder');
  FTreeModeCapture.Caption := LangStr('QuickStarter', 'Menu.ViewMode.Capture', 'Capture folder');
  FTreeModeData.Caption := LangStr('QuickStarter', 'Menu.ViewMode.Data', 'Games data folder');
  FTreeModeFull.Caption := LangStr('QuickStarter', 'Menu.ViewModes.Full', 'All folders');
  FTreeRename.Caption := LangStr('QuickStarter', 'Menu.Rename', 'Rename');
  FTreeDelete.Caption := LangStr('QuickStarter', 'Menu.Delete', 'Delete');
  FListRun.Caption := LangStr('Menu', 'Button.Open', 'Open');
  FListRunWithParams.Caption := LangStr('QuickStarter', 'Menu.RunWithParameters', 'Run with parameters...');
  FListOpenViewer.Caption := LangStr('QuickStarter', 'Menu.OpenInDefaultViewer', 'Open in default viewer');
  FListOpenEditor.Caption := LangStr('QuickStarter', 'Menu.OpenInTextEditor', 'Open in text editor');
  FListMakeProfile.Caption := LangStr('QuickStarter', 'Menu.MakeProfile', 'Make profile from file...');
  FListMakeProfileWizard.Caption := LangStr('QuickStarter', 'Menu.MakeProfileWizard', 'Make profile from file (wizard)...');
  FListRename.Caption := LangStr('QuickStarter', 'Menu.Rename', 'Rename');
  FListDelete.Caption := LangStr('QuickStarter', 'Menu.Delete', 'Delete');
end;

function TQuickStartForm.AddSubfolders(const AFolder: string;
  AParent: TTreeNode; AExpandPath: string): TTreeNode;
var
  Rec: TSearchRec;
  R: Integer;
  N: TTreeNode;
  FirstPart, Folder: string;
  I: Integer;
begin
  Result := nil;
  Folder := IncludeTrailingPathDelimiter(AFolder);
  if (AExpandPath <> '') and (AExpandPath[1] = PathDelim) then
    AExpandPath := Copy(AExpandPath, 2, MaxInt);
  FirstPart := '';
  if AExpandPath <> '' then
  begin
    I := Pos(PathDelim, AExpandPath);
    if I = 0 then
    begin
      FirstPart := AExpandPath;
      AExpandPath := '';
    end
    else
    begin
      FirstPart := Copy(AExpandPath, 1, I - 1);
      AExpandPath := Copy(AExpandPath, I, MaxInt);
    end;
  end;
  R := FindFirst(Folder + '*', faDirectory, Rec);
  if R = 0 then
  try
    repeat
      if ((Rec.Attr and faDirectory) <> 0) and (Rec.Name <> '.') and
         (Rec.Name <> '..') then
      begin
        N := FTree.Items.AddChild(AParent, Rec.Name);
        if Rec.Name = FirstPart then
        begin
          Result := AddSubfolders(Folder + Rec.Name + PathDelim, N, AExpandPath);
          if (Result = nil) and ((AExpandPath = '') or
             (AExpandPath = PathDelim)) then
            Result := N;
        end
        else if HasSubdirs(Folder + Rec.Name) then
          N.HasChildren := True;
      end;
    until FindNext(Rec) <> 0;
  finally
    FindClose(Rec);
  end;
  AParent.Expand(False);
end;

procedure TQuickStartForm.BuildTree;
var
  SavePath, Base, Rel, RootPath: string;
  N, Sel: TTreeNode;
begin
  SavePath := FCurrentPath;
  FTree.Items.BeginUpdate;
  try
    FTree.Items.Clear;
    Sel := nil;
    case FTypeCombo.ItemIndex of
      1: begin
           Base := FCaptureDir;
           N := FTree.Items.Add(nil,
             LangStr('QuickStarter', 'Type.CaptureDir', 'Capture folder'));
           if Copy(SavePath, 1, Length(Base)) = Base then
             Rel := Copy(SavePath, Length(Base) + 1, MaxInt)
           else
             Rel := '';
           Sel := AddSubfolders(Base, N, Rel);
         end;
      2: begin
           Base := FDataDir;
           N := FTree.Items.Add(nil,
             LangStr('QuickStarter', 'Type.DataDir', 'Games data folder'));
           if Copy(SavePath, 1, Length(Base)) = Base then
             Rel := Copy(SavePath, Length(Base) + 1, MaxInt)
           else
             Rel := '';
           Sel := AddSubfolders(Base, N, Rel);
         end;
      3: begin
{$IFDEF UNIX}
           RootPath := PathDelim;
{$ELSE}
           RootPath := ExtractFileDrive(PrgSetup.BaseDir) + PathDelim;
{$ENDIF}
           N := FTree.Items.Add(nil, RootPath);
           if Copy(SavePath, 1, Length(RootPath)) = RootPath then
             Rel := Copy(SavePath, Length(RootPath) + 1, MaxInt)
           else
             Rel := '';
           Sel := AddSubfolders(RootPath, N, Rel);
         end;
    else
      Base := FGameDir;
      N := FTree.Items.Add(nil,
        LangStr('QuickStarter', 'Type.GamesDir', 'Games folder'));
      if Copy(SavePath, 1, Length(Base)) = Base then
        Rel := Copy(SavePath, Length(Base) + 1, MaxInt)
      else
        Rel := '';
      Sel := AddSubfolders(Base, N, Rel);
    end;
  finally
    FTree.Items.EndUpdate;
  end;
  if Sel <> nil then FTree.Selected := Sel
  else if FTree.Items.Count > 0 then FTree.Selected := FTree.Items[0];
  if FTree.Selected <> nil then
  begin
    FTree.Selected.MakeVisible;
    FCurrentPath := IncludeTrailingPathDelimiter(PathFromNode(FTree.Selected));
    Caption := LangStr('QuickStarter', 'Caption', 'Quick starter') + ' [' +
      ExcludeTrailingPathDelimiter(FCurrentPath) + ']';
  end
  else
    FCurrentPath := '';
  BuildList;
end;

function TQuickStartForm.PathFromNode(ANode: TTreeNode): string;
var
  N: TTreeNode;
  Parts, Base: string;
begin
  Result := '';
  if ANode = nil then Exit;
  Parts := '';
  N := ANode;
  while N.Parent <> nil do
  begin
    Parts := PathDelim + N.Text + Parts;
    N := N.Parent;
  end;
  case FTypeCombo.ItemIndex of
    0: Base := FGameDir;
    1: Base := FCaptureDir;
    2: Base := FDataDir;
  else
    Base := '';
  end;
  if Base = '' then
  begin
    if N.Text = PathDelim then
      Result := PathDelim + Copy(Parts, 2, MaxInt)
    else
      Result := IncludeTrailingPathDelimiter(N.Text) + Copy(Parts, 2, MaxInt);
  end
  else
    Result := IncludeTrailingPathDelimiter(Base) + Copy(Parts, 2, MaxInt);
end;

procedure TQuickStartForm.TreeChange(Sender: TObject; Node: TTreeNode);
begin
  if FTree.Selected = nil then
    FCurrentPath := ''
  else
    FCurrentPath := IncludeTrailingPathDelimiter(PathFromNode(FTree.Selected));
  if FCurrentPath <> '' then
    Caption := LangStr('QuickStarter', 'Caption', 'Quick starter') + ' [' +
      ExcludeTrailingPathDelimiter(FCurrentPath) + ']'
  else
    Caption := LangStr('QuickStarter', 'Caption', 'Quick starter');
  BuildList;
  FTreeRename.Visible := (Node <> nil) and (Node.Parent <> nil);
  FTreeDelete.Visible := (Node <> nil) and (Node.Parent <> nil);
end;

procedure TQuickStartForm.TreeExpanding(Sender: TObject; Node: TTreeNode;
  var AllowExpansion: Boolean);
begin
  if Node.HasChildren and (Node.Count = 0) then
    AddSubfolders(PathFromNode(Node), Node, '');
end;

procedure TQuickStartForm.TreePopupPopup(Sender: TObject);
begin
  FTreeModeGames.Checked := FTypeCombo.ItemIndex = 0;
  FTreeModeCapture.Checked := FTypeCombo.ItemIndex = 1;
  FTreeModeData.Checked := FTypeCombo.ItemIndex = 2;
  FTreeModeFull.Checked := FTypeCombo.ItemIndex = 3;
  FTreeRename.Visible := (FTree.Selected <> nil) and (FTree.Selected.Parent <> nil);
  FTreeDelete.Visible := FTreeRename.Visible;
end;

function TQuickStartForm.SelectedFullName: string;
begin
  Result := '';
  if FList.Selected <> nil then
    Result := FCurrentPath + FList.Selected.Caption;
end;

function TQuickStartForm.SelectedKind: Integer;
begin
  Result := Ord(KindOf(FList.Selected));
end;

function TQuickStartForm.SelectedCanProfile: Boolean;
begin
  Result := CanProfileOf(FList.Selected);
end;

function TQuickStartForm.SelectedCanEdit: Boolean;
begin
  Result := CanEditOf(FList.Selected);
end;

{ Deleting/renaming/creating is allowed only in the games/capture/data
  tree (Full mode is for viewing and running, not for modifying the system). }
function TQuickStartForm.AllowedToModify(const APath: string): Boolean;
begin
  Result := IsUnderBase(APath, FGameDir) or IsUnderBase(APath, FCaptureDir) or
    IsUnderBase(APath, FDataDir);
  if not Result then
    MessageDlg(LangStr('LazDFend', 'ChangingFilesOutsideTheGamesCaptureData', 'Changing files outside the games/capture/data folders is not allowed.'),
      mtError, [mbOK], 0);
end;

procedure TQuickStartForm.BuildList;
var
  Rec: TSearchRec;
  R: Integer;
  Item: TListItem;
  S, Ext, TypeKey, TypeCaption, FullName: string;
  I: Integer;
  Kind: TQSFileKind;
  CanProf, CanEdit: Boolean;
  SaveSel: string;
begin
  SaveSel := '';
  if FList.Selected <> nil then SaveSel := FList.Selected.Caption;
  FList.Items.BeginUpdate;
  try
    FList.Items.Clear;
    if (FCurrentPath = '') or (not DirectoryExists(FCurrentPath)) then Exit;
    R := FindFirst(FCurrentPath + '*', faAnyFile, Rec);
    if R = 0 then
    try
      repeat
        if ((Rec.Attr and faDirectory) = 0) and (Rec.Name <> '.') and
           (Rec.Name <> '..') then
        begin
          FullName := FCurrentPath + Rec.Name;
          Ext := UpperCase(ExtractFileExt(Rec.Name));
          TypeKey := '';
          TypeCaption := '';
          Kind := qkOpen;
          CanProf := False;
          CanEdit := False;
          if Ext = '.EXE' then
          begin
            CanProf := True;
            if IsDOSExe(FullName) then
            begin
              Kind := qkDOSBox;
              TypeKey := 'DOS';
            end
            else
            begin
              Kind := qkWindowsExe;
              TypeKey := 'Windows';
            end;
          end
          else
          begin
            for I := 0 to High(QuickFileTypes) do
              if QuickFileTypes[I].Ext = Ext then
              begin
                Kind := QuickFileTypes[I].Kind;
                CanProf := QuickFileTypes[I].CanProfile;
                CanEdit := QuickFileTypes[I].CanEdit;
                TypeKey := QuickFileTypes[I].NameKey;
                Break;
              end;
            if Ext = '' then
            begin
              Kind := qkEditor;
              CanEdit := True;
            end;
          end;
          if TypeKey <> '' then
            TypeCaption := LangStr('QuickStarter', 'Columns.Type.' + TypeKey,
              TypeKey);
          Item := FList.Items.Add;
          Item.Caption := Rec.Name;
          Item.SubItems.Add(SizeToStr(Rec.Size));
          Item.SubItems.Add(TypeCaption);
          Item.Data := EncodeType(Kind, CanProf, CanEdit);
        end;
      until FindNext(Rec) <> 0;
    finally
      FindClose(Rec);
    end;
    FList.SortType := stText;
    FList.AlphaSort;
    if SaveSel <> '' then
      for I := 0 to FList.Items.Count - 1 do
        if FList.Items[I].Caption = SaveSel then
        begin
          FList.Items[I].Selected := True;
          FList.Items[I].Focused := True;
          Break;
        end;
  finally
    FList.Items.EndUpdate;
  end;
  ListSelect(Self, FList.Selected, FList.Selected <> nil);
end;

procedure TQuickStartForm.ListSelect(Sender: TObject; Item: TListItem;
  Selected: Boolean);
var
  Kind: TQSFileKind;
begin
  Kind := KindOf(Item);
  FStartBtn.Enabled := (Item <> nil) and (Kind <> qkNone);
  if FStartBtn.Enabled then
  begin
    if (Kind = qkDOSBox) or (Kind = qkWindowsExe) then
      FStartBtn.Caption := LangStr('Menu', 'Button.Run', 'Run')
    else
      FStartBtn.Caption := LangStr('Menu', 'Button.Open', 'Open');
  end
  else
    FStartBtn.Caption := LangStr('Menu', 'Button.Run', 'Run');
  FListRun.Visible := FStartBtn.Enabled;
  FListRun.Caption := FStartBtn.Caption;
  FListRunWithParams.Visible := FStartBtn.Enabled;
  FListOpenEditor.Visible := CanEditOf(Item);
  FListOpenViewer.Visible := (Item <> nil) and
    ((KindOf(Item) = qkImage) or (KindOf(Item) = qkSound) or
     (KindOf(Item) = qkVideo));
  FListMakeProfile.Visible := CanProfileOf(Item);
  FListMakeProfileWizard.Visible := CanProfileOf(Item);
  FListRename.Visible := Item <> nil;
  FListDelete.Visible := Item <> nil;
end;

procedure TQuickStartForm.ListPopupPopup(Sender: TObject);
begin
  ListSelect(Sender, FList.Selected, FList.Selected <> nil);
end;

procedure TQuickStartForm.ListDblClick(Sender: TObject);
begin
  RunSelected(False);
end;

procedure TQuickStartForm.TypeComboChange(Sender: TObject);
begin
  FCurrentPath := '';
  BuildTree;
end;

procedure TQuickStartForm.ButtonWork(Sender: TObject);
var
  LangBase, HFile: string;
begin
  case TComponent(Sender).Tag of
    0: Close;
    1: BuildTree;
    2: RunSelected(False);
    3: begin
         LangBase := ChangeFileExt(ExtractFileName(LangCurrentFile), '');
         if LangBase <> 'German' then LangBase := 'English';
         HFile := FindProgramDir + 'Help' + PathDelim + LangBase +
           PathDelim + 'Index.html';
         if FileExists(HFile) then
           OpenDocument(HFile)
         else
           ShowMessage(LangStr('LazDFend', 'HelpFilesCouldNotBeOpenedThe', 'Help files could not be opened.[13][10]The help pages are in the Help folder next to the program.'));
       end;
  end;
end;

procedure TQuickStartForm.MenuWork(Sender: TObject);
var
  ATag: Integer;
  S, T: string;
begin
  ATag := TComponent(Sender).Tag;
  case ATag of
    11..14: begin
              FTypeCombo.OnChange := nil;
              try
                FTypeCombo.ItemIndex := ATag - 11;
              finally
                FTypeCombo.OnChange := @TypeComboChange;
              end;
              TypeComboChange(Sender);
            end;
    15: if DirectoryExists(FCurrentPath) then OpenDocument(FCurrentPath);
    16: OpenDOSBox(FCurrentPath, '', '');
    17: if (FTree.Selected <> nil) and (FTree.Selected.Parent <> nil) then
        begin
          S := FTree.Selected.Text;
          if not InputQuery(
            LangStr('QuickStarter', 'Menu.Rename.CaptionFolder', 'Rename folder'),
            LangStr('QuickStarter', 'Menu.Rename.Label', 'New name'), S) then Exit;
          if not AllowedToModify(PathFromNode(FTree.Selected)) then Exit;
          T := IncludeTrailingPathDelimiter(PathFromNode(FTree.Selected.Parent)) + S;
          if not RenameFile(IncludeTrailingPathDelimiter(PathFromNode(FTree.Selected.Parent)) +
             FTree.Selected.Text, T) then
          begin
            MessageDlg(Format(LangStr('Messages', 'CouldNotRenameFile',
              'Cound not rename file from %s to %s.'),
              [PathFromNode(FTree.Selected), T]), mtError, [mbOK], 0);
            Exit;
          end;
          BuildTree;
        end;
    18: if (FTree.Selected <> nil) and (FTree.Selected.Parent <> nil) then
        begin
          S := ExcludeTrailingPathDelimiter(PathFromNode(FTree.Selected));
          if not AllowedToModify(S) then Exit;
          if MessageDlg(Format(LangStr('Messages', 'ConfirmationDeleteFolder',
            'Do you really want to delete %s with all its files and subfolders ?'),
            [S]), mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
          if not DeleteFolderRecursive(S) then
          begin
            MessageDlg(Format(LangStr('Messages', 'CouldNotDeleteFile',
              'Could not delete file %s.'), [S]), mtError, [mbOK], 0);
            Exit;
          end;
          FTree.Selected := FTree.Selected.Parent;
          BuildTree;
        end;
    19: CreateFolder;
    21: RunSelected(False);
    22: AddProfileFromSelected(False);
    23: AddProfileFromSelected(True);
    24: OpenSelectedInEditor;
    25: RenameSelected;
    26: DeleteSelected;
    27: RunSelected(True);
    28: OpenSelectedDefaultViewer;
  end;
end;

procedure TQuickStartForm.RunSelected(AWithParameters: Boolean);
var
  FullName, Params: string;
  Kind: TQSFileKind;
begin
  FullName := SelectedFullName;
  if FullName = '' then Exit;
  Kind := TQSFileKind(SelectedKind);
  Params := '';
  if AWithParameters then
    if not InputQuery(
      LangStr('QuickStarter', 'Menu.RunWithParameters.Caption',
        'Run program with parameters'),
      LangStr('QuickStarter', 'Menu.RunWithParameters.Label', 'Parameters:'),
      Params) then Exit;
  case Kind of
    qkDOSBox:
      OpenDOSBox(IncludeTrailingPathDelimiter(ExtractFilePath(FullName)),
        FullName, Trim(Params));
    qkWindowsExe, qkOpen:
      OpenDocument(FullName);
    qkImage:
      OpenSelectedDefaultViewer;
    qkSound, qkVideo:
      if Assigned(FOnPlayMedia) then
        FOnPlayMedia(Self, FullName, Kind = qkVideo)
      else
        OpenDocument(FullName);
    qkEditor:
      OpenFileInTextEditor(FullName);
  end;
end;

procedure TQuickStartForm.OpenDOSBox(const AFolder, AFileName,
  AParameters: string);
var
  Args: array of string;
  Folder: string;
  Err: string;

  procedure AddC(const ACommand: string);
  begin
    SetLength(Args, Length(Args) + 2);
    Args[High(Args) - 1] := '-c';
    Args[High(Args)] := ACommand;
  end;

  function Q(const S: string): string;
  begin
    if Pos(' ', S) > 0 then Result := '"' + S + '"' else Result := S;
  end;

begin
  Folder := ExcludeTrailingPathDelimiter(AFolder);
  if not DirectoryExists(Folder) then
  begin
    ShowMessage(Format(LangStr('Messages', 'MessageDirectoryNotFound',
      'The directory %s does not exist.'), [Folder]));
    Exit;
  end;
  AddC('mount C ' + Q(Folder));
  AddC('C:');
  if AFileName <> '' then
  begin
    AddC('cd \');
    AddC(Q(ExtractFileName(AFileName)) + ' ' + Trim(AParameters));
    if (FAutoCloseCombo <> nil) and (FAutoCloseCombo.ItemIndex = 0) then
      AddC('exit');
  end;
  if (FFullscreenCombo <> nil) and (FFullscreenCombo.ItemIndex = 0) then
  begin
    SetLength(Args, Length(Args) + 1);
    Args[High(Args)] := '-fullscreen';
  end;
  if not LaunchDOSBoxPlain(Args, Err) then
    ShowMessage(Err);
end;

procedure TQuickStartForm.AddProfileFromSelected(UseWizard: Boolean);
begin
  if (SelectedFullName = '') or (not Assigned(FOnAddProfile)) then Exit;
  FOnAddProfile(Self, SelectedFullName,
    KindOf(FList.Selected) = qkWindowsExe, UseWizard);
end;

procedure TQuickStartForm.OpenSelectedDefaultViewer;
var
  FullName, Ext, Folder: string;
  Files: TStringList;
  Rec: TSearchRec;
  R, Index: Integer;
begin
  FullName := SelectedFullName;
  if FullName = '' then Exit;
  case KindOf(FList.Selected) of
    qkImage:
      begin
        Folder := ExtractFilePath(FullName);
        Files := TStringList.Create;
        try
          R := FindFirst(Folder + '*', faAnyFile, Rec);
          if R = 0 then
          try
            repeat
              if (Rec.Attr and faDirectory) = 0 then
              begin
                Ext := UpperCase(ExtractFileExt(Rec.Name));
                if (Ext = '.BMP') or (Ext = '.JPG') or (Ext = '.JPEG') or
                   (Ext = '.PNG') or (Ext = '.GIF') then
                  Files.Add(Folder + Rec.Name);
              end;
            until FindNext(Rec) <> 0;
          finally
            FindClose(Rec);
          end;
          Files.Sort;
          Index := Files.IndexOf(FullName);
          TViewImageForm.ShowImage(Self, Files, Index);
        finally
          Files.Free;
        end;
      end;
    qkSound, qkVideo:
      if Assigned(FOnPlayMedia) then
        FOnPlayMedia(Self, FullName, KindOf(FList.Selected) = qkVideo)
      else
        OpenDocument(FullName);
  else
    OpenDocument(FullName);
  end;
end;

procedure TQuickStartForm.OpenSelectedInEditor;
var
  FullName: string;
begin
  FullName := SelectedFullName;
  if FullName <> '' then OpenFileInTextEditor(FullName);
end;

procedure TQuickStartForm.RenameSelected;
var
  S, OldName, NewName: string;
begin
  if FList.Selected = nil then Exit;
  S := FList.Selected.Caption;
  if not InputQuery(LangStr('QuickStarter', 'Menu.Rename.CaptionFile',
    'Rename file'), LangStr('QuickStarter', 'Menu.Rename.Label',
    'New name'), S) then Exit;
  OldName := FCurrentPath + FList.Selected.Caption;
  NewName := FCurrentPath + S;
  if not AllowedToModify(OldName) then Exit;
  if not RenameFile(OldName, NewName) then
  begin
    MessageDlg(Format(LangStr('Messages', 'CouldNotRenameFile',
      'Cound not rename file from %s to %s.'), [OldName, NewName]),
      mtError, [mbOK], 0);
    Exit;
  end;
  BuildList;
end;

procedure TQuickStartForm.DeleteSelected;
var
  FullName: string;
begin
  FullName := SelectedFullName;
  if FullName = '' then Exit;
  if not AllowedToModify(FullName) then Exit;
  if MessageDlg(Format(LangStr('Messages', 'ConfirmationDeleteFile',
    'Do you really want to delete %s ?'), [FullName]),
    mtConfirmation, [mbYes, mbNo], 0) <> mrYes then Exit;
  if not SysUtils.DeleteFile(FullName) then
  begin
    MessageDlg(Format(LangStr('Messages', 'CouldNotDeleteFile',
      'Could not delete file %s.'), [FullName]), mtError, [mbOK], 0);
    Exit;
  end;
  BuildList;
end;

procedure TQuickStartForm.CreateFolder;
var
  S, T: string;
begin
  S := LangStr('QuickStarter', 'Menu.CreateFolder.DefaultName', 'New folder');
  if not InputQuery(
    LangStr('QuickStarter', 'Menu.CreateFolder.DialogCaption', 'Create folder'),
    LangStr('QuickStarter', 'Menu.CreateFolder.DialogLabel', 'Name for new folder'),
    S) then Exit;
  if Trim(S) = '' then Exit;
  T := IncludeTrailingPathDelimiter(FCurrentPath) + S;
  if not AllowedToModify(FCurrentPath) then Exit;
  if DirectoryExists(T) then
  begin
    MessageDlg(Format(LangStr('Messages', 'DirectoryAlreadyExists',
      'The directory %s cannot be created because it already exists.'), [T]),
      mtError, [mbOK], 0);
    Exit;
  end;
  if not ForceDirectories(T) then
  begin
    MessageDlg(Format(LangStr('Messages', 'CouldNotCreateDir',
      'Could not create folder %s.'), [T]), mtError, [mbOK], 0);
    Exit;
  end;
  BuildTree;
end;

procedure TQuickStartForm.FormClose(Sender: TObject;
  var ACloseAction: TCloseAction);
begin
  if Assigned(FOnMenuCloseNotify) then FOnMenuCloseNotify(Self);
  ACloseAction := caFree;
end;

procedure TQuickStartForm.FormKeyDown(Sender: TObject; var Key: Word;
  Shift: TShiftState);
begin
  if Shift = [] then
    case Key of
      VK_F1: ButtonWork(FHelpBtn);
      VK_F5: ButtonWork(FUpdateBtn);
      VK_F2: if FTree.Focused then MenuWork(FTreeRename) else MenuWork(FListRename);
      VK_DELETE: if FTree.Focused then MenuWork(FTreeDelete) else MenuWork(FListDelete);
    end;
end;

end.
