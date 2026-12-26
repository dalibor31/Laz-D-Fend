unit DataReaderTGDBUnit;

{ TheGamesDB (new API v1) game data reader - oracle
  DataReaderTheGamesDBUnit.pas counterpart, but against the current API
  (api.thegamesdb.net, JSON, mandatory API key).
  Oracle's v1 XML API (GetGamesList.php/GetGame.php) today returns
  only a stub 'update your programs'.

  Endpoints:
    GET /v1/Games/ByGameName?apikey&name&filter[platform]=1
    GET /v1/Games/ByGameID?apikey&id&fields=publishers,genres,overview&include=boxart,platform
    GET /v1/Games/Images?apikey&games_id
    GET /v1/Genres/ByGenreID, /v1/Developers/ByDeveloperID,
        /v1/Publishers/ByPublisherID   (resolving ID -> name)
  Platform 1 = DOS (like oracle FBrowserURLDOS browse/1). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Contnrs;

type
  TTGDBHit = class(TObject)
  public
    Id: Integer;
    Title: string;
    ReleaseDate: string;
  end;

  TTGDBDetails = record
    Title: string;
    Genre: string;
    Developer: string;
    Publisher: string;
    Year: string;
    Overview: string;
    ImageURLs: TStringList; // priority: boxart front/back, fanart, screenshot, banner, clearlogo, titlescreen
  end;

function TGDBSearchGames(const AName, AApiKey: string; ADOSOnly: Boolean;
  AResults: TObjectList; out AError: string): Boolean;
function TGDBGetDetails(AId: Integer; const AApiKey: string;
  out ADetails: TTGDBDetails; out AError: string): Boolean;
function TGDBDownloadFile(const AURL, ADestFile: string;
  out AError: string): Boolean;

implementation

uses
  fphttpclient, fpjson, jsonparser, LanguageSetupUnit
{$IFDEF UNIX}
  , openssl, opensslsockets
{$ELSE}
  , opensslsockets
{$ENDIF}
  ;

const
  TGDBApiBase = 'https://api.thegamesdb.net';

var
  GSSLInitDone: Boolean = False;

procedure EnsureSSL3;
begin
  if GSSLInitDone then Exit;
  GSSLInitDone := True;
{$IFDEF UNIX}
  { FPC 3.2 openssl unit does not know about libssl.so.3 (systems with OpenSSL 3);
    slot 19 is otherwise '.0.9.1' - useless on modern systems }
  openssl.DLLVersions[19] := '.3';
{$ENDIF}
end;

function URLEncode(const S: string): string;
var
  i: Integer;
  C: Char;
begin
  Result := '';
  for i := 1 to Length(S) do
  begin
    C := S[i];
    if C in ['A'..'Z', 'a'..'z', '0'..'9', '-', '_', '.', '~'] then
      Result := Result + C
    else
      Result := Result + '%' + IntToHex(Ord(C), 2);
  end;
end;

function HttpGetJSON(const AURL: string; out AObj: TJSONObject;
  out AError: string): Boolean;
var
  Client: TFPHTTPClient;
  Body: string;
  Data: TJSONData;
begin
  Result := False;
  AObj := nil;
  AError := '';
  EnsureSSL3;
  Client := TFPHTTPClient.Create(nil);
  try
    Client.AddHeader('User-Agent', 'LazDFend/1.0');
    Client.ConnectTimeout := 15000;
    Client.IOTimeout := 30000;
    try
      Body := Client.Get(AURL);
    except
      on E: Exception do
      begin
        AError := E.Message;
        Exit;
      end;
    end;
  finally
    Client.Free;
  end;
  try
    Data := GetJSON(Body);
  except
    on E: Exception do
    begin
      AError := Format(LangStr('LazDFend', 'DataReaderInvalidJsonResponse',
        'Invalid JSON response: %s'), [E.Message]);
      Exit;
    end;
  end;
  if not (Data is TJSONObject) then
  begin
    AError := LangStr('LazDFend', 'DataReaderInvalidJsonNotObject',
      'Invalid JSON response (not an object).');
    Data.Free;
    Exit;
  end;
  AObj := TJSONObject(Data);
  if (AObj.FindPath('code') = nil) or (AObj.FindPath('code').AsInteger <> 200) then
  begin
    if AObj.FindPath('message') <> nil then
      AError := AObj.FindPath('message').AsString
    else
      AError := Format(LangStr('LazDFend', 'DataReaderAPIErrorCode',
        'API error (code %s)'), [AObj.FindPath('code').AsString]);
    AObj.Free;
    AObj := nil;
    Exit;
  end;
  Result := True;
end;

function JsonIdsToCsv(AArrData: TJSONData): string;
var
  i: Integer;
  AArr: TJSONArray;
begin
  Result := '';
  if not (AArrData is TJSONArray) then Exit;
  AArr := TJSONArray(AArrData);
  for i := 0 to AArr.Count - 1 do
  begin
    if Result <> '' then Result := Result + ',';
    Result := Result + AArr.Items[i].AsString;
  end;
end;

function ResolveNames(const AApiKey, AEndpoint, ASection, AIdsCsv: string;
  out AError: string): string;
var
  Obj: TJSONObject;
  Ids: TStringList;
  i: Integer;
  Item, NameNode: TJSONData;
begin
  Result := '';
  AError := '';
  if Trim(AIdsCsv) = '' then Exit;
  if not HttpGetJSON(TGDBApiBase + '/' + AEndpoint + '?apikey=' +
      URLEncode(AApiKey) + '&id=' + URLEncode(AIdsCsv), Obj, AError) then Exit;
  try
    Ids := TStringList.Create;
    try
      Ids.CommaText := AIdsCsv;
      for i := 0 to Ids.Count - 1 do
      begin
        Item := Obj.FindPath('data.' + ASection + '.' + Trim(Ids[i]));
        if Item = nil then Continue;
        NameNode := Item.FindPath('name');
        if NameNode = nil then Continue;
        if Result <> '' then Result := Result + '; ';
        Result := Result + NameNode.AsString;
      end;
    finally
      Ids.Free;
    end;
  finally
    Obj.Free;
  end;
end;

function TGDBSearchGames(const AName, AApiKey: string; ADOSOnly: Boolean;
  AResults: TObjectList; out AError: string): Boolean;
var
  Obj: TJSONObject;
  Games: TJSONArray;
  Node: TJSONData;
  i: Integer;
  Hit: TTGDBHit;
  URL: string;
begin
  Result := False;
  AError := '';
  AResults.Clear;
  if Trim(AApiKey) = '' then
  begin
    AError := LangStr('LazDFend', 'DataReaderTGDBAPIKeyNotSet',
      'TheGamesDB API key is not set.');
    Exit;
  end;
  URL := TGDBApiBase + '/v1/Games/ByGameName?apikey=' + URLEncode(AApiKey) +
    '&name=' + URLEncode(AName) + '&page=1';
  if ADOSOnly then
    URL := URL + '&filter[platform]=1';
  if not HttpGetJSON(URL, Obj, AError) then Exit;
  try
    Node := Obj.FindPath('data.games');
    if Node is TJSONArray then Games := TJSONArray(Node) else Games := nil;
    if Games = nil then
    begin
      AError := LangStr('LazDFend', 'DataReaderNoGamesFound',
        'No games found.');
      Exit;
    end;
    for i := 0 to Games.Count - 1 do
    begin
      Hit := TTGDBHit.Create;
      Hit.Id := Games.Items[i].FindPath('id').AsInteger;
      if Games.Items[i].FindPath('game_title') <> nil then
        Hit.Title := Games.Items[i].FindPath('game_title').AsString;
      if Games.Items[i].FindPath('release_date') <> nil then
        Hit.ReleaseDate := Games.Items[i].FindPath('release_date').AsString;
      AResults.Add(Hit);
    end;
    Result := True;
  finally
    Obj.Free;
  end;
end;

function ImagePriority(const AType, ASide: string): Integer;
begin
  if SameText(AType, 'boxart') and SameText(ASide, 'front') then Result := 0
  else if SameText(AType, 'boxart') then Result := 1
  else if SameText(AType, 'fanart') then Result := 2
  else if SameText(AType, 'screenshot') then Result := 3
  else if SameText(AType, 'banner') then Result := 4
  else if SameText(AType, 'clearlogo') then Result := 5
  else if SameText(AType, 'titlescreen') then Result := 6
  else Result := 7;
end;

function TGDBGetDetails(AId: Integer; const AApiKey: string;
  out ADetails: TTGDBDetails; out AError: string): Boolean;
var
  Obj, ImgObj: TJSONObject;
  Game, Images, BaseURL, Arr: TJSONData;
  URL, Err, IdsCsv, Base: string;
  i, j, Prio: Integer;
  PrioList: TStringList;
begin
  Result := False;
  AError := '';
  FillChar(ADetails, SizeOf(ADetails), 0);
  ADetails.ImageURLs := TStringList.Create;
  if Trim(AApiKey) = '' then
  begin
    AError := LangStr('LazDFend', 'DataReaderTGDBAPIKeyNotSet',
      'TheGamesDB API key is not set.');
    Exit;
  end;

  URL := TGDBApiBase + '/v1/Games/ByGameID?apikey=' + URLEncode(AApiKey) +
    '&id=' + IntToStr(AId) +
    '&fields=publishers,genres,overview,players&include=boxart,platform';
  if not HttpGetJSON(URL, Obj, AError) then Exit;
  try
    Game := Obj.FindPath('data.games[0]');
    if Game = nil then
    begin
      AError := Format(LangStr('LazDFend', 'DataReaderGameNotFoundId',
        'Game not found (id %s).'), [IntToStr(AId)]);
      Exit;
    end;
    if Game.FindPath('game_title') <> nil then
      ADetails.Title := Game.FindPath('game_title').AsString;
    if Game.FindPath('release_date') <> nil then
      ADetails.Year := Copy(Game.FindPath('release_date').AsString, 1, 4);
    if Game.FindPath('overview') <> nil then
      ADetails.Overview := Game.FindPath('overview').AsString;

    IdsCsv := JsonIdsToCsv(Game.FindPath('genres'));
    ADetails.Genre := ResolveNames(AApiKey, 'v1/Genres/ByGenreID', 'genres', IdsCsv, Err);
    IdsCsv := JsonIdsToCsv(Game.FindPath('developers'));
    ADetails.Developer := ResolveNames(AApiKey, 'v1/Developers/ByDeveloperID', 'developers', IdsCsv, Err);
    IdsCsv := JsonIdsToCsv(Game.FindPath('publishers'));
    ADetails.Publisher := ResolveNames(AApiKey, 'v1/Publishers/ByPublisherID', 'publishers', IdsCsv, Err);
  finally
    Obj.Free;
  end;

  { images }
  URL := TGDBApiBase + '/v1/Games/Images?apikey=' + URLEncode(AApiKey) +
    '&games_id=' + IntToStr(AId);
  if HttpGetJSON(URL, ImgObj, Err) then
  try
    BaseURL := ImgObj.FindPath('data.base_url.original');
    if BaseURL <> nil then Base := BaseURL.AsString;
    Arr := ImgObj.FindPath('data.images.' + IntToStr(AId));
    if Arr is TJSONArray then
    begin
      PrioList := TStringList.Create;
      try
        for i := 0 to Arr.Count - 1 do
        begin
          if (Arr.Items[i].FindPath('filename') = nil) then Continue;
          Prio := 7;
          if Arr.Items[i].FindPath('type') <> nil then
            Prio := ImagePriority(Arr.Items[i].FindPath('type').AsString,
              '');
          if (Arr.Items[i].FindPath('type') <> nil) and
             SameText(Arr.Items[i].FindPath('type').AsString, 'boxart') and
             (Arr.Items[i].FindPath('side') <> nil) then
            Prio := ImagePriority('boxart',
              Arr.Items[i].FindPath('side').AsString);
          PrioList.AddObject(Format('%.2d|%s', [Prio,
            Base + Arr.Items[i].FindPath('filename').AsString]), nil);
        end;
        PrioList.Sort;
        for j := 0 to PrioList.Count - 1 do
        begin
          { strip prefix "NN|" }
          ADetails.ImageURLs.Add(Copy(PrioList[j], 4, MaxInt));
        end;
      finally
        PrioList.Free;
      end;
    end;
  finally
    ImgObj.Free;
  end;

  Result := True;
end;

function TGDBDownloadFile(const AURL, ADestFile: string;
  out AError: string): Boolean;
var
  Client: TFPHTTPClient;
  Content: string;
  FS: TFileStream;
begin
  Result := False;
  AError := '';
  EnsureSSL3;
  Client := TFPHTTPClient.Create(nil);
  try
    Client.AddHeader('User-Agent', 'LazDFend/1.0');
    Client.ConnectTimeout := 15000;
    Client.IOTimeout := 60000;
    { GitHub release asset URLs redirect to the storage host. }
    Client.AllowRedirect := True;
    try
      Content := Client.Get(AURL);
    except
      on E: Exception do
      begin
        AError := E.Message;
        Exit;
      end;
    end;
    try
      FS := TFileStream.Create(ADestFile, fmCreate);
      try
        if Length(Content) > 0 then
          FS.WriteBuffer(Content[1], Length(Content));
      finally
        FS.Free;
      end;
    except
      on E: Exception do
      begin
        AError := E.Message;
        Exit;
      end;
    end;
    Result := True;
  finally
    Client.Free;
  end;
end;

end.
