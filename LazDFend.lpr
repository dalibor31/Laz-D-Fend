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
  ProfileMountEditorFormUnit, ScanGamesFolderFormUnit;

{ SingleInstanceOnly (oracle SingleInstanceUnit: named event + druga
  instanca se terminise; kod nas bez aktivacije prve instance -
  druga se odbija sa porukom). Unix: flock na lock fajlu u temp
  folderu (drzi se do kraja procesa); Windows: named mutex. }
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
    ShowMessage('D-Fend Reloaded is already running.' + LineEnding +
      'Close the running instance first.');
    Halt(0);
  end;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'D-Fend Reloaded';
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
