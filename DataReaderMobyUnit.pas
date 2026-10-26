unit DataReaderMobyUnit;

{ MobyGames API citač podataka o igrama - pandan oracle
  DataReaderMobyUnit.pas, ali protiv aktuelnog API-ja
  (api.mobygames.com/v1, JSON, obavezan api_key).
  Oracleov config-driven HTML scraper (DataReader*.xml configi,
  stari mobygames.com markup) danas ne radi na novom sajtu.

  Endpointi:
    GET /v1/games?api_key&title&format=normal&limit=25[&platform=2]
      (platforma 2 = DOS; normal format nosi title/description/
       genres/platforms/sample_cover/sample_screenshots - bez kompanija)
    GET /v1/games/{id}/platforms/{platformId}
      (releases[].companies[]: Developed by / Published by)
    GET /v1/games/{id}/platforms/{platformId}/covers
      (complete media library, samo uz ACompleteLibrary)

  Free tier je ~1 zahtjev/s, pa se pozivi trotluju (MobyThrottle).
  Vlasnistvo: TMobyHit posjeduje Details.ImageURLs; MobyGetDetails
  vraca record koji dijeli istu listu (pozivalac je NE oslobadja),
  isto kao TGDB putanja u formi. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Contnrs;

type
  TMobyDetails = record
    Title: string;
    Genre: string;
    Developer: string;
    Publisher: string;
    Year: string;
    Overview: string;
    ImageURLs: TStringList; // sample_cover, pa sample_screenshots, pa covers
    PreviewURL: string;     // thumbnail sample_cover ili prvog screenshota
  end;

  TMobyHit = class(TObject)
  public
    Id: Integer;
    Title: string;
    ReleaseDate: string;
    Details: TMobyDetails; // iz format=normal pretrage (bez kompanija)
    PlatformId: Integer;   // DOS (2) ako postoji, inace prva platforma
    constructor Create;
    destructor Destroy; override;
  end;

function MobySearchGames(const AName, AApiKey: string; ADOSOnly: Boolean;
  AResults: TObjectList; out AError: string): Boolean;
function MobyGetDetails(AHit: TMobyHit; const AApiKey: string;
  ACompleteLibrary: Boolean; out ADetails: TMobyDetails;
  out AError: string): Boolean;
{ Čisti parseri (bez mreze) - testabilni harnessom }
function MobyParseSearchJSON(const AJson: string; AResults: TObjectList;
  out AError: string): Boolean;
function MobyParsePlatformJSON(const AJson: string;
  out ADeveloper, APublisher: string): Boolean;

implementation

uses
  fphttpclient, fpjson, jsonparser
{$IFDEF UNIX}
  , openssl, opensslsockets
{$ELSE}
  , opensslsockets
{$ENDIF}
  ;

const
  MobyApiBase = 'https://api.mobygames.com/v1';
  MobyPlatformDOS = 2;

var
  GSSLInitDone: Boolean = False;
  GLastCallTick: QWord = 0;

procedure EnsureSSL3;
begin
  if GSSLInitDone then Exit;
  GSSLInitDone := True;
{$IFDEF UNIX}
  openssl.DLLVersions[19] := '.3';
{$ENDIF}
end;

procedure MobyThrottle;
var
  NowTick, Elapsed: QWord;
begin
  NowTick := GetTickCount64;
  if GLastCallTick <> 0 then
  begin
    Elapsed := NowTick - GLastCallTick;
    if Elapsed < 1100 then
      Sleep(1100 - Elapsed);
  end;
  GLastCallTick := GetTickCount64;
end;

function AsJSONObjectSafe(const N: TJSONData): TJSONObject;
begin
  if N is TJSONObject then Result := TJSONObject(N) else Result := nil;
end;

function AsJSONArray(const N: TJSONData): TJSONArray;
begin
  if N is TJSONArray then Result := TJSONArray(N) else Result := nil;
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
  MobyThrottle;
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
      AError := 'Invalid JSON response: ' + E.Message;
      Exit;
    end;
  end;
  if not (Data is TJSONObject) then
  begin
    AError := 'Invalid JSON response (not an object).';
    Data.Free;
    Exit;
  end;
  AObj := TJSONObject(Data);
  Result := True;
end;

{ TMobyHit }

constructor TMobyHit.Create;
begin
  inherited Create;
  Id := 0;
  Title := '';
  ReleaseDate := '';
  FillChar(Details, SizeOf(Details), 0);
  Details.ImageURLs := TStringList.Create;
  PlatformId := 0;
end;

destructor TMobyHit.Destroy;
begin
  Details.ImageURLs.Free;
  inherited Destroy;
end;

function JsonStr(const AObj: TJSONData; const APath: string): string;
var
  Node: TJSONData;
begin
  Result := '';
  if AObj = nil then Exit;
  Node := AObj.FindPath(APath);
  if Node <> nil then
    Result := Node.AsString;
end;

function MobyParseSearchJSON(const AJson: string; AResults: TObjectList;
  out AError: string): Boolean;
var
  Obj: TJSONObject;
  Games, Genres, Platforms, Shots: TJSONArray;
  Data, Item, Node: TJSONData;
  Hit: TMobyHit;
  i, gi: Integer;
  BasicGenres, AllGenres, S: string;
  PlatId: Integer;
begin
  Result := False;
  AError := '';
  AResults.Clear;
  try
    Data := GetJSON(AJson);
  except
    on E: Exception do
    begin
      AError := 'Invalid JSON response: ' + E.Message;
      Exit;
    end;
  end;
  if not (Data is TJSONObject) then
  begin
    AError := 'Invalid JSON response (not an object).';
    Data.Free;
    Exit;
  end;
  Obj := TJSONObject(Data);
  try
    Games := AsJSONArray(Obj.FindPath('games'));
    if Games = nil then
    begin
      AError := 'No games found.';
      Exit;
    end;
    for i := 0 to Games.Count - 1 do
    begin
      Item := Games.Items[i];
      Hit := TMobyHit.Create;
      try
        Node := Item.FindPath('game_id');
        if Node <> nil then Hit.Id := Node.AsInteger;
        Hit.Title := JsonStr(Item, 'title');
        Hit.Details.Title := Hit.Title;
        Hit.Details.Overview := JsonStr(Item, 'description');

        { Zanrovi: samo 'Basic Genres' kategorija (ostale su
          perspective/setting/... kao kod TGDB-a ne zelimo sve) }
        BasicGenres := '';
        AllGenres := '';
        Genres := AsJSONArray(Item.FindPath('genres'));
        if Genres <> nil then
          for gi := 0 to Genres.Count - 1 do
          begin
            Node := Genres.Items[gi];
            S := JsonStr(Node, 'genre_name');
            if S = '' then Continue;
            if AllGenres <> '' then AllGenres := AllGenres + ', ';
            AllGenres := AllGenres + S;
            if SameText(JsonStr(Node, 'genre_category'), 'Basic Genres') then
            begin
              if BasicGenres <> '' then BasicGenres := BasicGenres + ', ';
              BasicGenres := BasicGenres + S;
            end;
          end;
        if BasicGenres <> '' then
          Hit.Details.Genre := BasicGenres
        else
          Hit.Details.Genre := AllGenres;

        { Platforma: DOS (2) ako postoji, inace prva; godina iz nje }
        Hit.PlatformId := 0;
        Platforms := AsJSONArray(Item.FindPath('platforms'));
        if Platforms <> nil then
          for gi := 0 to Platforms.Count - 1 do
          begin
            Node := Platforms.Items[gi];
            PlatId := 0;
            if Node.FindPath('platform_id') <> nil then
              PlatId := Node.FindPath('platform_id').AsInteger;
            if (Hit.PlatformId = 0) or (PlatId = MobyPlatformDOS) then
            begin
              Hit.PlatformId := PlatId;
              Hit.ReleaseDate := JsonStr(Node, 'first_release_date');
              if PlatId = MobyPlatformDOS then Break;
            end;
          end;
        Hit.Details.Year := Copy(Hit.ReleaseDate, 1, 4);

        { Slike: sample cover pa screenshotovi; preview = cover thumb }
        Node := Item.FindPath('sample_cover');
        if Node <> nil then
        begin
          S := JsonStr(Node, 'image');
          if S <> '' then Hit.Details.ImageURLs.Add(S);
          Hit.Details.PreviewURL := JsonStr(Node, 'thumbnail_image');
        end;
        Shots := AsJSONArray(Item.FindPath('sample_screenshots'));
        if Shots <> nil then
          for gi := 0 to Shots.Count - 1 do
          begin
            Node := Shots.Items[gi];
            S := JsonStr(Node, 'image');
            if S = '' then Continue;
            Hit.Details.ImageURLs.Add(S);
            if Hit.Details.PreviewURL = '' then
              Hit.Details.PreviewURL := JsonStr(Node, 'thumbnail_image');
          end;
      except
        Hit.Free;
        raise;
      end;
      AResults.Add(Hit);
    end;
    Result := True;
  finally
    Obj.Free;
  end;
end;

function MobyParsePlatformJSON(const AJson: string;
  out ADeveloper, APublisher: string): Boolean;
var
  Obj: TJSONObject;
  Releases, Companies: TJSONArray;
  Rel, Comp: TJSONData;
  Devs, Pubs: TStringList;
  Role, Name: string;
  i, j: Integer;

  procedure AddUnique(L: TStringList; const S: string);
  begin
    if (S <> '') and (L.IndexOf(S) < 0) then L.Add(S);
  end;

begin
  Result := False;
  ADeveloper := '';
  APublisher := '';
  try
    Obj := AsJSONObjectSafe(GetJSON(AJson));
  except
    Exit;
  end;
  if Obj = nil then Exit;
  try
    Releases := AsJSONArray(Obj.FindPath('releases'));
    if Releases = nil then Exit;
    Devs := TStringList.Create;
    Pubs := TStringList.Create;
    try
      for i := 0 to Releases.Count - 1 do
      begin
        Rel := Releases.Items[i];
        Companies := AsJSONArray(Rel.FindPath('companies'));
        if Companies = nil then Continue;
        for j := 0 to Companies.Count - 1 do
        begin
          Comp := Companies.Items[j];
          Role := LowerCase(JsonStr(Comp, 'role'));
          Name := JsonStr(Comp, 'company_name');
          if Name = '' then Continue;
          if Pos('develop', Role) > 0 then
            AddUnique(Devs, Name)
          else if Pos('publish', Role) > 0 then
            AddUnique(Pubs, Name);
        end;
      end;
      ADeveloper := StringReplace(Devs.Text, #10, ', ', [rfReplaceAll]);
      ADeveloper := StringReplace(ADeveloper, #13, '', [rfReplaceAll]);
      while (Length(ADeveloper) > 0) and
            (ADeveloper[Length(ADeveloper)] in [',', ' ']) do
        Delete(ADeveloper, Length(ADeveloper), 1);
      APublisher := StringReplace(Pubs.Text, #10, ', ', [rfReplaceAll]);
      APublisher := StringReplace(APublisher, #13, '', [rfReplaceAll]);
      while (Length(APublisher) > 0) and
            (APublisher[Length(APublisher)] in [',', ' ']) do
        Delete(APublisher, Length(APublisher), 1);
    finally
      Devs.Free;
      Pubs.Free;
    end;
    Result := True;
  finally
    Obj.Free;
  end;
end;

function MobySearchGames(const AName, AApiKey: string; ADOSOnly: Boolean;
  AResults: TObjectList; out AError: string): Boolean;
var
  Obj: TJSONObject;
  URL, Body: string;
begin
  Result := False;
  AError := '';
  AResults.Clear;
  if Trim(AApiKey) = '' then
  begin
    AError := 'MobyGames API key is not set.';
    Exit;
  end;
  URL := MobyApiBase + '/games?api_key=' + URLEncode(AApiKey) +
    '&title=' + URLEncode(AName) + '&format=normal&limit=25';
  if ADOSOnly then
    URL := URL + '&platform=' + IntToStr(MobyPlatformDOS);
  if not HttpGetJSON(URL, Obj, AError) then Exit;
  try
    Body := Obj.AsJSON;
  finally
    Obj.Free;
  end;
  Result := MobyParseSearchJSON(Body, AResults, AError);
end;

function MobyGetDetails(AHit: TMobyHit; const AApiKey: string;
  ACompleteLibrary: Boolean; out ADetails: TMobyDetails;
  out AError: string): Boolean;
var
  Obj: TJSONObject;
  CoverGroups, Covers: TJSONArray;
  Group, Cover: TJSONData;
  Err, Dev, Pub, S: string;
  gi, ci, li: Integer;
  Found: Boolean;
begin
  Result := False;
  AError := '';
  FillChar(ADetails, SizeOf(ADetails), 0);
  ADetails.ImageURLs := nil;
  if AHit = nil then
  begin
    AError := 'No game selected.';
    Exit;
  end;

  { Kompanije (Developed/Published by) - enrich, neuspjeh nije fatalan }
  if AHit.PlatformId > 0 then
  begin
    if HttpGetJSON(MobyApiBase + '/games/' + IntToStr(AHit.Id) +
        '/platforms/' + IntToStr(AHit.PlatformId) + '?api_key=' +
        URLEncode(AApiKey), Obj, Err) then
    begin
      try
        if MobyParsePlatformJSON(Obj.AsJSON, Dev, Pub) then
        begin
          AHit.Details.Developer := Dev;
          AHit.Details.Publisher := Pub;
        end;
      finally
        Obj.Free;
      end;
    end;
  end;

  { Complete media library: cover grupe izabrane platforme }
  if ACompleteLibrary and (AHit.PlatformId > 0) then
  begin
    if HttpGetJSON(MobyApiBase + '/games/' + IntToStr(AHit.Id) +
        '/platforms/' + IntToStr(AHit.PlatformId) +
        '/covers?api_key=' + URLEncode(AApiKey), Obj, Err) then
    begin
      try
        CoverGroups := AsJSONArray(Obj.FindPath('cover_groups'));
        if CoverGroups <> nil then
          for gi := 0 to CoverGroups.Count - 1 do
          begin
            Group := CoverGroups.Items[gi];
            Covers := AsJSONArray(Group.FindPath('covers'));
            if Covers = nil then Continue;
            for ci := 0 to Covers.Count - 1 do
            begin
              Cover := Covers.Items[ci];
              S := JsonStr(Cover, 'image');
              if S = '' then Continue;
              Found := False;
              for li := 0 to AHit.Details.ImageURLs.Count - 1 do
                if AHit.Details.ImageURLs[li] = S then
                begin
                  Found := True;
                  Break;
                end;
              if not Found then
                AHit.Details.ImageURLs.Add(S);
            end;
          end;
      finally
        Obj.Free;
      end;
    end;
  end;

  ADetails := AHit.Details;
  Result := True;
end;

end.
