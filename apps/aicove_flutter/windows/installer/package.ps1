# Build the Windows installer from a sanitized copy of the release output.
#
# A release folder that the app was ever launched from also holds the user
# database, preferences with API keys, chat logs and media. Packaging that
# folder as-is would ship someone's data, so the installer is always built from
# a staging copy with those files stripped out, and the copy is scanned for
# key-shaped strings before compiling.
#
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File windows\installer\package.ps1
#
#   -Iscc <path>      use this compiler instead of discovery
#   -AppVersion <ver> stamp this version instead of the one in pubspec.yaml
#   -RunnerDir <path> package this folder (default build\windows\x64\runner)
#   -OutputDir <path> write the installer here (default build\package)
#
# Relative -RunnerDir and -OutputDir paths are resolved against the app folder,
# so the release workflow can pass them while running from anywhere.
#   -KeepStaging      leave build\package-staging behind for inspection
#
# The compiler is looked up in the Inno Setup 6 uninstall entry, then in the
# default Program Files locations, then in AICOVE_ISCC.

[CmdletBinding()]
param(
    [string]$Iscc,
    [string]$AppVersion,
    [string]$RunnerDir,
    [string]$OutputDir,
    [switch]$KeepStaging
)

$ErrorActionPreference = 'Stop'

$appRoot = Split-Path -Parent (Split-Path -Parent $PSScriptRoot)
$runner = if ($RunnerDir) { $RunnerDir } else { Join-Path $appRoot 'build\windows\x64\runner' }
$package = if ($OutputDir) { $OutputDir } else { Join-Path $appRoot 'build\package' }
# ISCC resolves OutputDir against the .iss file, not the caller's directory, so
# a relative path would put the installer under windows\installer and the
# Test-Path below would fail. Resolve both against the app folder instead.
if (-not [System.IO.Path]::IsPathRooted($runner)) { $runner = Join-Path $appRoot $runner }
if (-not [System.IO.Path]::IsPathRooted($package)) { $package = Join-Path $appRoot $package }
$staging = Join-Path $appRoot 'build\package-staging'
$pubspec = Join-Path $appRoot 'pubspec.yaml'

# Files that only exist because the app ran in the build folder, or that hold
# credentials. They never belong in a distributed installer.
$sensitivePatterns = @(
    '*.db', '*.db-wal', '*.db-shm', '*.db-journal', '*.sqlite', '*.sqlite3',
    '*.log', '*.bak', '*.tmp', '*.old',
    'storage.json', 'local_keys.json',
    '*.pfx', '*.pem', '*.key', '*.p12', '*.jks', '*.cer', '*.crt',
    '*secret*', '*token*', '*credential*', '*cookie*', '*password*',
    '.env', '*.env'
)

# Cheap content check for anything that looks like a live credential.
$secretContent = 'sk-[A-Za-z0-9]{16,}|AIza[0-9A-Za-z_-]{20,}|Bearer\s+[A-Za-z0-9._-]{20,}|eyJ[A-Za-z0-9._-]{20,}'

function Get-SensitiveFile([string]$Root) {
    $found = New-Object System.Collections.ArrayList
    foreach ($pattern in $sensitivePatterns) {
        Get-ChildItem -LiteralPath $Root -Recurse -File -Force -Filter $pattern -ErrorAction SilentlyContinue |
        ForEach-Object { [void]$found.Add($_) }
    }
    return @($found | Sort-Object -Property FullName -Unique)
}

function Find-Iscc {
    if ($Iscc) {
        if (-not (Test-Path -LiteralPath $Iscc)) { throw "ISCC.exe not found: $Iscc" }
        return $Iscc
    }
    $keys = @(
        'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\Inno Setup 6_is1',
        'HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\Inno Setup 6_is1'
    )
    $candidates = New-Object System.Collections.ArrayList
    foreach ($key in $keys) {
        if (Test-Path $key) {
            $location = (Get-ItemProperty -Path $key -ErrorAction SilentlyContinue).InstallLocation
            if ($location) { [void]$candidates.Add((Join-Path $location 'ISCC.exe')) }
        }
    }
    if ($env:ProgramFiles) { [void]$candidates.Add((Join-Path $env:ProgramFiles 'Inno Setup 6\ISCC.exe')) }
    $x86 = [Environment]::GetFolderPath('ProgramFilesX86')
    if ($x86) { [void]$candidates.Add((Join-Path $x86 'Inno Setup 6\ISCC.exe')) }
    if ($env:AICOVE_ISCC) { [void]$candidates.Add($env:AICOVE_ISCC) }
    foreach ($candidate in $candidates) {
        if ($candidate -and (Test-Path -LiteralPath $candidate)) { return $candidate }
    }
    return $null
}

