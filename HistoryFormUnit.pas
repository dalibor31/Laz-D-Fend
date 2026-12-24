unit HistoryFormUnit;

{ View history dialog - counterpart of oracle HistoryFormUnit.pas:
  PageControl with History (list of runs) and Statistics
  (per-game aggregates) lists, Clear button. Data comes from
  HistoryUnit (without GUI). }

{$mode objfpc}{$H+}

interface

uses
  Classes, SysUtils, Forms, Controls, Graphics, Dialogs, StdCtrls, ExtCtrls,
  Buttons, ComCtrls;

procedure ShowHistoryDialog(AOwner: TComponent);

implementation

uses
  Contnrs, PrgSetupUnit, LanguageSetupUnit, DialogIconsUnit, HistoryUnit;

type
  THistoryForm = class(TForm)
  private
    FLV1, FLV2: TListView;
    FSortCol1, FSortDir1: Integer;
    FSortCol2, FSortDir2: Integer;
    procedure ReloadLists;
    procedure ClearClick(Sender: TObject);
    procedure ColumnClick(Sender: TObject; Column: TListColumn);
    procedure FillList(ALV: TListView; AStats: Boolean);
  public
    constructor Create(AOwner: TComponent);
  end;

procedure THistoryForm.FillList(ALV: TListView; AStats: Boolean);
var
  Entries: TObjectList;
  i: Integer;
  E: THistoryEntry;
  It: TListItem;
  Col, Dir: Integer;
  IsStartsCol: Boolean;

  function KeyOf(AE: THistoryEntry): string;
  begin
    if AStats then
    begin
      case Col of
        2: Result := AE.FirstText;
        3: Result := AE.LastText;
      else
        Result := AE.Name;
      end;
    end
    else
    begin
      if Col = 1 then
        Result := AE.DateTimeText
      else
        Result := AE.Name;
    end;
  end;

begin
  ALV.Items.Clear;
  Entries := TObjectList.Create(True);
  try
    if AStats then
      HistoryLoadStatistics(Entries)
    else
      HistoryLoadEntries(Entries);
    if AStats then
      Col := FSortCol2
    else
      Col := FSortCol1;
    if AStats then
      Dir := FSortDir2
    else
      Dir := FSortDir1;
    IsStartsCol := (not AStats and (Col = 2)) or (AStats and (Col = 1));
    { bubble sort by column: Starts numeric, the rest textual }
    i := 0;
    while i < Entries.Count - 1 do
    begin
      if IsStartsCol then
      begin
        if (THistoryEntry(Entries[i]).Count -
            THistoryEntry(Entries[i + 1]).Count) * Dir > 0 then
        begin
          Entries.Exchange(i, i + 1);
          i := 0;
          Continue;
        end;
      end
      else
      begin
        if CompareText(KeyOf(THistoryEntry(Entries[i])),
             KeyOf(THistoryEntry(Entries[i + 1]))) * Dir > 0 then
        begin
          Entries.Exchange(i, i + 1);
          i := 0;
          Continue;
        end;
      end;
      Inc(i);
    end;
    for i := 0 to Entries.Count - 1 do
    begin
      E := THistoryEntry(Entries[i]);
      It := ALV.Items.Add;
      It.Caption := E.Name;
      if AStats then
      begin
        It.SubItems.Add(IntToStr(E.Count));
        It.SubItems.Add(E.FirstText);
        It.SubItems.Add(E.LastText);
      end
      else
      begin
        It.SubItems.Add(E.DateTimeText);
        It.SubItems.Add(IntToStr(E.Count));
      end;
    end;
  finally
    Entries.Free;
  end;
end;

procedure THistoryForm.ReloadLists;
begin
  FillList(FLV1, False);
  FillList(FLV2, True);
end;

procedure THistoryForm.ClearClick(Sender: TObject);
begin
  if HistoryClear then
  begin
    ReloadLists;
    ShowMessage(LangStr('SetupForm', 'DataPrivacy.DeleteHistory.Done',
      'All recorded history information have been deleted.'));
  end;
