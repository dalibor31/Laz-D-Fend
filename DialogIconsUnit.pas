unit DialogIconsUnit;

{ UI ikonice iz IconSets/<IconSet> - pandan oracle UserIconLoader
  (D-Fend/IconLoaderUnit.pas), u minijaturi: samo ucitavanje GIF/PNG
  fajlova iz aktivnog seta i dodjela Glyph-a dugmadima po formama.
  Classic set kod oraclea nema fajlove (ugradjene ikone) -> kod nas
  bez glyphova. Imena fajlova prate Modern Icons.ini ([Dialogs]/[Main]). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Graphics, Buttons, PrgSetupUnit;

function IconSetImageFile(const AGif: string): string;
function LoadDialogIconBitmap(const AGif: string): TBitmap;
procedure SetBtnGlyph(B: TBitBtn; const AGif: string);
{ 0=update checksum+continue, 1=cancel/keep, 2=turn off for profile }
function ConfirmChecksumMismatch(const AFilePath: string): Integer;

implementation

uses Dialogs, Controls;

function IconSetImageFile(const AGif: string): string;
begin
  Result := '';
  if (PrgSetup = nil) or (Trim(PrgSetup.IconSet) = '') or
     SameText(Trim(PrgSetup.IconSet), 'Classic') then Exit;
  Result := FindProgramDir + 'IconSets' + PathDelim + Trim(PrgSetup.IconSet) +
    PathDelim + AGif;
  if not FileExists(Result) then Result := '';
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
    Result := TBitmap.Create;
    Result.SetSize(Pic.Width, Pic.Height);
    Result.Canvas.Draw(0, 0, Pic.Graphic);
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
