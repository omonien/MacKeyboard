unit Main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.Classes, System.SysUtils,
  System.Win.Registry, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Menus, Vcl.Graphics, Keyboard, Layouts, Vcl.Dialogs;

type
  TKeyboardForm = class(TForm)
  private
    Tray: TTrayIcon;
    ToggleItem: TMenuItem;
    Profile, LayoutBox: TComboBox;
    Bindings: TBindings;
    procedure Wizard(Sender: TObject);
    procedure About(Sender: TObject);
    function Section: string;
    procedure DisplayBindings;
  private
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
  procedure Button(const S: string; X,W: Integer; Handler: TNotifyEvent; Y: Integer = 466; ID: Integer = 0);
  var B: TButton;
  begin
    B := TButton.Create(Self);
    B.Parent := Self;
    B.SetBounds(X,Y,W,36);
    B.Tag := ID;
    B.Caption := S;
    B.OnClick := Handler;
  end;
begin
  inherited CreateNew(AOwner);
  Receiver := AllocateHWnd(Receive);
  Caption := 'MacKeyboard for Windows   0.7.0';
  BorderStyle := bsSingle;
  BorderIcons := [biSystemMenu,biMinimize];
  Position := poScreenCenter;
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  ClientWidth := 540;
  ClientHeight := 548;
  with TLabel.Create(Self) do
  begin
    Parent := Self;
    SetBounds(24,16,480,34);
    Font.Size := 16;
    Font.Style := [fsBold];
    Caption := 'Apple-Tastatur';
  end;
  Profile := TComboBox.Create(Self);
  Profile.Parent := Self;
  Profile.Style := csDropDownList;
  Profile.SetBounds(24,65,215,30);
  Profile.Items.Add('RustDesk');
  Profile.Items.Add('Parallels');
  Profile.ItemIndex := 0;
  LayoutBox := TComboBox.Create(Self);
  LayoutBox.Parent := Self;
  LayoutBox.Style := csDropDownList;
  LayoutBox.SetBounds(24,111,215,30);
  LayoutBox.Items.Add('Deutsch · QWERTZ');
  LayoutBox.Items.Add('US · QWERTY');
  LayoutBox.Items.Add('QWERTY · Eigene');
  LayoutBox.Items.Add('AZERTY · Eigene');
  LayoutBox.Items.Add('Weitere · Eigene');
  LayoutBox.ItemIndex := 0;
  Button('Erkennen',255,122,Wizard,107);
  Button('Anlernen',387,129,Wizard,107,1);
  EnabledBox := Check('Alt-Kürzel systemweit aktiv',260,64,260);
  for I := 1 to Length(KeysDE) do
  begin
    Choices[I] := Check('Option + '+KeysDE[I]+'   →   '+Symbols[I],
      24+((I-1) div 5)*246,166+((I-1) mod 5)*30,230);
    if I = ShiftIndex then Choices[I].Caption := 'Option + Shift + 7   →   \';
    Choices[I].OnClick := RefreshKeys;
  end;
  Test := TEdit.Create(Self);
  Test.Parent := Self;
  Test.SetBounds(24,327,492,32);
  Test.TextHint := 'Hier die gewählten Kürzel testen';
  Status := TLabel.Create(Self);
  Status.Parent := Self;
  Status.AutoSize := False;
  Status.WordWrap := True;
  Status.SetBounds(24,367,492,49);
  Startup := Check('Bei Windows-Anmeldung im Infobereich starten',24,421,492);
  R := TRegistry.Create(KEY_READ);
  try
    if R.OpenKeyReadOnly(Settings) and R.ValueExists('Profile') then
      if R.ReadInteger('Profile') = 1 then Profile.ItemIndex := 1;
    R.CloseKey;
    if R.OpenKeyReadOnly(Settings) and R.ValueExists('Layout') then
    begin
      I := R.ReadInteger('Layout');
      if (I >= 0) and (I < LayoutBox.Items.Count) then LayoutBox.ItemIndex := I;
    end;
    R.CloseKey;
    Startup.Checked := R.OpenKeyReadOnly(RunKey) and R.ValueExists(AppKey);
  finally
    R.Free;
  end;
  Startup.OnClick := ChangeStartup;
  Button('Beenden',24,116,Finish);
  Button('In den Infobereich',315,201,HideWindow);
  Button('Über …',151,115,About);
  with TLabel.Create(Self) do
  begin
    Parent := Self;
    SetBounds(24,514,490,24);
    Font.Color := clGrayText;
    Caption := 'Developer Experts, LLC   ·   MIT License   ·   Made with Delphi';
  end;
  Menu := TPopupMenu.Create(Self);
  Item('Einstellungen',Restore);
  Item('Über MacKeyboard',About);
  ToggleItem := Item('Aktiv',Toggle);
  Item('Beenden',Finish);
  Tray := TTrayIcon.Create(Self);
  Application.Icon.Handle := LoadIcon(HInstance, 'MAINICON');
  Tray.Icon.Assign(Application.Icon);
  Icon.Assign(Tray.Icon);
  Tray.PopupMenu := Menu;
  Tray.OnDblClick := Restore;
  Tray.Visible := not FindCmdLineSwitch('test');
  OnClose := Closing;
  LayoutBox.OnChange := ReadProfile;
  Profile.OnChange := ReadProfile;
  EnabledBox.OnClick := RefreshKeys;
  if not FindCmdLineSwitch('test') then ReadProfile(nil)
  else
  begin
    if Tray.Icon.Empty then raise Exception.Create('Missing icon');
    Bindings := DefaultBindings(0);
    DisplayBindings;
    if (Bindings[1] <> Ord('L')) or (Bindings[6] <> 311) then raise Exception.Create('German layout');
    Bindings := DefaultBindings(1);
    DisplayBindings;
    if (Bindings[2] <> 306) or Choices[1].Enabled then raise Exception.Create('US layout');
  end;