end;

procedure THistoryForm.ColumnClick(Sender: TObject; Column: TListColumn);
begin
  if Sender = FLV1 then
  begin
    if FSortCol1 = Column.Index then
      FSortDir1 := -FSortDir1
    else
    begin
      FSortCol1 := Column.Index;
      FSortDir1 := 1;
    end;
    FillList(FLV1, False);
  end
  else
  begin
    if FSortCol2 = Column.Index then
      FSortDir2 := -FSortDir2
    else
    begin
      FSortCol2 := Column.Index;
      FSortDir2 := 1;
    end;
    FillList(FLV2, True);
  end;
end;

constructor THistoryForm.Create(AOwner: TComponent);
var
  PC: TPageControl;
  Tab1, Tab2: TTabSheet;
  Btn: TBitBtn;
  C: TListColumn;

  function MkLV(ATab: TTabSheet): TListView;
  begin
    Result := TListView.Create(Self);
    Result.Parent := ATab;
    Result.Align := alClient;
    Result.ViewStyle := vsReport;
    Result.ReadOnly := True;
    Result.RowSelect := True;
    Result.OnColumnClick := @ColumnClick;
  end;

begin
  inherited CreateNew(AOwner);
  Caption := LangStr('HistoryForm', 'Caption', 'History');
  BorderStyle := bsDialog;
  Position := poScreenCenter;
  Width := 640;
  Height := 460;
  FSortCol1 := 0;
  FSortDir1 := 1;
  FSortCol2 := 0;
  FSortDir2 := 1;

  PC := TPageControl.Create(Self);
  PC.Parent := Self;
  PC.Align := alClient;

  Tab1 := TTabSheet.Create(Self);
  Tab1.PageControl := PC;
  Tab1.Caption := LangStr('HistoryForm', 'Caption', 'History');

  Tab2 := TTabSheet.Create(Self);
  Tab2.PageControl := PC;
  Tab2.Caption := LangStr('StatisticsForm', 'Caption', 'Statistics');

  FLV1 := MkLV(Tab1);
  C := FLV1.Columns.Add;
  C.Caption := LangStr('HistoryForm', 'Game', 'Game');
  C.Width := 260;
  C := FLV1.Columns.Add;
  C.Caption := LangStr('HistoryForm', 'DateTime', 'Date and Time');
  C.Width := 150;
  C := FLV1.Columns.Add;
  C.Caption := LangStr('HistoryForm', 'Starts', 'Number of starts');
  C.Width := 120;

  FLV2 := MkLV(Tab2);
  C := FLV2.Columns.Add;
  C.Caption := LangStr('HistoryForm', 'Game', 'Game');
  C.Width := 260;
  C := FLV2.Columns.Add;
  C.Caption := LangStr('HistoryForm', 'Starts', 'Number of starts');
  C.Width := 100;
  C := FLV2.Columns.Add;
  C.Caption := LangStr('HistoryForm', 'First', 'First run');
  C.Width := 150;
  C := FLV2.Columns.Add;
  C.Caption := LangStr('HistoryForm', 'Last', 'Last run');
  C.Width := 150;

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 12;
  Btn.Top := 420;
  Btn.Width := 110;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Clear', 'Clear');
  Btn.OnClick := @ClearClick;
  SetBtnGlyph(Btn, 'delete.gif');

  Btn := TBitBtn.Create(Self);
  Btn.Parent := Self;
  Btn.Left := 520;
  Btn.Top := 420;
  Btn.Width := 104;
  Btn.Height := 30;
  Btn.Caption := LangStr('Global', 'Close', 'Close');
  Btn.ModalResult := mrOk;
  SetBtnGlyph(Btn, 'door_in.gif');

  ReloadLists;
end;

procedure ShowHistoryDialog(AOwner: TComponent);
var
  F: THistoryForm;
begin
  F := THistoryForm.Create(AOwner);
  try
    F.ShowModal;
  finally
    F.Free;
  end;
end;

end.
