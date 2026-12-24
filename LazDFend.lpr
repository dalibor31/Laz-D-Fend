program LazDFend;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads, BaseUnix, Unix,
  {$ENDIF}
  {$IFDEF WINDOWS}
  Windows,
  {$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, Dialogs, SysUtils, MainFormUnit, ProfileEditorFormUnit, SetupFormUnit,
  WizardFormUnit, GameProfileUnit, DosBoxUnit, PrgSetupUnit, ViewImageFormUnit,
  ProfileMountEditorFormUnit, ScanGamesFolderFormUnit, LanguageSetupUnit;

{ SingleInstanceOnly (oracle SingleInstanceUnit: named event + the second
  instance is terminated; in our implementation without activating the first instance -
  the second is refused with a message). Unix: flock on a lock file in the temp
  folder (held until the process ends); Windows: named mutex. }
{$IFDEF UNIX}
var
  LockFD: cint = -1;

function InstanceAlreadyRunning: Boolean;
var
  LockFile, UserName: string;
begin
  Result := False;
  UserName := SysUtils.GetEnvironmentVariable('USER');
  if UserName = '' then UserName := 'user';
  LockFile := GetTempDir + 'lazdfend-' + UserName + '.lock';
  LockFD := fpOpen(PChar(LockFile), O_CREAT or O_RDWR, 384);
  if LockFD < 0 then Exit;
  if fpFlock(LockFD, LOCK_EX or LOCK_NB) <> 0 then
    Result := True;
end;
{$ELSE}
var
  InstanceMutex: THandle = 0;

function InstanceAlreadyRunning: Boolean;
begin
  InstanceMutex := CreateMutex(nil, False, 'LazDFendSingleInstance');
  Result := (InstanceMutex <> 0) and (GetLastError = ERROR_ALREADY_EXISTS);
end;
{$ENDIF}

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  EnsurePrgSetup;
  if (PrgSetup <> nil) and PrgSetup.SingleInstance and
     InstanceAlreadyRunning then
  begin
    ShowMessage(LangStr('LazDFend', 'LazDFendIsAlreadyRunningClose', 'Laz-D-Fend is already running.[13][10]Close the running instance first.'));
    Halt(0);
  end;
  Application.MainFormOnTaskbar := True;
  Application.Title := LangStr('LazDFend', 'LazDFend', 'Laz-D-Fend');
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