end;

function TKeyboardForm.Section: string;
begin
  Result := Settings+'\'+Profile.Text;
  if LayoutBox.ItemIndex <> 0 then Result := Result+'\Layout'+IntToStr(LayoutBox.ItemIndex);
end;

procedure TKeyboardForm.About(Sender: TObject);
var
  D: TForm;
  Image: TImage;
  CloseButton: TButton;
  procedure Line(const Text: string; Y, Size: Integer);
  var L: TLabel;
  begin
    L := TLabel.Create(D);
    L.Parent := D;
    L.SetBounds(24,Y,392,25);
    L.AutoSize := False;
    L.Alignment := taCenter;
    L.Font.Size := Size;
    L.Caption := Text;
  end;
begin
  D := TForm.CreateNew(Self);
  try
    D.Caption := 'Über MacKeyboard';
    D.BorderStyle := bsDialog;
    D.Position := poScreenCenter;
    D.ClientWidth := 440;
    D.ClientHeight := 348;
    D.Font.Name := 'Segoe UI';
    Image := TImage.Create(D);
    Image.Parent := D;
    Image.SetBounds(196,20,48,48);
    Image.Stretch := True;
    Image.Picture.Icon.Assign(Tray.Icon);
    Line('MacKeyboard for Windows',80,14);
    Line('Version 0.7.0   ·   Developer Experts, LLC',116,10);
    Line('Copyright © 2026 Olaf Monien',147,10);
    Line('MIT License   ·   Lizenztext in LICENSE',173,10);
    Line('github.com/omonien/MacKeyboard',205,10);
    Line('Made with Delphi',240,9);
    CloseButton := TButton.Create(D);
    CloseButton.Parent := D;
    CloseButton.SetBounds(150,282,140,38);
    CloseButton.Caption := 'Schließen';
    CloseButton.Cancel := True;
    CloseButton.Default := True;
    CloseButton.ModalResult := mrOk;
    D.ShowModal;
  finally
    D.Free;
  end;
