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
  Classes, SysUtils, Types, Graphics, Buttons, Controls, PrgSetupUnit;

function IconSetImageFile(const AGif: string): string;
function LoadDialogIconBitmap(const AGif: string): TBitmap;
{ Ucitaj fajl (gif/png/bmp/jpg preko FPImage sa pravom providnoscu,
  ostalo preko TPicture) u bitmapu; ALtrBox = letterbox u AMaxW x AMaxH,
  inace se veca slika smanjuje na AMaxW x AMaxH }
function LoadBitmapFromFile(const AFile: string; AMaxW, AMaxH: Integer;
  ALtrBox: Boolean): TBitmap;
procedure SetBtnGlyph(B: TBitBtn; const AGif: string);
{ Dodaj bitmapu u imagelist sa ispravnom providnoscu: maska se gradi
  iz alpha kanala izvornog fajla (FPImage dekodiranje za gif/png/bmp/jpg,
  IntfImage inace); AddMasked(clNone) providnost gubi. Vraca index. }
function AddIconToImageList(IL: TImageList; Bmp: TBitmap;
  const AFile: string): Integer;
{ 0=update checksum+continue, 1=cancel/keep, 2=turn off for profile }
function ConfirmChecksumMismatch(const AFilePath: string): Integer;

implementation

uses Dialogs, IntfGraphics, FPImage, fpreadgif, fpreadpng, fpreadbmp,
  fpreadjpeg;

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
    // [Main] slot 17 je kod oraclea ugradjena ikona; nas 16x16 sloj
    // izveden iz dosbox.ico je pouzdaniji od LCL icon selekcije
    Result := FindProgramDir + 'IconLibrary' + PathDelim + 'dosbox16.png';
    if FileExists(Result) then Exit;
    Result := FindProgramDir + 'IconLibrary' + PathDelim + 'dosbox.ico';
    if FileExists(Result) then Exit;
  end;
  Result := '';
end;

function LoadBitmapFromFile(const AFile: string; AMaxW, AMaxH: Integer;
  ALtrBox: Boolean): TBitmap;
var
  FPImg: TFPCustomImage = nil;
  Reader: TFPCustomImageReader = nil;
  Pic: TPicture = nil;
  OutImg: TLazIntfImage;
  Ext: string;
  SrcW, SrcH, OutW, OutH, DW, DH, X0, Y0, x, y, SX, SY: Integer;
  Scale: Double;
begin
  Result := nil;
  if (AFile = '') or (not FileExists(AFile)) then Exit;
  Ext := LowerCase(ExtractFileExt(AFile));
  if (Ext = '.gif') or (Ext = '.png') or (Ext = '.bmp') or
     (Ext = '.jpg') or (Ext = '.jpeg') then
  begin
    if Ext = '.gif' then Reader := TFPReaderGIF.Create
    else if Ext = '.png' then Reader := TFPReaderPNG.Create
    else if Ext = '.bmp' then Reader := TFPReaderBMP.Create
    else Reader := TFPReaderJPEG.Create;
    FPImg := TFPMemoryImage.Create(0, 0);
    try
      try
        FPImg.LoadFromFile(AFile, Reader);
      except
        FreeAndNil(FPImg);
      end;
    finally
      Reader.Free;
    end;
    if FPImg = nil then Exit;
  end
  else
  begin
    Pic := TPicture.Create;
    try
      try
        Pic.LoadFromFile(AFile);
      except
        Exit;
      end;
      if Pic.Graphic = nil then Exit;
      if Pic.Graphic is TCustomIcon then
        TCustomIcon(Pic.Graphic).Current :=
          TCustomIcon(Pic.Graphic).GetBestIndexForSize(Size(AMaxW, AMaxH));
      FPImg := TRasterImage(Pic.Graphic).CreateIntfImage;
    finally
      Pic.Free;
    end;
    if FPImg = nil then Exit;
  end;
  try
    SrcW := FPImg.Width;
    SrcH := FPImg.Height;
    if (SrcW <= 0) or (SrcH <= 0) then Exit;
    if ALtrBox or (SrcW > AMaxW) or (SrcH > AMaxH) then
    begin
      OutW := AMaxW;
      OutH := AMaxH;
    end
    else
    begin
      OutW := SrcW;
      OutH := SrcH;
    end;
    DW := SrcW;
    DH := SrcH;
    X0 := 0;
    Y0 := 0;
    if ALtrBox or (SrcW > OutW) or (SrcH > OutH) then
    begin
      if SrcW / SrcH > OutW / OutH then
        Scale := OutW / SrcW
      else
        Scale := OutH / SrcH;
      DW := Round(SrcW * Scale);
      DH := Round(SrcH * Scale);
      if DW < 1 then DW := 1;
      if DH < 1 then DH := 1;
      X0 := (OutW - DW) div 2;
      Y0 := (OutH - DH) div 2;
    end;
    OutImg := TLazIntfImage.Create(OutW, OutH, []);
    try
      for y := 0 to DH - 1 do
        for x := 0 to DW - 1 do
        begin
          SX := (x * SrcW) div DW;
          SY := (y * SrcH) div DH;
          if SX >= SrcW then SX := SrcW - 1;
          if SY >= SrcH then SY := SrcH - 1;
          OutImg.Colors[X0 + x, Y0 + y] := FPImg.Colors[SX, SY];
        end;
      try
        Result := TBitmap.Create;
        Result.LoadFromIntfImage(OutImg);
        Result.Transparent := True;
      except
        FreeAndNil(Result);
      end;
    finally
      OutImg.Free;
    end;
  finally
    FPImg.Free;
  end;
