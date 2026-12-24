unit ViewImageFormUnit;

{ Image viewer - modeled after the original ViewImageFormUnit
  (734x434+, toolbar Previous/Next...). Here minimal:
  1:1 image in a scrollbox, Previous/Next through the folder, Close. }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls, Buttons;

type
  TViewImageForm = class(TForm)
    ScrollBox1: TScrollBox;
    ImgView: TImage;
    PanelButtons: TPanel;
    btnPrevious: TBitBtn;
    btnNext: TBitBtn;
    btnClose: TBitBtn;
    lblInfo: TLabel;
    procedure btnPreviousClick(Sender: TObject);
    procedure btnNextClick(Sender: TObject);
    procedure FormShow(Sender: TObject);
  private
    FFiles: TStringList;
    FIndex: Integer;
    procedure FormCloseFree(Sender: TObject; var CloseAction: TCloseAction);
    procedure LoadCurrent;
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
    { AFiles: full list of paths in the folder; AIndex: starting image }
    procedure ShowFileList(AFiles: TStringList; AIndex: Integer);
    class procedure ShowImage(AParent: TComponent; AFiles: TStringList; AIndex: Integer);
    class procedure ShowImageModeless(AParent: TComponent; AFiles: TStringList; AIndex: Integer);
  end;

var
  ViewImageForm: TViewImageForm;

implementation

uses
  DialogIconsUnit, LanguageSetupUnit;

{$R *.lfm}

constructor TViewImageForm.Create(AOwner: TComponent);
begin
  inherited Create(AOwner);
  FFiles := TStringList.Create;
  FIndex := 0;
end;

destructor TViewImageForm.Destroy;
begin
  FFiles.Free;
  inherited Destroy;
end;

procedure TViewImageForm.ShowFileList(AFiles: TStringList; AIndex: Integer);
begin
  FFiles.Assign(AFiles);
  FIndex := AIndex;
  if (FIndex < 0) or (FIndex >= FFiles.Count) then FIndex := 0;
end;

procedure TViewImageForm.LoadCurrent;
begin
  if (FIndex < 0) or (FIndex >= FFiles.Count) then Exit;
  try
    ImgView.Picture.LoadFromFile(FFiles[FIndex]);
  except
    lblInfo.Caption := LangStr('LazDFend', 'CouldNotLoadImage', 'Could not load image.');
    Exit;
  end;
  Caption := ExtractFileName(FFiles[FIndex]);
  lblInfo.Caption := Format('%d / %d - %dx%d', [FIndex + 1, FFiles.Count,
    ImgView.Picture.Width, ImgView.Picture.Height]);
  btnPrevious.Enabled := FIndex > 0;
  btnNext.Enabled := FIndex < FFiles.Count - 1;
  ScrollBox1.ScrollInView(ImgView);
end;

procedure TViewImageForm.FormShow(Sender: TObject);
begin
  Caption := LangStr('ViewImageForm', 'Caption', 'View image');
  btnPrevious.Caption := LangStr('WizardForm', 'Button.Previous', '< Previous');
  btnNext.Caption := LangStr('WizardForm', 'Button.Next', 'Next >');
  btnClose.Caption := LangStr('Global', 'Close', 'Close');
  SetBtnGlyph(btnPrevious, 'resultset_previous.gif');
  SetBtnGlyph(btnNext, 'resultset_next.gif');
  SetBtnGlyph(btnClose, 'door_in.gif');
  LoadCurrent;
end;

procedure TViewImageForm.btnPreviousClick(Sender: TObject);
begin
  if FIndex > 0 then
  begin
    Dec(FIndex);
    LoadCurrent;
  end;
end;

procedure TViewImageForm.btnNextClick(Sender: TObject);
begin
  if FIndex < FFiles.Count - 1 then
  begin
    Inc(FIndex);
    LoadCurrent;
  end;
end;

procedure TViewImageForm.FormCloseFree(Sender: TObject;
  var CloseAction: TCloseAction);
begin
  CloseAction := caFree;
end;

class procedure TViewImageForm.ShowImageModeless(AParent: TComponent; AFiles: TStringList; AIndex: Integer);
var
  F: TViewImageForm;
begin
  F := TViewImageForm.Create(AParent);
  F.OnClose := @F.FormCloseFree;
  F.ShowFileList(AFiles, AIndex);
  F.Show;
end;

class procedure TViewImageForm.ShowImage(AParent: TComponent; AFiles: TStringList; AIndex: Integer);
var
  F: TViewImageForm;
begin
  F := TViewImageForm.Create(AParent);
  try
    F.ShowFileList(AFiles, AIndex);
    F.ShowModal;
  finally
    F.Free;
  end;
end;

end.
