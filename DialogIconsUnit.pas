unit DialogIconsUnit;

{ UI ikonice iz IconSets/<IconSet> - pandan oracle UserIconLoader
  (D-Fend/IconLoaderUnit.pas), u minijaturi: samo ucitavanje GIF/PNG
  fajlova iz aktivnog seta i dodjela Glyph-a dugmadima po formama.
  Imena fajlova prate Modern Icons.ini ([Dialogs]/[Main]).
  Classic set kod oraclea nema fajlove vec ugradjene ikone u exe-u;
  kod nas se za Classic koriste Modern fajlovi istog imena (fallback,
  vidi IconSetImageFile) da dugmad ne bi ostala bez ikonica.
  Slot 17 (DOSBox) je kod oraclea ugradjena dosbox.ico iz IconLibrary. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, Buttons, PrgSetupUnit;

function IconSetImageFile(const AGif: string): string;
function LoadDialogIconBitmap(const AGif: string): TBitmap;
procedure SetBtnGlyph(B: TBitBtn; const AGif: string);
{ 0=update checksum+continue, 1=cancel/keep, 2=turn off for profile }
function ConfirmChecksumMismatch(const AFilePath: string): Integer;

implementation

uses Dialogs, Controls;

function IconSetImageFile(const AGif: string): string;
var
  SetName: string;
begin
  Result := '';
  if PrgSetup = nil then Exit;
  SetName := Trim(PrgSetup.IconSet);
  if SetName = '' then SetName := 'Modern'; // oracle LoadIcons default
  Result := FindProgramDir + 'IconSets' + PathDelim + SetName +
    PathDelim + AGif;
  if FileExists(Result) then Exit;
  if SameText(SetName, 'Classic') then
  begin
    // Classic kod oraclea = ugradjene ikone; mi nemamo te glyphove,
    // pa se koriste Modern fajlovi istog imena umjesto praznih dugmadi
    Result := FindProgramDir + 'IconSets' + PathDelim + 'Modern' +
      PathDelim + AGif;
    if FileExists(Result) then Exit;
  end;
  if SameText(AGif, 'dosbox.gif') then
  begin
    // [Main] slot 17 je kod oraclea ugradjena ikona (IconLibrary/dosbox.ico)
    Result := FindProgramDir + 'IconLibrary' + PathDelim + 'dosbox.ico';
    if FileExists(Result) then Exit;
  end;
  Result := '';
end;

function LoadDialogIconBitmap(const AGif: string): TBitmap;
var
  F: string;
  Pic: TPicture;
begin
  Result := nil;
  F := IconSetImageFile(AGif);
  if F = '' then Exit;
  Pic := TPicture.Create;
  try
    try
      Pic.LoadFromFile(F);
    except
      Exit;
    end;
    if Pic.Graphic = nil then Exit;
    { .ico: izaberi 16px sloj umjesto skaliranja najveceg (256px bi
      pri smanjenju dao pruge/moar) }
    if Pic.Graphic is TCustomIcon then
      TCustomIcon(Pic.Graphic).Current :=
        TCustomIcon(Pic.Graphic).GetBestIndexForSize(Size(16, 16));
    Result := TBitmap.Create;
    if (Pic.Width > 16) or (Pic.Height > 16) then
    begin
      { npr. dosbox.ico ima 256x256 sloj; meni/dugme ikonice su 16px }
      Result.SetSize(16, 16);
      Result.Canvas.Brush.Style := bsClear;
      Result.Canvas.StretchDraw(Rect(0, 0, 16, 16), Pic.Graphic);
    end
    else
    begin
      Result.SetSize(Pic.Width, Pic.Height);
      Result.Canvas.Draw(0, 0, Pic.Graphic);
    end;
    { Canvas.Draw pravi masku providnosti; widgeti je koriste samo
      uz Transparent=True (inace providni pikseli ostaju crni kvadrat) }
    Result.Transparent := True;
  finally
    Pic.Free;
  end;
end;

procedure SetBtnGlyph(B: TBitBtn; const AGif: string);
var
  Bmp: TBitmap;
begin
  if B = nil then Exit;
  Bmp := LoadDialogIconBitmap(AGif);
  if Bmp = nil then Exit;
  try
    B.Glyph.Assign(Bmp);
    B.Layout := blGlyphLeft;
    B.Spacing := 4;
  finally
    Bmp.Free;
  end;
end;

function ConfirmChecksumMismatch(const AFilePath: string): Integer;
var
  R: LongInt;
begin
  R := MessageDlg('Checksum error',
    'The checksum of ' + AFilePath + ' does not match with the checksum ' +
    'stored in this profile.' + LineEnding + LineEnding +
    'If this profile was imported it could be made for some other game ' +
    'and should not be used with this game.' + LineEnding + LineEnding +
    'Yes = update the stored checksum and continue' + LineEnding +
    'No = cancel' + LineEnding +
    'Abort = disable checksums for this profile',
    mtWarning, [mbYes, mbNo, mbAbort], 0);
  case R of
    mrYes: Result := 0;
    mrAbort: Result := 2;
  else
    Result := 1;
  end;
end;

end.
