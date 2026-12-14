unit Main;

interface

uses
  Winapi.Windows, Winapi.Messages, System.Classes, System.SysUtils,
  System.Win.Registry, Vcl.Forms, Vcl.Controls, Vcl.StdCtrls, Vcl.ExtCtrls,
  Vcl.Menus, Vcl.Graphics, Keyboard, Layouts, Vcl.Dialogs, Language, Winapi.ShellAPI, Vcl.ComCtrls;

type
  TKeyboardForm = class(TForm)
  private
    Tray: TTrayIcon;
    ToggleItem: TMenuItem;
    Profile, LayoutBox: TComboBox;
    Bindings: TBindings;
    procedure Wizard(Sender: TObject);
    procedure About(Sender: TObject);
    procedure Visit(Sender: TObject; const Link: string; LinkType: TSysLinkType);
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
  Bar: TMainMenu;
  Group: TMenuItem;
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
  procedure Entry(const S: string; Handler: TNotifyEvent; ID: Integer = 0);
  var E: TMenuItem;
  begin
    E := TMenuItem.Create(Bar);
    E.Caption := S;
    E.OnClick := Handler;
    E.Tag := ID;
    if Assigned(Handler) then Group.Add(E)
    else
    begin
      Bar.Items.Add(E);
      Group := E;
    end;
  end;
begin
  inherited CreateNew(AOwner);
  Receiver := AllocateHWnd(Receive);
  Caption := 'MacKeyboard for Windows   0.8.0';
  BorderStyle := bsSingle;
  BorderIcons := [biSystemMenu,biMinimize];
  Position := poScreenCenter;
  Font.Name := 'Segoe UI';
  Font.Size := 10;
  Bar := TMainMenu.Create(Self);
  Entry(L('&Datei','&File'),nil);
  Entry(L('In den Infobereich','Hide to tray'),HideWindow);
  Entry(L('Beenden','Exit'),Finish);
  Entry(L('&Tastatur','&Keyboard'),nil);
  Entry(L('Layout erkennen …','Detect layout…'),Wizard);
  Entry(L('Kürzel anlernen …','Learn shortcuts…'),Wizard,1);
  Entry(L('&Hilfe','&Help'),nil);
  Entry(L('Über MacKeyboard …','About MacKeyboard…'),About);
  Self.Menu := Bar;
  ClientWidth := 540;
  ClientHeight := 491;
  with TLabel.Create(Self) do
  begin
    Parent := Self;
    SetBounds(24,16,480,34);
    Font.Size := 16;
    Font.Style := [fsBold];
    Caption := L('Apple-Tastatur','Apple keyboard');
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
  LayoutBox.SetBounds(24,111,492,30);
  LayoutBox.Items.Add(L('Deutsch · QWERTZ','German · QWERTZ'));
  LayoutBox.Items.Add('US · QWERTY');
  LayoutBox.Items.Add(L('QWERTY · Eigene','QWERTY · Custom'));
  LayoutBox.Items.Add(L('AZERTY · Eigene','AZERTY · Custom'));
  LayoutBox.Items.Add(L('Weitere · Eigene','Other · Custom'));
  LayoutBox.ItemIndex := 0;
  EnabledBox := Check(L('Alt-Kürzel systemweit aktiv','Enable Alt shortcuts system-wide'),260,64,260);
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
  Test.TextHint := L('Hier die gewählten Kürzel testen','Test your shortcuts here');
  Status := TLabel.Create(Self);
  Status.Parent := Self;
  Status.AutoSize := False;
  Status.WordWrap := True;
  Status.SetBounds(24,367,492,49);
  Startup := Check(L('Bei Windows-Anmeldung im Infobereich starten','Start in the system tray when I sign in'),24,421,492);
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
  with TStatusBar.Create(Self) do
  begin
    Parent := Self;
    SimplePanel := True;
    SimpleText := 'Made with Delphi';
    SizeGrip := False;
  end;
  Menu := TPopupMenu.Create(Self);
  Item(L('Einstellungen','Settings'),Restore);
  Item(L('Über MacKeyboard','About MacKeyboard'),About);
  ToggleItem := Item(L('Aktiv','Enabled'),Toggle);
  Item(L('Beenden','Exit'),Finish);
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
    About(nil);
    if Bar.Items.Count <> 3 then raise Exception.Create('Menu setup');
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

procedure TKeyboardForm.Visit(Sender: TObject; const Link: string; LinkType: TSysLinkType);
begin
  if ShellExecute(Handle,'open',PChar(Link),nil,nil,SW_SHOWNORMAL) <= 32 then
    ShowMessage(L('Link konnte nicht geöffnet werden.','Unable to open link.')+#13#10+Link);
end;

procedure TKeyboardForm.About(Sender: TObject);
var
  D: TForm;
  Image: TImage;
  CloseButton: TButton;
  procedure WebLink(const Title, URL: string; Y: Integer);
  var Anchor: TLinkLabel;
  begin
    Anchor := TLinkLabel.Create(D);
    Anchor.Parent := D;
    Anchor.AutoSize := True;
    Anchor.Caption := '<a href="'+URL+'">'+Title+'</a>';
    Anchor.Top := Y;
    Anchor.Left := (D.ClientWidth - Anchor.Width) div 2;
    Anchor.TabStop := True;
    Anchor.OnLinkClick := Visit;
  end;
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
    D.Caption := L('Über MacKeyboard','About MacKeyboard');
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
    Line('Version 0.8.0',109,10);
    WebLink('Developer Experts, LLC','https://www.developer-experts.net/',138);
    Line('Copyright © 2026 Olaf Monien',166,10);
    Line(L('MIT License   ·   Lizenztext in LICENSE','MIT License   ·   See LICENSE for details'),192,10);
    WebLink('github.com/omonien/MacKeyboard','https://github.com/omonien/MacKeyboard',222);
    Line('Made with Delphi',253,9);
    CloseButton := TButton.Create(D);
    CloseButton.Parent := D;
    CloseButton.SetBounds(150,282,140,38);
    CloseButton.Caption := L('Schließen','Close');
    CloseButton.Cancel := True;
    CloseButton.Default := True;
    CloseButton.ModalResult := mrOk;
    if not FindCmdLineSwitch('test') then D.ShowModal;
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
  if EnabledBox.Checked then Status.Caption := Format(L('%d Kürzel aktiv.','Active shortcuts: %d'),[Count])
  else Status.Caption := L('Pausiert. Windows verwendet die normale Belegung.','Paused. Windows uses its normal keyboard layout.');
  if Missing <> '' then Status.Caption := Status.Caption+L(' Bereits belegt:',' Already in use:')+Missing;
  if EnabledBox.Checked and (Count = 0) and (Missing = '') then
    Status.Caption := L('Keine Kürzel aktiv. Unter Tastatur anlernen oder Haken setzen.','No shortcuts enabled. Select Keyboard → Learn shortcuts or check a box.');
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
    Status.Caption := L('SendInput fehlgeschlagen. Berechtigungen der Ziel-App prüfen.','SendInput failed. Check the permissions of the target app.');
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








