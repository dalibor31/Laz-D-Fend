unit DialogIconsUnit;

{ UI icons from IconSets/<IconSet> - oracle UserIconLoader
  (D-Fend/IconLoaderUnit.pas) counterpart, in miniature: only loading GIF/PNG
  files from the active set and assigning Glyphs to buttons across forms.
  File names follow Modern Icons.ini ([Dialogs]/[Main]).
  Classic set in oracle has no files, only built-in icons in the exe;
  its main icons are extracted from oracle MainUnit.dfm ImageList
  into IconSets/Classic (same names as Modern [Main] slots), and for
  dialog icons that Classic lacks the Modern file is still used
  under the same name (fallback, see IconSetImageFileForSet).
  Slot 17 (DOSBox) in oracle is the built-in dosbox.ico from IconLibrary. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Types, Graphics, Buttons, Controls, IntfGraphics,
  PrgSetupUnit;

function IconSetImageFile(const AGif: string): string;
function IconSetImageFileForSet(const ASetName, AGif: string): string;
function LoadDialogIconBitmap(const AGif: string): TBitmap;
function LoadDialogIconBitmapForSet(const ASetName, AGif: string): TBitmap;
{ For the icon set preview: loads the icon as an IntfImage with true alpha
  transparency (FPImage decoder), without affecting the main UI (which goes
  through the LoadDialogIconBitmap / TPicture path). }
function LoadIconIntfImageForSet(const ASetName, AGif: string): TLazIntfImage;
{ Load a file (gif/png/bmp/jpg via FPImage with true transparency,
  otherwise via TPicture) into a bitmap; ALtrBox = letterbox in AMaxW x AMaxH,
  otherwise a larger image is scaled down to AMaxW x AMaxH }
function LoadBitmapFromFile(const AFile: string; AMaxW, AMaxH: Integer;
  ALtrBox: Boolean): TBitmap;
procedure SetBtnGlyph(B: TBitBtn; const AGif: string);
{ Add bitmap to imagelist with correct transparency: mask is built
  from the source file's alpha channel (FPImage decoding for gif/png/bmp/jpg,
  IntfImage otherwise); AddMasked(clNone) loses transparency. Returns index. }
function AddIconToImageList(IL: TImageList; Bmp: TBitmap;
  const AFile: string): Integer;
{ 0=update checksum+continue, 1=cancel/keep, 2=turn off for profile }
function ConfirmChecksumMismatch(const AFilePath: string): Integer;

implementation

uses Dialogs, GraphType, FPImage, fpreadgif, fpreadpng, fpreadbmp,
  fpreadjpeg, LanguageSetupUnit;

function IconSetImageFileForSet(const ASetName, AGif: string): string;
var
  SetName: string;
begin
  Result := '';
  SetName := Trim(ASetName);
  if SetName = '' then SetName := 'Modern'; // oracle LoadIcons default
  Result := FindProgramDir + 'IconSets' + PathDelim + SetName +
    PathDelim + AGif;
  if FileExists(Result) then Exit;
  if SameText(SetName, 'Classic') then
  begin
    // Classic in oracle uses built-in icons; for those we don't have
    // extracted (dialogs) we use the Modern file under the same name
    Result := FindProgramDir + 'IconSets' + PathDelim + 'Modern' +
      PathDelim + AGif;
    if FileExists(Result) then Exit;
  end;
  if SameText(AGif, 'dosbox.gif') then
  begin
    // [Main] slot 17 in oracle is a built-in icon; our 16x16 layer
    // derived from dosbox.ico is more reliable than LCL icon selection
    Result := FindProgramDir + 'IconLibrary' + PathDelim + 'dosbox16.png';
    if FileExists(Result) then Exit;
    Result := FindProgramDir + 'IconLibrary' + PathDelim + 'dosbox.ico';
    if FileExists(Result) then Exit;
  end;
  Result := '';
end;

function IconSetImageFile(const AGif: string): string;
begin
  if PrgSetup = nil then
    Result := IconSetImageFileForSet('', AGif)
  else
    Result := IconSetImageFileForSet(PrgSetup.IconSet, AGif);
end;

function IcoByte(P: PByte; Off: Integer): Byte; inline;
begin
  Result := PByte(PtrUInt(P) + PtrUInt(Off))^;
end;

function IcoU16(P: PByte; Off: Integer): Word; inline;
begin
  Result := Word(IcoByte(P, Off)) or (Word(IcoByte(P, Off + 1)) shl 8);
