# Erzeugt das Xcode-Projekt für iOS (iPhone und iPad).
#   Aufruf aus dem Projektordner:  powershell -ExecutionPolicy Bypass -File deploy\build_ios.ps1
#
# Ergebnis: build\ios\speedynap.xcodeproj samt Ordnern (als build\ios-xcode.zip zum Kopieren auf den Mac).
# Auf dem Mac: Ordner entpacken, speedynap.xcodeproj in Xcode öffnen, unter "Signing & Capabilities"
# das Team wählen, auf einem iPhone testen, dann "Product > Archive" und zu App Store Connect hochladen.
#
# Die Team-ID (10 Zeichen, developer.apple.com > Account > Membership) steht in
# %USERPROFILE%\SpeedyNap-Release\apple-team-id.txt. Fehlt sie, wird ein Platzhalter eingesetzt
# und das Team muss in Xcode gewählt werden.
# Vor jedem neuen Upload in export_presets.cfg beim Preset "iOS" "application/version" um 1 erhöhen.

$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$keys = Join-Path $env:USERPROFILE "SpeedyNap-Release"
$godot = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter "Godot_v*_win64_console.exe" | Select-Object -First 1

$teamFile = Join-Path $keys "apple-team-id.txt"
if (Test-Path $teamFile) {
    $team = (Get-Content $teamFile -Raw).Trim()
} else {
    $team = "XXXXXXXXXX"
    Write-Host "Hinweis: keine Team-ID in $teamFile - Platzhalter verwendet, Team in Xcode wählen."
}

# Die Team-ID nur für den Export ins Preset schreiben, danach wieder leeren (bleibt nicht im Repository)
$presets = Join-Path $root "export_presets.cfg"
$original = [System.IO.File]::ReadAllText($presets)
$patched = $original -replace 'application/app_store_team_id=""', "application/app_store_team_id=`"$team`""
[System.IO.File]::WriteAllText($presets, $patched)

$out = Join-Path $root "build\ios"
try {
    if (Test-Path $out) { Remove-Item -Recurse -Force $out }
    New-Item -ItemType Directory -Force $out | Out-Null
    Write-Host "Exportiere Xcode-Projekt nach $out ..."
    $ErrorActionPreference = "Continue"
    & $godot.FullName --headless --path $root --export-release "iOS" "$out\speedynap.ipa" 2>&1 |
        ForEach-Object { "$_" } | Where-Object { $_ -match "ERROR: (?!.*leaked)|error" } | Select-Object -First 20
    $ErrorActionPreference = "Stop"
} finally {
    [System.IO.File]::WriteAllText($presets, $original)
}

if (-not (Test-Path "$out\speedynap.xcodeproj")) { throw "Export fehlgeschlagen: kein Xcode-Projekt." }
$zip = Join-Path $root "build\ios-xcode.zip"
if (Test-Path $zip) { Remove-Item $zip }
& tar -a -cf $zip -C $out .
Write-Host ("Fertig: {0} ({1:N1} MB)" -f $zip, ((Get-Item $zip).Length / 1MB))
