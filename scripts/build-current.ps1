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

$AbsFile = ""
if ([System.IO.Path]::IsPathRooted($InputFile)) {
  $AbsFile = [System.IO.Path]::GetFullPath($InputFile)
} else {
  $cwd = (Get-Location).Path
  $AbsFile = "$cwd\$InputFile"
}

$AbsFile = $AbsFile -replace '\\', '/'
while ($AbsFile -match '//') {
    $AbsFile = $AbsFile -replace '//', '/'
}
if ($AbsFile -ne '/' -and $AbsFile.EndsWith('/')) {
    $AbsFile = $AbsFile.Substring(0, $AbsFile.Length - 1)
}

$srcNorm = [System.IO.Path]::GetFullPath($SrcDir) -replace '\\', '/'

if (-not ($AbsFile.StartsWith($srcNorm + [System.IO.Path]::DirectorySeparatorChar, [System.StringComparison]::OrdinalIgnoreCase) -or $AbsFile.Equals($srcNorm, [System.StringComparison]::OrdinalIgnoreCase))) {
  Write-Error "error: file must be under src/: $AbsFile"
  exit 1
}

$relPath = $AbsFile.Substring($srcNorm.Length).TrimStart([System.IO.Path]::DirectorySeparatorChar, [System.IO.Path]::AltDirectorySeparatorChar)
$relPath = $relPath -replace '\\','/'

$baseNoExt = [System.IO.Path]::ChangeExtension($relPath, $null)
$targetName = $baseNoExt -replace '[^A-Za-z0-9]', '_'
$targetName = $targetName -replace '_+', '_'
$targetName = $targetName.Trim('_')
if ([string]::IsNullOrWhiteSpace($targetName)) { $targetName = 'target' }

if (-not (Test-Path (Join-Path $BuildDir "CMakeCache.txt"))) {
  Write-Host "[build-current] configuring dev preset..." -ForegroundColor Cyan
  Push-Location $RootDir
  try { cmake --preset dev } finally { Pop-Location }
  if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }
}

Write-Host "[build-current] building target: $targetName" -ForegroundColor Cyan
Push-Location $RootDir
try { cmake --build --preset dev --target $targetName } finally { Pop-Location }
if ($LASTEXITCODE -ne 0) { exit $LASTEXITCODE }

$exe = Join-Path $BinDir $targetName
$exeWin = "$exe.exe"
$dest = Join-Path $BuildDir "current"
if (Test-Path $exeWin) { $exe = $exeWin; $dest = "$dest.exe" }
elseif (-not (Test-Path $exe)) {
  Write-Error "error: built executable not found: $exe(.exe)"
  exit 1
}

Copy-Item -Force $exe $dest
Write-Host "[build-current] copied to $dest" -ForegroundColor Cyan