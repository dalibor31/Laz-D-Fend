unit WizardFormUnit;

{ Wizard za dodavanje igre - po ugledu na originalni WizardForm
  (koraci: program file -> game info -> template -> finish).
  UI faza: koraci su vizuelni stub, Next/Back mijenjaju opis. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls;

type
  TWizardForm = class(TForm)
    PanelHeader: TPanel;
    lblWizardTitle: TLabel;
    lblStep: TLabel;
    lblStepDesc: TLabel;
    lblGameExe: TLabel;
    edtGameExe: TEdit;
    btnBrowse: TButton;
    lblGameName: TLabel;
    edtGameName: TEdit;
    PanelButtons: TPanel;
    btnBack: TButton;
    btnNext: TButton;
    btnFinish: TButton;
    btnCancel: TButton;
    OpenDialogExe: TOpenDialog;
    procedure FormCreate(Sender: TObject);
    procedure btnNextClick(Sender: TObject);
    procedure btnBackClick(Sender: TObject);
    procedure btnFinishClick(Sender: TObject);
    procedure btnBrowseClick(Sender: TObject);
  private
    FStep: Integer;
    procedure UpdateStep;
  public
    function GameExeFile: string;
    function GameName: string;
  end;

var
  WizardForm: TWizardForm;

implementation

{$R *.lfm}

const
  StepTitles: array[0..2] of string = (
    '1. Program file',
    '2. Game information',
    '3. Finish'
  );
  StepDescs: array[0..2] of string = (
    'Choose the main executable file of the game (EXE, COM or BAT).',
    'Enter the name under which the game will appear in the list.',
    'Click Finish to create the profile. Settings can be changed later in the profile editor.'
  );

procedure TWizardForm.FormCreate(Sender: TObject);
begin
  FStep := 0;
  UpdateStep;
end;

procedure TWizardForm.UpdateStep;
begin
  lblStep.Caption := StepTitles[FStep];
  lblStepDesc.Caption := StepDescs[FStep];
  btnBack.Enabled := FStep > 0;
  btnNext.Enabled := FStep < 2;
  btnFinish.Enabled := FStep = 2;
  // prva dva koraka dijele ista polja, skupljena radi jednostavnosti UI faze
  edtGameExe.Visible := FStep < 2;
  lblGameExe.Visible := FStep < 2;
  btnBrowse.Visible := FStep < 2;
  edtGameName.Visible := FStep < 2;
  lblGameName.Visible := FStep < 2;
end;

procedure TWizardForm.btnNextClick(Sender: TObject);
begin
  if FStep < 2 then
  begin
    Inc(FStep);
    UpdateStep;
  end;
end;

procedure TWizardForm.btnBackClick(Sender: TObject);
begin
  if FStep > 0 then
  begin
    Dec(FStep);
    UpdateStep;
  end;
end;

procedure TWizardForm.btnFinishClick(Sender: TObject);
begin
  ModalResult := mrOk;
end;

procedure TWizardForm.btnBrowseClick(Sender: TObject);
begin
  if OpenDialogExe.Execute then
  begin
    edtGameExe.Text := OpenDialogExe.FileName;
    if edtGameName.Text = '' then
      edtGameName.Text := ChangeFileExt(ExtractFileName(OpenDialogExe.FileName), '');
  end;
end;

function TWizardForm.GameExeFile: string;
begin
  Result := edtGameExe.Text;
end;

function TWizardForm.GameName: string;
begin
  Result := edtGameName.Text;
end;

end.
