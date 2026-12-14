unit Keyboard;

interface

uses Winapi.Windows;

const
  KeysDE = 'LE567789N0';
  Symbols = '@€[]|\{}~\';
  ShiftIndex = 6;

function EmitSymbol(C: Char): Boolean;
function SelfTest: Integer;

implementation

type
  TBatch = array[0..7] of TInput;

function Build(var B: TBatch; C: Char; Alt: Boolean): Integer;
var
  N: Integer;
  procedure Key(VK, Scan: Word; Flags: DWORD);
  begin
    B[N].Itype := INPUT_KEYBOARD;
    B[N].ki.wVk := VK;
    B[N].ki.wScan := Scan;
    B[N].ki.dwFlags := Flags;
    Inc(N);
  end;
  procedure MaskMenu;
  begin
    Key(VK_LCONTROL, 29, 0);
    Key(VK_LCONTROL, 29, KEYEVENTF_KEYUP);
  end;
begin
  FillChar(B, SizeOf(B), 0);
  N := 0;
  // Keep the entire sequence in one SendInput call so held Option can repeat.
  if Alt then
  begin
    MaskMenu;
    Key(VK_LMENU, 56, KEYEVENTF_KEYUP);
  end;
  Key(0, Ord(C), KEYEVENTF_UNICODE);
  Key(0, Ord(C), KEYEVENTF_UNICODE or KEYEVENTF_KEYUP);
  if Alt then
  begin
    Key(VK_LMENU, 56, 0);
    MaskMenu;
  end;
  Result := N;
end;

function EmitSymbol(C: Char): Boolean;
var
  B: TBatch;
  N: Integer;
begin
  N := Build(B, C, GetAsyncKeyState(VK_LMENU) < 0);
  Result := SendInput(N, B[0], SizeOf(TInput)) = Cardinal(N);
end;

function SelfTest: Integer;
var
  B: TBatch;
  I, P: Integer;
  Held: Boolean;
begin
  Result := 1;
  if (SizeOf(TInput) <> 40) or (Length(KeysDE) <> Length(Symbols)) then Exit;
  for I := 1 to Length(Symbols) do
    for Held := False to True do
    begin
      P := 3 * Ord(Held);
      if Build(B, Symbols[I], Held) <> 2 + P * 2 then Exit;
      if (B[P].ki.wScan <> Ord(Symbols[I])) or (B[P].ki.dwFlags <> 4)
        or (B[P+1].ki.dwFlags <> 6) then Exit;
      if Held and ((B[2].ki.wVk <> VK_LMENU) or (B[2].ki.dwFlags <> 2)
        or (B[5].ki.wVk <> VK_LMENU) or (B[5].ki.dwFlags <> 0)) then Exit;
    end;
  Result := 0;
end;
end.
