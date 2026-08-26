unit SetupFormUnit;

{ Program options - po ugledu na originalni SetupForm (709x434):
  kategorije lijevo, sadrzaj desno.
  Funkcionalne kategorije (UI faza 2): General (stablo/search),
  Directories (folder igara), DOSBox (bundlovani vs. sopstveni emulator,
  AskBeforeDelete), ScummVM (putanja do exe-a).
  Ostale kategorije su jos placeholderi (kao frame-ovi u originalu,
  po jedan frame po kategoriji - dolaze postepeno). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  PrgSetupUnit;

type
  TSetupForm = class(TForm)
    PanelLeft: TPanel;
    lbCategories: TListBox;
    PanelRight: TPanel;
    lblCategoryTitle: TLabel;
    lblCategoryDesc: TLabel;
    chkPlaceholder1: TCheckBox;
    chkPlaceholder2: TCheckBox;
    lblPathCaption: TLabel;
    edtPathPlaceholder: TEdit;
    btnBrowsePlaceholder: TButton;
    lblNotImpl: TLabel;
    PanelButtons: TPanel;
    btnOk: TButton;
    btnCancel: TButton;
    OpenDialogExe: TOpenDialog;
    SelectDirectoryDialog1: TSelectDirectoryDialog;
    procedure FormCreate(Sender: TObject);
    procedure lbCategoriesClick(Sender: TObject);
    procedure btnOkClick(Sender: TObject);
    procedure BrowsePlaceholderClick(Sender: TObject);
    procedure Chk1Click(Sender: TObject);
  private
    FInitialCategory: Integer;
    procedure SetInitialCategory(AValue: Integer);
    procedure UpdateCategory;
    procedure LoadCategoryControls;
    procedure SaveCurrentCategory;
    function CurrentCategory: string;
  public
    constructor Create(AOwner: TComponent); override;
    property InitialCategory: Integer read FInitialCategory write SetInitialCategory;
  end;

var
  SetupForm: TSetupForm;

implementation

uses
  DosBoxUnit;

{$R *.lfm}

const
  Categories: array[0..11] of string = (
    'General', 'Appearance', 'Games list', 'Directories', 'Language',
    'Profile editor', 'Default values', 'DOSBox', 'ScummVM',
    'Programs', 'Compression', 'Update / Service'
  );
  CategoryDesc: array[0..11] of string = (
    'Basic behaviour of the program window and startup.',
    'Colours, fonts and general look of the interface.',
    'Columns, icons and screenshots shown in the games list.',
    'Folders for games, captures, icons and temporary files.',
    'Language of the user interface and DOSBox language files.',
    'Which profile editor is used and its default tabs.',
    'Default values used when creating a new profile.',
    'DOSBox emulator used to run DOS games.',
    'ScummVM path and global ScummVM options.',
    'External helper programs (encoders, image tools...).',
    'ZIP/7Z programs and compression level for packages.',
    'Update checks, statistics, logs and data privacy.'
  );

constructor TSetupForm.Create(AOwner: TComponent);
begin
  FInitialCategory := 0;
  inherited Create(AOwner);
end;

procedure TSetupForm.SetInitialCategory(AValue: Integer);
begin
  FInitialCategory := AValue;
  if (lbCategories <> nil) and (AValue >= 0) and (AValue <= High(Categories)) then
  begin
    lbCategories.ItemIndex := AValue;
    UpdateCategory;
  end;
end;

function TSetupForm.CurrentCategory: string;
begin
  Result := '';
  if (lbCategories.ItemIndex >= 0) and (lbCategories.ItemIndex <= High(Categories)) then
    Result := Categories[lbCategories.ItemIndex];
end;

procedure TSetupForm.SaveCurrentCategory;
begin
  if PrgSetup = nil then Exit;
  if CurrentCategory = 'General' then
  begin
    PrgSetup.ShowFilterTree := chkPlaceholder1.Checked;
    PrgSetup.ShowSearchBox := chkPlaceholder2.Checked;
  end
  else if CurrentCategory = 'Directories' then
  begin
    PrgSetup.GamesDir := Trim(edtPathPlaceholder.Text);
  end
  else if CurrentCategory = 'DOSBox' then
  begin
    if chkPlaceholder1.Checked then
      PrgSetup.DOSBoxLocation := ''
    else
      PrgSetup.DOSBoxLocation := Trim(edtPathPlaceholder.Text);
    PrgSetup.AskBeforeDelete := chkPlaceholder2.Checked;
  end
  else if CurrentCategory = 'ScummVM' then
  begin
    PrgSetup.ScummVMPath := Trim(edtPathPlaceholder.Text);
  end;
end;

procedure TSetupForm.LoadCategoryControls;
var
  Cat: string;
  ShowChecks, ShowPath, IsImplemented: Boolean;
begin
  Cat := CurrentCategory;
  ShowChecks := (Cat = 'General') or (Cat = 'DOSBox');
  ShowPath := (Cat = 'Directories') or (Cat = 'DOSBox') or (Cat = 'ScummVM');
  IsImplemented := ShowChecks or ShowPath;
  chkPlaceholder1.Visible := ShowChecks;
  chkPlaceholder2.Visible := ShowChecks;
  lblPathCaption.Visible := ShowPath;
  edtPathPlaceholder.Visible := ShowPath;
  btnBrowsePlaceholder.Visible := ShowPath;
  lblNotImpl.Visible := not IsImplemented;
  if PrgSetup = nil then Exit;

  if Cat = 'General' then
  begin
    chkPlaceholder1.Caption := 'Show groups tree';
    chkPlaceholder1.Checked := PrgSetup.ShowFilterTree;
    chkPlaceholder2.Caption := 'Show search box';
    chkPlaceholder2.Checked := PrgSetup.ShowSearchBox;
  end
  else if Cat = 'Directories' then
  begin
    lblPathCaption.Caption := 'Games folder:';
    edtPathPlaceholder.Text := PrgSetup.GamesDir;
  end
  else if Cat = 'DOSBox' then
  begin
    chkPlaceholder1.Caption := 'Use bundled DOSBox Staging (DOSBoxStaging folder)';
    chkPlaceholder1.Checked := PrgSetup.DOSBoxLocation = '';
    chkPlaceholder2.Caption := 'Ask before deleting a profile';
    chkPlaceholder2.Checked := PrgSetup.AskBeforeDelete;
    lblPathCaption.Caption := 'DOSBox executable or folder (blank = bundled):';
    edtPathPlaceholder.Text := PrgSetup.DOSBoxLocation;
    edtPathPlaceholder.Enabled := not chkPlaceholder1.Checked;
  end
  else if Cat = 'ScummVM' then
  begin
    lblPathCaption.Caption := 'ScummVM executable:';
    edtPathPlaceholder.Text := PrgSetup.ScummVMPath;
  end;
end;

procedure TSetupForm.FormCreate(Sender: TObject);
var
  i: Integer;
begin
  EnsurePrgSetup;
  for i := Low(Categories) to High(Categories) do
    lbCategories.Items.Add(Categories[i]);
  lbCategories.ItemIndex := FInitialCategory;
  UpdateCategory;
end;

procedure TSetupForm.UpdateCategory;
var
  Idx: Integer;
begin
  Idx := lbCategories.ItemIndex;
  if (Idx < 0) or (Idx > High(Categories)) then Exit;
  lblCategoryTitle.Caption := Categories[Idx];
  lblCategoryDesc.Caption := CategoryDesc[Idx];
  if Categories[Idx] = 'DOSBox' then
    lblCategoryDesc.Caption := lblCategoryDesc.Caption + LineEnding +
      'Bundled DOSBox Staging ' + BundledDOSBoxVersion + ' (DOSBoxStaging folder).';
  LoadCategoryControls;
end;

procedure TSetupForm.lbCategoriesClick(Sender: TObject);
begin
  SaveCurrentCategory;
  UpdateCategory;
end;

procedure TSetupForm.btnOkClick(Sender: TObject);
begin
  SaveCurrentCategory;
  if PrgSetup <> nil then PrgSetup.Save;
  ModalResult := mrOk;
end;

procedure TSetupForm.Chk1Click(Sender: TObject);
begin
  if CurrentCategory = 'DOSBox' then
    edtPathPlaceholder.Enabled := not chkPlaceholder1.Checked;
end;

procedure TSetupForm.BrowsePlaceholderClick(Sender: TObject);
begin
  if CurrentCategory = 'Directories' then
  begin
    SelectDirectoryDialog1.Title := 'Choose games folder';
    SelectDirectoryDialog1.InitialDir := edtPathPlaceholder.Text;
    if SelectDirectoryDialog1.Execute then
      edtPathPlaceholder.Text := IncludeTrailingPathDelimiter(SelectDirectoryDialog1.FileName);
  end
  else
  begin
    OpenDialogExe.FileName := edtPathPlaceholder.Text;
    if OpenDialogExe.Execute then
      edtPathPlaceholder.Text := OpenDialogExe.FileName;
  end;
end;

end.
