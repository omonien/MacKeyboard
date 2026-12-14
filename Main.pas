unit Main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.Classes, System.SysUtils,
  System.Win.Registry, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Menus, Vcl.Graphics, Keyboard;

type
  TKeyboardForm = class(TForm)
  private
    Tray: TTrayIcon;
    ToggleItem: TMenuItem;
    Profile: TComboBox;
    EnabledBox, Startup: TCheckBox;
    Status: TLabel;
    Choices: array[1..Length(KeysDE)] of TCheckBox;
    Updating: Boolean;
    Receiver: HWND;
    procedure Receive(var Msg: TMessage);
    procedure RefreshKeys(Sender: TObject);
    procedure ReadProfile(Sender: TObject);
    procedure ChangeStartup(Sender: TObject);
    procedure Toggle(Sender: TObject);
    procedure Restore(Sender: TObject);
    procedure Finish(Sender: TObject);
    procedure HideWindow(Sender: TObject);
    procedure Closing(Sender: TObject; var Action: TCloseAction);
  public
    constructor Create(AOwner: TComponent); override;
    destructor Destroy; override;
  end;

implementation

const
  Settings = 'Software\MacKeyboardDE';
  RunKey = 'Software\Microsoft\Windows\CurrentVersion\Run';
  AppKey = 'MacKeyboardDE';

constructor TKeyboardForm.Create(AOwner: TComponent);
var
  I: Integer;
  Menu: TPopupMenu;
  R: TRegistry;
  Test: TEdit;
  Images: TImageList;
  SelfBitmap: TBitmap;
  function Check(const S: string; X,Y,W: Integer): TCheckBox;
  begin
    Result := TCheckBox.Create(Self);
    Result.Parent := Self;
    Result.SetBounds(X,Y,W,26);
    Result.Caption := S;
  end;
  function Item(const S: string; Handler: TNotifyEvent): TMenuItem;
  begin
    Result := TMenuItem.Create(Menu);
    Result.Caption := S;
    Result.OnClick := Handler;
    Menu.Items.Add(Result);
  end;
  procedure Button(const S: string; X,W: Integer; Handler: TNotifyEvent);
  var B: TButton;
  begin
    B := TButton.Create(Self);
    B.Parent := Self;
    B.SetBounds(X,410,W,36);
    B.Caption := S;
    B.OnClick := Handler;
  end;
begin
  inherited CreateNew(AOwner);
  Receiver := AllocateHWnd(Receive);
  Caption := 'MacKeyboard for Windows   0.6.0';
  BorderStyle := bsSingle;
  BorderIcons := [biSystemMenu,biMinimize];
  Position := poScreenCenter;
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  ClientWidth := 540;
  ClientHeight := 466;
  with TLabel.Create(Self) do
  begin
    Parent := Self;
    SetBounds(24,16,480,34);
    Font.Size := 16;
    Font.Style := [fsBold];
    Caption := 'Deutsche Apple-Tastatur';
  end;
  Profile := TComboBox.Create(Self);
  Profile.Parent := Self;
  Profile.Style := csDropDownList;
  Profile.SetBounds(24,65,215,30);
  Profile.Items.Add('RustDesk');
  Profile.Items.Add('Parallels');
  Profile.ItemIndex := 0;
  EnabledBox := Check('Alt-Kürzel systemweit aktiv',260,64,260);
  for I := 1 to Length(KeysDE) do
  begin
    Choices[I] := Check('Option + '+KeysDE[I]+'   →   '+Symbols[I],
      24+((I-1) div 5)*236,110+((I-1) mod 5)*30,230);
    if I = ShiftIndex then Choices[I].Caption := 'Option + Shift + 7   →   \';
    Choices[I].OnClick := RefreshKeys;
  end;
  Test := TEdit.Create(Self);
  Test.Parent := Self;
  Test.SetBounds(24,271,492,32);
  Test.TextHint := 'Hier testen: Option halten und 8 9 5 6 drücken';
  Status := TLabel.Create(Self);
  Status.Parent := Self;
  Status.AutoSize := False;
  Status.WordWrap := True;
  Status.SetBounds(24,311,492,49);
  Startup := Check('Bei Windows-Anmeldung im Infobereich starten',24,365,492);
  R := TRegistry.Create(KEY_READ);
  try
    if R.OpenKeyReadOnly(Settings) and R.ValueExists('Profile') then
      if R.ReadInteger('Profile') = 1 then Profile.ItemIndex := 1;
    R.CloseKey;
    Startup.Checked := R.OpenKeyReadOnly(RunKey) and R.ValueExists(AppKey);
  finally
    R.Free;
  end;
  Startup.OnClick := ChangeStartup;
  Button('Beenden',24,116,Finish);
  Button('In den Infobereich',315,201,HideWindow);
  Menu := TPopupMenu.Create(Self);
  Item('Einstellungen',Restore);
  ToggleItem := Item('Aktiv',Toggle);
  Item('Beenden',Finish);
  Tray := TTrayIcon.Create(Self);
  Images := TImageList.Create(Self);
  Images.Width := 32;
  Images.Height := 32;
  SelfBitmap := TBitmap.Create;
  with SelfBitmap do
  try
    SetSize(32,32);
    Canvas.Brush.Color := $00845716;
    Canvas.FillRect(Rect(0,0,32,32));
    Canvas.Pen.Color := clWhite;
    Canvas.Pen.Width := 3;
    Canvas.MoveTo(4,8);
    Canvas.LineTo(10,8);
    Canvas.LineTo(21,24);
    Canvas.LineTo(29,24);
    Canvas.MoveTo(17,8);
    Canvas.LineTo(29,8);

    Images.Add(SelfBitmap,nil);
    Images.GetIcon(0,Tray.Icon);
  finally
    Free;
  end;
  Icon.Assign(Tray.Icon);
  Tray.PopupMenu := Menu;
  Tray.OnDblClick := Restore;
  Tray.Visible := not FindCmdLineSwitch('test');
  OnClose := Closing;
  Profile.OnChange := ReadProfile;
  EnabledBox.OnClick := RefreshKeys;
  if not FindCmdLineSwitch('test') then ReadProfile(nil);
