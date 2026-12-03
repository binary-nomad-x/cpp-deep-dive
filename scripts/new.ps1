#!/usr/bin/env pwsh
$ErrorActionPreference = 'Stop'

if ($args.Count -lt 2) {
  Write-Error "Usage: scripts/new.ps1 <dir> <name>`nCreates src/<dir>/<name>.cpp from templates/exercise.cpp."
  exit 2
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir = (Resolve-Path (Join-Path $ScriptDir "..")).Path
$Template = Join-Path $RootDir "templates/exercise.cpp"
$SrcDir = Join-Path $RootDir "src"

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

# Compute target name (must match cmake/AutoTargets.cmake and docs/conventions.md):
$relPath = (Join-Path $DirName ($FileName + ".cpp"))
$baseNoExt = [System.IO.Path]::ChangeExtension($relPath, $null)
$targetName = $baseNoExt -replace '[^A-Za-z0-9]', '_'
$targetName = $targetName -replace '_+', '_'
$targetName = $targetName.Trim('_')
if ([string]::IsNullOrWhiteSpace($targetName)) { $targetName = 'target' }

Write-Host "Created $DestFile" -ForegroundColor Green
Write-Host "Target name: $targetName" -ForegroundColor Green
Write-Host "" -ForegroundColor Green
Write-Host "Next steps:" -ForegroundColor Green
Write-Host "  1. Reconfigure: cmake --preset dev" -ForegroundColor Green
Write-Host "  2. Build target:   cmake --build --preset dev --target $targetName" -ForegroundColor Green
Write-Host "  3. Run:           ./build/dev/bin/$targetName" -ForegroundColor Green
Write-Host "  4. Run via script: scripts/run.sh src/$DirName/$FileName.cpp" -ForegroundColor Green