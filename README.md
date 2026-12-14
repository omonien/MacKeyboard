# MacKeyboard for Windows

**Auf der deutschen Mac-Tastatur programmieren, auch wenn der Editor unter Windows läuft.**

Halte **⌥ Option** gedrückt und tippe **8 9 5 6**. Im Windows-Editor sollte direkt **`{}[]`** erscheinen. MacKeyboard übersetzt dafür die Alt-Kürzel, die etwa RustDesk im Zuordnungsmodus an Windows sendet.

[Release herunterladen](https://github.com/omonien/MacKeyboard/releases/latest) · [Belegung](#belegung) · [Selbst bauen](#selbst-bauen) · [MIT-Lizenz](LICENSE)

## In einer Minute startklar

1. Lade **MacKeyboard-0.6.0-Win64.zip** aus den Release-Assets herunter und entpacke es auf dem **Windows-Zielrechner**. Beende ältere Testversionen.
2. Starte **MacKeyboard.exe**. Die App ist unsigniert. Du brauchst weder Administratorrechte noch eine Delphi-Installation.
3. Wähle **RustDesk** oder **Parallels**. Aktiviere **Alt-Kürzel systemweit aktiv**. Beim ersten Start sind beide Profile pausiert.
4. Teste im Eingabefeld zuerst **⌥ L**, dann **⌥ 8 9 5 6**. Das Ergebnis sollte `@{}[]` sein.
5. Schließe das Fenster mit **X**. Die App bleibt im Infobereich neben der Uhr. Doppelklick auf das Option-Symbol öffnet die Einstellungen. Rechtsklick bietet **Aktiv** und **Beenden**.

> Die Kürzel gelten für alle Anwendungen der Sitzung. Wenn etwa Alt+E in deiner IDE ein Menü öffnen soll, entferne den Haken bei Option + E. Schon anderweitig registrierte Kürzel zeigt die App als belegt an.

## Belegung

| Deutsche Apple-Tastatur | Ausgabe |
| --- | :---: |
| ⌥ L | `@` |
| ⌥ E | `€` |
| ⌥ 5 und ⌥ 6 | `[` und `]` |
| ⌥ 8 und ⌥ 9 | `{` und `}` |
| ⌥ 7 | &#124; |
| ⌥ ⇧ 7 oder ⌥ 0 | `\` |
| ⌥ N | `~` |

Die Tilde erscheint direkt. Eine anschließende Leertaste fügt ein Leerzeichen ein. Falls die Verbindung Umschalt+7 verschluckt, verwende **⌥ 0** für den Backslash.

## RustDesk und Parallels

**RustDesk** · Verwende den Zuordnungsmodus und die linke Option-Taste. Die App erwartet linkes Alt unter Windows. Im Übersetzungsmodus kann bereits das fertige Zeichen ankommen.

**Parallels** · Teste zuerst ohne aktive Kürzel. Wenn das Apple-Layout der Parallels Tools die richtigen Zeichen liefert, lass das Profil pausiert. Aktiviere nur fehlende Kürzel, sofern Option als Alt ankommt.

Beide Profile speichern unabhängig, welche der zehn Kombinationen aktiv sind. Du wechselst sie von Hand. Die App erkennt keine Verbindung automatisch. Version 0.6 unterstützt neun Zeichen. Ein vollständiges macOS-Layout, frei definierbare Zeichen und Command-Kürzel sind noch offen.

## Installation und Updates

Du kannst die EXE direkt im entpackten Ordner verwenden. Für einen festen Speicherort und einen Startmenüeintrag öffne PowerShell im entpackten Release-Ordner und führe den folgenden Befehl aus, sofern deine Skriptrichtlinie dies erlaubt.

```powershell
.\Setup.ps1
```

Die Installation liegt unter `%LOCALAPPDATA%\Programs\MacKeyboardDE`. Für ein Update beende die App über das Tray-Menü und wiederhole den Befehl im neuen Release-Ordner. Aktiviere den optionalen Autostart erst am endgültigen Speicherort.

Zur Deinstallation beende die App und führe im entpackten Release-Ordner folgenden Befehl aus.

```powershell
.\Setup.ps1 -Uninstall
```

Bei portabler Nutzung deaktiviere zuerst den Autostart, beende die App und lösche den entpackten Ordner. Profile bleiben unter `HKCU\Software\MacKeyboardDE` erhalten. Der Autostart verwendet den Wert `MacKeyboardDE` im Run-Schlüssel des aktuellen Benutzers.

## Wenn etwas fehlt

- **Keine Ausgabe** – Überprüfe das aktive Profil, die einzelnen Haken und die Statuszeile. Teste in einem normalen Windows-Editor. Windows kann Eingaben in Anwendungen mit höheren Rechten blockieren.
- **Ein Menü öffnet sich** – Prüfe, ob die Verbindung die linke Option-Taste als Alt überträgt und ob eine andere Anwendung das Kürzel reserviert.
- **Doppelte Zeichen** – Beende ältere Versionen und deaktiviere überlappende Zuordnungen in der VM.

## Selbst bauen

Delphi 12 Athens mit VCL und Win64-Compiler. Öffne `MacKeyboard.dpr` in der IDE und wähle Win64 oder starte im Repository PowerShell.

```powershell
.\build.ps1
```

Mit `-Studio` kannst du den RAD-Studio-Installationsordner angeben. Das Skript erzeugt `bin\MacKeyboard.exe` und führt den Selbsttest aus. The Delphi Forge kann dasselbe Projekt im Modus `dcc` mit BDS 23.0, Win64 und Release bauen. Starte das Artefakt mit `-test`. Exitcode 0 bedeutet Erfolg, 1 einen Fehler in den Eingabesequenzen und 2 einen Fehler beim Erstellen des Fensters. Der Test sendet keine Tastendrücke.

**Technik** · `Main.pas` registriert ausgewählte Kürzel über RegisterHotKey. `Keyboard.pas` erzeugt eine zusammenhängende SendInput-Sequenz, die linkes Alt kurz löst, das Unicode-Zeichen einfügt und Alt wiederherstellt. Die App protokolliert keine Eingaben und benötigt keine Netzwerkverbindung.

**Teststand** · Die Soforteingabe des Vorläufers wurde über RustDesk mit gedrückter Option-Taste bestätigt. Die Delphi-Portierung wurde automatisiert geprüft. Praxistests der neuen EXE über RustDesk und Parallels stehen aus.
