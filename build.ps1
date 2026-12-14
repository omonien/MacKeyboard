param([string]$Studio = 'C:\Program Files (x86)\Embarcadero\Studio\23.0')
$ErrorActionPreference='Stop'
Push-Location $PSScriptRoot
try {
    New-Item -ItemType Directory -Force bin | Out-Null
    & "$Studio\bin\dcc64.exe" -B -Q -Ebin -N0bin "-U$Studio\lib\win64\release" '-NSSystem;Winapi;Vcl;System.Win;Data;Xml' MacKeyboard.dpr
    if ($LASTEXITCODE) {throw 'Build failed'}
    $test = Start-Process .\bin\MacKeyboard.exe -ArgumentList '-test' -PassThru -Wait -WindowStyle Hidden
    if ($test.ExitCode) {throw 'Input test failed'}
    Get-FileHash .\bin\MacKeyboard.exe
} finally {Pop-Location}