end;

function LoadDialogIconBitmap(const AGif: string): TBitmap;
var
  F: string;
  Pic: TPicture;
begin
  Result := nil;
  F := IconSetImageFile(AGif);
  if F = '' then Exit;
  Result := LoadBitmapFromFile(F, 16, 16, False);
  if Result <> nil then Exit;
  { fallback: stari TPicture put }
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

function AddIconToImageList(IL: TImageList; Bmp: TBitmap;
  const AFile: string): Integer;
var
  Img: TFPCustomImage = nil;
  Reader: TFPCustomImageReader = nil;
  Intf: TLazIntfImage = nil;
  Mask, Plain: TBitmap;
  Ext: string;
  x, y: Integer;
  Alpha: Word;
begin
  Result := -1;
  if (IL = nil) or (Bmp = nil) then Exit;
  Ext := LowerCase(ExtractFileExt(AFile));
  if (Ext = '.gif') or (Ext = '.png') or (Ext = '.bmp') or
     (Ext = '.jpg') or (Ext = '.jpeg') then
  begin
    if Ext = '.gif' then Reader := TFPReaderGIF.Create
    else if Ext = '.png' then Reader := TFPReaderPNG.Create
    else if Ext = '.bmp' then Reader := TFPReaderBMP.Create
    else Reader := TFPReaderJPEG.Create;
    Img := TFPMemoryImage.Create(0, 0);
    try
      try
        Img.LoadFromFile(AFile, Reader);
      except
        FreeAndNil(Img);
      end;
    finally
      Reader.Free;
    end;
    if (Img <> nil) and ((Img.Width <> Bmp.Width) or
       (Img.Height <> Bmp.Height)) then
      FreeAndNil(Img); // skalirane slike: alpha iz IntfImage je bolji izvor
  end;
  Mask := TBitmap.Create;
  Plain := TBitmap.Create;
  try
    Mask.SetSize(Bmp.Width, Bmp.Height);
    Mask.Monochrome := True;
    Plain.SetSize(Bmp.Width, Bmp.Height);
    Plain.PixelFormat := pf24bit;
    Plain.Canvas.Draw(0, 0, Bmp);
    if Img <> nil then
    begin
      for y := 0 to Bmp.Height - 1 do
        for x := 0 to Bmp.Width - 1 do
        begin
          Alpha := Img.Colors[x, y].Alpha;
          { LCL imagelist maska: belo (1) = providno, crno (0) = neprovidno }
          if Alpha > 32768 then
            Mask.Canvas.Pixels[x, y] := clBlack
          else
            Mask.Canvas.Pixels[x, y] := clWhite;
        end;
    end
    else
    begin
      Intf := Bmp.CreateIntfImage;
      try
        for y := 0 to Bmp.Height - 1 do
          for x := 0 to Bmp.Width - 1 do
          begin
            Alpha := Intf.Colors[x, y].Alpha;
            if Alpha > 32768 then
              Mask.Canvas.Pixels[x, y] := clBlack
            else
              Mask.Canvas.Pixels[x, y] := clWhite;
          end;
      finally
        Intf.Free;
      end;
    end;
    Result := IL.Add(Plain, Mask);
  finally
    Mask.Free;
    Plain.Free;
    if Img <> nil then Img.Free;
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
