unit LinkFileUnit;

{ Link menus and edit dialog - counterpart of oracle LinkFileUnit.pas +
  LinkFileEditFormUnit (simplified, forms in code):
  - WWW links of a profile (fixed 9 name/link pairs)
  - SearchGame links from Settings/SearchLinks.txt
    (fallback: SearchLinks.txt in the program root)
  Items: Tag 1 = link (Hint = URL), Tag 2 = Edit links...
  The first item optionally gets the Ctrl+W shortcut (as in oracle). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, Menus;

function LinkMaskAmp(const S: string): string;
function LinkUnmaskAmp(const S: string): string;
{ Display name for a link: the given name, otherwise the URL without http(s):// }
function LinkDisplayName(const AName, ALink: string): string;
{ Loads link pairs from a file (Settings override, then program root) }
procedure LoadLinkFile(const AFileNameOnly: string;
  ANames, ALinks: TStringList);
procedure SaveLinkFile(const AFileNameOnly: string;
  ANames, ALinks: TStringList);
procedure LoadSearchLinks(ANames, ALinks: TStringList);
procedure SaveSearchLinks(ANames, ALinks: TStringList);
{ Builds menu items: for each non-empty link an item (Tag 1,
  Hint=link), at the end a separator + Edit links... (Tag 2).
  AParent is cleared first. }
procedure RebuildLinkMenu(AParent: TMenuItem; ANames, ALinks: TStringList;
  AHandler: TNotifyEvent; AFirstShortcut: Boolean;
  const AEditCaption: string; const AEditGif: string);
{ Edit dialog for pairs; fixed mode: exactly 9 rows (WWW),
  variable: list + Add/Delete (SearchLinks). Returns True
  when the user confirmed (the lists are then updated). }
function EditLinksDialog(AOwner: TComponent; ANames, ALinks: TStringList;
  AFixed9: Boolean): Boolean;
{ Opens a link in the browser; the <GAMENAME> placeholder (case-insens.)
  is replaced with the URL-encoded game name (oracle OpenLink). }
function OpenLinkURL(const ALink, AGameName: string): Boolean;

implementation

uses
  PrgSetupUnit, LanguageSetupUnit, DialogIconsUnit, LclIntf;

function LinkMaskAmp(const S: string): string;
var
  J: Integer;
begin
  J := Pos('&', S);
  if J = 0 then
  begin
    Result := S;
    Exit;
  end;
  Result := Copy(S, 1, J - 1);
  for J := J to Length(S) do
    if S[J] = '&' then
      Result := Result + '&&'
    else
      Result := Result + S[J];
end;

function LinkUnmaskAmp(const S: string): string;
var
  i: Integer;
begin
  Result := '';
  i := 1;
  while i <= Length(S) do
  begin
    if S[i] = '&' then
    begin
      if i = Length(S) then
        Result := Result + ' '
      else if S[i + 1] = '&' then
      begin
        Result := Result + '&';
        Inc(i);
      end;
    end
    else
      Result := Result + S[i];
    Inc(i);
  end;
end;

function LinkDisplayName(const AName, ALink: string): string;
var
  U: string;
begin
  Result := Trim(AName);
  if Result <> '' then Exit;
  Result := Trim(ALink);
  U := UpperCase(Result);
  if Copy(U, 1, 8) = 'HTTPS://' then
    Result := Copy(Result, 9, MaxInt)
  else if Copy(U, 1, 7) = 'HTTP://' then
    Result := Copy(Result, 8, MaxInt);
end;

procedure LoadLinkFile(const AFileNameOnly: string;
  ANames, ALinks: TStringList);
var
  Path: string;
  Raw: TStringList;
  i, P: Integer;
  S: string;
begin
  ANames.Clear;
  ALinks.Clear;
  Path := FindProgramDir + 'Settings' + PathDelim + AFileNameOnly;
  if not FileExists(Path) then
    Path := FindProgramDir + AFileNameOnly;
  if not FileExists(Path) then Exit;
  Raw := TStringList.Create;
  try
    try
      Raw.LoadFromFile(Path);
    except
      Exit;
    end;
    for i := 0 to Raw.Count - 1 do
    begin
      S := Trim(Raw[i]);
      if S = '' then Continue;
      if (S = '-') or (S = '---') then
      begin
        ANames.Add('');
        ALinks.Add('');
        Continue;
      end;
      P := Pos(';', S);
      if P = 0 then Continue;
      ANames.Add(Trim(Copy(S, 1, P - 1)));
      ALinks.Add(Trim(Copy(S, P + 1, MaxInt)));
    end;
  finally
    Raw.Free;
  end;
end;

procedure SaveLinkFile(const AFileNameOnly: string;
  ANames, ALinks: TStringList);
var
  St: TStringList;
  i: Integer;
  Path: string;
begin
  St := TStringList.Create;
  try
    for i := 0 to ANames.Count - 1 do
      if Trim(ANames[i]) = '' then
        St.Add('---')
      else
        St.Add(ANames[i] + ';' + ALinks[i]);
    Path := FindProgramDir + 'Settings' + PathDelim + AFileNameOnly;
    ForceDirectories(ExtractFilePath(Path));
    try
      St.SaveToFile(Path);
    except
      ShowMessage(Format(LangStr('LazDFend', 'CouldNotSaveTheSearchLinksFile', 'Could not save the search links file:[13][10]%s'), [Path]));
    end;
  finally
    St.Free;
  end;
end;

procedure RebuildLinkMenu(AParent: TMenuItem; ANames, ALinks: TStringList;
  AHandler: TNotifyEvent; AFirstShortcut: Boolean;
  const AEditCaption: string; const AEditGif: string);
var
  i: Integer;
  M: TMenuItem;
  Bmp: Graphics.TBitmap;
  FirstDone: Boolean;

  function NewItem(const ACaption: string; ATag: Integer;
    const AGif: string): TMenuItem;
  begin
    Result := TMenuItem.Create(AParent);
    Result.Caption := ACaption;
    Result.Tag := ATag;
    Result.OnClick := AHandler;
    if AGif <> '' then
    begin
      Bmp := LoadDialogIconBitmap(AGif);
      if Bmp <> nil then
      begin
        Result.Bitmap.Assign(Bmp);
        Bmp.Free;
      end;
    end;
    AParent.Add(Result);
  end;

begin
  if AParent = nil then Exit;
  while AParent.Count > 0 do
    AParent.Items[0].Free;
  FirstDone := False;
  for i := 0 to ANames.Count - 1 do
  begin
    if (i >= ALinks.Count) or (Trim(ALinks[i]) = '') then
    begin
      if (i < ANames.Count) and (Trim(ANames[i]) = '') and
         (AParent.Count > 0) and
         (AParent.Items[AParent.Count - 1].Caption <> '-') then
        NewItem('-', 0, '');
      Continue;
    end;
    M := NewItem(LinkMaskAmp(LinkDisplayName(ANames[i], ALinks[i])), 1, '');
    M.Hint := ALinks[i];
    if AFirstShortcut and not FirstDone then
    begin
      M.ShortCut := ShortCut(Ord('W'), [ssCtrl]);
      FirstDone := True;
    end;
  end;
  if (AParent.Count > 0) and
     (AParent.Items[AParent.Count - 1].Caption <> '-') then
    NewItem('-', 0, '');
  NewItem(AEditCaption, 2, AEditGif);
end;

type
  TLinkEditForm = class(TForm)
  private
    FLst: TListBox;
    FEdN, FEdL: TEdit;
    FLoading: Boolean;
    procedure EditChanged(Sender: TObject);
  public
    Names, Links: TStringList;
    procedure BuildUI;
    procedure ReloadList;
    procedure AddClick(Sender: TObject);
    procedure DelClick(Sender: TObject);
    procedure ListClick(Sender: TObject);
    procedure OkClick(Sender: TObject);
  end;

procedure TLinkEditForm.ReloadList;
var
  j: Integer;
  SelN, SelL: string;
begin
  SelN := FEdN.Text;
  SelL := FEdL.Text;
  FLoading := True;
  try
    FLst.Items.BeginUpdate;
    try
      FLst.Items.Clear;
      for j := 0 to Names.Count - 1 do
        if Trim(Names[j]) = '' then
          FLst.Items.Add('-')
        else
          FLst.Items.Add(Names[j]);
    finally
      FLst.Items.EndUpdate;
    end;
    FEdN.Text := SelN;
    FEdL.Text := SelL;
  finally
    FLoading := False;
  end;
end;

procedure TLinkEditForm.EditChanged(Sender: TObject);
var
  Idx: Integer;
begin
  if FLoading then Exit;
  Idx := FLst.ItemIndex;
  if (Idx < 0) or (Idx >= Names.Count) or (Idx >= Links.Count) then Exit;
  Names[Idx] := Trim(FEdN.Text);
  Links[Idx] := Trim(FEdL.Text);
  if Idx < FLst.Items.Count then
    if Trim(Names[Idx]) = '' then
      FLst.Items[Idx] := '-'
    else
      FLst.Items[Idx] := Names[Idx];
end;

procedure TLinkEditForm.AddClick(Sender: TObject);
begin
  if (Trim(FEdN.Text) = '') and (Trim(FEdL.Text) = '') then Exit;
  Names.Add(Trim(FEdN.Text));
  Links.Add(Trim(FEdL.Text));
  FLoading := True;
  try
    FLst.Items.Add(LinkDisplayName(Names[Names.Count - 1],
      Links[Links.Count - 1]));
    FLst.ItemIndex := FLst.Items.Count - 1;
  finally
    FLoading := False;
  end;
end;

procedure TLinkEditForm.DelClick(Sender: TObject);
begin
  if FLst.ItemIndex < 0 then Exit;
  Names.Delete(FLst.ItemIndex);
  Links.Delete(FLst.ItemIndex);
  FLoading := True;
  try
    FEdN.Text := '';
    FEdL.Text := '';
  finally
    FLoading := False;
  end;
  ReloadList;
end;

procedure TLinkEditForm.ListClick(Sender: TObject);
begin
  if FLst.ItemIndex < 0 then Exit;
  if (FLst.ItemIndex >= Names.Count) or (FLst.ItemIndex >= Links.Count) then Exit;
  FLoading := True;
  try
    FEdN.Text := Names[FLst.ItemIndex];
    FEdL.Text := Links[FLst.ItemIndex];
  finally
    FLoading := False;
  end;
end;

procedure TLinkEditForm.OkClick(Sender: TObject);
begin
  EditChanged(Self);
  ModalResult := mrOk;
end;

procedure TLinkEditForm.BuildUI;
var
  Btn: TBitBtn;
begin
  Caption := LangStr('Menu', 'Profile.SearchGame.EditLinks', 'Edit links');
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  Width := 640;
  Height := 420;
  FLst := TListBox.Create(Self);
  FLst.Parent := Self;
  FLst.Left := 12;
  FLst.Top := 12;
  FLst.Width := 300;
  FLst.Height := 300;
  FLst.OnClick := @ListClick;
  FEdN := TEdit.Create(Self);
  FEdN.Parent := Self;
  FEdN.Left := 324;
  FEdN.Top := 12;
  FEdN.Width := 300;
  FEdN.Height := 26;
  FEdN.OnChange := @EditChanged;
  FEdL := TEdit.Create(Self);
  FEdL.Parent := Self;
  FEdL.Left := 324;
  FEdL.Top := 46;
  FEdL.Width := 300;
  FEdL.Height := 26;
  FEdL.OnChange := @EditChanged;
  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 324;
  Btn.Top := 80;
  Btn.Width := 140;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Add', 'Add');
  Btn.OnClick := @AddClick;
  SetBtnGlyph(Btn, 'add.gif');
  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 472;
  Btn.Top := 80;
  Btn.Width := 140;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Delete', 'Delete');
  Btn.OnClick := @DelClick;
  SetBtnGlyph(Btn, 'delete.gif');
  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 420;
  Btn.Top := 352;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'OK', 'OK');
  Btn.OnClick := @OkClick;
  Btn.ModalResult := mrOk;
  SetBtnGlyph(Btn, 'accept.gif');
  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 528;
  Btn.Top := 352;
  Btn.Width := 100;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Cancel', 'Cancel');
  Btn.ModalResult := mrCancel;
  SetBtnGlyph(Btn, 'door_in.gif');
  ReloadList;
end;

function EditLinksDialog(AOwner: TComponent; ANames, ALinks: TStringList;
  AFixed9: Boolean): Boolean;

  { Form with 9 fixed rows (profile WWW links) }
  function EditFixed9: Boolean;
  var
    F: TForm;
    EdN, EdL: array[1..9] of TEdit;
    Lbl: TLabel;
    Btn: TBitBtn;
    i: Integer;
  begin
    Result := False;
    F := TForm.Create(AOwner);
    try
      F.Caption := LangStr('Menu', 'Profile.SearchGame.EditLinks', 'Edit links');
      F.BorderStyle := bsDialog;
      F.Position := poScreenCenter;
      F.Width := 660;
      F.Height := 420;
      Lbl := TLabel.Create(F);
      Lbl.Parent := F;
      Lbl.Left := 12;
      Lbl.Top := 12;
      Lbl.Caption := LangStr('ProfileEditorForm', 'Mounting.Label', 'Name');
      Lbl := TLabel.Create(F);
      Lbl.Parent := F;
      Lbl.Left := 200;
      Lbl.Top := 12;
      Lbl.Caption := LangStr('UpdateCheck', 'UpdateURL', 'URL');
      for i := 1 to 9 do
      begin
        EdN[i] := TEdit.Create(F);
        EdN[i].Parent := F;
        EdN[i].Left := 12;
        EdN[i].Top := 36 + (i - 1) * 30;
        EdN[i].Width := 180;
        EdN[i].Height := 26;
        if i - 1 < ANames.Count then EdN[i].Text := ANames[i - 1];
        EdL[i] := TEdit.Create(F);
        EdL[i].Parent := F;
        EdL[i].Left := 200;
        EdL[i].Top := 36 + (i - 1) * 30;
        EdL[i].Width := 440;
        EdL[i].Height := 26;
        if i - 1 < ALinks.Count then EdL[i].Text := ALinks[i - 1];
      end;
      Btn := TBitBtn.Create(F);
      Btn.Parent := F;
      Btn.Left := 424;
      Btn.Top := 332;
      Btn.Width := 100;
      Btn.Height := 30;
      Btn.Caption := LangStr('Global', 'OK', 'OK');
      Btn.ModalResult := mrOk;
      SetBtnGlyph(Btn, 'accept.gif');
      Btn := TBitBtn.Create(F);
      Btn.Parent := F;
      Btn.Left := 540;
      Btn.Top := 332;
      Btn.Width := 100;
      Btn.Height := 30;
      Btn.Caption := LangStr('Global', 'Cancel', 'Cancel');
      Btn.ModalResult := mrCancel;
      SetBtnGlyph(Btn, 'door_in.gif');
      if F.ShowModal <> mrOk then Exit;
      ANames.Clear;
      ALinks.Clear;
      for i := 1 to 9 do
      begin
        ANames.Add(Trim(EdN[i].Text));
        ALinks.Add(Trim(EdL[i].Text));
      end;
      Result := True;
    finally
      F.Free;
    end;
  end;

  { Variable list (SearchLinks) }
  function EditVariable: Boolean;
  var
    F: TLinkEditForm;
    TmpN, TmpL: TStringList;
  begin
    Result := False;
    TmpN := TStringList.Create;
    TmpL := TStringList.Create;
    try
      TmpN.Assign(ANames);
      TmpL.Assign(ALinks);
      F := TLinkEditForm.Create(AOwner);
      try
        F.Names := TmpN;
        F.Links := TmpL;
        F.BuildUI;
        Result := (F.ShowModal = mrOk);
      finally
        F.Free;
      end;
      if Result then
      begin
        ANames.Clear;
        ALinks.Clear;
        ANames.Assign(TmpN);
        ALinks.Assign(TmpL);
      end;
    finally
      TmpL.Free;
      TmpN.Free;
    end;
  end;

begin
  if AFixed9 then
    Result := EditFixed9
  else
    Result := EditVariable;
end;

function OpenLinkURL(const ALink, AGameName: string): Boolean;
var
  S, U, Enc: string;
  i, P: Integer;
  Src: UTF8String;
begin
  Result := False;
  S := Trim(ALink);
  if S = '' then Exit;
  Src := UTF8String(AGameName);
  Enc := '';
  for i := 1 to Length(Src) do
  begin
    if Src[i] in ['A'..'Z', 'a'..'z', '0'..'9'] then
      Enc := Enc + Src[i]
    else
      Enc := Enc + '%' + IntToHex(Ord(Src[i]), 2);
  end;
  P := Pos(UpperCase('<GAMENAME>'), UpperCase(S));
  if P > 0 then
    S := Copy(S, 1, P - 1) + Enc + Copy(S, P + Length('<GAMENAME>'), MaxInt);
  if (Copy(UpperCase(S), 1, 7) <> 'HTTP://') and
     (Copy(UpperCase(S), 1, 8) <> 'HTTPS://') then
    S := 'http://' + S;
  U := S;
  Result := OpenURL(U);
end;


procedure LoadSearchLinks(ANames, ALinks: TStringList);
begin
  LoadLinkFile('SearchLinks.txt', ANames, ALinks);
end;

procedure SaveSearchLinks(ANames, ALinks: TStringList);
begin
  SaveLinkFile('SearchLinks.txt', ANames, ALinks);
end;

end.
