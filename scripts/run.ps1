#!/usr/bin/env pwsh
$ErrorActionPreference = 'Stop'

if ($args.Count -lt 1) {
  Write-Error "Usage: scripts/run.ps1 <file.cpp> [args...]"
  exit 2
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir = (Resolve-Path (Join-Path $ScriptDir "..")).Path
$SrcDir = Join-Path $RootDir "src"
$BuildDir = Join-Path $RootDir "build/dev"
$BinDir = Join-Path $BuildDir "bin"

$InputFile = $args[0]
$RunArgs = @()
if ($args.Count -gt 1) { $RunArgs = $args[1..($args.Count - 1)] }

$AbsFile = ""

if ([System.IO.Path]::IsPathRooted($InputFile)) {
  $AbsFile = [System.IO.Path]::GetFullPath($InputFile)
} else {
  $cwd = (Get-Location).Path
  $AbsFile = "$cwd\$InputFile"
}

# Normalize both paths to forward slashes for consistent comparison
$AbsFile = $AbsFile -replace '\\', '/'
$srcNorm = [System.IO.Path]::GetFullPath($SrcDir) -replace '\\', '/'

# Remove duplicate forward slashes
while ($AbsFile -match '//') {
    $AbsFile = $AbsFile -replace '//', '/'
}
# Remove trailing slash if present (but keep root /)
if ($AbsFile -ne '/' -and $AbsFile.EndsWith('/')) {
    $AbsFile = $AbsFile.Substring(0, $AbsFile.Length - 1)
}

# Verify file is under src/ (case-insensitive, forward-slash normalized)
if (-not ($AbsFile.StartsWith($srcNorm + '/', [System.StringComparison]::OrdinalIgnoreCase) -or $AbsFile.Equals($srcNorm, [System.StringComparison]::OrdinalIgnoreCase))) {
  Write-Error "error: file must be under src/: $AbsFile"
  exit 1
}

Write-Host "Under src/: OK" -ForegroundColor Green

# Compute relative path from src (forward slashes only)
$relPath = $AbsFile.Substring($srcNorm.Length).TrimStart('/')
$relPath = $relPath -replace '\\','/'

Write-Host "relPath: $relPath" -ForegroundColor Green

# Target name algorithm (must match cmake/AutoTargets.cmake and docs/conventions.md):
$baseNoExt = [System.IO.Path]::ChangeExtension($relPath, $null)
Write-Host "baseNoExt before: $baseNoExt" -ForegroundColor Cyan

$targetName = $baseNoExt -replace '[^A-Za-z0-9]', '_'
Write-Host "after filter 1:" $targetName -ForegroundColor Cyan

$targetName = $targetName -replace '_+', '_'
Write-Host "after filter 2:" $targetName -ForegroundColor Cyan

$targetName = $targetName.Trim('_')
Write-Host "after trim:" $targetName -ForegroundColor Cyan

if ([string]::IsNullOrWhiteSpace($targetName)) { $targetName = 'target' }

Write-Host "final targetName: $targetName" -ForegroundColor Green

# Configure if needed.
if (-not (Test-Path (Join-Path $BuildDir "CMakeCache.txt"))) {
  Write-Host "[run] configuring dev preset..." -ForegroundColor Cyan
  Push-Location $RootDir
  try { cmake --preset dev } finally { Pop-Location }
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

Write-Host "[run] building target: $targetName" -ForegroundColor Cyan
Push-Location $RootDir
try { cmake --build --preset dev --target $targetName } finally { Pop-Location }
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

# Locate executable (Windows .exe or Unix).
$exe = Join-Path $BinDir $targetName
$exeWin = "$exe.exe"
if (Test-Path $exeWin) { $exe = $exeWin }
elseif (-not (Test-Path $exe)) {
  Write-Error "error: built executable not found: $exe(.exe)"
  exit 1
}

Write-Host "[run] $exe" -ForegroundColor Cyan
& $exe @RunArgs
exit $LASTEXITCODE