end;

function IcoU32(P: PByte; Off: Integer): LongWord; inline;
begin
  Result := LongWord(IcoByte(P, Off)) or
    (LongWord(IcoByte(P, Off + 1)) shl 8) or
    (LongWord(IcoByte(P, Off + 2)) shl 16) or
    (LongWord(IcoByte(P, Off + 3)) shl 24);
end;

function DecodeIcoPng(P: PByte; AOff, ASize: Integer): TLazIntfImage;
var
  MS: TMemoryStream;
  Reader: TLazReaderPNG;
begin
  Result := nil;
  if (AOff < 0) or (ASize <= 0) then Exit;
  MS := TMemoryStream.Create;
  try
    MS.SetSize(ASize);
    Move(PByte(PtrUInt(P) + PtrUInt(AOff))^, MS.Memory^, ASize);
    MS.Position := 0;
    Result := TLazIntfImage.Create(0, 0);
    Reader := TLazReaderPNG.Create;
    try
      try
        Reader.UpdateDescription := True;
        Reader.ImageRead(MS, Result);
      except
        FreeAndNil(Result);
      end;
    finally
      Reader.Free;
    end;
  finally
    MS.Free;
  end;
end;

{ ICO DIB (BITMAPINFOHEADER + palette + XOR bitmap + AND mask).
  LCL TIcon draws these frames stretched (and TLazReaderIconDIB can
  also hang on palette frames), so we decode them directly. }
function DecodeIcoDib(P: PByte; AOff, ASize: Integer): TLazIntfImage;
var
  HdrSize, W, HFull, H, BitCount, PaletteOff, XorOff, XorStride: Integer;
  MaskStride, MaskOff, PalCount, i, x, y, Row, Pos, Idx: Integer;
  Compression, ColorsUsed, V: LongWord;
  PalR, PalG, PalB: array[0..255] of Byte;
  HasAlpha: Boolean;
  R, G, B, A: Integer;

  function TransparentMask(ARow, AX: Integer): Boolean;
  begin
    Result := (MaskOff >= 0) and
      (((IcoByte(P, MaskOff + ARow * MaskStride + (AX div 8)) shr
        (7 - (AX and 7))) and 1) <> 0);
  end;

