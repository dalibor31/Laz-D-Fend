unit DataReaderFormUnit;

{ Dijalog za preuzimanje podataka o igri sa TheGamesDB-a -
  pandan oracle DataReaderFormUnit.pas (izvor: TheGamesDB).
  Pretraga po imenu -> izbor igre -> detalji (zanr/developer/
  publisher/godina/opis) + opciono skidanje slika u capture folder.
  Forma se gradi u kodu (bez .lfm), kao SetupPages.
  F1: DataReaderAllPlatforms -> DOS-only checkbox; aktivna polja
  (ActiveDataReaderFields) se ucitavaju/snimaju; broj slika cap-ovan
  sa DataReaderMaxImages kad je AllImages ukljucen. Izvor (F2) i
  CheckForUpdates raspored (Moby config) jos nisu vezani. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, Contnrs, DataReaderTGDBUnit, DialogIconsUnit;

type
  TDetailsHolder = class(TObject)
  public
    Details: TTGDBDetails;
    destructor Destroy; override;
  end;

  TDataReaderForm = class(TForm)
  private
    edtApiKey: TEdit;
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
    FCache: TStringList;
    FSelected: TTGDBHit;
    FDetails: TTGDBDetails;
    FHasDetails: Boolean;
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
  PrgSetupUnit;

destructor TDetailsHolder.Destroy;
begin
  Details.ImageURLs.Free;
  inherited Destroy;
end;

constructor TDataReaderForm.Create(AOwner: TComponent);
begin
  inherited CreateNew(AOwner);
  Caption := 'Download game data (TheGamesDB)';
  Width := 720;
  Height := 620;
  Position := poScreenCenter;
  BorderStyle := bsDialog;
  FHits := TObjectList.Create(True);
  FCache := TStringList.Create;
  BuildUI;
end;

destructor TDataReaderForm.Destroy;
begin
  FCache.Free;
  FHits.Free;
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
  MkLabel('TheGamesDB API key (saved in LazDFend.ini):', 8, 8);
  edtApiKey := MkEdit(8, 26, 480);
  edtApiKey.EchoMode := emPassword;
  if PrgSetup <> nil then
    edtApiKey.Text := PrgSetup.TheGamesDBApiKey;

  MkLabel('Game name:', 8, 56);
  edtSearch := MkEdit(8, 74, 340);
  btnSearch := TBitBtn.Create(Self);
  btnSearch.Parent := Self;
  btnSearch.Left := 356;
  btnSearch.Top := 72;
  btnSearch.Width := 110;
  btnSearch.Height := 28;
  btnSearch.Caption := 'Search';
  btnSearch.OnClick := @SearchClick;
  SetBtnGlyph(btnSearch, 'find.gif');
  chkDOSOnly := MkCheck('DOS only', 480, 78, True);
  chkDOSOnly.Width := 160;
  { F1: DOS-only dolazi iz DataReaderAllPlatforms (oracle
    SearchTypeCheckBox.Checked := not DataReaderAllPlatforms) }
  if PrgSetup <> nil then
    chkDOSOnly.Checked := not PrgSetup.DataReaderAllPlatforms;
  chkDOSOnly.OnClick := @DOSOnlyClick;

  MkLabel('Results:', 8, 108);
  lstResults := TListBox.Create(Self);
  lstResults.Parent := Self;
  lstResults.Left := 8;
  lstResults.Top := 126;
  lstResults.Width := 300;
  lstResults.Height := 330;
  lstResults.OnClick := @ResultsClick;

  imgCover := TImage.Create(Self);
  imgCover.Parent := Self;
  imgCover.Left := 320;
  imgCover.Top := 126;
  imgCover.Width := 170;
  imgCover.Height := 170;
  imgCover.Proportional := True;
  imgCover.Stretch := True;

  MkLabel('Details:', 502, 108);
  memoInfo := TMemo.Create(Self);
  memoInfo.Parent := Self;
  memoInfo.Left := 502;
  memoInfo.Top := 126;
  memoInfo.Width := 206;
  memoInfo.Height := 170;
  memoInfo.ReadOnly := True;
  memoInfo.WordWrap := True;

  MkLabel('Description:', 320, 306);
  memoOverview := TMemo.Create(Self);
  memoOverview.Parent := Self;
  memoOverview.Left := 320;
  memoOverview.Top := 324;
  memoOverview.Width := 388;
  memoOverview.Height := 132;
  memoOverview.ReadOnly := True;
  memoOverview.WordWrap := True;

  chkName := MkCheck('Name', 8, 466, True);
  chkGenre := MkCheck('Genre', 168, 466, True);
  chkDeveloper := MkCheck('Developer', 328, 466, True);
  chkPublisher := MkCheck('Publisher', 488, 466, True);
  chkYear := MkCheck('Year', 8, 490, True);
  chkDescription := MkCheck('Description', 168, 490, True);
  chkDescription.Width := 180;
  chkCover := MkCheck('Download cover', 328, 490, True);
  chkCover.Width := 180;
  chkAllImages := MkCheck('All images (media library)', 488, 490, False);
  chkAllImages.Width := 220;
  chkCover.OnClick := @CoverClick;

  { F1: aktivna polja iz ActiveDataReaderFields (oracle redoslijed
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
  btnInsert.Caption := 'Insert';
  btnInsert.OnClick := @InsertClick;
  SetBtnGlyph(btnInsert, 'accept.gif');

  btnCancelForm := TBitBtn.Create(Self);
  btnCancelForm.Parent := Self;
  btnCancelForm.Left := 608;
  btnCancelForm.Top := 548;
  btnCancelForm.Width := 100;
  btnCancelForm.Height := 28;
  btnCancelForm.Caption := 'Cancel';
  btnCancelForm.OnClick := @CancelClick;
  SetBtnGlyph(btnCancelForm, 'door_in.gif');
end;

procedure TDataReaderForm.SetStatus(const S: string);
begin
  lblStatus.Caption := S;
  Application.ProcessMessages;
end;

procedure TDataReaderForm.SaveApiKey;
begin
  if (PrgSetup <> nil) and (Trim(edtApiKey.Text) <> PrgSetup.TheGamesDBApiKey) then
  begin
    PrgSetup.TheGamesDBApiKey := Trim(edtApiKey.Text);
    PrgSetup.Save;
  end;
end;

procedure TDataReaderForm.SaveDataReaderSettings;
begin
  if PrgSetup = nil then Exit;
  { F1 (oracle FormDestroy/SearchTypeCheckBoxClick): AllPlatforms i
    aktivna polja se cuvaju pri zatvaranju dijaloga i odmah pri
    promjeni DOS-only checkboxa }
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
  { oracle DownloadCoverCheckBoxClick: samo Enabled, stanje se ne dira }
  chkAllImages.Enabled := chkCover.Checked;
end;

procedure TDataReaderForm.SearchClick(Sender: TObject);
var
  Err: string;
  i: Integer;
  Hit: TTGDBHit;
begin
  SaveApiKey;
  if Trim(edtApiKey.Text) = '' then
  begin
    MessageDlg('TheGamesDB API key is not set.' + LineEnding +
      'Paste your key (format: 64 hex characters) in the field above.', mtWarning, [mbOK], 0);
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
    if not TGDBSearchGames(Trim(edtSearch.Text), Trim(edtApiKey.Text),
        chkDOSOnly.Checked, FHits, Err) then
    begin
      MessageDlg('Search failed: ' + Err, mtError, [mbOK], 0);
      Exit;
    end;
  finally
    Screen.Cursor := crDefault;
  end;
  lstResults.Items.BeginUpdate;
  try
    lstResults.Items.Clear;
    for i := 0 to FHits.Count - 1 do
    begin
      Hit := TTGDBHit(FHits[i]);
      lstResults.Items.Add(Hit.Title + ' (' + Copy(Hit.ReleaseDate, 1, 4) + ')');
    end;
  finally
    lstResults.Items.EndUpdate;
  end;
  SetStatus(IntToStr(FHits.Count) + ' result(s)');
  if FHits.Count > 0 then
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
  Err, SmallURL, PrevFile: string;
  Index: Integer;
begin
  Index := lstResults.ItemIndex;
  if (Index < 0) or (Index >= FHits.Count) then Exit;
  FSelected := TTGDBHit(FHits[Index]);
  Screen.Cursor := crHourGlass;
  try
    FDetails := GetDetailsFor(FSelected, Err);
    FHasDetails := Err = '';
    if not FHasDetails then
    begin
      MessageDlg('Could not load game data: ' + Err, mtError, [mbOK], 0);
      Exit;
    end;
  finally
    Screen.Cursor := crDefault;
  end;
  memoInfo.Text :=
    'Genre: ' + FDetails.Genre + LineEnding +
    'Developer: ' + FDetails.Developer + LineEnding +
    'Publisher: ' + FDetails.Publisher + LineEnding +
    'Year: ' + FDetails.Year;
  memoOverview.Text := FDetails.Overview;

  imgCover.Picture.Clear;
  if (FDetails.ImageURLs <> nil) and (FDetails.ImageURLs.Count > 0) then
  begin
    SmallURL := StringReplace(FDetails.ImageURLs[0], '/original/', '/small/', []);
    PrevFile := GetTempDir + 'lazdfend-tgdb-' + IntToStr(FSelected.Id) + '.jpg';
    if not FileExists(PrevFile) then
      TGDBDownloadFile(SmallURL, PrevFile, Err);
    if FileExists(PrevFile) then
    begin
      try
        imgCover.Picture.LoadFromFile(PrevFile);
      except
        { preview je opcionalan }
      end;
    end;
  end;
end;

procedure TDataReaderForm.InsertClick(Sender: TObject);
var
  Err, DestFolder, DestFile, U: string;
  i, Downloaded, MaxCount, Limit: Integer;
begin
  if FSelected = nil then
  begin
    MessageDlg('Select a game from the results list first.', mtWarning, [mbOK], 0);
    Exit;
  end;
  if not FHasDetails then
  begin
    MessageDlg('Game details are not loaded yet.', mtWarning, [mbOK], 0);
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
  if chkName.Checked then OutName := FDetails.Title;
  if chkGenre.Checked then OutGenre := FDetails.Genre;
  if chkDeveloper.Checked then OutDeveloper := FDetails.Developer;
  if chkPublisher.Checked then OutPublisher := FDetails.Publisher;
  if chkYear.Checked then OutYear := FDetails.Year;
  if chkDescription.Checked then OutNotes := FDetails.Overview;

  if chkCover.Checked and (CaptureDir <> '') and
     (FDetails.ImageURLs.Count > 0) then
  begin
    ForceDirectories(CaptureDir);
    DestFolder := IncludeTrailingPathDelimiter(CaptureDir);
    Downloaded := 0;
    { F1 (oracle thread Execute): bez AllImages samo 1 slika, sa
      AllImages do DataReaderMaxImages. DownloadCompleteMediaLibrary
      je Moby-specifičan (dodatni media-list fetch) i za TGDB nema
      efekta - cap važi u oba slucaja. }
    MaxCount := 1;
    if chkAllImages.Checked and (PrgSetup <> nil) and
       (PrgSetup.DataReaderMaxImages >= 1) then
      MaxCount := PrgSetup.DataReaderMaxImages;
    Limit := FDetails.ImageURLs.Count;
    if Limit > MaxCount then Limit := MaxCount;
    Screen.Cursor := crHourGlass;
    try
      for i := 0 to Limit - 1 do
      begin
        U := FDetails.ImageURLs[i];
        DestFile := DestFolder + ExtractFileName(U);
        SetStatus('Downloading image ' + IntToStr(i + 1) + ': ' +
          ExtractFileName(U));
        if TGDBDownloadFile(U, DestFile, Err) then
          Inc(Downloaded)
        else
          SetStatus('Download failed: ' + Err);
      end;
    finally
      Screen.Cursor := crDefault;
    end;
    SetStatus('Downloaded ' + IntToStr(Downloaded) + ' image(s) to ' + DestFolder);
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
    if FHits.Count > 0 then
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