end;

procedure TKeyboardForm.DisplayBindings;
var I: Integer;
begin
  for I := Low(Bindings) to High(Bindings) do
  begin
    Choices[I].Enabled := Bindings[I] <> 0;
    Choices[I].Caption := KeyName(Bindings[I])+'  →  '+Symbols[I];
  end;

end;

procedure TKeyboardForm.Wizard(Sender: TObject);
var D: TLayoutDialog; I: Integer; Detect: Boolean;
begin
  Detect := TComponent(Sender).Tag = 0;
  for I := Low(Bindings) to High(Bindings) do UnregisterHotKey(Receiver,I);
  D := TLayoutDialog.CreateNew(Self);
  try
    if not D.Execute(Detect) then Exit;
    if Detect then
    begin
      LayoutBox.ItemIndex := D.Suggestion;
      ReadProfile(Sender);
    end
    else
    begin
      Bindings := D.Data;
      Updating := True;
      try
        for I := Low(Bindings) to High(Bindings) do Choices[I].Checked := True;
      finally
        Updating := False;
      end;
      DisplayBindings;
      RefreshKeys(Sender);
    end;
  finally
    D.Free;
    RefreshKeys(nil);
  end;
end;

procedure TKeyboardForm.ReadProfile(Sender: TObject);
var R: TRegistry; I: Integer;
begin
  Updating := True;
  R := TRegistry.Create(KEY_READ);
  try
    EnabledBox.Checked := True;
    Bindings := DefaultBindings(LayoutBox.ItemIndex);
    for I := 1 to Length(KeysDE) do Choices[I].Checked := True;
    if R.OpenKeyReadOnly(Section) then
    begin
      for I := Low(Bindings) to High(Bindings) do
        if R.ValueExists('Key'+IntToStr(I)) then Bindings[I] := R.ReadInteger('Key'+IntToStr(I));
      if R.ValueExists('Active') then EnabledBox.Checked := R.ReadBool('Active');
      for I := 1 to Length(KeysDE) do
        if R.ValueExists(IntToStr(I)) then Choices[I].Checked := R.ReadBool(IntToStr(I));
    end;
  finally
    R.Free;
    Updating := False;
  end;
  DisplayBindings;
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
    if Bindings[I] = 0 then Continue;
    if Bindings[I] and $100 <> 0 then Mods := Mods or MOD_SHIFT;
    if RegisterHotKey(Receiver,I,Mods,Bindings[I] and 255) then Inc(Count)
    else Missing := Missing+' '+Symbols[I];
  end;
  ToggleItem.Checked := EnabledBox.Checked;
  if EnabledBox.Checked then Status.Caption := Format('%d Kürzel aktiv.',[Count])
  else Status.Caption := 'Pausiert. Windows verwendet die normale Belegung.';
  if Missing <> '' then Status.Caption := Status.Caption+' Bereits belegt:'+Missing;
  if EnabledBox.Checked and (Count = 0) and (Missing = '') then
    Status.Caption := 'Keine Kürzel aktiv. Anlernen wählen oder Haken setzen.';
  Tray.Hint := 'MacKeyboard · '+Profile.Text+' · '+Status.Caption;
  if Sender = nil then Exit;
  R := TRegistry.Create;
  try
    if not R.OpenKey(Settings,True) then RaiseLastOSError;
    R.WriteInteger('Layout',LayoutBox.ItemIndex);
    R.WriteInteger('Profile',Profile.ItemIndex);
    R.CloseKey;
    if not R.OpenKey(Section,True) then RaiseLastOSError;
    for I := Low(Bindings) to High(Bindings) do
      R.WriteInteger('Key'+IntToStr(I),Bindings[I]);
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
  if EnabledBox.Checked and (Bindings[I] <> 0) and Choices[I].Checked and not EmitSymbol(Symbols[I]) then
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
  Action := caNone;
  Hide;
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




