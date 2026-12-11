# Lädt eine Test-Konfiguration aus dem Tuner auf den Server.
#   powershell -ExecutionPolicy Bypass -File deploy\upload_tuning.ps1 C:\Pfad\hart-1.json
#   ... -Remove hart-1     (wieder löschen)
#   ... -List              (alle hochgeladenen anzeigen)
# Testen danach im Browser: https://speedynap.sabineundmarc.ch/?unlock&cfg=hart-1
param([string]$File, [string]$Remove, [switch]$List)

$ErrorActionPreference = "Stop"
$OutputEncoding = New-Object System.Text.UTF8Encoding $false
$server = "root@80.47.224.123"
$dir = "/opt/speedynap/public/tuning"
$site = "https://speedynap.sabineundmarc.ch"

if ($List) {
    & ssh $server "ls -1 $dir 2>/dev/null | sed 's/\.json$//'"
    exit
}
if ($Remove) {
    $name = $Remove -replace '[^A-Za-z0-9_-]', '-'
    & ssh $server "rm -f $dir/$name.json"
    Write-Host "Gelöscht: $name"
    exit
}
if (-not $File -or -not (Test-Path $File)) { throw "Datei angeben: deploy\upload_tuning.ps1 C:\Pfad\name.json" }

# muss gültiges JSON sein
$null = Get-Content $File -Raw | ConvertFrom-Json
$name = [System.IO.Path]::GetFileNameWithoutExtension($File) -replace '[^A-Za-z0-9_-]', '-'
& ssh $server "mkdir -p $dir"
& scp -q $File "${server}:$dir/$name.json"
if ($LASTEXITCODE -ne 0) { throw "Upload fehlgeschlagen." }
& ssh $server "chmod 644 $dir/$name.json"
Write-Host "Hochgeladen: $name"
Write-Host "Testen: $site/?unlock&cfg=$name"
