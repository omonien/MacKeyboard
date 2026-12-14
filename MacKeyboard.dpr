program MacKeyboard;
{$R Brand.res}

uses
  Winapi.Windows, Vcl.Forms, System.SysUtils,
  Language in 'Language.pas', Layouts in 'Layouts.pas', Keyboard in 'Keyboard.pas', Main in 'Main.pas';

var
  Window: TKeyboardForm;
  Lock: THandle;
begin
  if FindCmdLineSwitch('test') then
  begin
    if (Family(30,44) <> 0) or (Family(30,21) <> 1) or (Family(16,21) <> 3) or (Family(0,0) <> 4) then Halt(3);
    if not IsGerman($0407) or not IsGerman($0807) or IsGerman($0409) or IsGerman($040C) then Halt(5);
    if SelfTest <> 0 then Halt(1);
    try
      Application.Initialize;
      Window := TKeyboardForm.Create(nil);
      Window.Close;
      if Application.Terminated or Window.Visible then Halt(4);
      Window.Free;
    except
      Halt(2);
    end;
    Halt(0);
  end;
  Lock := CreateMutex(nil, False, 'Local\MacKeyboard-DE-VCL');
  if (Lock = 0) or (GetLastError = ERROR_ALREADY_EXISTS) then
  begin
    MessageBox(0, PChar(L('MacKeyboard läuft bereits oder konnte nicht starten. Bitte im Infobereich nachsehen.','MacKeyboard is already running or could not start. Check the system tray.')), 'MacKeyboard', MB_OK);
    Exit;
  end;
  Application.Initialize;
  Application.MainFormOnTaskbar := True;
  Application.ShowMainForm := not FindCmdLineSwitch('tray');
  Application.CreateForm(TKeyboardForm, Window);
  Application.Run;
  CloseHandle(Lock);
end.