if (-not (Test-Path -LiteralPath $runner)) { throw "Build output not found: $runner" }

$version = $AppVersion
if (-not $version) {
    foreach ($line in [System.IO.File]::ReadAllLines($pubspec)) {
        if ($line -match '^version:\s*([0-9][0-9.]*)') { $version = $Matches[1]; break }
    }
    if (-not $version) { throw "Cannot read the version from $pubspec" }
}

Write-Host "AIcove $version"
Write-Host "  from  $runner"
Write-Host "  to    $package"
Write-Host ''

if (Test-Path -LiteralPath $staging) { Remove-Item -LiteralPath $staging -Recurse -Force }
New-Item -ItemType Directory -Path $staging -Force | Out-Null
$null = robocopy $runner $staging /E /NFL /NDL /NJH /NJS /NP
if ($LASTEXITCODE -ge 8) { throw "Copying the build output failed with exit code $LASTEXITCODE" }

$stripped = Get-SensitiveFile $staging
if ($stripped.Count -gt 0) {
    Write-Host "Stripped $($stripped.Count) sensitive file(s) from the package:" -ForegroundColor Yellow
    foreach ($file in $stripped) {
        Write-Host ('  ' + $file.FullName.Substring($staging.Length).TrimStart('\'))
        Remove-Item -LiteralPath $file.FullName -Force -ErrorAction SilentlyContinue
    }
    Write-Host ''
}
else {
    Write-Host 'No user data, keys or logs in the build output.'
}

$suspects = @(Get-ChildItem -LiteralPath $staging -Recurse -File -Force |
    Where-Object { $_.Extension -in '.json', '.txt', '.yaml', '.yml', '.js', '.html', '.properties' } |
    Select-String -Pattern $secretContent -ErrorAction SilentlyContinue)
if ($suspects.Count -gt 0) {
    Write-Host 'Possible credentials in the packaged files, check these before shipping:' -ForegroundColor Yellow
    foreach ($hit in $suspects) {
        Write-Host ('  ' + $hit.Path.Substring($staging.Length).TrimStart('\') + ':' + $hit.LineNumber)
    }
    Write-Host ''
}

$compiler = Find-Iscc
if (-not $compiler) { throw 'ISCC.exe not found. Install Inno Setup 6 or pass -Iscc.' }

New-Item -ItemType Directory -Path $package -Force | Out-Null
$setupName = "AIcove-$version-windows-x64-setup"
$isccArgs = @(
    '/Q',
    "/DAppVersion=$version",
    "/DBuildDir=$staging",
    "/DOutputDir=$package",
    "/DOutputBaseName=$setupName",
    (Join-Path $PSScriptRoot 'aicove.iss')
)
& $compiler @isccArgs
if ($LASTEXITCODE -ne 0) { throw "ISCC failed with exit code $LASTEXITCODE" }

$setup = Join-Path $package ($setupName + '.exe')
if (-not (Test-Path -LiteralPath $setup)) { throw "The installer was not produced: $setup" }

$setupFile = $setupName + '.exe'
$hash = (Get-FileHash -LiteralPath $setup -Algorithm SHA256).Hash.ToLower()
$sums = Join-Path $package 'SHA256SUMS'
$others = @()
if (Test-Path -LiteralPath $sums) {
    $others = @([System.IO.File]::ReadAllLines($sums) |
        Where-Object { $_ -and ($_ -notmatch ('\s' + [regex]::Escape($setupFile) + '$')) })
}
[System.IO.File]::WriteAllLines($sums, (@($others) + ($hash + '  ' + $setupFile)), (New-Object System.Text.UTF8Encoding($false)))

if (-not $KeepStaging) { Remove-Item -LiteralPath $staging -Recurse -Force -ErrorAction SilentlyContinue }

Write-Host ''
Write-Host "Built $setup"
Write-Host "  $([math]::Round((Get-Item -LiteralPath $setup).Length / 1MB, 2)) MB, sha256 $hash"
