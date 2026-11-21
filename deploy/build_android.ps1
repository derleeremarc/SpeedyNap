# Baut das Android App Bundle (AAB) für den Google Play Store.
#   Aufruf aus dem Projektordner:  powershell -ExecutionPolicy Bypass -File deploy\build_android.ps1
# Optional eine Test-APK statt des Bundles:      ... -File deploy\build_android.ps1 -Apk
#
# Der Upload-Schlüssel liegt ausserhalb des Projekts in %USERPROFILE%\SpeedyNap-Release
# und wird nur über Umgebungsvariablen an Godot übergeben (landet nie im Repository).
# Vor jedem neuen Upload in export_presets.cfg "version/code" um 1 erhöhen (beide Android-Presets).

param([switch]$Apk)
$ErrorActionPreference = "Stop"
$root = Split-Path $PSScriptRoot -Parent
$keys = Join-Path $env:USERPROFILE "SpeedyNap-Release"
$godot = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter "Godot_v*_win64_console.exe" | Select-Object -First 1

if (-not (Test-Path "$keys\speedynap-upload.keystore")) { throw "Upload-Schlüssel nicht gefunden: $keys" }
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PATH = "$keys\speedynap-upload.keystore"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_USER = "speedynap"
$env:GODOT_ANDROID_KEYSTORE_RELEASE_PASSWORD = (Get-Content "$keys\keystore-password.txt" -Raw).Trim()

$out = Join-Path $root "build\android"
New-Item -ItemType Directory -Force $out | Out-Null
if ($Apk) {
    $preset = "Android"; $file = "$out\speedynap-release.apk"
} else {
    $preset = "Android AAB"; $file = "$out\speedynap.aab"
}
if (Test-Path $file) { Remove-Item $file }
Write-Host "Baue $preset -> $file ..."
# Ohne Gradle-Hintergrunddienst - sonst wartet Godot nach dem Build endlos auf ihn
$gp = Join-Path $root "android\build\gradle.properties"
if ((Test-Path $gp) -and -not (Select-String -Path $gp -Pattern "^org.gradle.daemon" -Quiet)) {
    Add-Content -Path $gp -Value "`norg.gradle.daemon=false"
}
$extra = @()
if (-not $Apk -and -not (Test-Path "$root\android\build")) { $extra += "--install-android-build-template" }
# Godot schreibt Warnungen nach stderr - PowerShell darf deshalb nicht abbrechen
$ErrorActionPreference = "Continue"
& $godot.FullName --headless --path $root @extra --export-release $preset $file 2>&1 |
    ForEach-Object { "$_" } | Where-Object { $_ -match "BUILD (SUCCESSFUL|FAILED)|FAILURE|error:|ERROR: (?!.*leaked)" } | Select-Object -First 30
$ErrorActionPreference = "Stop"
if (-not (Test-Path $file)) { throw "Build fehlgeschlagen." }
Write-Host ("Fertig: {0} ({1:N1} MB)" -f $file, ((Get-Item $file).Length / 1MB))
