param(
    [string]$AppExe,
    [string]$Version,
    [string]$OutputDirectory
)

$ErrorActionPreference = 'Stop'
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
if (-not $AppExe) { $AppExe = Join-Path $repo 'build\release\ElectroLauncher.exe' }
if (-not $OutputDirectory) { $OutputDirectory = Join-Path $repo 'build\release' }
$installerBuild = Join-Path $repo 'build\installer'
$payload = Join-Path $installerBuild 'payload'
$script = Join-Path $PSScriptRoot 'ElectroLauncher.iss'
$icon = Join-Path $repo 'packages\oneclient_app\icons\icon.ico'

if (-not $Version) {
    $cargo = Get-Content (Join-Path $repo 'Cargo.toml') -Raw
    $match = [regex]::Match($cargo, '(?m)^version\s*=\s*"([^"]+)"')
    if (-not $match.Success) { throw 'Could not read the workspace version from Cargo.toml.' }
    $Version = $match.Groups[1].Value
}

$iscc = Get-Command ISCC.exe -ErrorAction SilentlyContinue
$isccPath = if ($iscc) { $iscc.Source } else { $null }
if (-not $isccPath -and $env:INNO_SETUP_COMPILER -and (Test-Path -LiteralPath $env:INNO_SETUP_COMPILER)) { $isccPath = $env:INNO_SETUP_COMPILER }
if (-not $isccPath) {
    $programFilesCandidates = @($env:ProgramFiles, ${env:ProgramFiles(x86)}) | Where-Object { $_ }
    foreach ($directory in $programFilesCandidates) {
        $candidate = Join-Path $directory 'Inno Setup 7\ISCC.exe'
        if (Test-Path -LiteralPath $candidate) { $isccPath = $candidate; break }
    }
}
if (-not $isccPath) { throw 'Inno Setup 7.1.1 is required. Install the publisher-signed release from jrsoftware.org.' }

$runtimeRoot = $env:VCToolsRedistDir
if (-not $runtimeRoot -or -not (Test-Path $runtimeRoot)) { throw 'Run this script from an x64 Visual Studio developer PowerShell so VCToolsRedistDir is set.' }
$runtimeDirectory = Get-ChildItem (Join-Path $runtimeRoot 'x64') -Directory -Filter 'Microsoft.VC*.CRT' -ErrorAction SilentlyContinue | Sort-Object Name -Descending | Select-Object -First 1
if (-not $runtimeDirectory) { throw "Microsoft Visual C++ x64 runtime files were not found under $runtimeRoot." }
$runtimeFiles = @('msvcp140.dll', 'vcruntime140.dll', 'vcruntime140_1.dll')
$inputs = @($AppExe, $script, $icon, (Join-Path $repo 'LICENSE'), (Join-Path $repo 'README.md'), (Join-Path $repo 'ATTRIBUTION.md')) + @($runtimeFiles | ForEach-Object { Join-Path $runtimeDirectory.FullName $_ })
foreach ($required in $inputs) { if (-not (Test-Path -LiteralPath $required -PathType Leaf)) { throw "Installer input is missing: $required" } }

foreach ($runtimeFile in $runtimeFiles) {
    $runtimePath = Join-Path $runtimeDirectory.FullName $runtimeFile
    $signature = Get-AuthenticodeSignature -FilePath $runtimePath
    if ($signature.Status -ne 'Valid' -or $signature.SignerCertificate.Subject -notlike '*Microsoft*') {
        throw "Microsoft signature validation failed for runtime DLL: $runtimeFile ($($signature.Status))"
    }
}

New-Item -ItemType Directory -Force -Path $payload, $OutputDirectory | Out-Null
Copy-Item -LiteralPath $AppExe -Destination (Join-Path $payload 'ElectroLauncher.exe') -Force
foreach ($runtimeFile in $runtimeFiles) { Copy-Item -LiteralPath (Join-Path $runtimeDirectory.FullName $runtimeFile) -Destination (Join-Path $payload $runtimeFile) -Force }
Copy-Item -LiteralPath (Join-Path $repo 'LICENSE') -Destination (Join-Path $payload 'LICENSE.txt') -Force
Copy-Item -LiteralPath (Join-Path $repo 'README.md') -Destination (Join-Path $payload 'README.txt') -Force
Copy-Item -LiteralPath (Join-Path $repo 'ATTRIBUTION.md') -Destination (Join-Path $payload 'ATTRIBUTION.txt') -Force

$setupArgs = @("/DAppVersion=$Version", "/DPayloadDir=$payload", "/DIconFile=$icon", "/DOutputDirectory=$OutputDirectory", '/FElectroLauncherSetup', $script)
& $isccPath @setupArgs
if ($LASTEXITCODE -ne 0) { throw "Inno Setup build failed for the installer (exit code $LASTEXITCODE)." }

$updateArgs = @('/DUPDATE_BUILD=1', "/DAppVersion=$Version", "/DPayloadDir=$payload", "/DIconFile=$icon", "/DOutputDirectory=$OutputDirectory", '/FElectroLauncherUpdate', $script)
& $isccPath @updateArgs
if ($LASTEXITCODE -ne 0) { throw "Inno Setup build failed for the update package (exit code $LASTEXITCODE)." }

Write-Output "Built $(Join-Path $OutputDirectory 'ElectroLauncherSetup.exe')"
Write-Output "Built $(Join-Path $OutputDirectory 'ElectroLauncherUpdate.exe')"
