#!/usr/bin/env pwsh
$ErrorActionPreference = 'Stop'

if ($args.Count -lt 1) {
  Write-Error "Usage: scripts/build-current.ps1 <file.cpp>"
  exit 2
}

$ScriptDir = Split-Path -Parent $MyInvocation.MyCommand.Path
$RootDir = (Resolve-Path (Join-Path $ScriptDir "..")).Path
$SrcDir = Join-Path $RootDir "src"
$BuildDir = Join-Path $RootDir "build/dev"
$BinDir = Join-Path $BuildDir "bin"

$InputFile = $args[0]
if ([System.IO.Path]::IsPathRooted($InputFile)) {
  $AbsFile = [System.IO.Path]::GetFullPath($InputFile)
} else {
  $AbsFile = [System.IO.Path]::GetFullPath((Join-Path (Get-Location).Path $InputFile))
}
$SrcNorm = [System.IO.Path]::GetFullPath($SrcDir)
if (-not ($AbsFile.StartsWith($SrcNorm + [System.IO.Path]::DirectorySeparatorChar, [System.StringComparison]::OrdinalIgnoreCase) -or $AbsFile.Equals($SrcNorm, [System.StringComparison]::OrdinalIgnoreCase))) {
  Write-Error "error: file must be under src/: $AbsFile"
  exit 1
}

$RelPath = $AbsFile.Substring($SrcNorm.Length).TrimStart([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar)
$RelPath = $RelPath -replace '\\','/'
$BaseNoExt = [System.IO.Path]::ChangeExtension($RelPath, $null).TrimEnd('.')
$TargetName = $BaseNoExt -replace '[^A-Za-z0-9]', '_'
$TargetName = $TargetName -replace '_+', '_'
$TargetName = $TargetName.Trim('_')
if ([string]::IsNullOrWhiteSpace($TargetName)) { $TargetName = 'target' }

if (-not (Test-Path (Join-Path $BuildDir "CMakeCache.txt"))) {
  Write-Host "[build-current] configuring dev preset..." -ForegroundColor Cyan
  Push-Location $RootDir
  try { cmake --preset dev } finally { Pop-Location }
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

Write-Host "[build-current] building target: $TargetName" -ForegroundColor Cyan
Push-Location $RootDir
try { cmake --build --preset dev --target $TargetName } finally { Pop-Location }
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$Exe = Join-Path $BinDir $TargetName
$ExeWin = "$Exe.exe"
$Dest = Join-Path $BuildDir "current"
if (Test-Path $ExeWin) { $Exe = $ExeWin; $Dest = "$Dest.exe" }
elseif (-not (Test-Path $Exe)) {
  Write-Error "error: built executable not found: $Exe(.exe)"
  exit 1
}

Copy-Item -Force $Exe $Dest
Write-Host "[build-current] copied to $Dest" -ForegroundColor Cyan
