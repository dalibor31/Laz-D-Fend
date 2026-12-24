unit DataReaderFormUnit;

{ Game data download dialog - oracle
  DataReaderFormUnit.pas counterpart. Sources: TheGamesDB (DataReaderTGDBUnit)
  and MobyGames API (DataReaderMobyUnit), selected via the combo at the top
  (DataReaderSource is saved). Search by name -> select game ->
  details (genre/developer/publisher/year/description) + optionally
  downloading images to the capture folder.
  Form is built in code (no .lfm), like SetupPages.
  F1: DataReaderAllPlatforms -> DOS-only checkbox; active fields
  (ActiveDataReaderFields) are loaded/saved; image count is capped
  with DataReaderMaxImages when AllImages is enabled.
  CheckForUpdates layout in oracle is tied to downloading
  the Moby scraper XML config; API sources have no config file so
  the field remains storage only. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, Contnrs, DataReaderTGDBUnit, DataReaderMobyUnit, DialogIconsUnit;

type
  TDetailsHolder = class(TObject)
  public
    Details: TTGDBDetails;
    destructor Destroy; override;
  end;

  TDataReaderForm = class(TForm)
  private
    edtApiKey: TEdit;
    lblApiKey: TLabel;
    cbSource: TComboBox;
    edtSearch: TEdit;
    chkDOSOnly: TCheckBox;
    lstResults: TListBox;
    imgCover: TImage;
    memoInfo: TMemo;
    memoOverview: TMemo;
    lblStatus: TLabel;
    chkName, chkGenre, chkDeveloper, chkPublisher, chkYear: TCheckBox;
    chkDescription, chkCover, chkAllImages: TCheckBox;
    btnSearch, btnInsert, btnCancelForm: TBitBtn;
    FHits: TObjectList;
    FMobyHits: TObjectList;
    FMobyLoaded: TStringList;
    FCache: TStringList;
    FSelected: TTGDBHit;
    FSelectedMoby: TMobyHit;
    FDetails: TTGDBDetails;
    FHasDetails: Boolean;
    FSource: Integer; // 0=TheGamesDB, 1=MobyGames (DataReaderSource)
    { Unified details for Insert (from any source); FImageURLs
      is a borrowed list (owned by cache/hit) - the form does NOT
      free it }
    FTitle, FGenre, FDeveloper, FPublisher, FYear, FOverview: string;
    FImageURLs: TStringList;
    FPreviewURL: string;
    procedure BuildUI;
    procedure SearchClick(Sender: TObject);
    procedure ResultsClick(Sender: TObject);
    procedure InsertClick(Sender: TObject);
    procedure CancelClick(Sender: TObject);
    procedure SetStatus(const S: string);
    procedure SaveApiKey;
    procedure SaveDataReaderSettings;
    procedure DOSOnlyClick(Sender: TObject);
    procedure CoverClick(Sender: TObject);
    procedure SourceChange(Sender: TObject);
    procedure LoadKeyForCurrentSource;
    function CurrentApiKey: string;
    function GetDetailsFor(AHit: TTGDBHit; out AError: string): TTGDBDetails;
  public
    CaptureDir: string;
    SearchText: string;
    OutName, OutGenre, OutDeveloper, OutPublisher, OutYear, OutNotes: string;
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    function Execute: Boolean;
  end;

function ShowTGDBDataReader(AOwner: TComponent; const AGameName,
  ACaptureDir: string; out AName, AGenre, ADeveloper, APublisher,
  AYear, ANotes: string): Boolean;

implementation

uses
  PrgSetupUnit, LanguageSetupUnit;

destructor TDetailsHolder.Destroy;
begin
  Details.ImageURLs.Free;
  inherited Destroy;
end;

constructor TDataReaderForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := LangStr('DataReader', 'Caption', 'Download game data');
  Width := 720;
  Height := 620;
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  FHits := TObjectList.Create(True);
  FMobyHits := TObjectList.Create(True);
  FMobyLoaded := TStringList.Create;
  FCache := TStringList.Create;
  FSource := 0;
  FImageURLs := nil;
  BuildUI;
end;

destructor TDataReaderForm.Destroy;
begin
  FCache.Free;
  FHits.Free;
  FMobyHits.Free;
  FMobyLoaded.Free;
  inherited Destroy;
end;

procedure TDataReaderForm.BuildUI;
var
  B1, B2, B3, B4, B5, B6, B7, B8: Boolean;

  function MkLabel(const ACaption: string; ALeft, ATop: Integer): TLabel;
  begin
    Result := TLabel.Create(Self);
    Result.Parent := Self;
    Result.Left := ALeft;
    Result.Top := ATop;
    Result.Caption := ACaption;
  end;

  function MkEdit(ALeft, ATop, AWidth: Integer): TEdit;
  begin
    Result := TEdit.Create(Self);
    Result.Parent := Self;
    Result.Left := ALeft;
    Result.Top := ATop;
    Result.Width := AWidth;
  end;

  function MkCheck(const ACaption: string; ALeft, ATop: Integer;
    AChecked: Boolean): TCheckBox;
  begin
    Result := TCheckBox.Create(Self);
    Result.Parent := Self;
    Result.Left := ALeft;
    Result.Top := ATop;
    Result.Width := 150;
    Result.Caption := ACaption;
    Result.Checked := AChecked;
  end;

begin
  lblApiKey := MkLabel(LangStr('LazDFend', 'TheGamesDBAPIKeySavedInLazDFendIni',
    'TheGamesDB API key (saved in LazDFend.ini):'), 8, 8);
  edtApiKey := MkEdit(8, 26, 480);
  edtApiKey.EchoMode := emPassword;

  MkLabel(LangStr('DataReader', 'Source', 'Source:'), 500, 8);
  cbSource := TComboBox.Create(Self);
  cbSource.Parent := Self;
  cbSource.Left := 500;
  cbSource.Top := 26;
  cbSource.Width := 208;
  cbSource.Height := 26;
  cbSource.Style := csDropDownList;
  cbSource.Items.Add('TheGamesDB');
  cbSource.Items.Add('MobyGames');
  if PrgSetup <> nil then
    FSource := PrgSetup.DataReaderSource;
  if (FSource < 0) or (FSource > 1) then FSource := 0;
  cbSource.ItemIndex := FSource;
  LoadKeyForCurrentSource;
  cbSource.OnChange := @SourceChange;

  MkLabel(LangStr('LazDFend', 'DataReaderGameNameLabel', 'Game name:'), 8, 56);
  edtSearch := MkEdit(8, 74, 340);
  btnSearch := TBitBtn.Create(Self);
  btnSearch.Parent := Self;
  btnSearch.Left := 356;
  btnSearch.Top := 72;
  btnSearch.Width := 110;
  btnSearch.Height := 28;
  btnSearch.Caption := LangStr('Global', 'Search', 'Search');
  btnSearch.OnClick := @SearchClick;
  SetBtnGlyph(btnSearch, 'find.gif');
  chkDOSOnly := MkCheck(LangStr('LazDFend', 'DataReaderDOSOnly', 'DOS only'), 480, 78, True);
  chkDOSOnly.Width := 160;
  { F1: DOS-only comes from DataReaderAllPlatforms (oracle
    SearchTypeCheckBox.Checked := not DataReaderAllPlatforms) }
  if PrgSetup <> nil then
    chkDOSOnly.Checked := not PrgSetup.DataReaderAllPlatforms;
  chkDOSOnly.OnClick := @DOSOnlyClick;

  MkLabel(LangStr('DataReader', 'SearchResults', 'Results:'), 8, 108);
  lstResults := TListBox.Create(Self);
  lstResults.Parent := Self;
  lstResults.Left := 8;
  lstResults.Top := 126;
  lstResults.Width := 300;
  lstResults.Height := 324;
  lstResults.OnClick := @ResultsClick;

  imgCover := TImage.Create(Self);
  imgCover.Parent := Self;
  imgCover.Left := 320;
  imgCover.Top := 126;
  imgCover.Width := 170;
  imgCover.Height := 170;
  imgCover.Proportional := True;
  imgCover.Stretch := True;

  MkLabel(LangStr('LazDFend', 'DataReaderDetailsLabel', 'Details:'), 502, 108);
  memoInfo := TMemo.Create(Self);
  memoInfo.Parent := Self;
  memoInfo.Left := 502;
  memoInfo.Top := 126;
  memoInfo.Width := 206;
  memoInfo.Height := 170;
  memoInfo.ReadOnly := True;
  memoInfo.WordWrap := True;

  MkLabel(LangStr('LazDFend', 'DataReaderDescriptionLabel', 'Description:'), 320, 306);
  memoOverview := TMemo.Create(Self);
  memoOverview.Parent := Self;
  memoOverview.Left := 320;
  memoOverview.Top := 324;
  memoOverview.Width := 388;
  memoOverview.Height := 140;
  memoOverview.ReadOnly := True;
  memoOverview.WordWrap := True;

  chkName := MkCheck(LangStr('LazDFend', 'DataReaderCheckName', 'Name'), 8, 466, True);
  chkGenre := MkCheck(LangStr('LazDFend', 'DataReaderCheckGenre', 'Genre'), 168, 466, True);
  chkDeveloper := MkCheck(LangStr('LazDFend', 'DataReaderCheckDeveloper', 'Developer'), 328, 466, True);
  chkPublisher := MkCheck(LangStr('LazDFend', 'DataReaderCheckPublisher', 'Publisher'), 488, 466, True);
  chkYear := MkCheck(LangStr('LazDFend', 'DataReaderCheckYear', 'Year'), 8, 490, True);
  chkDescription := MkCheck(LangStr('LazDFend', 'DataReaderCheckDescription', 'Description'), 168, 490, True);
  chkDescription.Width := 180;
  chkCover := MkCheck(LangStr('LazDFend', 'DataReaderCheckDownloadCover', 'Download cover'), 328, 490, True);
  chkCover.Width := 180;
  chkAllImages := MkCheck(LangStr('LazDFend', 'DataReaderCheckAllImages', 'All images'), 488, 490, False);
  chkAllImages.Width := 220;
  chkCover.OnClick := @CoverClick;

  { F1: active fields from ActiveDataReaderFields (oracle order
    Name/Genre/Developer/Publisher/Year/Cover/CoverAll/Description) }
  if PrgSetup <> nil then
  begin
    DecodeDataReaderFields(PrgSetup.ActiveDataReaderFields,
      B1, B2, B3, B4, B5, B6, B7, B8);
    chkName.Checked := B1;
    chkGenre.Checked := B2;
    chkDeveloper.Checked := B3;
    chkPublisher.Checked := B4;
    chkYear.Checked := B5;
    chkCover.Checked := B6;
    chkAllImages.Checked := B7;
    chkDescription.Checked := B8;
    chkAllImages.Enabled := chkCover.Checked;
  end;

  lblStatus := MkLabel('', 8, 522);

  btnInsert := TBitBtn.Create(Self);
  btnInsert.Parent := Self;
  btnInsert.Left := 500;
  btnInsert.Top := 548;
  btnInsert.Width := 100;
  btnInsert.Height := 28;
  btnInsert.Caption := LangStr('DataReader', 'InsertButton', 'Insert');
  btnInsert.OnClick := @InsertClick;
  SetBtnGlyph(btnInsert, 'accept.gif');

  btnCancelForm := TBitBtn.Create(Self);
  btnCancelForm.Parent := Self;
  btnCancelForm.Left := 608;
  btnCancelForm.Top := 548;
  btnCancelForm.Width := 100;
  btnCancelForm.Height := 28;
  btnCancelForm.Caption := LangStr('Global', 'Cancel', 'Cancel');
  btnCancelForm.OnClick := @CancelClick;
  SetBtnGlyph(btnCancelForm, 'door_in.gif');
end;

procedure TDataReaderForm.SetStatus(const S: string);
begin
  lblStatus.Caption := S;
  Application.ProcessMessages;
end;

function TDataReaderForm.CurrentApiKey: string;
begin
  if edtApiKey = nil then
    Result := ''
  else
    Result := Trim(edtApiKey.Text);
end;

procedure TDataReaderForm.LoadKeyForCurrentSource;
begin
  if PrgSetup = nil then Exit;
  if FSource = 1 then
  begin
    lblApiKey.Caption := LangStr('LazDFend', 'MobyGamesAPIKeySavedInLazDFendIni', 'MobyGames API key (saved in LazDFend.ini):');
    edtApiKey.Text := PrgSetup.MobyGamesApiKey;
  end
  else
  begin
    lblApiKey.Caption := LangStr('LazDFend', 'TheGamesDBAPIKeySavedInLazDFendIni', 'TheGamesDB API key (saved in LazDFend.ini):');
    edtApiKey.Text := PrgSetup.TheGamesDBApiKey;
  end;
end;

procedure TDataReaderForm.SaveApiKey;
begin
  if PrgSetup = nil then Exit;
  if FSource = 1 then
  begin
    if Trim(edtApiKey.Text) <> PrgSetup.MobyGamesApiKey then
    begin
      PrgSetup.MobyGamesApiKey := Trim(edtApiKey.Text);
      PrgSetup.Save;
    end;
  end
  else if Trim(edtApiKey.Text) <> PrgSetup.TheGamesDBApiKey then
  begin
    PrgSetup.TheGamesDBApiKey := Trim(edtApiKey.Text);
    PrgSetup.Save;
  end;
end;

procedure TDataReaderForm.SourceChange(Sender: TObject);
begin
  if cbSource.ItemIndex = FSource then Exit;
  SaveApiKey; // save the old source's key
  FSource := cbSource.ItemIndex;
  LoadKeyForCurrentSource;
  FHits.Clear;
  FMobyHits.Clear;
  lstResults.Items.Clear;
  memoInfo.Text := '';
  memoOverview.Text := '';
  imgCover.Picture.Clear;
  FSelected := nil;
  FSelectedMoby := nil;
  FHasDetails := False;
  FImageURLs := nil;
  FPreviewURL := '';
  SetStatus(LangStr('LazDFend', 'SourceChangedPressSearch', 'Source changed - press Search.'));
  SaveDataReaderSettings;
end;

procedure TDataReaderForm.SaveDataReaderSettings;
begin
  if PrgSetup = nil then Exit;
  { F1 (oracle FormDestroy/SearchTypeCheckBoxClick): AllPlatforms and
    active fields are saved when the dialog closes and immediately on
    DOS-only checkbox change }
  PrgSetup.DataReaderSource := FSource;
  PrgSetup.DataReaderAllPlatforms := not chkDOSOnly.Checked;
  PrgSetup.ActiveDataReaderFields := EncodeDataReaderFields(
    chkName.Checked, chkGenre.Checked, chkDeveloper.Checked,
    chkPublisher.Checked, chkYear.Checked, chkCover.Checked,
    chkAllImages.Checked, chkDescription.Checked);
  PrgSetup.Save;
end;

procedure TDataReaderForm.DOSOnlyClick(Sender: TObject);
begin
  SaveDataReaderSettings;
end;

procedure TDataReaderForm.CoverClick(Sender: TObject);
begin
  { oracle DownloadCoverCheckBoxClick: only Enabled, state is not touched }
  chkAllImages.Enabled := chkCover.Checked;
end;

procedure TDataReaderForm.SearchClick(Sender: TObject);
var
  Err: string;
  i: Integer;
  Hit: TTGDBHit;
  MHit: TMobyHit;
  SearchOk: Boolean;
  HitCount: Integer;
begin
  SaveApiKey;
  if Trim(edtApiKey.Text) = '' then
  begin
    if FSource = 1 then
      MessageDlg(LangStr('LazDFend', 'MobyGamesAPIKeyIsNotSetPaste', 'MobyGames API key is not set.[13][10]Paste your key in the field above.'), mtWarning, [mbOK], 0)
    else
      MessageDlg(LangStr('LazDFend', 'TheGamesDBAPIKeyIsNotSetPaste', 'TheGamesDB API key is not set.[13][10]Paste your key (format: 64 hex characters) in the field above.'), mtWarning, [mbOK], 0);
    edtApiKey.SetFocus;
    Exit;
  end;
  if Trim(edtSearch.Text) = '' then
  begin
    edtSearch.SetFocus;
    Exit;
  end;
  Screen.Cursor := crHourGlass;
  try
    if FSource = 1 then
      SearchOk := MobySearchGames(Trim(edtSearch.Text),
        Trim(edtApiKey.Text), chkDOSOnly.Checked, FMobyHits, Err)
    else
      SearchOk := TGDBSearchGames(Trim(edtSearch.Text),
        Trim(edtApiKey.Text), chkDOSOnly.Checked, FHits, Err);
    if not SearchOk then
    begin
      MessageDlg(Format(LangStr('LazDFend', 'SearchFailed', 'Search failed: %s'), [Err]), mtError, [mbOK], 0);
      Exit;
    end;
  finally
    Screen.Cursor := crDefault;
  end;
  lstResults.Items.BeginUpdate;
  try
    lstResults.Items.Clear;
    if FSource = 1 then
    begin
      for i := 0 to FMobyHits.Count - 1 do
      begin
        MHit := TMobyHit(FMobyHits[i]);
        lstResults.Items.Add(MHit.Title + ' (' +
          Copy(MHit.ReleaseDate, 1, 4) + ')');
      end;
      HitCount := FMobyHits.Count;
    end
    else
    begin
      for i := 0 to FHits.Count - 1 do
      begin
        Hit := TTGDBHit(FHits[i]);
        lstResults.Items.Add(Hit.Title + ' (' + Copy(Hit.ReleaseDate, 1, 4) + ')');
      end;
      HitCount := FHits.Count;
    end;
  finally
    lstResults.Items.EndUpdate;
  end;
  SetStatus(Format(LangStr('LazDFend', 'ResultS', '%s result(s)'), [IntToStr(HitCount)]));
  if HitCount > 0 then
    lstResults.ItemIndex := 0;
end;

function TDataReaderForm.GetDetailsFor(AHit: TTGDBHit;
  out AError: string): TTGDBDetails;
var
  Holder: TDetailsHolder;
  Idx: Integer;
  Err: string;
begin
  FillChar(Result, SizeOf(Result), 0);
  AError := '';
  Idx := FCache.IndexOf(IntToStr(AHit.Id));
  if Idx >= 0 then
  begin
    Result := TDetailsHolder(FCache.Objects[Idx]).Details;
    Exit;
  end;
  if not TGDBGetDetails(AHit.Id, Trim(edtApiKey.Text), Result, Err) then
  begin
    AError := Err;
    Result.ImageURLs := TStringList.Create;
    Exit;
  end;
  Holder := TDetailsHolder.Create;
  Holder.Details := Result;
  FCache.AddObject(IntToStr(AHit.Id), Holder);
end;

procedure TDataReaderForm.ResultsClick(Sender: TObject);
var
  Err, SmallURL, PrevFile, PrevTag: string;
  Index, HitId: Integer;
  MDetails: TMobyDetails;
  CompleteLib: Boolean;
begin
  Index := lstResults.ItemIndex;
  FHasDetails := False;
  FImageURLs := nil;
  FPreviewURL := '';
  if FSource = 1 then
  begin
    if (Index < 0) or (Index >= FMobyHits.Count) then Exit;
    FSelectedMoby := TMobyHit(FMobyHits[Index]);
    FSelected := nil;
    HitId := FSelectedMoby.Id;
    PrevTag := 'moby-';
    Screen.Cursor := crHourGlass;
    try
      if FMobyLoaded.IndexOf(IntToStr(HitId)) >= 0 then
      begin
        MDetails := FSelectedMoby.Details;
        Err := '';
      end
      else
      begin
        CompleteLib := (PrgSetup <> nil) and
          PrgSetup.DataReaderDownloadCompleteMediaLibrary;
        if MobyGetDetails(FSelectedMoby, Trim(edtApiKey.Text),
            CompleteLib, MDetails, Err) then
          FMobyLoaded.Add(IntToStr(HitId))
        else
          MDetails.ImageURLs := FSelectedMoby.Details.ImageURLs;
      end;
      FHasDetails := Err = '';
      if not FHasDetails then
      begin
        MessageDlg(Format(LangStr('LazDFend', 'CouldNotLoadGameData', 'Could not load game data: %s'), [Err]), mtError, [mbOK], 0);
        Exit;
      end;
    finally
      Screen.Cursor := crDefault;
    end;
    FTitle := MDetails.Title;
    FGenre := MDetails.Genre;
    FDeveloper := MDetails.Developer;
    FPublisher := MDetails.Publisher;
    FYear := MDetails.Year;
    FOverview := MDetails.Overview;
    FImageURLs := MDetails.ImageURLs;
    FPreviewURL := MDetails.PreviewURL;
  end
  else
  begin
    if (Index < 0) or (Index >= FHits.Count) then Exit;
    FSelected := TTGDBHit(FHits[Index]);
    FSelectedMoby := nil;
    HitId := FSelected.Id;
    PrevTag := 'tgdb-';
    Screen.Cursor := crHourGlass;
    try
      FDetails := GetDetailsFor(FSelected, Err);
      FHasDetails := Err = '';
      if not FHasDetails then
      begin
        MessageDlg(Format(LangStr('LazDFend', 'CouldNotLoadGameData', 'Could not load game data: %s'), [Err]), mtError, [mbOK], 0);
        Exit;
      end;
    finally
      Screen.Cursor := crDefault;
    end;
    FTitle := FDetails.Title;
    FGenre := FDetails.Genre;
    FDeveloper := FDetails.Developer;
    FPublisher := FDetails.Publisher;
    FYear := FDetails.Year;
    FOverview := FDetails.Overview;
    FImageURLs := FDetails.ImageURLs;
    FPreviewURL := '';
  end;
  memoInfo.Text :=
    LangStr('GameSetup', 'Genre', 'Genre:') + ' ' + FGenre + LineEnding +
    LangStr('GameSetup', 'Developer', 'Developer:') + ' ' + FDeveloper + LineEnding +
    LangStr('GameSetup', 'Publisher', 'Publisher:') + ' ' + FPublisher + LineEnding +
    LangStr('GameSetup', 'Year', 'Year:') + ' ' + FYear;
  memoOverview.Text := FOverview;

  imgCover.Picture.Clear;
  SmallURL := FPreviewURL;
  if (SmallURL = '') and (FImageURLs <> nil) and (FImageURLs.Count > 0) then
    SmallURL := StringReplace(FImageURLs[0], '/original/', '/small/', []);
  if SmallURL <> '' then
  begin
    PrevFile := GetTempDir + 'lazdfend-' + PrevTag + IntToStr(HitId) + '.jpg';
    if not FileExists(PrevFile) then
      TGDBDownloadFile(SmallURL, PrevFile, Err);
    if FileExists(PrevFile) then
    begin
      try
        imgCover.Picture.LoadFromFile(PrevFile);
      except
        { preview is optional }
      end;
    end;
  end;
end;

procedure TDataReaderForm.InsertClick(Sender: TObject);
var
  Err, DestFolder, DestFile, U: string;
  i, Downloaded, MaxCount, Limit: Integer;
begin
  if (FSelected = nil) and (FSelectedMoby = nil) then
  begin
    MessageDlg(LangStr('LazDFend', 'SelectAGameFromTheResultsList', 'Select a game from the results list first.'), mtWarning, [mbOK], 0);
    Exit;
  end;
  if not FHasDetails then
  begin
    MessageDlg(LangStr('LazDFend', 'GameDetailsAreNotLoadedYet', 'Game details are not loaded yet.'), mtWarning, [mbOK], 0);
    Exit;
  end;
  SaveApiKey;
  SaveDataReaderSettings;
  OutName := '';
  OutGenre := '';
  OutDeveloper := '';
  OutPublisher := '';
  OutYear := '';
  OutNotes := '';
  if chkName.Checked then OutName := FTitle;
  if chkGenre.Checked then OutGenre := FGenre;
  if chkDeveloper.Checked then OutDeveloper := FDeveloper;
  if chkPublisher.Checked then OutPublisher := FPublisher;
  if chkYear.Checked then OutYear := FYear;
  if chkDescription.Checked then OutNotes := FOverview;

  if chkCover.Checked and (CaptureDir <> '') and (FImageURLs <> nil) and
     (FImageURLs.Count > 0) then
  begin
    ForceDirectories(CaptureDir);
    DestFolder := IncludeTrailingPathDelimiter(CaptureDir);
    Downloaded := 0;
    { F1 (oracle thread Execute): without AllImages only 1 image, with
      AllImages up to DataReaderMaxImages. DownloadCompleteMediaLibrary
      is Moby-specific (additional covers fetch in MobyGetDetails);
      cap applies in both cases. TGDBDownloadFile is generic HTTP
      download and is used for both sources. }
    MaxCount := 1;
    if chkAllImages.Checked and (PrgSetup <> nil) and
       (PrgSetup.DataReaderMaxImages >= 1) then
      MaxCount := PrgSetup.DataReaderMaxImages;
    Limit := FImageURLs.Count;
    if Limit > MaxCount then Limit := MaxCount;
    Screen.Cursor := crHourGlass;
    try
      for i := 0 to Limit - 1 do
      begin
        U := FImageURLs[i];
        DestFile := DestFolder + ExtractFileName(U);
        SetStatus(Format(LangStr('LazDFend', 'DownloadingImage', 'Downloading image %s: %s'), [IntToStr(i + 1), ExtractFileName(U)]));
        if TGDBDownloadFile(U, DestFile, Err) then
          Inc(Downloaded)
        else
          SetStatus(Format(LangStr('LazDFend', 'DownloadFailed', 'Download failed: %s'), [Err]));
      end;
    finally
      Screen.Cursor := crDefault;
    end;
    SetStatus(Format(LangStr('LazDFend', 'DownloadedImageSTo', 'Downloaded %s image(s) to %s'), [IntToStr(Downloaded), DestFolder]));
  end;

  ModalResult := mrOk;
end;

procedure TDataReaderForm.CancelClick(Sender: TObject);
begin
  SaveDataReaderSettings;
  ModalResult := mrCancel;
end;

function TDataReaderForm.Execute: Boolean;
begin
  edtSearch.Text := SearchText;
  if Trim(edtSearch.Text) <> '' then
  begin
    SearchClick(Self);
    if lstResults.Items.Count > 0 then
    begin
      lstResults.ItemIndex := 0;
      ResultsClick(Self);
    end;
  end;
  Result := ShowModal = mrOk;
end;

function ShowTGDBDataReader(AOwner: TComponent; const AGameName,
  ACaptureDir: string; out AName, AGenre, ADeveloper, APublisher,
  AYear, ANotes: string): Boolean;
var
  F: TDataReaderForm;
begin
  Result := False;
  AName := '';
  AGenre := '';
  ADeveloper := '';
  APublisher := '';
  AYear := '';
  ANotes := '';
  F := TDataReaderForm.Create(AOwner);
  try
    F.SearchText := AGameName;
    F.CaptureDir := ACaptureDir;
    if F.Execute then
    begin
      AName := F.OutName;
      AGenre := F.OutGenre;
      ADeveloper := F.OutDeveloper;
      APublisher := F.OutPublisher;
      AYear := F.OutYear;
      ANotes := F.OutNotes;
      Result := True;
    end;
  finally
    F.Free;
  end;
end;

end.
