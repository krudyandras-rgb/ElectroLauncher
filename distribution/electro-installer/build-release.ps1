$ErrorActionPreference = 'Stop'
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
$buildApp = Join-Path $repo 'distribution\electro-branding\build-windows.ps1'
$buildPackages = Join-Path $PSScriptRoot 'build-installer.ps1'

& $buildApp
if ($LASTEXITCODE -ne 0) { throw "Electro Launcher build failed with exit code $LASTEXITCODE." }

& $buildPackages -AppExe (Join-Path $repo 'build\release\ElectroLauncher.exe')
if ($LASTEXITCODE -ne 0) { throw "Installer packaging failed with exit code $LASTEXITCODE." }
