$ErrorActionPreference = 'Stop'

$flutterDir = Join-Path $env:USERPROFILE 'lily_flutter_sdk'
$flutterBat = Join-Path $flutterDir 'flutter\bin\flutter.bat'
$flutterZip = Join-Path $env:TEMP 'flutter_windows_stable.zip'

if (Test-Path $flutterBat) {
    Write-Host "Flutter da ton tai tai: $flutterBat"
    exit 0
}

Write-Host 'Dang lay thong tin Flutter stable...'
$manifestUrl = 'https://storage.googleapis.com/flutter_infra_release/releases/releases_windows.json'
$manifest = Invoke-RestMethod -Uri $manifestUrl
$stableHash = $manifest.current_release.stable
$release = $manifest.releases | Where-Object { $_.hash -eq $stableHash } | Select-Object -First 1

if (-not $release) {
    throw 'Khong tim thay ban Flutter stable trong release manifest.'
}

$archiveUrl = 'https://storage.googleapis.com/flutter_infra_release/releases/' + $release.archive
Write-Host ("Dang tai Flutter: " + $release.version)
Write-Host $archiveUrl
Invoke-WebRequest -UseBasicParsing -Uri $archiveUrl -OutFile $flutterZip

if (-not (Test-Path $flutterZip)) {
    throw 'Tai Flutter that bai: khong tim thay file ZIP.'
}

if (-not (Test-Path $flutterDir)) {
    New-Item -ItemType Directory -Path $flutterDir | Out-Null
}

Write-Host 'Dang giai nen Flutter...'
Expand-Archive -Path $flutterZip -DestinationPath $flutterDir -Force

if (-not (Test-Path $flutterBat)) {
    throw 'Giai nen xong nhung khong tim thay flutter.bat.'
}

Write-Host 'Flutter da san sang.'
exit 0
