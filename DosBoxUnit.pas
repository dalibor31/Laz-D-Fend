unit DosBoxUnit;

{ DOSBox Staging kao podrazumijevani (bundlovani) emulator.
  Kao i originalni D-Fend Reloaded, drzimo emulator u folderu programa:
    DOSBoxStaging/dosbox          (Linux)
    DOSBoxStaging/dosbox.exe      (Windows, kad se doda portable build)
  Ako bundlovani nije nadjen, trazimo redom dosbox-staging / dosbox-x /
  dosbox u PATH-u.

  Generisanje .conf prati originalni DosBoxUnit.pas (BuildConfFile /
  BuildAutoexec / BuildMountData / BuildRunCommands), uz prilagodbe:
   - putanje: MakeAbsPath(path, BaseDir) - relativne u odnosu na BaseDir
     profila; Windows separatori se konvertuju u host separatore
   - mount linije: path;TYPE;Letter;IO;Label;FreeSpace
     (DRIVE, FLOPPY, CDROM, FLOPPYIMAGE, CDROMIMAGE, IMAGE)
   - run: najduzi preklapajuci DRIVE/CDROM/FLOPPY mount za exe folder,
     pa "<L>:", "cd\", "cd \<unutra>", exe + parametri
   - izostavljeno za sada: FreeDOS temp mount, 4DOS/DOS32A, loadfix,
     user interpreter, AutoMountCDs (Windows), ShortName/UnmapDrive (Win32)
   - imena opcija po DOSBox Staging 0.83 (window_size, cpu_cycles,
     keyboard_layout, sbmixer...); klasicne prof vrijednosti se mapiraju }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, GameProfileUnit, PrgSetupUnit;

const
  BundledDOSBoxVersion = '0.83.1';

function BundledDOSBoxPath: string;
function FindDOSBox: string;
function WriteProfileConf(AProfile: TGameProfile; const AConfPath: string): Boolean;
function LaunchProfile(AProfile: TGameProfile; out AError: string): Boolean;

implementation

function DecodeToList(const S: string): TStringList; forward;

function DOSBoxExeName: string;
begin
{$IFDEF WINDOWS}
  Result := 'dosbox.exe';
{$ELSE}
  Result := 'dosbox';
{$ENDIF}
end;

function BundledDOSBoxPath: string;
var
  Dir, Candidate: string;
  i: Integer;
begin
  Result := '';
  Dir := ExtractFilePath(ParamStr(0));
  // Binarije iz lazarus builda leze u lib/x86_64-linux/, pa idemo i par
  // nivoa gore prema korijenu projekta, kao i u radni folder.
  // (FileExists sa ".." u putanji radi uredu na svim platformama.)
  for i := 0 to 4 do
  begin
    Candidate := Dir + 'DOSBoxStaging' + PathDelim + DOSBoxExeName;
    if FileExists(Candidate) then
    begin
      Result := Candidate;
      Exit;
    end;
{$IFDEF WINDOWS}
    Candidate := Dir + 'DOSBoxStaging' + PathDelim + 'dosbox-staging.exe';
    if FileExists(Candidate) then
    begin
      Result := Candidate;
      Exit;
    end;
{$ENDIF}
    Dir := Dir + '..' + PathDelim;
  end;
  Candidate := GetCurrentDir + PathDelim + 'DOSBoxStaging' + PathDelim + DOSBoxExeName;
  if FileExists(Candidate) then Result := Candidate;
end;

function FindInPath(const AName: string): string;
var
  PathEnv, Dir: string;
  i, Len: Integer;
  Sep: Char;
begin
  Result := '';
{$IFDEF WINDOWS}
  Sep := ';';
{$ELSE}
  Sep := ':';
{$ENDIF}
  PathEnv := GetEnvironmentVariable('PATH');
  i := 1;
  while i <= Length(PathEnv) do
  begin
    Len := Pos(Sep, Copy(PathEnv, i, Length(PathEnv)));
    if Len = 0 then Len := Length(PathEnv) - i + 2;
    Dir := Copy(PathEnv, i, Len - 1);
    if Dir <> '' then
    begin
      if FileExists(Dir + PathDelim + AName) then
      begin
        Result := Dir + PathDelim + AName;
        Exit;
      end;
    end;
    i := i + Len;
  end;
