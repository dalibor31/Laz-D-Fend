program LazDFend;

{$mode objfpc}{$H+}

uses
  {$IFDEF UNIX}
  cthreads,
  {$ENDIF}
  Interfaces, // this includes the LCL widgetset
  Forms, MainFormUnit, ProfileEditorFormUnit, SetupFormUnit, WizardFormUnit,
  GameProfileUnit, DosBoxUnit, PrgSetupUnit, ViewImageFormUnit,
  ProfileMountEditorFormUnit, ScanGamesFolderFormUnit;

begin
  RequireDerivedFormResource := True;
  Application.Scaled := True;
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.Title := 'D-Fend Reloaded';
  Application.CreateForm(TMainForm, MainForm);
  Application.Run;
end.
