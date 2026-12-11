# Exportiert SpeedyNap für den Browser und lädt es auf den Server.
#   Aufruf aus dem Projektordner:  powershell -ExecutionPolicy Bypass -File deploy\deploy.ps1
# Voraussetzung: SSH-Zugang per Schlüssel (ssh-agent) auf root@80.47.224.123.

$ErrorActionPreference = "Stop"
$OutputEncoding = New-Object System.Text.UTF8Encoding $false  # kein BOM an ssh senden
$server = "root@80.47.224.123"
$root = Split-Path $PSScriptRoot -Parent
$godot = Get-ChildItem "$env:LOCALAPPDATA\Microsoft\WinGet\Packages" -Recurse -Filter "Godot_v*_win64_console.exe" | Select-Object -First 1

Write-Host "1/4 Exportiere Web-Version..."
$out = Join-Path $root "build\web"
if (Test-Path $out) { Remove-Item -Recurse -Force $out }
New-Item -ItemType Directory -Force $out | Out-Null
& $godot.FullName --headless --path $root --export-release "Web" "$out\index.html" | Out-Null
if (-not (Test-Path "$out\index.wasm")) { throw "Export fehlgeschlagen." }
# Datenschutz & Disclaimer (deploy/site) neben das Spiel legen
Copy-Item -Recurse -Force "$PSScriptRoot\site\*" $out
# Tuner (Balancing-Werkzeug) mit den aktuellen Grundwerten unter /tuner/
& $godot.FullName --headless --path $root -s tools/export_tuning.gd | Out-Null
Copy-Item -Recurse -Force (Join-Path $root "tools\tuner") (Join-Path $out "tuner")

Write-Host "2/4 Komprimiere..."
$tarball = Join-Path $root "build\speedynap-web.tar.gz"
& tar -czf $tarball -C $out .

Write-Host "3/4 Lade hoch..."
& scp -q $tarball "${server}:/tmp/speedynap-web.tar.gz"
if ($LASTEXITCODE -ne 0) { throw "Upload fehlgeschlagen." }

Write-Host "4/4 Entpacke auf dem Server..."
$remote = @'
set -e
mkdir -p /opt/speedynap/public/tuning
# alles ausser den hochgeladenen Test-Konfigurationen (tuning/) ersetzen
find /opt/speedynap/public -mindepth 1 -maxdepth 1 ! -name tuning -exec rm -rf {} +
tar -xzf /tmp/speedynap-web.tar.gz -C /opt/speedynap/public --no-same-owner --no-same-permissions
cd /opt/speedynap/public
# Rechte aus dem Windows-Archiv sind 777/666 -> nur root darf schreiben
chmod -R u=rwX,go=rX /opt/speedynap/public
for f in index.wasm index.pck index.js; do gzip -9 -k -f "$f"; done
rm /tmp/speedynap-web.tar.gz
echo "Fertig: $(du -sh /opt/speedynap/public | cut -f1)"
'@
$remote -replace "`r", "" | & ssh $server "tr -d '\357\273\277' | bash -s"
Write-Host "Online: https://speedynap.sabineundmarc.ch"