begin
  Result := nil;
  if (AOff < 0) or (ASize < 40) then Exit;
  HdrSize := LongInt(IcoU32(P, AOff));
  if (HdrSize < 40) or (HdrSize > ASize) then Exit;
  W := LongInt(IcoU32(P, AOff + 4));
  HFull := LongInt(IcoU32(P, AOff + 8));
  if (W <= 0) or (W > 2048) or (HFull = 0) then Exit;
  H := Abs(HFull) div 2;
  if H <= 0 then Exit;
  if H > 2048 then Exit;
  BitCount := IcoU16(P, AOff + 14);
  if not (BitCount in [1, 4, 8, 16, 24, 32]) then Exit;
  Compression := IcoU32(P, AOff + 16);
  if (Compression <> 0) and (Compression <> 3) then Exit;
  ColorsUsed := IcoU32(P, AOff + 32);

  PaletteOff := AOff + HdrSize;
  if (Compression = 3) and (HdrSize = 40) then
    Inc(PaletteOff, 12);

  if BitCount <= 8 then
  begin
    PalCount := ColorsUsed;
    if (PalCount = 0) or (PalCount > LongWord(1 shl BitCount)) then
      PalCount := 1 shl BitCount;
    if PaletteOff + PalCount * 4 > AOff + ASize then Exit;
    for i := 0 to PalCount - 1 do
    begin
      PalB[i] := IcoByte(P, PaletteOff + i * 4);
      PalG[i] := IcoByte(P, PaletteOff + i * 4 + 1);
      PalR[i] := IcoByte(P, PaletteOff + i * 4 + 2);
    end;
    XorOff := PaletteOff + PalCount * 4;
  end
  else
    XorOff := PaletteOff;

  XorStride := ((W * BitCount + 31) div 32) * 4;
  if (XorOff < 0) or
     (Int64(XorOff) + Int64(XorStride) * H > Int64(AOff) + ASize) then Exit;
  MaskStride := ((W + 31) div 32) * 4;
  MaskOff := XorOff + XorStride * H;
  if Int64(MaskOff) + Int64(MaskStride) * H >
     Int64(AOff) + ASize then
    MaskOff := -1;

  HasAlpha := False;
  if BitCount = 32 then
    for y := 0 to H - 1 do
    begin
      for x := 0 to W - 1 do
        if IcoByte(P, XorOff + y * XorStride + x * 4 + 3) <> 0 then
        begin
          HasAlpha := True;
          Break;
        end;
      if HasAlpha then Break;
    end;

  Result := TLazIntfImage.Create(0, 0);
  try
    Result.DataDescription := QueryDescription([riqfRGB, riqfAlpha], W, H);
    for y := 0 to H - 1 do
    begin
      if HFull < 0 then Row := y else Row := H - 1 - y;
      Pos := XorOff + Row * XorStride;
      for x := 0 to W - 1 do
      begin
        R := 0; G := 0; B := 0; A := 255;
        case BitCount of
          32:
            begin
              B := IcoByte(P, Pos + x * 4);
              G := IcoByte(P, Pos + x * 4 + 1);
              R := IcoByte(P, Pos + x * 4 + 2);
              if HasAlpha then
                A := IcoByte(P, Pos + x * 4 + 3)
              else if TransparentMask(Row, x) then
                A := 0;
            end;
          24:
            begin
              B := IcoByte(P, Pos + x * 3);
              G := IcoByte(P, Pos + x * 3 + 1);
              R := IcoByte(P, Pos + x * 3 + 2);
              if TransparentMask(Row, x) then A := 0;
            end;
          16:
            begin
              V := IcoByte(P, Pos + x * 2) or
                (LongWord(IcoByte(P, Pos + x * 2 + 1)) shl 8);
              R := ((V shr 10) and 31) * 255 div 31;
              G := ((V shr 5) and 31) * 255 div 31;
              B := (V and 31) * 255 div 31;
              if TransparentMask(Row, x) then A := 0;
            end;
          8, 4, 1:
            begin
              if BitCount = 8 then
                Idx := IcoByte(P, Pos + x)
              else if BitCount = 4 then
                Idx := (IcoByte(P, Pos + (x div 2)) shr
                  (4 * (1 - (x and 1)))) and $F
              else
                Idx := (IcoByte(P, Pos + (x div 8)) shr (7 - (x and 7))) and 1;
              if Idx < PalCount then
              begin
                R := PalR[Idx];
                G := PalG[Idx];
                B := PalB[Idx];
              end;
              if TransparentMask(Row, x) then A := 0;
            end;
        end;
        Result.Colors[x, y] := FPColor(R * 257, G * 257, B * 257, A * 257);
      end;
    end;
  except
    FreeAndNil(Result);
  end;
end;

{ Load the best frame from .ico/.cur (by size), independent of LCL TIcon. }
function LoadIcoFrame(const AFile: string; ATargetW, ATargetH: Integer): TLazIntfImage;
var
  MS: TMemoryStream;
  P: PByte;
  Count, i, EntryOff, W, H, Bpp, FrameSize, FrameOff: Integer;
  BestIdx, BestCoverIdx, BestBelowIdx, CoverArea, BestCoverArea: Integer;
  BelowArea, BestBelowArea, BestCoverBpp, BestBelowBpp: Integer;
  DN: array[0..7] of Byte;
  IsPng: Boolean;
