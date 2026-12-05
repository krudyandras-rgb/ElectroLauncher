$ErrorActionPreference = 'Stop'
$repo = [IO.Path]::GetFullPath((Join-Path $PSScriptRoot '..\..'))
$gradle = Get-Command gradle -ErrorAction SilentlyContinue
if (-not $gradle) { throw 'Gradle 9.8.2 is required.' }

$jdk17 = $env:ELECTRO_JAVA_17_HOME
if (-not $jdk17) { $jdk17 = $env:JAVA_HOME_17_X64 }
$jdk21 = $env:ELECTRO_JAVA_21_HOME
if (-not $jdk21) { $jdk21 = $env:JAVA_HOME_21_X64 }
$jdk25 = $env:ELECTRO_JAVA_25_HOME
if (-not $jdk25) { $jdk25 = $env:JAVA_HOME_25_X64 }
if (-not $jdk17 -and $env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME 'bin\javac.exe'))) {
    $currentVersion = (& (Join-Path $env:JAVA_HOME 'bin\java.exe') -version 2>&1 | Out-String)
    if ($currentVersion -match '"17\.') { $jdk17 = $env:JAVA_HOME }
}
if (-not $jdk25 -and $env:JAVA_HOME -and (Test-Path (Join-Path $env:JAVA_HOME 'bin\javac.exe'))) {
    $currentVersion = (& (Join-Path $env:JAVA_HOME 'bin\java.exe') -version 2>&1 | Out-String)
    if ($currentVersion -match '"25\.') { $jdk25 = $env:JAVA_HOME }
}
foreach ($requiredJdk in @(@{Version=17;Home=$jdk17},@{Version=21;Home=$jdk21},@{Version=25;Home=$jdk25})) {
    if (-not $requiredJdk.Home -or -not (Test-Path (Join-Path $requiredJdk.Home 'bin\javac.exe'))) {
        throw "JDK $($requiredJdk.Version) is required; set ELECTRO_JAVA_$($requiredJdk.Version)_HOME."
    }
    $versionText = (& (Join-Path $requiredJdk.Home 'bin\java.exe') -version 2>&1 | Out-String)
    if ($versionText -notmatch "`"$($requiredJdk.Version)\.") {
        throw "JDK $($requiredJdk.Version) was expected at the configured home; found $($versionText.Trim())."
    }
}

$env:GRADLE_USER_HOME = if ($env:GRADLE_USER_HOME) { $env:GRADLE_USER_HOME } else { Join-Path $repo '.cache\gradle' }
$assetDir = Join-Path $repo 'packages\oneclient_core\assets\branding'
New-Item -ItemType Directory -Force -Path $assetDir | Out-Null
$originalPath = $env:PATH

foreach ($project in (Get-ChildItem $PSScriptRoot -Directory | Where-Object { Test-Path (Join-Path $_.FullName 'settings.gradle') } | Sort-Object Name)) {
    Push-Location $project.FullName
    try {
        & $gradle.Source --no-daemon --no-build-cache "-Dorg.gradle.java.installations.paths=$jdk17,$jdk21,$jdk25" clean copyModJar
        if ($LASTEXITCODE -ne 0) { throw "Gradle failed in $($project.Name) with exit code $LASTEXITCODE." }
    } finally {
        Pop-Location
    }
}

$generated = Join-Path $PSScriptRoot 'build\libs'
$jars = @(Get-ChildItem $generated -File -Filter 'ElectroClientBranding-*.jar' | Sort-Object Name)
if ($jars.Count -ne 5) { throw "Expected five generated Electro branding JARs; found $($jars.Count)." }
foreach ($jar in $jars) { Copy-Item -LiteralPath $jar.FullName -Destination $assetDir -Force }
$manifestEntries = foreach ($jar in $jars) {
    if ($jar.BaseName -notmatch '^ElectroClientBranding-(\d+\.\d+(?:\.\d+)?)-(.+)$') {
        throw "Unexpected branding JAR name: $($jar.Name)"
    }
    [ordered]@{
        minecraft = $Matches[1]
        file = $jar.Name
        sha256 = (Get-FileHash -LiteralPath (Join-Path $assetDir $jar.Name) -Algorithm SHA256).Hash
    }
}
$manifestEntries = @($manifestEntries | Sort-Object { [version]$_.minecraft })
$manifest = [ordered]@{ mods = $manifestEntries } | ConvertTo-Json -Depth 4
$manifestPath = Join-Path $assetDir 'manifest.json'
[IO.File]::WriteAllText($manifestPath, $manifest + "`n", [Text.UTF8Encoding]::new($false))
Write-Output "Generated and staged $($jars.Count) branding JARs and their hash manifest from checked-in Java sources."
