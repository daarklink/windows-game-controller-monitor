# Builds the release version of the app, then its installer in
# build\installer. Requires Inno Setup 6: winget install JRSoftware.InnoSetup
param(
    [string]$InnoSetupCompiler
)

$ErrorActionPreference = 'Stop'
$project = Split-Path -Parent $PSScriptRoot

if (-not $InnoSetupCompiler) {
    $InnoSetupCompiler = @(
        "${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe",
        "$env:LOCALAPPDATA\Programs\Inno Setup 6\ISCC.exe"
    ) | Where-Object { Test-Path $_ } | Select-Object -First 1
}
if (-not $InnoSetupCompiler) {
    throw 'ISCC.exe not found: install Inno Setup 6 or pass -InnoSetupCompiler.'
}

# "version: 1.2.3+4" in pubspec.yaml gives 1.2.3.
$version = (Select-String -Path "$project\pubspec.yaml" -Pattern '^version:\s*([0-9.]+)').Matches[0].Groups[1].Value

Push-Location $project
try {
    flutter build windows --release
    if ($LASTEXITCODE -ne 0) { throw 'flutter build windows failed' }
}
finally {
    Pop-Location
}

& $InnoSetupCompiler "/DAppVersion=$version" "$PSScriptRoot\GameControllerMonitor.iss"
if ($LASTEXITCODE -ne 0) { throw 'Inno Setup compilation failed' }