begin
  Result := nil;
  if ATargetW <= 0 then ATargetW := 16;
  if ATargetH <= 0 then ATargetH := 16;
  MS := TMemoryStream.Create;
  try
    try
      MS.LoadFromFile(AFile);
    except
      Exit;
    end;
    if MS.Size < 6 then Exit;
    P := MS.Memory;
    if (IcoByte(P, 0) <> 0) or (IcoByte(P, 1) <> 0) or
       ((IcoByte(P, 2) <> 1) and (IcoByte(P, 2) <> 2)) or
       (IcoByte(P, 3) <> 0) then Exit;
    Count := IcoU16(P, 4);
    if (Count <= 0) or (6 + Count * 16 > MS.Size) then Exit;

    BestCoverIdx := -1;
    BestBelowIdx := -1;
    BestCoverArea := MaxInt;
    BestCoverBpp := -1;
    BestBelowArea := -1;
    BestBelowBpp := -1;
    for i := 0 to Count - 1 do
    begin
      EntryOff := 6 + i * 16;
      W := IcoByte(P, EntryOff);
      if W = 0 then W := 256;
      H := IcoByte(P, EntryOff + 1);
      if H = 0 then H := 256;
      Bpp := IcoU16(P, EntryOff + 6);
      FrameSize := IcoU32(P, EntryOff + 8);
      FrameOff := IcoU32(P, EntryOff + 12);
      if (FrameSize = 0) or (Int64(FrameOff) + FrameSize > MS.Size) then Continue;
      if (W >= ATargetW) and (H >= ATargetH) then
      begin
        CoverArea := W * H;
        if (BestCoverIdx < 0) or (CoverArea < BestCoverArea) or
           ((CoverArea = BestCoverArea) and (Bpp > BestCoverBpp)) then
        begin
          BestCoverIdx := i;
          BestCoverArea := CoverArea;
          BestCoverBpp := Bpp;
        end;
      end
      else
      begin
        BelowArea := W * H;
        if (BestBelowIdx < 0) or (BelowArea > BestBelowArea) or
           ((BelowArea = BestBelowArea) and (Bpp > BestBelowBpp)) then
        begin
          BestBelowIdx := i;
          BestBelowArea := BelowArea;
          BestBelowBpp := Bpp;
        end;
      end;
    end;
    if BestCoverIdx >= 0 then BestIdx := BestCoverIdx
    else BestIdx := BestBelowIdx;
    if BestIdx < 0 then Exit;

    EntryOff := 6 + BestIdx * 16;
    FrameSize := IcoU32(P, EntryOff + 8);
    FrameOff := IcoU32(P, EntryOff + 12);
    IsPng := False;
    if FrameSize >= 8 then
    begin
      for i := 0 to 7 do
        DN[i] := IcoByte(P, FrameOff + i);
      IsPng := (DN[0] = $89) and (DN[1] = $50) and (DN[2] = $4E) and
        (DN[3] = $47) and (DN[4] = $0D) and (DN[5] = $0A) and
        (DN[6] = $1A) and (DN[7] = $0A);
    end;
    if IsPng then
      Result := DecodeIcoPng(P, FrameOff, FrameSize)
    else
      Result := DecodeIcoDib(P, FrameOff, FrameSize);
  finally
    MS.Free;
  end;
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
  if (Ext = '.ico') or (Ext = '.cur') then
  begin
    FPImg := LoadIcoFrame(AFile, AMaxW, AMaxH);
    if FPImg = nil then Exit;
  end
  else if (Ext = '.gif') or (Ext = '.png') or (Ext = '.bmp') or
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
      begin
        { Draw the selected icon frame through the canvas; CreateIntfImage
          on a TIcon returns an all-black bitmap on GTK2/LCL. }
        TCustomIcon(Pic.Graphic).Current :=
          TCustomIcon(Pic.Graphic).GetBestIndexForSize(Size(AMaxW, AMaxH));
        SrcW := Pic.Width;
        SrcH := Pic.Height;
        if (SrcW <= 0) or (SrcH <= 0) then Exit;
        OutW := SrcW;
        OutH := SrcH;
        if ALtrBox or (SrcW > AMaxW) or (SrcH > AMaxH) then
        begin
          if SrcW / SrcH > AMaxW / AMaxH then
            Scale := AMaxW / SrcW
          else
            Scale := AMaxH / SrcH;
          DW := Round(SrcW * Scale);
          DH := Round(SrcH * Scale);
          if DW < 1 then DW := 1;
          if DH < 1 then DH := 1;
          if ALtrBox then
          begin
            OutW := AMaxW;
            OutH := AMaxH;
          end
          else
          begin
            OutW := DW;
            OutH := DH;
          end;
        end
        else
        begin
          DW := SrcW;
          DH := SrcH;
        end;
        if ALtrBox then
        begin
          X0 := (OutW - DW) div 2;
          Y0 := (OutH - DH) div 2;
        end
        else
        begin
          X0 := 0;
          Y0 := 0;
        end;
        Result := TBitmap.Create;
        try
          Result.SetSize(OutW, OutH);
          Result.Canvas.Brush.Color := clWhite;
          Result.Canvas.FillRect(0, 0, OutW, OutH);
          Result.Canvas.StretchDraw(Rect(X0, Y0, X0 + DW, Y0 + DH),
            Pic.Graphic);
        except
          FreeAndNil(Result);
        end;
        Exit;
      end;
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
    OutImg := TLazIntfImage.Create(0, 0);
    try
      OutImg.DataDescription := QueryDescription([riqfRGB, riqfAlpha],
        OutW, OutH);
      OutImg.FillPixels(FPColor(0, 0, 0, 0));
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

