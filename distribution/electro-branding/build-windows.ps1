param(
    [string]$BuildRoot,
    [string]$CacheRoot
)

$ErrorActionPreference = 'Stop'
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
if (-not $BuildRoot) { $BuildRoot = Join-Path $repo 'build' }
if (-not $CacheRoot) { $CacheRoot = Join-Path $repo '.cache' }
$BuildRoot = [IO.Path]::GetFullPath($BuildRoot)
$CacheRoot = [IO.Path]::GetFullPath($CacheRoot)

$env:CARGO_HOME = if ($env:CARGO_HOME) { $env:CARGO_HOME } else { Join-Path $CacheRoot 'cargo' }
$env:RUSTUP_HOME = if ($env:RUSTUP_HOME) { $env:RUSTUP_HOME } else { Join-Path $CacheRoot 'rustup' }
$env:CARGO_TARGET_DIR = Join-Path $BuildRoot 'target'
$env:GRADLE_USER_HOME = if ($env:GRADLE_USER_HOME) { $env:GRADLE_USER_HOME } else { Join-Path $CacheRoot 'gradle' }
$env:TEMP = if ($env:TEMP -and ([IO.Path]::GetPathRoot($env:TEMP) -eq [IO.Path]::GetPathRoot($repo))) { $env:TEMP } else { Join-Path $CacheRoot 'temp' }
$env:TMP = $env:TEMP
$env:CI = 'true'
New-Item -ItemType Directory -Force -Path $BuildRoot, $CacheRoot, $env:TEMP | Out-Null

$gradle = Get-Command gradle -ErrorAction SilentlyContinue
if (-not $gradle) { throw 'Gradle 9.8.2 is required. Install that version or use the prepared GitHub Actions build.' }
$java = Get-Command java -ErrorAction SilentlyContinue
if (-not $java) { throw 'Java 21 or newer is required to build the Electro branding mods.' }

Push-Location $repo
try {
    & (Join-Path $PSScriptRoot '..\electro-branding-mod\build-all.ps1')
    if ($LASTEXITCODE -ne 0) { throw "Electro branding mod build failed with exit code $LASTEXITCODE." }

    $cargo = Get-Command cargo -ErrorAction SilentlyContinue
    if (-not $cargo) { throw 'Rust 1.100.0 and Cargo are required. Install them or use the prepared GitHub Actions build.' }
    & $cargo.Source '+1.100.0' build --locked -p oneclient_app --profile electro-release --features electro-no-updater
    if ($LASTEXITCODE -ne 0) { throw "Cargo release build failed with exit code $LASTEXITCODE." }

    $release = Join-Path $BuildRoot 'release'
    New-Item -ItemType Directory -Force -Path $release | Out-Null
    Copy-Item -LiteralPath (Join-Path $env:CARGO_TARGET_DIR 'electro-release\oneclient_app.exe') -Destination (Join-Path $release 'ElectroLauncher.exe') -Force
    Write-Output "Built $(Join-Path $release 'ElectroLauncher.exe')"
} finally {
    Pop-Location
}
