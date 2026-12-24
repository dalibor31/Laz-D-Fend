unit ScummVMUnit;

{ ScummVM launch - counterpart of oracle ScummVMUnit.pas:
  BuildScummVMIniFile + GetScummVMCommandLine + RunScummVMGame.
  - temp scummvm ini: [scummvm] global part + [DFR<target>] part
    (DFR prefix so we don't touch the user's target in their ini)
  - keys from the default scummvm ini/rc [scummvm] section are copied
  - command: <exe> [global parameters+profile parameters]
      [--no-console] --config="<temp ini>"
      [--render-mode=X] [--platform=Y] DFR<target>
  Linux adaptations: exe 'scummvm', default ini
  ~/.config/scummvm/scummvmrc (then ~/.scummvmrc, then next to exe);
  CenterScummVMWindow: on Windows applied as in oracle
  (pause then center window by PID), on Linux skipped
  (the window manager places the window itself; X11 has no PID equivalent). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Process, GameProfileUnit, PrgSetupUnit;

function ProfileIsScummVM(AProfile: TGameProfile): Boolean;
function ScummVMDefaultIniPath: string;
function ParseScummVMGamesList(AStrings: TStringList;
  ADescriptions: TStringList): Boolean;
function GetScummVMGamesDescriptions(ADescriptions: TStringList;
  out AError: string): Boolean;
function FindScummVMExe(out AError: string): string;
function BuildScummVMIni(AProfile: TGameProfile): TStringList;
function LaunchScummVMProfile(AProfile: TGameProfile; out AError: string;
  out AProc: TProcess): Boolean;

implementation

uses
  IniFiles, DosBoxUnit, HistoryUnit, LanguageSetupUnit
{$IFDEF WINDOWS}
  , Windows
{$ENDIF}
  ;

{$IFDEF WINDOWS}
{ Oracle CenterWindowFromProcessID (CommonTools): finds a visible
  caption window of the process and centers it on the screen. }
function CenterEnumProc(Wnd: HWND; LParam: LPARAM): BOOL; stdcall;
var
  Pid: Cardinal;
  Style: Cardinal;
  R: TRect;
begin
  Result := True;
  GetWindowThreadProcessId(Wnd, Pid);
  if Pid <> Cardinal(LParam) then Exit;
  Style := Cardinal(GetWindowLong(Wnd, GWL_STYLE));
  if ((Style and WS_VISIBLE) <> 0) and ((Style and WS_CAPTION) <> 0) and
     ((Style and WS_SYSMENU) <> 0) and ((Style and WS_DISABLED) = 0) and
     ((Style and WS_TABSTOP) = 0) then
  begin
    GetWindowRect(Wnd, R);
    SetWindowPos(Wnd, HWND_TOP,
      (GetSystemMetrics(SM_CXSCREEN) div 2) - ((R.Right - R.Left) div 2),
      (GetSystemMetrics(SM_CYSCREEN) div 2) - ((R.Bottom - R.Top) div 2),
      0, 0, SWP_SHOWWINDOW or SWP_NOSIZE);
  end;
end;

procedure CenterWindowsOfProcess(APid: Cardinal);
begin
  Sleep(1000);
  EnumWindows(@CenterEnumProc, APid);
end;
{$ENDIF}

function SvmS(AProfile: TGameProfile; const AKey, ADef: string): string;
begin
  Result := AProfile.IniReadString('ScummVM', AKey, ADef);
end;

function SvmB(AProfile: TGameProfile; const AKey: string;
  ADef: Boolean): Boolean;
var
  V: string;
begin
  V := Trim(AProfile.IniReadString('ScummVM', AKey, ''));
  if V = '' then
    Result := ADef
  else
    Result := SameText(V, 'true') or (V = '1') or SameText(V, 'yes');
end;

function SvmI(AProfile: TGameProfile; const AKey: string;
  ADef: Integer): Integer;
begin
  Result := AProfile.IniReadInteger('ScummVM', AKey, ADef);
end;

function ProfileIsScummVM(AProfile: TGameProfile): Boolean;
begin
  Result := False;
  if AProfile = nil then Exit;
  Result := SameText(Trim(AProfile.IniReadString('Extra', 'ProfileMode', '')),
    'ScummVM');
end;

function ScummVMExeName: string;
begin
{$IFDEF WINDOWS}
  Result := 'scummvm.exe';
{$ELSE}
  Result := 'scummvm';
{$ENDIF}
end;

function FindInPathS(const AName: string): string;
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
  PathEnv := SysUtils.GetEnvironmentVariable('PATH');
  i := 1;
  while i <= Length(PathEnv) do
  begin
    Len := Pos(Sep, Copy(PathEnv, i, Length(PathEnv)));
    if Len = 0 then Len := Length(PathEnv) - i + 2;
    Dir := Copy(PathEnv, i, Len - 1);
    if (Dir <> '') and FileExists(Dir + PathDelim + AName) then
    begin
      Result := Dir + PathDelim + AName;
      Exit;
    end;
    i := i + Len;
  end;
end;

function FindScummVMExe(out AError: string): string;
var
  Loc, Dir: string;
begin
  Result := '';
  AError := '';
  Loc := '';
  if PrgSetup <> nil then Loc := Trim(PrgSetup.ScummVMPath);
  if Loc <> '' then
  begin
    if FileExists(Loc) then
    begin
      Result := Loc;
      Exit;
    end;
    Dir := Loc;
    if DirectoryExists(Dir) then
    begin
      Dir := IncludeTrailingPathDelimiter(Dir);
      if FileExists(Dir + ScummVMExeName) then
      begin
        Result := Dir + ScummVMExeName;
        Exit;
      end;
{$IFDEF WINDOWS}
      if FileExists(Dir + 'scummvm.exe') then
      begin
        Result := Dir + 'scummvm.exe';
        Exit;
      end;
{$ENDIF}
    end;
    { relative path with respect to the program folder }
    Dir := FindProgramDir + StringReplace(Loc, '\', '/', [rfReplaceAll]);
    if FileExists(Dir) then
    begin
      Result := Dir;
      Exit;
    end;
    if DirectoryExists(Dir) then
    begin
      Dir := IncludeTrailingPathDelimiter(Dir);
      if FileExists(Dir + ScummVMExeName) then
      begin
        Result := Dir + ScummVMExeName;
        Exit;
      end;
    end;
  end;
  Result := FindInPathS(ScummVMExeName);
  if Result = '' then
    AError := LangStr('LazDFend', 'ScummVMNotFound',
      'ScummVM not found.[13][10]Install ScummVM or set its path in Program options > ScummVM.');
end;

function FindDefaultScummVMIni(const AExePath: string): string;
var
  Home, Xdg, ExeDir: string;
begin
  Result := '';
{$IFDEF UNIX}
  Xdg := SysUtils.GetEnvironmentVariable('XDG_CONFIG_HOME');
  if Xdg = '' then
  begin
    Home := SysUtils.GetEnvironmentVariable('HOME');
    if Home <> '' then Xdg := Home + PathDelim + '.config';
  end;
  if Xdg <> '' then
  begin
    Result := Xdg + PathDelim + 'scummvm' + PathDelim + 'scummvmrc';
    if FileExists(Result) then Exit;
  end;
  Home := SysUtils.GetEnvironmentVariable('HOME');
  if Home <> '' then
  begin
    Result := Home + PathDelim + '.scummvmrc';
    if FileExists(Result) then Exit;
  end;
{$ELSE}
  Result := SysUtils.GetEnvironmentVariable('APPDATA') + PathDelim + 'ScummVM' +
    PathDelim + 'scummvm.ini';
  if FileExists(Result) then Exit;
{$ENDIF}
  ExeDir := ExtractFilePath(AExePath);
  if ExeDir <> '' then
  begin
    Result := ExeDir + 'scummvm.ini';
    if FileExists(Result) then Exit;
    Result := ExeDir + 'scummvmrc';
    if FileExists(Result) then Exit;
  end;
  Result := '';
end;

function ScummVMDefaultIniPath: string;
var
  Err, Exe: string;
begin
  Exe := FindScummVMExe(Err);
  Result := FindDefaultScummVMIni(Exe);
end;

{ Counterpart of Oracle ScummVMToolsUnit.LoadListFromScummVMStringList:
  lines from the output of `scummvm -z`, after the '---' separator pairs
  id/description; J = position of the first space in the separator. }
function ParseScummVMGamesList(AStrings: TStringList;
  ADescriptions: TStringList): Boolean;
var
  Mode, i, J: Integer;
  Line: string;
begin
  Result := False;
  Mode := 0;
  J := 10;
  ADescriptions.Clear;
  for i := 0 to AStrings.Count - 1 do
  begin
    Line := AStrings[i];
    case Mode of
      0:
        if Copy(Line, 1, 3) = '---' then
        begin
          J := Pos(' ', Line);
          Mode := 1;
        end;
      1:
        ADescriptions.Add(Trim(Copy(Line, J + 1, MaxInt)));
    end;
  end;
  Result := (Mode = 1);
end;

function GetScummVMGamesDescriptions(ADescriptions: TStringList;
  out AError: string): Boolean;
var
  Exe, OutStr: string;
  Lines: TStringList;
begin
  Result := False;
  AError := '';
  Exe := FindScummVMExe(AError);
  if Exe = '' then Exit;
  { RunCommand reads stdout while the process runs; the old poUsePipes+poWaitOnExit
    could hang because `scummvm -z` output is larger than the pipe buffer. }
  try
    if not RunCommand(Exe, ['-z'], OutStr) then
      OutStr := '';
  except
    on E: Exception do
    begin
      AError := E.Message;
      Exit;
    end;
  end;
  Lines := TStringList.Create;
  try
    Lines.Text := OutStr;
    Result := ParseScummVMGamesList(Lines, ADescriptions);
  finally
    Lines.Free;
  end;
  if not Result then
    AError := LangStr('LazDFend', 'ScummVMCouldNotReadGamesList',
      'Could not read the ScummVM games list.');
end;

function B2S(B: Boolean): string;
begin
  if B then Result := 'true' else Result := 'false';
end;

function BuildScummVMIni(AProfile: TGameProfile): TStringList;
var
  St1, St2, Keys: TStringList;
  Target, S, Lk, GamePath, SavePath: string;
  Sect: TStringList;
  Ini: TMemIniFile;
  DefaultIniFile, ExePath, Err: string;
  i: Integer;
begin
  Result := TStringList.Create;
  St1 := TStringList.Create;
  St2 := TStringList.Create;
  Keys := TStringList.Create;
  try
    Target := Trim(SvmS(AProfile, 'GameName', ''));
    St1.Add('[scummvm]');
    St1.Add('gfx_mode=' + SvmS(AProfile, 'Filter', '2x'));
    St1.Add('fullscreen=' + B2S(AProfile.Fullscreen));
    St1.Add('confirm_exit=' + B2S(SvmB(AProfile, 'ConfirmExit', False)));
    {$IFDEF WINDOWS}
    if (PrgSetup <> nil) and PrgSetup.HideScummVMConsole then
      St1.Add('console=false');
    {$ENDIF}

    St2.Add('[DFR' + Target + ']');
    St2.Add('gameid=' + Target);

    GamePath := '';
    if Trim(SvmS(AProfile, 'GamePath', '')) <> '' then
      GamePath := IncludeTrailingPathDelimiter(
        MakeAbsPath(SvmS(AProfile, 'GamePath', ''), AProfile.BaseDir));
    St2.Add('path=' + GamePath);

    SavePath := '';
    if Trim(SvmS(AProfile, 'Savepath', '')) <> '' then
      SavePath := IncludeTrailingPathDelimiter(
        MakeAbsPath(SvmS(AProfile, 'Savepath', ''), AProfile.BaseDir))
    else
      SavePath := GamePath;
    St2.Add('savepath=' + SavePath);

    St2.Add('autosave_period=' + IntToStr(SvmI(AProfile, 'AutosavePeriod', 300)));
    if Trim(SvmS(AProfile, 'Language', '')) <> '' then
      St2.Add('language=' + SvmS(AProfile, 'Language', ''));
    St2.Add('music_volume=' + IntToStr(SvmI(AProfile, 'MusicVolume', 192)));
    St2.Add('speech_volume=' + IntToStr(SvmI(AProfile, 'SpeechVolume', 192)));
    St2.Add('sfx_volume=' + IntToStr(SvmI(AProfile, 'SFXVolume', 192)));
    St2.Add('midi_gain=' + IntToStr(SvmI(AProfile, 'MIDIGain', 100)));
    St2.Add('output_rate=' + IntToStr(SvmI(AProfile, 'SampleRate', 22050)));
    St2.Add('aspect_ratio=' +
      B2S(AProfile.IniReadBool('render', 'aspect', False)));
    S := SvmS(AProfile, 'MusicDriver', 'auto');
    if (S <> '') and (S[Length(S)] = ')') then
      SetLength(S, Length(S) - 1);
    St2.Add('music_driver=' + S);
    St2.Add('native_mt32=' + B2S(SvmB(AProfile, 'NativeMT32', False)));
    St2.Add('enable_gs=' + B2S(SvmB(AProfile, 'EnableGS', False)));
    St2.Add('multi_midi=' + B2S(SvmB(AProfile, 'MultiMIDI', False)));
    St2.Add('talkspeed=' + IntToStr(SvmI(AProfile, 'TalkSpeed', 60)));
    St2.Add('speech_mute=' + B2S(SvmB(AProfile, 'SpeechMute', False)));
    St2.Add('subtitles=' + B2S(SvmB(AProfile, 'Subtitles', True)));
    St2.Add('cdrom=' + IntToStr(SvmI(AProfile, 'CDROM', 0)));
    St2.Add('joystick_num=' + IntToStr(SvmI(AProfile, 'JoystickNum', 0)));
    if Trim(SvmS(AProfile, 'ExtraPath', '')) <> '' then
      St2.Add('extrapath=' + MakeAbsPath(SvmS(AProfile, 'ExtraPath', ''),
        AProfile.BaseDir));

    Lk := LowerCase(Target);
    if (Lk = 'sky') or (Lk = 'queen') then
      St2.Add('alt_intro=' + B2S(SvmB(AProfile, 'AltIntro', False)));
    if Lk = 'sword2' then
    begin
      St2.Add('gfx_details=' + IntToStr(SvmI(AProfile, 'GFXDetails', 3)));
      St2.Add('music_mute=' + B2S(SvmB(AProfile, 'MusicMute', False)));
      St2.Add('object_labels=' + B2S(SvmB(AProfile, 'ObjectLabels', False)));
      St2.Add('reverse_stereo=' + B2S(SvmB(AProfile, 'ReverseStereo', False)));
      St2.Add('sfx_mute=' + B2S(SvmB(AProfile, 'SFXMute', False)));
    end;
    if (Lk = 'queen') or (Lk = 'simon1') or (Lk = 'simon2') then
    begin
      St2.Add('music_mute=' + B2S(SvmB(AProfile, 'MusicMute', False)));
      St2.Add('sfx_mute=' + B2S(SvmB(AProfile, 'SFXMute', False)));
    end;
    if Lk = 'kyra1' then
      St2.Add('walkspeed=' + IntToStr(SvmI(AProfile, 'Walkspeed', 2)));

    { themepath/gui_theme/extrapath + other [scummvm] keys from
      the default ini (oracle AddKeysFromDefaultScummVMIni) }
    ExePath := FindScummVMExe(Err);
    DefaultIniFile := FindDefaultScummVMIni(ExePath);
    if DefaultIniFile <> '' then
    begin
      Ini := TMemIniFile.Create(DefaultIniFile);
      try
        S := Ini.ReadString('scummvm', 'themepath', '');
        if S = '' then S := ExtractFilePath(ExePath);
        St1.Add('themepath=' + S);
        S := Ini.ReadString('scummvm', 'gui_theme', '');
        St1.Add('gui_theme=' + S);
        S := Ini.ReadString('scummvm', 'extrapath', '');
        if S = '' then S := ExtractFilePath(ExePath);
        St1.Add('extrapath=' + S);
        for i := 0 to St1.Count - 1 do
        begin
          S := Trim(UpperCase(St1[i]));
          if (S <> '') and (S[1] <> '[') and (Pos('=', S) > 0) then
            Keys.Add(Trim(Copy(S, 1, Pos('=', S) - 1)));
        end;
        for i := 0 to St2.Count - 1 do
        begin
          S := Trim(UpperCase(St2[i]));
          if (S <> '') and (S[1] <> '[') and (Pos('=', S) > 0) then
            Keys.Add(Trim(Copy(S, 1, Pos('=', S) - 1)));
        end;
        Sect := TStringList.Create;
        try
          Ini.ReadSection('scummvm', Sect);
          for i := 0 to Sect.Count - 1 do
          begin
            if Keys.IndexOf(UpperCase(Sect[i])) >= 0 then Continue;
            St1.Add(Sect[i] + '=' + Ini.ReadString('scummvm', Sect[i], ''));
            Keys.Add(UpperCase(Sect[i]));
          end;
        finally
          Sect.Free;
        end;
      finally
        Ini.Free;
      end;
    end
    else
      St1.Add('themepath="' + ExtractFilePath(ExePath) + '"');

    Result.AddStrings(St1);
    Result.Add('');
    Result.AddStrings(St2);

    S := AProfile.IniReadString('Extra', 'CustomSettings', '');
    if Trim(S) <> '' then
    begin
      Result.Add('');
      Sect := TStringList.Create;
      try
        Sect.Text := DecodeMultiline(S);
        Result.AddStrings(Sect);
      finally
        Sect.Free;
      end;
    end;
  finally
    St1.Free;
    St2.Free;
    Keys.Free;
  end;
end;

function LaunchScummVMProfile(AProfile: TGameProfile; out AError: string;
  out AProc: TProcess): Boolean;
var
  Exe, Target, IniPath, CaptureDir, LogFile: string;
  Lines, Params: TStringList;
  Proc: TProcess;
  i: Integer;

  procedure AddAllParams(AList: TStrings);
  var
    j: Integer;
  begin
    for j := 0 to Params.Count - 1 do
      AList.Add(Params[j]);
  end;

begin
  Result := False;
  AProc := nil;
  AError := '';
  if AProfile = nil then
  begin
    AError := LangStr('LazDFend', 'ErrNoProfileSelected', 'No profile selected.');
    Exit;
  end;
  Exe := FindScummVMExe(AError);
  if Exe = '' then Exit;
  Target := Trim(SvmS(AProfile, 'GameName', ''));
  if Target = '' then
  begin
    AError := LangStr('LazDFend', 'ScummVMNoGameTarget',
      'This ScummVM profile has no game target ([ScummVM] GameName).');
    Exit;
  end;

  Lines := BuildScummVMIni(AProfile);
  IniPath := GetTempDir + 'lazdfend-scummvm.ini';
  try
    try
      Lines.SaveToFile(IniPath);
    except
      on E: Exception do
      begin
        AError := Format(LangStr('LazDFend', 'ScummVMCouldNotWriteConfig',
          'Could not write ScummVM config: %s'), [E.Message]);
        Exit;
      end;
    end;
  finally
    Lines.Free;
  end;

  CaptureDir := '';
  if Trim(AProfile.CaptureDir) <> '' then
  begin
    CaptureDir := AProfile.ResolvePath(AProfile.CaptureDir);
    ForceDirectories(CaptureDir);
  end;

  Params := TStringList.Create;
  try
    if PrgSetup <> nil then
    begin
      AddCommandLineParams(Params, PrgSetup.ScummVMAdditionalCommandLine);
      {$IFDEF WINDOWS}
      if PrgSetup.HideScummVMConsole then
        Params.Add('--no-console');
      {$ENDIF}
    end;
    AddCommandLineParams(Params,
      Trim(SvmS(AProfile, 'AdditionalParameters', '')));
    Params.Add('--config=' + IniPath);
    if Trim(SvmS(AProfile, 'RenderMode', '')) <> '' then
      Params.Add('--render-mode=' + Trim(SvmS(AProfile, 'RenderMode', '')));
    if Trim(SvmS(AProfile, 'Platform', '')) <> '' then
      Params.Add('--platform=' + Trim(SvmS(AProfile, 'Platform', '')));
    Params.Add('DFR' + Target);

    Proc := TProcess.Create(nil);
    try
      if CaptureDir <> '' then
        Proc.CurrentDirectory := CaptureDir
      else if Trim(SvmS(AProfile, 'GamePath', '')) <> '' then
        Proc.CurrentDirectory := IncludeTrailingPathDelimiter(
          MakeAbsPath(SvmS(AProfile, 'GamePath', ''), AProfile.BaseDir))
      else
        Proc.CurrentDirectory := ExtractFilePath(Exe);
{$IFDEF UNIX}
      if (PrgSetup <> nil) and PrgSetup.HideScummVMConsole then
      begin
        LogFile := GetTempDir + 'lazdfend-scummvm.log';
        Proc.Executable := '/bin/sh';
        Proc.Parameters.Add('-c');
        Proc.Parameters.Add('exec "$@" >>"' + LogFile + '" 2>&1');
        Proc.Parameters.Add('lazdfend-scummvm');
        Proc.Parameters.Add(Exe);
        AddAllParams(Proc.Parameters);
      end
      else
      begin
        Proc.Executable := Exe;
        AddAllParams(Proc.Parameters);
      end;
{$ELSE}
      Proc.Executable := Exe;
      AddAllParams(Proc.Parameters);
{$ENDIF}
      Proc.Execute;
      HistoryAdd(AProfile.Name);
{$IFDEF WINDOWS}
      { Oracle: if CenterScummVMWindow is set and it's not fullscreen,
        pause 1s then center the window. Skipped on Linux
        (see note in the unit header). }
      if (PrgSetup <> nil) and PrgSetup.CenterScummVMWindow and
         (not AProfile.Fullscreen) then
        CenterWindowsOfProcess(Cardinal(Proc.ProcessID));
{$ENDIF}
      AProc := Proc;
      Result := True;
    except
      on E: Exception do
      begin
        AError := Format(LangStr('LazDFend', 'ScummVMCouldNotStart',
          'Could not start ScummVM (%s): %s'), [Exe, E.Message]);
        Proc.Free;
      end;
    end;
  finally
    Params.Free;
  end;
end;

end.