function LoadDialogIconBitmapForSet(const ASetName, AGif: string): TBitmap;
var
  F: string;
  Pic: TPicture;
begin
  Result := nil;
  F := IconSetImageFileForSet(ASetName, AGif);
  if F = '' then Exit;
  Result := LoadBitmapFromFile(F, 16, 16, False);
  if Result <> nil then Exit;
  if (ExtractFileExt(F) = '.ico') or (ExtractFileExt(F) = '.cur') then Exit;
  { fallback: old TPicture path }
  Pic := TPicture.Create;
  try
    try
      Pic.LoadFromFile(F);
    except
      Exit;
    end;
    if Pic.Graphic = nil then Exit;
    { .ico: choose the 16px layer instead of scaling the largest (256px would
      produce stripes/moiré when downscaled) }
    if Pic.Graphic is TCustomIcon then
      TCustomIcon(Pic.Graphic).Current :=
        TCustomIcon(Pic.Graphic).GetBestIndexForSize(Size(16, 16));
    Result := TBitmap.Create;
    if (Pic.Width > 16) or (Pic.Height > 16) then
    begin
      { e.g. dosbox.ico has a 256x256 layer; menu/button icons are 16px }
      Result.SetSize(16, 16);
      Result.Canvas.Brush.Style := bsClear;
      Result.Canvas.StretchDraw(Rect(0, 0, 16, 16), Pic.Graphic);
    end
    else
    begin
      Result.SetSize(Pic.Width, Pic.Height);
      Result.Canvas.Draw(0, 0, Pic.Graphic);
    end;
    { Canvas.Draw makes an alpha mask; widgets only use it
      with Transparent=True (otherwise transparent pixels remain a black square) }
    Result.Transparent := True;
  finally
    Pic.Free;
  end;
end;

function LoadIconIntfImageForSet(const ASetName, AGif: string): TLazIntfImage;
var
  F, Ext: string;
  Reader: TFPCustomImageReader = nil;
  FPImg: TFPMemoryImage = nil;
  Bmp: TBitmap = nil;
  x, y: Integer;
begin
  Result := nil;
  F := IconSetImageFileForSet(ASetName, AGif);
  if F = '' then Exit;
  Ext := LowerCase(ExtractFileExt(F));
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
        FPImg.LoadFromFile(F, Reader);
      except
        FreeAndNil(FPImg);
      end;
    finally
      Reader.Free;
    end;
    if FPImg <> nil then
    begin
      try
        Result := TLazIntfImage.Create(0, 0);
        try
          Result.DataDescription := QueryDescription([riqfRGB, riqfAlpha],
            FPImg.Width, FPImg.Height);
          for y := 0 to FPImg.Height - 1 do
            for x := 0 to FPImg.Width - 1 do
              Result.Colors[x, y] := FPImg.Colors[x, y];
        except
          FreeAndNil(Result);
        end;
      finally
        FPImg.Free;
      end;
    end;
    Exit;
  end;
  Bmp := LoadDialogIconBitmapForSet(ASetName, AGif);
  if Bmp = nil then Exit;
  try
    Result := Bmp.CreateIntfImage;
  finally
    Bmp.Free;
  end;
end;

function LoadDialogIconBitmap(const AGif: string): TBitmap;
begin
  if PrgSetup = nil then
    Result := LoadDialogIconBitmapForSet('', AGif)
  else
    Result := LoadDialogIconBitmapForSet(PrgSetup.IconSet, AGif);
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
      FreeAndNil(Img); // scaled images: alpha from IntfImage is a better source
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
          { LCL imagelist mask: white (1) = transparent, black (0) = opaque }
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
  R := MessageDlg(LangStr('CheckSum', 'Caption', 'Checksum error'),
    Format(LangStr('LazDFend', 'TheChecksumOfDoesNotMatchWith', 'The checksum of %s does not match with the checksum stored in this profile.[13][10][13][10]If this profile was imported it could be made for some other game and should not be used with this game.[13][10][13][10]Yes = update the stored checksum and continue[13][10]No = cancel[13][10]Abort = disable checksums for this profile'), [AFilePath]),
    mtWarning, [mbYes, mbNo, mbAbort], 0);
  case R of
    mrYes: Result := 0;
    mrAbort: Result := 2;
  else
    Result := 1;
  end;
end;

end.
