# MacKeyboard for Windows

**Use familiar Apple Option shortcuts on Windows 11.** MacKeyboard is a small tray app for people who work on a Mac and type into a Windows machine through RustDesk or Parallels.

[Download for Windows x64](https://github.com/omonien/MacKeyboard/releases/latest) · [Layout setup](#choose-your-layout) · [Shortcut table](#shortcuts) · [MIT license](LICENSE)

On a German Apple keyboard, hold **⌥ Option** and press **8 9 5 6**. You should see `{}[]` immediately, without releasing Option between keys.

## Quick start

1. Download **MacKeyboard-0.8.0-Win64.zip** from the release assets and extract it **on the Windows machine**. Quit any earlier version from its tray menu.
2. Run **MacKeyboard.exe**. The app is unsigned. No administrator account or development tools are required.
3. Choose **RustDesk** or **Parallels**. MacKeyboard follows the Windows display language. German variants use German, all other languages use English. The keyboard layout is independent of the interface language. Select the keyboard layout below the connection profile.
4. Type in the test field. New profiles start with **Enable Alt shortcuts system-wide** (Alt-Kürzel systemweit aktiv) checked. Existing preferences are preserved.
5. Click **X** to hide the window. Double-click the Option icon near the clock to reopen it. Right-click for **Enabled**, **About MacKeyboard** or **Exit**. The **File** menu also offers **Hide to tray** and **Exit**. Open **Help → About MacKeyboard** for links to Developer Experts and the GitHub project.

> Enabled shortcuts apply across Windows. If Alt+E normally opens a menu you use, uncheck that row. The status line lists any shortcuts that another app has already reserved.

## Choose your layout

**Keyboard → Detect layout** (Tastatur → Layout erkennen) asks you to press the keys **labelled A and Y** without modifiers. It uses the two positions received by Windows to suggest QWERTZ, QWERTY or AZERTY. Confirm with **Apply** (Übernehmen) or cancel with **Cancel** (Abbrechen). A remote session may translate keys. Two positions cannot identify a country, Apple hardware model or macOS input source.

| Selection | Starting behavior |
| --- | --- |
| German · QWERTZ | German Apple shortcuts listed below |
| US · QWERTY | Option + Shift + 2 for the euro sign. Use the US Windows keyboard layout for normal punctuation. |
| QWERTY · Custom | Custom slot for other QWERTY layouts |
| AZERTY · Custom | Custom slot for AZERTY layouts |
| Other · Custom | Custom slot for other keyboards |

Choose **Keyboard → Learn shortcuts** (Tastatur → Kürzel anlernen) to create a mapping for any of the slots. Press the desired Option shortcut for each displayed symbol. Use **Skip** (Überspringen) to leave that symbol to Windows. **Save** (Speichern) replaces the selected slot's mappings for this connection profile. Cancel to keep them unchanged.

The wizard accepts left Alt with a letter, number or supported punctuation key, optionally with Shift. It rejects duplicate assignments. If you skip an entry, the disabled row marked **Windows** means the app leaves that character alone. It does not change the underlying Windows keyboard layout.

## Shortcuts

The German preset provides ten combinations for nine programming characters.

| Apple keyboard | Output |
| --- | :---: |
| ⌥ L | `@` |
| ⌥ E | `€` |
| ⌥ 5 and ⌥ 6 | `[` and `]` |
| ⌥ 8 and ⌥ 9 | `{` and `}` |
| ⌥ 7 | &#124; |
| ⌥ ⇧ 7 or ⌥ 0 | `\` |
| ⌥ N | `~` |

The tilde appears immediately. Pressing Space afterwards adds a space. Try **⌥ 0** if your connection intercepts **⌥ ⇧ 7**.

## Connection tips

- **RustDesk** — Select Map mode and use left Option. Windows must receive Alt and the second key. Translate mode may already deliver the final character.
- **Parallels** — If Parallels Tools already provides the correct Apple layout, turn off conflicting shortcuts. You can pause the entire profile with the **Enabled** tray item.
- **No output** — Try a regular Windows editor first. Elevated applications may reject input. Shortcuts intercepted by macOS or the remote client cannot be learned on Windows.

Profiles are selected manually. Each connection and layout pair has its own settings. The app handles the nine symbols above. It cannot reproduce a full macOS input source, Command shortcuts or dead-key composition.

## Install, update or remove

For portable use, keep the extracted folder. For a Start menu entry and a fixed installation path, open PowerShell in the extracted release folder and run the following command if your script policy permits it.

```powershell
.\Setup.ps1
```

The installer copies the app to `%LOCALAPPDATA%\Programs\MacKeyboardDE`. Open **MacKeyboard** from Start. To update, quit the previous version and run the script from the new extracted folder. Enable optional sign-in startup only from the final installation location.

To remove the installed copy, quit the app and run this command from the extracted release folder.

```powershell
.\Setup.ps1 -Uninstall
```

For a portable copy, disable startup, quit and remove the folder. Preferences remain under `HKCU\Software\MacKeyboardDE`. Startup uses the current user's Run value named `MacKeyboardDE`.

## Privacy and implementation

The app registers selected shortcuts with RegisterHotKey. It sends Unicode input in one SendInput batch, temporarily releasing and restoring left Alt. The setup wizard reads key events only while its dialog is active. The app keeps the chosen mappings locally. It does not log typed text or use a network connection.

## Build and test

Use Delphi 12 Athens with VCL and the Win64 compiler. Open `MacKeyboard.dpr` and select Win64, or run `.\build.ps1` from the repository. Pass `-Studio` to specify another installation directory. The checked-in icon resource can be regenerated with `brcc32 Brand.rc`.

The Delphi Forge can build the same DPR in dcc mode with BDS 23.0, Win64 and Release. Run the executable with `-test` for a local self-test without injecting keystrokes. Exit code 0 means success. Codes 1–4 indicate input sequence, form or preset initialization, layout detection or close behavior failures. Code 5 indicates a language selection failure.

The release was built and self-tested on Windows x64. Please verify actual typing and modifier handling in your particular remote session.

---

Developer Experts, LLC · [MIT license](LICENSE) · Built with Delphi

