param([switch]$Uninstall)
$ErrorActionPreference = 'Stop'
$folder = Join-Path $env:LOCALAPPDATA 'Programs\MacKeyboardDE'
$exe = Join-Path $folder 'MacKeyboard.exe'
$link = Join-Path ([Environment]::GetFolderPath('Programs')) 'MacKeyboard.lnk'
$run = 'HKCU:\Software\Microsoft\Windows\CurrentVersion\Run'
if (Get-Process MacKeyboard -ErrorAction SilentlyContinue) {
    throw 'Bitte MacKeyboard zuerst im Infobereich beenden.'
}
if ($Uninstall) {
    $value = Get-ItemPropertyValue $run MacKeyboardDE -ErrorAction SilentlyContinue
    if ($value -eq ('"'+$exe+'" -tray')) { Remove-ItemProperty $run MacKeyboardDE }
    if (Test-Path -LiteralPath $link) {
        $shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
        if ($shortcut.TargetPath -eq $exe) { Remove-Item -LiteralPath $link }
    }
    foreach ($name in 'MacKeyboard.exe','LICENSE','README.md','Setup.ps1') {
        $path = Join-Path $folder $name
        if (Test-Path -LiteralPath $path) { Remove-Item -LiteralPath $path }
    }
    if ((Test-Path $folder) -and !(Get-ChildItem -Force -LiteralPath $folder)) {
        Remove-Item -LiteralPath $folder
    }
    Write-Output 'MacKeyboard entfernt. Profile bleiben gespeichert.'
    return
}
if (!(Test-Path "$PSScriptRoot\MacKeyboard.exe")) { throw 'Bitte das Release-ZIP entpacken.' }
New-Item -ItemType Directory -Force -Path $folder | Out-Null
foreach ($name in 'MacKeyboard.exe','LICENSE','README.md','Setup.ps1') {
    Copy-Item -LiteralPath (Join-Path $PSScriptRoot $name) -Destination $folder -Force
}
$shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut($link)
$shortcut.TargetPath = $exe
$shortcut.WorkingDirectory = $folder
$shortcut.IconLocation = "$exe,0"
$shortcut.Save()
$old = Join-Path ([Environment]::GetFolderPath('Programs')) 'MacKeyboard DE.lnk'
if (Test-Path -LiteralPath $old) {
    $previous = (New-Object -ComObject WScript.Shell).CreateShortcut($old)
    if ($previous.TargetPath -eq $exe) { Remove-Item -LiteralPath $old }
}
Write-Output 'Installiert. Im Startmenü MacKeyboard öffnen.'