end;

procedure TKeyboardForm.ReadProfile(Sender: TObject);
var R: TRegistry; I: Integer;
begin
  Updating := True;
  R := TRegistry.Create(KEY_READ);
  try
    EnabledBox.Checked := False;
    for I := 1 to Length(KeysDE) do Choices[I].Checked := True;
    if R.OpenKeyReadOnly(Settings+'\'+Profile.Text) then
    begin
      if R.ValueExists('Active') then EnabledBox.Checked := R.ReadBool('Active');
      for I := 1 to Length(KeysDE) do
        if R.ValueExists(IntToStr(I)) then Choices[I].Checked := R.ReadBool(IntToStr(I));
    end;
  finally
    R.Free;
    Updating := False;
  end;
  RefreshKeys(Sender);
end;

procedure TKeyboardForm.RefreshKeys(Sender: TObject);
var
  I, Count: Integer;
  Mods: Cardinal;
  Missing: string;
  R: TRegistry;
begin
  if Updating then Exit;
  Count := 0;
  Missing := '';
  for I := 1 to Length(KeysDE) do
  begin
    UnregisterHotKey(Receiver,I);
    if not (EnabledBox.Checked and Choices[I].Checked) then Continue;
    Mods := MOD_ALT;
    if I = ShiftIndex then Mods := Mods or MOD_SHIFT;
    if RegisterHotKey(Receiver,I,Mods,Ord(KeysDE[I])) then Inc(Count)
    else Missing := Missing+' '+Symbols[I];
  end;
  ToggleItem.Checked := EnabledBox.Checked;
  if EnabledBox.Checked then Status.Caption := Format('%d Kürzel aktiv.',[Count])
  else Status.Caption := 'Pausiert. Windows verwendet die normale Belegung.';
  if Missing <> '' then Status.Caption := Status.Caption+' Bereits belegt:'+Missing;
  Tray.Hint := 'MacKeyboard · '+Profile.Text+' · '+Status.Caption;
  if Sender = nil then Exit;
  R := TRegistry.Create;
  try
    if not R.OpenKey(Settings,True) then RaiseLastOSError;
    R.WriteInteger('Profile',Profile.ItemIndex);
    R.CloseKey;
    if not R.OpenKey(Settings+'\'+Profile.Text,True) then RaiseLastOSError;
    R.WriteBool('Active',EnabledBox.Checked);
    for I := 1 to Length(KeysDE) do R.WriteBool(IntToStr(I),Choices[I].Checked);
  finally
    R.Free;
  end;
end;

procedure TKeyboardForm.Receive(var Msg: TMessage);
var I: Integer;
begin
  if Msg.Msg <> WM_HOTKEY then
  begin
    Msg.Result := DefWindowProc(Receiver,Msg.Msg,Msg.WParam,Msg.LParam);
    Exit;
  end;
  I := Msg.WParam;
  if (I < 1) or (I > Length(KeysDE)) then Exit;
  if EnabledBox.Checked and Choices[I].Checked and not EmitSymbol(Symbols[I]) then
    Status.Caption := 'SendInput fehlgeschlagen. Berechtigungen der Ziel-App prüfen.';
end;

procedure TKeyboardForm.ChangeStartup(Sender: TObject);
var R: TRegistry;
begin
  R := TRegistry.Create;
  try
    if not R.OpenKey(RunKey,True) then RaiseLastOSError;
    if Startup.Checked then R.WriteString(AppKey,'"'+ParamStr(0)+'" -tray')
    else R.DeleteValue(AppKey);
  finally
    R.Free;
  end;
end;

procedure TKeyboardForm.Toggle(Sender: TObject);
begin
  EnabledBox.Checked := not EnabledBox.Checked;
end;

procedure TKeyboardForm.Restore(Sender: TObject);
begin
  WindowState := wsNormal;
  Show;
  SetForegroundWindow(Handle);
end;

procedure TKeyboardForm.Finish(Sender: TObject);
begin
  Application.Terminate;
end;

procedure TKeyboardForm.HideWindow(Sender: TObject);
begin
  Hide;
end;

procedure TKeyboardForm.Closing(Sender: TObject; var Action: TCloseAction);
begin
  Action := caHide;
end;

destructor TKeyboardForm.Destroy;
var I: Integer;
begin
  if Receiver <> 0 then
  begin
    for I := 1 to Length(KeysDE) do UnregisterHotKey(Receiver,I);
    DeallocateHWnd(Receiver);
  end;
  inherited;
end;
end.