end;

{ Location iz podešavanja: putanja do exe-a ili foldera sa emulatorom
  (original: DOSBoxSettings[0].DosBoxDir, DOSBOX.EXE u tom folderu) }
function ResolveEmulatorLocation(Loc: string): string;
var
  Names: array[0..3] of string;
  i: Integer;
  Candidate, L: string;
begin
  Result := '';
  if Loc = '' then Exit;
  L := Loc;
  if not FileExists(L) and not DirectoryExists(L) then
  begin
    // relativna putanja u odnosu na folder programa (kao original)
    Candidate := StringReplace(L, '\', '/', [rfReplaceAll]);
    while Copy(Candidate, 1, 2) = './' do Candidate := Copy(Candidate, 3, MaxInt);
    L := FindProgramDir + Candidate;
  end;
  if FileExists(L) then
  begin
    Result := L;
    Exit;
  end;
  Loc := L;
  if DirectoryExists(Loc) then
  begin
    Names[0] := 'dosbox-staging.exe';
    Names[1] := 'dosbox.exe';
    Names[2] := 'dosbox-staging';
    Names[3] := 'dosbox';
    for i := 0 to 3 do
    begin
      Candidate := IncludeTrailingPathDelimiter(Loc) + Names[i];
      if FileExists(Candidate) then
      begin
        Result := Candidate;
        Exit;
      end;
    end;
  end;
end;

function FindDOSBoxForProfile(AProfile: TGameProfile): string; forward;

function FindDOSBox: string;
begin
  if PrgSetup <> nil then
  begin
    Result := ResolveEmulatorLocation(PrgSetup.DOSBoxLocation);
    if Result <> '' then Exit;
  end;
  Result := BundledDOSBoxPath;
  if Result <> '' then Exit;
  Result := FindInPath('dosbox-staging');
  if Result <> '' then Exit;
{$IFDEF WINDOWS}
  Result := FindInPath('dosbox-staging.exe');
  if Result <> '' then Exit;
{$ENDIF}
  Result := FindInPath('dosbox-x');
  if Result <> '' then Exit;
  Result := FindInPath('dosbox');
end;

function FindDOSBoxForProfile(AProfile: TGameProfile): string;
begin
  // Profilni DOSBoxDirectory ima prednost nad globalnim podešavanjem
  Result := ResolveEmulatorLocation(AProfile.CustomDOSBoxDir);
  if Result <> '' then Exit;
  Result := FindDOSBox;
end;

function BoolStr(B: Boolean): string;
begin
  if B then Result := 'true' else Result := 'false';
end;

{ ValueToList iz originala: split po ';', trim, <semicolon> -> ';' }
function ValueToList(const Value: string): TStringList;
var
  S: string;
  I, J: Integer;
begin
  Result := TStringList.Create;
  S := Trim(Value);
  while S <> '' do
  begin
    I := 0;
    for J := 1 to Length(S) do
      if S[J] = ';' then
      begin
        I := J;
        Break;
      end;
    if I > 0 then
    begin
      Result.Add(Trim(Copy(S, 1, I - 1)));
      S := Trim(Copy(S, I + 1, MaxInt));
    end
    else
    begin
      Result.Add(Trim(S));
      S := '';
    end;
  end;
  for I := 0 to Result.Count - 1 do
    Result[I] := StringReplace(Result[I], '<semicolon>', ';', [rfReplaceAll, rfIgnoreCase]);
end;

function Tok(St: TStringList; I: Integer): string;
begin
  if (I >= 0) and (I < St.Count) then Result := St[I] else Result := '';
end;

{ BuildMountData (DosBoxUnit.pas originala), bez ShortName/UnmapDrive }
function BuildMountData(const ProfString: string; AProfile: TGameProfile): string;
var
  St, St2: TStringList;
  S, T, U: string;
  I: Integer;
  Paths: TStringList;

  function AbsPath(const P: string): string;
  begin
    Result := Trim(AProfile.ResolvePath(Trim(P)));
  end;

begin
  Result := '';
  St := ValueToList(ProfString);
  St2 := TStringList.Create;
  Paths := TStringList.Create;
  try
    if St.Count < 3 then Exit;
    S := Trim(St[0]);
    T := Trim(UpperCase(St[1]));
    // vise putanja odvojenih sa '$' (slike diskova)
    I := Pos('$', S);
    while I > 0 do
    begin
      Paths.Add(Trim(Copy(S, 1, I - 1)));
      S := Trim(Copy(S, I + 1, MaxInt));
      I := Pos('$', S);
    end;
    Paths.Add(S);
    for I := 0 to Paths.Count - 1 do
      Paths[I] := AbsPath(Paths[I]);
    S := Tok(Paths, 0);
    while St.Count < 6 do St.Add('');

    if T = 'DRIVE' then
    begin
      U := S;
      Result := 'mount ' + St[2] + ' "' + U + '"';
      if St[5] <> '' then Result := Result + ' -freesize ' + St[5];
    end
    else if T = 'FLOPPY' then
    begin
      Result := 'mount ' + St[2] + ' "' + S + '" -t floppy';
    end
    else if T = 'CDROM' then
    begin
      if (UpperCase(S) = 'ASK') or (Copy(UpperCase(S), 1, 7) = 'NUMBER:') or
         (Copy(UpperCase(S), 1, 6) = 'LABEL:') or (Copy(UpperCase(S), 1, 5) = 'FILE:') or
         (Copy(UpperCase(S), 1, 7) = 'FOLDER:') then
      begin
        St2.Add('rem CDROM mount needs user selection, skipped: ' + ProfString);
        Result := St2.Text;
        Exit;
      end;
      Result := 'mount ' + St[2] + ' "' + S + '" -t cdrom';
      if Trim(UpperCase(St[3])) = 'TRUE' then Result := Result + ' -IOCTL';
      if Trim(UpperCase(St[3])) = 'NOIOCTL' then Result := Result + ' -NOIOCTL';
      if Trim(UpperCase(St[3])) = 'DX' then Result := Result + ' -IOCTL_DX';
      if Trim(UpperCase(St[3])) = 'DIO' then Result := Result + ' -IOCTL_DIO';
      if Trim(UpperCase(St[3])) = 'MCI' then Result := Result + ' -IOCTL_MCI';
      if St[4] <> '' then Result := Result + ' -label ' + St[4];
    end
    else if T = 'FLOPPYIMAGE' then
    begin
      if (Trim(St[2]) = '0') or (Trim(St[2]) = '1') then U := 'none' else U := 'fat';
      Result := 'imgmount ' + St[2];
      for I := 0 to Paths.Count - 1 do
        Result := Result + ' "' + Paths[I] + '"';
      Result := Result + ' -t floppy -fs ' + U;
    end
    else if T = 'CDROMIMAGE' then
    begin
      Result := 'imgmount ' + St[2];
      for I := 0 to Paths.Count - 1 do
        Result := Result + ' "' + Paths[I] + '"';
      Result := Result + ' -t cdrom';
    end
    else if T = 'IMAGE' then
    begin
      if (Trim(St[2]) = '2') or (Trim(St[2]) = '3') then U := 'none' else U := 'fat';
      Result := 'imgmount ' + St[2] + ' "' + S + '" -t hdd -fs ' + U + ' -size ' + St[5];
    end
    else if (T = 'PHYSFS') or (T = 'ZIP') then
    begin
      // Staging nema physfs/zip mount kao originalni DOSBox - preskoci
      Result := 'rem unsupported mount type skipped: ' + ProfString;
    end;
  finally
    St.Free;
    St2.Free;
    Paths.Free;
  end;
end;

procedure AddVolume(St: TStringList; AProfile: TGameProfile; const Channel, ProfPrefix: string);
var
  L, R: Integer;
begin
  L := AProfile.IniReadInteger('mixer', 'Volume' + ProfPrefix + 'Left', 100);
  R := AProfile.IniReadInteger('mixer', 'Volume' + ProfPrefix + 'Right', 100);
  if (L <> 100) or (R <> 100) then
    St.Add('mixer ' + Channel + ' ' + IntToStr(L) + ':' + IntToStr(R) + ' /NOSHOW');
end;

function WriteProfileConf(AProfile: TGameProfile; const AConfPath: string): Boolean;
var
  Lines: TStringList;
  i: Integer;
  ExeAbs, ExeDir, BestLetter, BestInside: string;
  BestLen: Integer;
  St: TStringList;
  MountLine, Inside: string;

  function IniS(const Sec, Key, Def: string): string;
  begin
    Result := AProfile.IniReadString(Sec, Key, Def);
  end;
  function IniI(const Sec, Key: string; Def: Integer): Integer;
  begin
    Result := AProfile.IniReadInteger(Sec, Key, Def);
  end;
  function IniB(const Sec, Key: string; Def: Boolean): Boolean;
  begin
    Result := AProfile.IniReadBool(Sec, Key, Def);
  end;

begin
  Lines := TStringList.Create;
  try
    { [sdl] - BuildConfFile originala }
    Lines.Add('[sdl]');
    Lines.Add('fullscreen=' + BoolStr(AProfile.Fullscreen));
    if (AProfile.FullscreenResolution <> 'original') and (AProfile.FullscreenResolution <> '0x0') then
      Lines.Add('fullresolution=' + AProfile.FullscreenResolution);
    if (AProfile.WindowResolution <> '') and (AProfile.WindowResolution <> 'original') then
      Lines.Add('window_size=' + AProfile.WindowResolution);
    Lines.Add('priority=' + IniS('sdl', 'priority', 'higher,normal'));
    Lines.Add('');

    Lines.Add('[dosbox]');
    Lines.Add('machine=' + IniS('dosbox', 'machine', 'svga_s3'));
    if AProfile.CaptureDir <> '' then
      Lines.Add('captures=' + AProfile.ResolvePath(AProfile.CaptureDir));
    Lines.Add('memsize=' + AProfile.Memory);
    Lines.Add('');

    Lines.Add('[render]');
    Lines.Add('frameskip=' + IntToStr(IniI('render', 'frameskip', 0)));
    Lines.Add('aspect=' + BoolStr(IniB('render', 'aspect', True)));
    Lines.Add('shader=crt-auto');
    Lines.Add('');

    Lines.Add('[cpu]');
    Lines.Add('core=' + AProfile.Core);
    Lines.Add('cputype=' + IniS('cpu', 'type', 'auto'));
    Lines.Add('cpu_cycles=' + AProfile.Cycles);
    Lines.Add('cycleup=' + IntToStr(IniI('cpu', 'cyclesup', 10)));
    Lines.Add('cycledown=' + IntToStr(IniI('cpu', 'cyclesdown', 20)));
    Lines.Add('');

    Lines.Add('[mixer]');
    Lines.Add('nosound=' + BoolStr(IniB('mixer', 'nosound', False)));
    Lines.Add('rate=' + IntToStr(IniI('mixer', 'rate', 44100)));
    Lines.Add('blocksize=' + IntToStr(IniI('mixer', 'blocksize', 2048)));
    Lines.Add('prebuffer=' + IntToStr(IniI('mixer', 'prebuffer', 10)));
    Lines.Add('');

    Lines.Add('[midi]');
    Lines.Add('mpu401=' + IniS('midi', 'mpu401', 'intelligent'));
    Lines.Add('mididevice=' + IniS('midi', 'device', 'default'));
    Lines.Add('');

    Lines.Add('[sblaster]');
    Lines.Add('sbtype=' + AProfile.SBType);
    Lines.Add('sbbase=' + IniS('sblaster', 'sbbase', '220'));
    Lines.Add('irq=' + IntToStr(IniI('sblaster', 'irq', 7)));
    Lines.Add('dma=' + IntToStr(IniI('sblaster', 'dma', 1)));
    Lines.Add('hdma=' + IntToStr(IniI('sblaster', 'hdma', 5)));
    Lines.Add('sbmixer=' + BoolStr(IniB('sblaster', 'mixer', True)));
    Lines.Add('oplmode=' + IniS('sblaster', 'oplmode', 'auto'));
    Lines.Add('oplemu=' + IniS('sblaster', 'oplemu', 'default'));
    Lines.Add('oplrate=' + IntToStr(IniI('sblaster', 'oplrate', 44100)));
    Lines.Add('');

    Lines.Add('[gus]');
    Lines.Add('gus=' + BoolStr(IniB('gus', 'gus', False)));
    Lines.Add('gusrate=' + IntToStr(IniI('gus', 'gusrate', 22050)));
    Lines.Add('gusbase=' + IniS('gus', 'gusbase', '240'));
    Lines.Add('gusirq=' + IntToStr(IniI('gus', 'irq1', IniI('gus', 'gusirq', 5))));
    Lines.Add('gusdma=' + IntToStr(IniI('gus', 'dma1', IniI('gus', 'gusdma', 1))));
    Lines.Add('ultradir=' + IniS('gus', 'ultradir', 'C:\ULTRASND'));
    Lines.Add('');

    Lines.Add('[speaker]');
    Lines.Add('pcspeaker=' + BoolStr(IniB('speaker', 'pcspeaker', True)));
    Lines.Add('pcrate=' + IntToStr(IniI('speaker', 'pcrate', 44100)));
    Lines.Add('tandy=' + IniS('speaker', 'tandy', 'auto'));
    Lines.Add('tandyrate=' + IntToStr(IniI('speaker', 'tandyrate', 44100)));
    Lines.Add('disney=' + BoolStr(IniB('speaker', 'disney', True)));
    Lines.Add('');

    Lines.Add('[joystick]');
    Lines.Add('joysticktype=' + IniS('joystick', 'joysticktype', 'none'));
    Lines.Add('timed=' + BoolStr(IniB('joystick', 'timed', True)));
    Lines.Add('autofire=' + BoolStr(IniB('joystick', 'autofire', False)));
    Lines.Add('swap34=' + BoolStr(IniB('joystick', 'swap34', False)));
    Lines.Add('buttonwrap=' + BoolStr(IniB('joystick', 'buttonwrap', False)));
    Lines.Add('');

    Lines.Add('[serial]');
    Lines.Add('serial1=' + LowerCase(IniS('serial', 'serial1', 'dummy')));
    Lines.Add('serial2=' + LowerCase(IniS('serial', 'serial2', 'dummy')));
    Lines.Add('serial3=' + LowerCase(IniS('serial', 'serial3', 'disabled')));
    Lines.Add('serial4=' + LowerCase(IniS('serial', 'serial4', 'disabled')));
    Lines.Add('');

    if IniB('ipx', 'ipx', False) then
    begin
      Lines.Add('[ipx]');
      Lines.Add('ipx=true');
      Lines.Add('');
    end;

    Lines.Add('[dos]');
    Lines.Add('xms=' + BoolStr(IniB('dos', 'xms', True)));
    Lines.Add('ems=' + BoolStr(IniB('dos', 'ems', True)));
    Lines.Add('umb=' + BoolStr(IniB('dos', 'umb', True)));
    Lines.Add('keyboard_layout=us');
    Lines.Add('');

    { [autoexec] - BuildAutoexec originala }
    Lines.Add('[autoexec]');
    Lines.Add('@echo off');

    St := DecodeToList(IniS('Extra', 'Environment', ''));
    try
      for i := 0 to St.Count - 1 do
        if Trim(St[i]) <> '' then Lines.Add('SET ' + St[i]);
    finally
      St.Free;
    end;

    if (UpperCase(Trim(IniS('dos', 'keyboardlayout', ''))) <> '') and
       (UpperCase(Trim(IniS('dos', 'keyboardlayout', ''))) <> 'DEFAULT') and
       (UpperCase(Trim(IniS('dos', 'keyboardlayout', ''))) <> 'NONE') then
      Lines.Add('keyb ' + IniS('dos', 'keyboardlayout', 'us'));

    // Mountovi (kao original, bez AutoMountCDs/FreeDOS dodataka)
    if AProfile.Mounts.Count = 0 then
    begin
      // Nas novi profili: mount DataDir (ili exe folder) kao C:
      if AProfile.DataDir <> '' then
        Lines.Add('mount C "' + AProfile.ResolvePath(AProfile.DataDir) + '"')
      else if AProfile.GameExe <> '' then
        Lines.Add('mount C "' + ExtractFilePath(AProfile.ResolvePath(AProfile.GameExe)) + '"');
    end
    else
    begin
      for i := 0 to AProfile.Mounts.Count - 1 do
      begin
        MountLine := BuildMountData(AProfile.Mounts[i], AProfile);
        if MountLine <> '' then
        begin
          St := TStringList.Create;
          try
            St.Text := MountLine;
            Lines.AddStrings(St);
          finally
            St.Free;
          end;
        end;
      end;
    end;

    { Kanali po originalu (BuildAutoexec SetVolume): }
    AddVolume(Lines, AProfile, 'MASTER', 'Master');
    AddVolume(Lines, AProfile, 'DISNEY', 'Disney');
    AddVolume(Lines, AProfile, 'SPKR', 'Speaker');
    AddVolume(Lines, AProfile, 'GUS', 'GUS');
    AddVolume(Lines, AProfile, 'SB', 'SB');
    AddVolume(Lines, AProfile, 'FM', 'FM');
    AddVolume(Lines, AProfile, 'CDAUDIO', 'CD');

    // Korisnicki autoexec
    if Trim(AProfile.Autoexec) <> '' then
    begin
      Lines.Add('echo.');
      St := TStringList.Create;
      try
        St.Text := AProfile.Autoexec;
        Lines.AddStrings(St);
      finally
        St.Free;
      end;
    end;

    // Run komande (BuildRunCommands): najduzi preklapajuci mount
    ExeAbs := AProfile.ResolvePath(AProfile.GameExe);
    ExeDir := IncludeTrailingPathDelimiter(ExtractFilePath(ExeAbs));
    BestLetter := '';
    BestLen := 0;
    BestInside := '';
    for i := 0 to AProfile.Mounts.Count - 1 do
    begin
      St := ValueToList(AProfile.Mounts[i]);
      try
        if St.Count < 3 then Continue;
        if (UpperCase(Trim(St[1])) <> 'DRIVE') and (UpperCase(Trim(St[1])) <> 'CDROM') and
           (UpperCase(Trim(St[1])) <> 'FLOPPY') then Continue;
        Inside := IncludeTrailingPathDelimiter(AProfile.ResolvePath(Trim(St[0])));
        if Copy(ExeDir, 1, Length(Inside)) = Inside then
        begin
          if (BestLetter = '') or (Length(Inside) > BestLen) then
          begin
            BestLen := Length(Inside);
            BestLetter := Trim(St[2]);
            BestInside := Copy(ExeDir, BestLen + 1, MaxInt);
          end;
        end;
      finally
        St.Free;
      end;
    end;

    if BestLetter <> '' then
    begin
      Lines.Add(BestLetter + ':');
      Lines.Add('cd\');
      BestInside := StringReplace(BestInside, '/', '\', [rfReplaceAll]);
      if Trim(BestInside) <> '' then
        Lines.Add('cd \' + BestInside);
    end
    else if ExeDir <> '' then
    begin
      // Fallback (nas profili bez mountova): mount exe foldera kao C:
      if AProfile.Mounts.Count = 0 then
      begin
        Lines.Add('C:');
        Lines.Add('cd\');
      end
      else
      begin
        Lines.Add('mount C "' + ExeDir + '"');
        Lines.Add('C:');
        Lines.Add('cd\');
      end;
    end;

    if ExtractFileName(ExeAbs) <> '' then
    begin
      if AProfile.GameParameters <> '' then
        Lines.Add(ExtractFileName(ExeAbs) + ' ' + AProfile.GameParameters)
      else
        Lines.Add(ExtractFileName(ExeAbs));
    end;

    // Finalization iz profa, pa exit ako CloseOnExit
    St := DecodeToList(IniS('Extra', 'Finalization', ''));
    try
      Lines.AddStrings(St);
    finally
      St.Free;
    end;
    if IniB('Extra', 'CloseOnExit', False) and (AProfile.GameExe <> '') then
      Lines.Add('exit');

    Lines.SaveToFile(AConfPath);
    Result := True;
  except
    Result := False;
    raise;
  end;
  Lines.Free;
end;

function DecodeToList(const S: string): TStringList;
begin
  Result := TStringList.Create;
  if Trim(S) = '' then Exit;
  Result.Text := DecodeMultiline(S);
  // TStringList.Text na Linuxu dijeli po #10; ocisti #13 na krajevima linija
  // (vec radi DecodeMultiline koji cuva [13][10] kao CRLF; Text to mijesa,
  //  pa normalizujemo: linije bez #13 su ovdje vec ociscene od vecine)
end;

{ Razdvaja dodatne command line parametre kao sto to radi Windows
  command line: navodnici grupisju argument, razmaci razdvajaju. }
procedure AddCommandLineParams(Params: TStrings; const S: string);
var
  i: Integer;
  Cur: string;
  InQuotes: Boolean;
  C: Char;
begin
  Cur := '';
  InQuotes := False;
  for i := 1 to Length(S) do
  begin
    C := S[i];
    if C = '"' then
      InQuotes := not InQuotes
    else if (C = ' ') and not InQuotes then
    begin
      if Cur <> '' then
      begin
        Params.Add(Cur);
        Cur := '';
      end;
    end
    else
      Cur := Cur + C;
  end;
  if Cur <> '' then
    Params.Add(Cur);
end;

function LaunchProfile(AProfile: TGameProfile; out AError: string): Boolean;
var
  Emulator, ConfPath: string;
  Proc: TProcess;
  SafeName: string;
  i: Integer;
begin
  Result := False;
  AError := '';
  Emulator := FindDOSBoxForProfile(AProfile);
  if Emulator = '' then
  begin
    AError := 'DOSBox Staging not found.' + LineEnding +
      'Expected bundled copy in DOSBoxStaging folder next to the program.';
    Exit;
  end;
  SafeName := AProfile.Name;
  for i := 1 to Length(SafeName) do
    if not (SafeName[i] in ['A'..'Z', 'a'..'z', '0'..'9', '-', '_']) then
      SafeName[i] := '_';
  ConfPath := GetTempDir + 'lazdfend-' + SafeName + '.conf';
  try
    if not WriteProfileConf(AProfile, ConfPath) then
    begin
      AError := 'Could not write DOSBox configuration file.';
      Exit;
    end;
  except
    on E: Exception do
    begin
      AError := 'Could not write DOSBox configuration: ' + E.Message;
      Exit;
    end;
  end;

  Proc := TProcess.Create(nil);
  try
    Proc.Executable := Emulator;
    Proc.Parameters.Add('--noprimaryconf');
    Proc.Parameters.Add('--conf');
    Proc.Parameters.Add(ConfPath);
    if PrgSetup <> nil then
      AddCommandLineParams(Proc.Parameters, PrgSetup.DOSBoxCommandLineParameters);
    if (AProfile.DataDir <> '') and DirectoryExists(AProfile.DataDir) then
      Proc.CurrentDirectory := AProfile.DataDir;
    Proc.Execute;
    Result := True;
  except
    on E: Exception do
    begin
      AError := 'Could not start DOSBox Staging (' + Emulator + '): ' + E.Message;
      Result := False;
    end;
  end;
  Proc.Free;
end;

end.
