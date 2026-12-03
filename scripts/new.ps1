#!/usr/bin/env pwsh
$ErrorActionPreference = 'Stop'

if ($args.Count -lt 2) {
  Write-Error "Usage: scripts/new.ps1 <dir> <name>`nCreates src/<dir>/<name>.cpp from templates/exercise.cpp."
  exit 2
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir = (Resolve-Path (Join-Path $ScriptDir "..")).Path
$Template = Join-Path $RootDir "templates/exercise.cpp"

$DirName = $args[0] -replace '^src[\\/]',''
$FileName = $args[1]
if ($FileName.EndsWith('.cpp')) { $FileName = $FileName.Substring(0, $FileName.Length - 4) }

$DestDir = Join-Path $RootDir (Join-Path "src" $DirName)
$DestFile = Join-Path $DestDir ($FileName + ".cpp")

if (-not (Test-Path $Template)) {
  Write-Error "error: template not found: $Template"
  exit 1
}
if (Test-Path $DestFile) {
  Write-Error "error: file already exists: $DestFile"
  exit 1
}

New-Item -ItemType Directory -Force -Path $DestDir | Out-Null
Copy-Item $Template $DestFile
Write-Host "Created $DestFile" -ForegroundColor Green
Write-Host "Next: reconfigure/build (cmake --preset dev && cmake --build --preset dev --target <target>)"
