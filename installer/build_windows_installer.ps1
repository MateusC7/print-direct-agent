# Compila la app de Windows (release) y genera el instalador.
# Uso: powershell -ExecutionPolicy Bypass -File installer\build_windows_installer.ps1 [-SkipBuild]
param([switch]$SkipBuild)
$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$version = (Select-String -Path 'pubspec.yaml' -Pattern '^version:\s*([0-9]+\.[0-9]+\.[0-9]+)').Matches[0].Groups[1].Value
Write-Host "Version: $version"

if (-not $SkipBuild) {
  flutter build windows --release
  if ($LASTEXITCODE -ne 0) { throw 'flutter build windows fallo' }
}

$iscc = @("${env:ProgramFiles(x86)}\Inno Setup 6\ISCC.exe", "$env:ProgramFiles\Inno Setup 6\ISCC.exe") |
  Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $iscc) { throw 'Inno Setup 6 no esta instalado (https://jrsoftware.org/isdl.php)' }

& $iscc "/DMyAppVersion=$version" 'installer\windows_installer.iss'
if ($LASTEXITCODE -ne 0) { throw 'ISCC fallo' }
Write-Host "Instalador: $root\build\installer\Installer Software Restaurante.exe"
