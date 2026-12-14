unit Layouts;

interface

uses Winapi.Windows, Winapi.Messages, System.Classes, System.SysUtils,
  Vcl.Forms, Vcl.StdCtrls, Vcl.Controls, Vcl.Dialogs, Keyboard;

type
  TBindings = array[1..Length(Symbols)] of Integer;
  TLayoutDialog = class(TForm)
  private
    Prompt, Detail: TLabel;
    Skip, Accept: TButton;
    Step, ScanA: Integer;
    Detecting: Boolean;
    Previous: TMessageEvent;
    procedure Capture(var M: TMsg; var Handled: Boolean);
    procedure Advance(Sender: TObject);
  public
    Data: TBindings;
    Suggestion: Integer;
    function Execute(Detect: Boolean): Boolean;
  end;

function KeyName(Code: Integer): string;
function DefaultBindings(Index: Integer): TBindings;
function Family(A, Y: Integer): Integer;

implementation

function Family(A, Y: Integer): Integer;
begin
  Result := 4;
  if (A = $1E) and (Y = $2C) then Result := 0;
  if (A = $1E) and (Y = $15) then Result := 1;
  if (A = $10) and (Y = $15) then Result := 3;
end;

function DefaultBindings(Index: Integer): TBindings;
var I: Integer;
begin
  Result := Default(TBindings);
  if Index = 0 then
  begin
    for I := Low(Result) to High(Result) do Result[I] := Ord(KeysDE[I]);
    Result[ShiftIndex] := Result[ShiftIndex] or $100;
  end;
  // US punctuation uses ordinary keys. Leave these to the matching Windows layout.
  if Index = 1 then Result[2] := Ord('2') or $100;
end;

function KeyName(Code: Integer): string;
var Buf: array[0..63] of Char;
begin
  if Code = 0 then Exit('Windows');
  if GetKeyNameText(MapVirtualKey(Code and 255,0) shl 16,Buf,Length(Buf)) > 0 then
    Result := Buf
  else Result := 'VK '+IntToHex(Code and 255,2);
  if Code and $100 <> 0 then Result := 'Shift + '+Result;
  Result := 'Option + '+Result;
end;

procedure TLayoutDialog.Advance(Sender: TObject);
begin
  Inc(Step);
  if Step > High(Data) then
  begin
    Prompt.Caption := 'Zuordnungen übernehmen?';
    Detail.Caption := 'Mit Speichern ersetzt du die bisherigen Kürzel für diese Auswahl.';
    Skip.Visible := False;
    Accept.Visible := True;
    Exit;
  end;
  Prompt.Caption := 'Kürzel für   '+Symbols[Step];
  Detail.Caption := Format('%d / %d    Drücke Option mit der gewünschten Taste, ggf. mit Shift. '+
    'Bei normalen Windows-Zeichen überspringen. Übrig bleibt dann keine Zuordnung.',[Step,High(Data)]);
  if Step = 10 then Detail.Caption := 'Optionales zweites Kürzel für den Backslash.';
end;

procedure TLayoutDialog.Capture(var M: TMsg; var Handled: Boolean);
var VK, Scan, I: Integer;
begin
  if (Screen.ActiveForm <> Self) or Accept.Visible then Exit;
  if (M.message <> WM_KEYDOWN) and (M.message <> WM_SYSKEYDOWN) then Exit;
  VK := M.wParam;
  if (VK = VK_ESCAPE) or (VK = VK_TAB) or (VK = VK_RETURN) then Exit;
  if (VK = VK_F4) and (GetKeyState(VK_MENU)<0) then Exit;
  if (VK = VK_SPACE) and (GetKeyState(VK_MENU)>=0) then Exit;
  Handled := True;
  if (M.lParam and $40000000 <> 0) or (VK in [VK_SHIFT,VK_CONTROL,VK_MENU]) then Exit;
  if Detecting then
  begin
    Scan := (M.lParam shr 16) and $FF;
    if Step = 0 then
    begin
      ScanA := Scan;
      Inc(Step);
      Prompt.Caption := 'Drücke die Taste mit der Aufschrift Y';
      Exit;
    end;
    Suggestion := Family(ScanA,Scan);
    case Suggestion of
      0: Prompt.Caption := 'QWERTZ · Vorschlag Deutsch';
      1: Prompt.Caption := 'QWERTY · Vorschlag US';
      3: Prompt.Caption := 'AZERTY · Eigene Zuordnung';
      else Prompt.Caption := 'Keine eindeutige Erkennung';
    end;
    Detail.Caption := Format('Scancodes A = %.2x, Y = %.2x. Land und Mac-Eingabequelle sind damit nicht eindeutig. '+
      'Übernimm den Vorschlag nur, wenn er passt.',[ScanA,Scan]);
    Accept.Visible := True;
    Exit;
  end;
  if (GetKeyState(VK_MENU)>=0) or (GetKeyState(VK_CONTROL)<0) or
    not ((VK in [48..57,65..90,186..192,219..223,226])) then
  begin
    Detail.Caption := 'Benötigt wird linkes Alt mit Buchstabe, Ziffer oder Satzzeichen. Sonst überspringen.';
    Exit;
  end;
  if GetKeyState(VK_SHIFT)<0 then VK := VK or $100;
  for I := 1 to Step-1 do
    if Data[I] = VK then
    begin
      Detail.Caption := 'Bereits für '+Symbols[I]+' belegt. Andere Kombination wählen.';
      Exit;
    end;
  Data[Step] := VK;
  Advance(nil);
end;

function TLayoutDialog.Execute(Detect: Boolean): Boolean;
  function MakeButton(const S: string; X: Integer; Code: Integer): TButton;
  begin
    Result := TButton.Create(Self);
    Result.Parent := Self;
    Result.SetBounds(X,162,150,34);
    Result.Caption := S;
    Result.ModalResult := Code;
  end;
begin
  Detecting := Detect;
  BorderStyle := bsDialog;
  Position := poOwnerFormCenter;
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  ClientWidth := 540;
  ClientHeight := 220;
  Caption := 'MacKeyboard · Einrichtung';
  Prompt := TLabel.Create(Self);
  Prompt.Parent := Self;
  Prompt.SetBounds(24,22,490,35);
  Prompt.Font.Size := 14;
  Detail := TLabel.Create(Self);
  Detail.Parent := Self;
  Detail.AutoSize := False;
  Detail.WordWrap := True;
  Detail.SetBounds(24,67,490,85);
  MakeButton('Abbrechen',24,mrCancel).Cancel := True;
  Skip := MakeButton('Überspringen',365,mrNone);
  Skip.OnClick := Advance;
  Accept := MakeButton('Speichern',365,mrOk);
  Accept.Visible := False;
  if Detect then
  begin
    Skip.Visible := False;
    Prompt.Caption := 'Drücke die Taste mit der Aufschrift A';
    Detail.Caption := 'Ohne Umschalttaste oder Option. Der Test vergleicht die Positionen von A und Y.';
    Accept.Caption := 'Übernehmen';
  end
  else Advance(nil);
  Previous := Application.OnMessage;
  Application.OnMessage := Capture;
  try
    Result := ShowModal = mrOk;
  finally
    Application.OnMessage := Previous;
  end;
end;
end.
