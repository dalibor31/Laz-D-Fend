unit ScanGamesFolderFormUnit;

{ Scan games folder - modeled after original ScanGamesFolderFormUnit:
  scans subfolders of selected folder; for each folder without a known
  profile picks main program by heuristic from ZipPackageUnit
  (GetPrgFilesFromFolder/RatePrgFiles: RUNME.BAT/RUN.BAT=20,
  GAME.*=10, other BAT=1, setup.*=-10, otherwise 0; DOS4GW/README are
  skipped), user reviews/checks hits and chooses name and file,
  then profiles are saved as .prof (mount C: = game folder,
  Capture folder and first .ico icon from folder, like original AddGame).
  AutoSetup template match (MD5) is intentionally not included in this version. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  ComCtrls, Buttons, GameProfileUnit, PrgSetupUnit;

type
  TNewGame = class
  public
    Name: string;
    ExeFile: string;       // absolute path
    AllExeFiles: TStringList;
    constructor Create(const AName, AExeFile: string);
    destructor Destroy; override;
  end;

  TScanGamesFolderForm = class(TForm)
    lblFolder: TLabel;
    edtFolder: TEdit;
    btnBrowseFolder: TBitBtn;
    btnScan: TBitBtn;
    rbNameFolder: TRadioButton;
    rbNameFile: TRadioButton;
    GamesList: TListView;
    lblInfo: TLabel;
    lblProfileName: TLabel;
    edtProfileName: TEdit;
    lblProgramFile: TLabel;
    cbProgramFile: TComboBox;
    btnSelectAll: TBitBtn;
    btnSelectNone: TBitBtn;
    PanelButtons: TPanel;
    btnAddSelected: TBitBtn;
    btnClose: TBitBtn;
    SelectDirectoryDialog1: TSelectDirectoryDialog;
    procedure FormCreate(Sender: TObject);
    procedure btnScanClick(Sender: TObject);
    procedure btnBrowseFolderClick(Sender: TObject);
    procedure GamesListSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
    procedure btnSelectAllClick(Sender: TObject);
    procedure btnSelectNoneClick(Sender: TObject);
    procedure btnAddSelectedClick(Sender: TObject);
    procedure cbProgramFileChange(Sender: TObject);
  private
    FProfiles: TList;
    FProfilesDir: string;
    FBaseDir: string;
    FNewGames: TList;
    FLastSelected: Integer;
    function FolderAlreadyKnown(const Folder: string): Boolean;
    procedure ScanFolders;
    procedure ScanFolder(const Folder: string);
    procedure UpdateCurrentFromEditors;
    function StoredPath(const AAbsPath: string): string;
    function SaveNewGame(NG: TNewGame): Boolean;
    procedure ClearResults;
  public
    destructor Destroy; override;
    { Returns number of added profiles }
    class function ShowScan(AOwner: TComponent; AProfiles: TList;
      const AProfilesDir, ABaseDir: string): Integer;
  end;

var
  ScanGamesFolderForm: TScanGamesFolderForm;

implementation

uses
  DialogIconsUnit, AutoSetupUnit, LanguageSetupUnit;

{$R *.lfm}

constructor TNewGame.Create(const AName, AExeFile: string);
begin
  inherited Create;
  Name := AName;
  ExeFile := AExeFile;
  AllExeFiles := TStringList.Create;
end;

destructor TNewGame.Destroy;
begin
  AllExeFiles.Free;
  inherited Destroy;
end;

function RatePrgFile(const AName: string): Integer;
var
  S: string;
begin
  S := UpperCase(AName);
  Result := 0;
  if Copy(S, 1, 5) = 'GAME.' then Result := 10;
  if Copy(S, 1, 6) = 'SETUP.' then Result := -10;
  if S = 'RUNME.BAT' then Result := 20;
  if S = 'RUN.BAT' then Result := 20;
  if (Result = 0) and (Copy(S, Length(S) - 3, 4) = '.BAT') then Result := 1;
end;

function GetPrgFilesFromFolder(const Folder: string): TStringList;
var
  Rec: TSearchRec;
  Dir: string;
  Ext: string;

  procedure AddMask(const AMask: string);
  begin
    if FindFirst(Dir + AMask, faAnyFile, Rec) = 0 then
    begin
      repeat
        if (Rec.Attr and faDirectory) = 0 then
        begin
          Ext := LowerCase(ExtractFileExt(Rec.Name));
          if (Ext = '.exe') or (Ext = '.com') or (Ext = '.bat') then
          begin
            if (UpperCase(Rec.Name) <> 'DOS4GW.EXE') and
               (Copy(UpperCase(Rec.Name), 1, 6) <> 'README') then
              Result.Add(Rec.Name);
          end;
        end;
      until FindNext(Rec) <> 0;
      FindClose(Rec);
    end;
  end;

begin
  Result := TStringList.Create;
  Dir := IncludeTrailingPathDelimiter(Folder);
  AddMask('*.exe');
  AddMask('*.com');
  AddMask('*.bat');
  AddMask('*.EXE');
  AddMask('*.COM');
  AddMask('*.BAT');
end;

destructor TScanGamesFolderForm.Destroy;
begin
  ClearResults;
  FNewGames.Free;
  inherited Destroy;
end;

procedure TScanGamesFolderForm.ClearResults;
var
  i: Integer;
begin
  if FNewGames <> nil then
  begin
    for i := 0 to FNewGames.Count - 1 do
      TNewGame(FNewGames[i]).Free;
    FNewGames.Clear;
  end;
  GamesList.Items.Clear;
  FLastSelected := -1;
end;

procedure TScanGamesFolderForm.FormCreate(Sender: TObject);
var
  Col: TListColumn;
begin
  { H1: captions from language ([AutoDetectGames] keys) }
  Caption := LangStr('AutoDetectGames', 'Caption', 'Scan games folder');
  lblFolder.Caption := LangStr('LazDFend', 'GamesFolderLabel', 'Games folder:');
  SelectDirectoryDialog1.Title := LangStr('LazDFend', 'ChooseGamesFolder', 'Choose games folder');
  btnBrowseFolder.Caption := LangStr('LazDFend', 'Browse', 'Browse...');
  btnScan.Caption := LangStr('AutoDetectGames', 'ScanButton', 'Scan');
  rbNameFolder.Caption := LangStr('AutoDetectGames', 'ProfileNameSelection.Foldername',
    'Choose folder name as profile name');
  rbNameFile.Caption := LangStr('AutoDetectGames', 'ProfileNameSelection.GameFilename',
    'Choose game filename as profile name');
  lblProfileName.Caption := LangStr('AutoDetectGames', 'Edit.ProfileName', 'Profile name:');
  lblProgramFile.Caption := LangStr('AutoDetectGames', 'Edit.ProgramFile', 'Program file:');
  btnSelectAll.Caption := LangStr('AutoDetectGames', 'Popup.SelectAll', 'Select all');
  btnSelectNone.Caption := LangStr('AutoDetectGames', 'Popup.SelectNone', 'Unselect all');
  btnAddSelected.Caption := LangStr('AutoDetectGames', 'AddButton', 'Add selected games');
  btnClose.Caption := LangStr('Global', 'Close', 'Close');
  SetBtnGlyph(btnClose, 'door_in.gif');
  SetBtnGlyph(btnBrowseFolder, 'folder_go.gif');
  SetBtnGlyph(btnScan, 'find.gif');
  SetBtnGlyph(btnSelectAll, 'accept.gif');
  SetBtnGlyph(btnSelectNone, 'delete.gif');
  SetBtnGlyph(btnAddSelected, 'add.gif');
  FNewGames := TList.Create;
  FLastSelected := -1;
  EnsurePrgSetup;
  Col := GamesList.Columns.Add; Col.Caption := LangStr('AutoDetectGames', 'Edit.ProfileName', 'Profile name'); Col.Width := 220;
  Col := GamesList.Columns.Add; Col.Caption := LangStr('AutoDetectGames', 'List.Folder', 'Folder'); Col.Width := 260;
  Col := GamesList.Columns.Add; Col.Caption := LangStr('AutoDetectGames', 'Edit.ProgramFile', 'Program file'); Col.Width := 180;
  if PrgSetup <> nil then
    edtFolder.Text := PrgSetup.GamesDir;
  ScanFolders;
end;

function TScanGamesFolderForm.FolderAlreadyKnown(const Folder: string): Boolean;
var
  i: Integer;
  P: TGameProfile;
  ExeAbs, F: string;
begin
  Result := False;
  if FProfiles = nil then Exit;
  F := IncludeTrailingPathDelimiter(Folder);
  for i := 0 to FProfiles.Count - 1 do
  begin
    P := TGameProfile(FProfiles[i]);
    if P.GameExe <> '' then
    begin
      ExeAbs := P.ResolvePath(P.GameExe);
      if Copy(ExeAbs, 1, Length(F)) = F then
      begin
        Result := True;
        Exit;
      end;
    end;
  end;
end;

procedure TScanGamesFolderForm.ScanFolder(const Folder: string);
var
  PrgFiles: TStringList;
  i, BestLevel, Level: Integer;
  FileToStart, ProfName, DirOnly: string;
  NG: TNewGame;
begin
  if FolderAlreadyKnown(Folder) then Exit;
  PrgFiles := GetPrgFilesFromFolder(Folder);
  try
    if PrgFiles.Count = 0 then Exit;
    BestLevel := -1000;
    FileToStart := '';
    for i := 0 to PrgFiles.Count - 1 do
    begin
      Level := RatePrgFile(PrgFiles[i]);
      if Level > BestLevel then
      begin
        BestLevel := Level;
        FileToStart := PrgFiles[i];
      end;
    end;
    if rbNameFile.Checked then
      ProfName := ChangeFileExt(FileToStart, '')
    else
    begin
      DirOnly := ExcludeTrailingPathDelimiter(Folder);
      ProfName := ExtractFileName(DirOnly);
      if ProfName = '' then ProfName := ChangeFileExt(FileToStart, '');
    end;
    NG := TNewGame.Create(ProfName, IncludeTrailingPathDelimiter(Folder) + FileToStart);
    NG.AllExeFiles.AddStrings(PrgFiles);
    FNewGames.Add(NG);
  finally
    PrgFiles.Free;
  end;
end;

procedure TScanGamesFolderForm.ScanFolders;
var
  Rec: TSearchRec;
  RootDir: string;
  NG: TNewGame;
  Item: TListItem;
  i: Integer;
begin
  GamesList.Items.BeginUpdate;
  try
    ClearResults;
    RootDir := IncludeTrailingPathDelimiter(Trim(edtFolder.Text));
    if (RootDir <> '') and DirectoryExists(RootDir) then
    begin
      if FindFirst(RootDir + '*', faDirectory, Rec) = 0 then
      begin
        repeat
          if (Rec.Attr and faDirectory <> 0) and (Rec.Name <> '.') and (Rec.Name <> '..') then
            ScanFolder(RootDir + Rec.Name);
        until FindNext(Rec) <> 0;
        FindClose(Rec);
      end;
    end;
    for i := 0 to FNewGames.Count - 1 do
    begin
      NG := TNewGame(FNewGames[i]);
      Item := GamesList.Items.Add;
      Item.Caption := NG.Name;
      Item.SubItems.Add(StoredPath(ExtractFilePath(NG.ExeFile)));
      Item.SubItems.Add(ExtractFileName(NG.ExeFile));
      Item.Checked := True;
      Item.Data := NG;
    end;
  finally
    GamesList.Items.EndUpdate;
  end;
  lblInfo.Visible := GamesList.Items.Count = 0;
  if lblInfo.Visible then
    lblInfo.Caption := LangStr('AutoDetectGames', 'Result.NoNewGames', 'No unknown games found in this folder.');
  btnAddSelected.Enabled := GamesList.Items.Count > 0;
end;

procedure TScanGamesFolderForm.btnScanClick(Sender: TObject);
begin
  ScanFolders;
end;

procedure TScanGamesFolderForm.btnBrowseFolderClick(Sender: TObject);
begin
  SelectDirectoryDialog1.InitialDir := edtFolder.Text;
  if SelectDirectoryDialog1.Execute then
  begin
    edtFolder.Text := SelectDirectoryDialog1.FileName;
    ScanFolders;
  end;
end;

procedure TScanGamesFolderForm.UpdateCurrentFromEditors;
var
  NG: TNewGame;
begin
  if (FLastSelected < 0) or (FLastSelected >= FNewGames.Count) then Exit;
  NG := TNewGame(FNewGames[FLastSelected]);
  NG.Name := edtProfileName.Text;
  if GamesList.Items[FLastSelected] <> nil then
  begin
    GamesList.Items[FLastSelected].Caption := edtProfileName.Text;
    NG.ExeFile := IncludeTrailingPathDelimiter(ExtractFilePath(NG.ExeFile)) + cbProgramFile.Text;
    GamesList.Items[FLastSelected].SubItems[1] := ExtractFileName(NG.ExeFile);
  end;
end;

procedure TScanGamesFolderForm.GamesListSelectItem(Sender: TObject; Item: TListItem; Selected: Boolean);
var
  NG: TNewGame;
begin
  if not Selected then Exit;
  UpdateCurrentFromEditors;
  FLastSelected := GamesList.ItemIndex;
  if FLastSelected < 0 then Exit;
  NG := TNewGame(FNewGames[FLastSelected]);
  edtProfileName.Text := NG.Name;
  cbProgramFile.Items.Assign(NG.AllExeFiles);
  cbProgramFile.ItemIndex := cbProgramFile.Items.IndexOf(ExtractFileName(NG.ExeFile));
  if cbProgramFile.ItemIndex < 0 then cbProgramFile.ItemIndex := 0;
end;

procedure TScanGamesFolderForm.cbProgramFileChange(Sender: TObject);
begin
  UpdateCurrentFromEditors;
end;

procedure TScanGamesFolderForm.btnSelectAllClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to GamesList.Items.Count - 1 do
    GamesList.Items[i].Checked := True;
end;

procedure TScanGamesFolderForm.btnSelectNoneClick(Sender: TObject);
var
  i: Integer;
begin
  for i := 0 to GamesList.Items.Count - 1 do
    GamesList.Items[i].Checked := False;
end;

function TScanGamesFolderForm.StoredPath(const AAbsPath: string): string;
var
  Base, S: string;
begin
  Result := AAbsPath;
  if (AAbsPath = '') or (FBaseDir = '') then Exit;
  Base := StringReplace(FBaseDir, '/', PathDelim, [rfReplaceAll]);
  S := StringReplace(AAbsPath, '/', PathDelim, [rfReplaceAll]);
  if Copy(S, 1, Length(Base)) = Base then
    Result := '.' + PathDelim + Copy(S, Length(Base) + 1, MaxInt);
end;

function MakeSafeFileName(const S: string): string;
var
  i: Integer;
begin
  Result := S;
  for i := 1 to Length(Result) do
    if Result[i] in ['\', '/', ':', '*', '?', '"', '<', '>', '|'] then
      Result[i] := '_';
end;

function TScanGamesFolderForm.SaveNewGame(NG: TNewGame): Boolean;
var
  P, NP, Tpl: TGameProfile;
  FolderAbs, FolderStored, CapDir, FileName: string;
  Rec: TSearchRec;
  N: Integer;
begin
  Result := False;
  P := TGameProfile.Create;
  try
    P.Name := Trim(NG.Name);
    if P.Name = '' then P.Name := ChangeFileExt(ExtractFileName(NG.ExeFile), '');
    P.BaseDir := FBaseDir;
    P.GameExe := StoredPath(NG.ExeFile);
    FolderAbs := ExtractFilePath(NG.ExeFile);
    FolderStored := StoredPath(FolderAbs);
    P.DataDir := FolderStored;
    P.Mounts.Add(FolderStored + ';Drive;C;false');
    // setup in same folder (detected, as in wizard)
    if FileExists(FolderAbs + 'SETUP.EXE') then P.SetupExe := 'SETUP.EXE'
    else if FileExists(FolderAbs + 'setup.exe') then P.SetupExe := 'setup.exe'
    else if FileExists(FolderAbs + 'INSTALL.EXE') then P.SetupExe := 'INSTALL.EXE'
    else if FileExists(FolderAbs + 'install.exe') then P.SetupExe := 'install.exe';
    // capture folder (like original: Capture\<name>\)
    CapDir := '.\Capture\' + MakeSafeFileName(P.Name) + '\';
    N := 1;
    while ((PrgSetup = nil) or (not PrgSetup.IgnoreDirectoryCollisions)) and
          DirectoryExists(FBaseDir + 'Capture' + PathDelim + MakeSafeFileName(P.Name) + IntToStr(N)) do
      Inc(N);
    if N > 1 then
      CapDir := '.\Capture\' + MakeSafeFileName(P.Name) + IntToStr(N) + '\';
    P.CaptureDir := CapDir;
    ForceDirectories(FBaseDir + 'Capture' + PathDelim + ExtractFileName(ExcludeTrailingPathDelimiter(CapDir)));
    // first .ico icon from game folder (like original)
    if FindFirst(FolderAbs + '*.ico', faAnyFile, Rec) = 0 then
    begin
      P.Icon := StoredPath(FolderAbs + Rec.Name);
      FindClose(Rec);
    end;
    { AutoSetup template by name+MD5 of exe file (G2c2): clone
      of template with scanned folder identity; detected
      setup/icon from scan take precedence }
    Tpl := FindAutoSetupTemplate(LoadedAutoSetupTemplates, NG.ExeFile);
    if Tpl <> nil then
    begin
      NP := ApplyAutoSetupTemplate(Tpl, P.Name, P.GameExe, NG.ExeFile,
        P.DataDir, P.CaptureDir, FBaseDir);
      if P.SetupExe <> '' then
        NP.SetupExe := P.SetupExe
      else if (NP.SetupExe <> '') and
              (not FileExists(FolderAbs + NP.SetupExe)) then
        NP.SetupExe := '';
      if P.Icon <> '' then
        NP.Icon := P.Icon;
      P.Free;
      P := NP;
    end;
    if not DirectoryExists(FProfilesDir) then
      ForceDirectories(FProfilesDir);
    FileName := IncludeTrailingPathDelimiter(FProfilesDir) + MakeSafeFileName(P.Name) + '.prof';
    N := 2;
    while FileExists(FileName) do
    begin
      FileName := IncludeTrailingPathDelimiter(FProfilesDir) + MakeSafeFileName(P.Name) +
        ' (' + IntToStr(N) + ').prof';
      Inc(N);
    end;
    if P.SaveToFile(FileName) then
    begin
      FProfiles.Add(P);
      Result := True;
    end;
    if not Result then P.Free;
  except
    P.Free;
    Result := False;
  end;
end;

procedure TScanGamesFolderForm.btnAddSelectedClick(Sender: TObject);
var
  i, Added: Integer;
  NG: TNewGame;
begin
  UpdateCurrentFromEditors;
  Added := 0;
  for i := 0 to GamesList.Items.Count - 1 do
  begin
    if not GamesList.Items[i].Checked then Continue;
    NG := TNewGame(GamesList.Items[i].Data);
    if (NG <> nil) and SaveNewGame(NG) then
      Inc(Added);
  end;
  if Added > 0 then
  begin
    Tag := Added;
    ModalResult := mrOk;
  end
  else
    ShowMessage(LangStr('LazDFend', 'NoGamesWereAddedCheckAtLeast', 'No games were added. Check at least one game in the list.'));
end;

class function TScanGamesFolderForm.ShowScan(AOwner: TComponent; AProfiles: TList;
  const AProfilesDir, ABaseDir: string): Integer;
var
  F: TScanGamesFolderForm;
begin
  Result := 0;
  F := TScanGamesFolderForm.Create(AOwner);
  try
    F.FProfiles := AProfiles;
    F.FProfilesDir := AProfilesDir;
    F.FBaseDir := ABaseDir;
    // FormCreate scans with default folder; if given
    // BaseDir is different, scanning folder is BaseDir\VirtualHD
    if DirectoryExists(ABaseDir + 'VirtualHD') then
      F.edtFolder.Text := ABaseDir + 'VirtualHD' + PathDelim;
    F.ScanFolders;
    if F.ShowModal = mrOk then
      Result := F.Tag;
  finally
    F.Free;
  end;
end;

end.
