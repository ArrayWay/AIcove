# AIcove Windows release build
#
# Flutter can't find Visual Studio on this machine (vswhere.exe is absent), so the
# local flutter_tools carries a patch that honours FLUTTER_CMAKE_PATH /
# FLUTTER_CMAKE_GENERATOR / FLUTTER_CMAKE_EXTRA_ARGS and skips vswhere entirely.
# Those three variables plus the MSVC environment *are* the toolchain. Never drop them.
#
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File windows\build_release.ps1
#
# Override any path below with an environment variable of the same name.

$ErrorActionPreference = 'Stop'

function Get-Setting([string]$Name, [string]$Default) {
    $value = [Environment]::GetEnvironmentVariable($Name)
    if ([string]::IsNullOrWhiteSpace($value)) { return $Default }
    return $value
}

$BuildTools   = Get-Setting 'AICOVE_VS_BUILDTOOLS'  'E:\dev-tools\VS2022\BuildTools'
$CMakeHome    = Get-Setting 'AICOVE_CMAKE_HOME'     'F:\vscoding-tools\extract\cmake\cmake-3.31.5-windows-x86_64'
$NinjaHome    = Get-Setting 'AICOVE_NINJA_HOME'     'F:\vscoding-tools\extract\ninja'
$Toolchain    = Get-Setting 'AICOVE_TOOLCHAIN_FILE' 'F:\vscoding-tools\toolchain_msvc.cmake'
$JavaHome     = Get-Setting 'AICOVE_JAVA_HOME'      'E:\jdk1.8'
$FlutterHome  = Get-Setting 'AICOVE_FLUTTER_HOME'   'D:\ai_tools\ai_sandbox\tools-global\flutter'

$CMakeExe = Join-Path $CMakeHome 'bin\cmake.exe'
$NinjaExe = Join-Path $NinjaHome 'ninja.exe'
$vswhere  = 'C:\Program Files (x86)\Microsoft Visual Studio\Installer\vswhere.exe'

$required = @{
    'vcvars64.bat'   = Join-Path $BuildTools 'VC\Auxiliary\Build\vcvars64.bat'
    'cmake.exe'      = $CMakeExe
    'ninja.exe'      = $NinjaExe
    'toolchain file' = $Toolchain
    'flutter.bat'    = Join-Path $FlutterHome 'bin\flutter.bat'
    "java home"      = $JavaHome
}
$missing = @()
foreach ($entry in $required.GetEnumerator()) {
    if (-not (Test-Path $entry.Value)) { $missing += "$($entry.Key) -> $($entry.Value)" }
}
if (-not (Test-Path $vswhere)) {
    Write-Host 'note: vswhere.exe not found; relying on the patched flutter_tools CMake override (expected on this machine).' -ForegroundColor DarkYellow
}
if ($missing.Count -gt 0) {
    Write-Host 'Build toolchain is incomplete:' -ForegroundColor Red
    $missing | ForEach-Object { Write-Host "  missing $_" -ForegroundColor Red }
    exit 1
}

# Load the MSVC environment into this process so cl.exe / link.exe / rc.exe resolve.
$vcvars = Join-Path $BuildTools 'VC\Auxiliary\Build\vcvars64.bat'
$vcvarsOut = Join-Path $env:TEMP "aicove_vcvars_$PID.txt"
cmd.exe /c "`"$vcvars`" >nul 2>&1 && set" | Set-Content -Path $vcvarsOut -Encoding Ascii
if ($LASTEXITCODE -ne 0) {
    Write-Host "vcvars64.bat failed ($LASTEXITCODE)" -ForegroundColor Red
    exit 1
}
foreach ($line in Get-Content $vcvarsOut) {
    $idx = $line.IndexOf('=')
    if ($idx -gt 0) { [Environment]::SetEnvironmentVariable($line.Substring(0, $idx), $line.Substring($idx + 1)) }
}
Remove-Item $vcvarsOut -ErrorAction SilentlyContinue

# --- sqlite3 offline fallback -------------------------------------------------
# sqlite3_flutter_libs/windows/CMakeLists.txt pulls its source through
# FetchContent from https://sqlite.org/.... CMake's bundled libcurl transfers at
# roughly 10 KB/s here and prints nothing while doing it, so the build looks hung
# forever at "Got dependencies!". Point FetchContent at a local copy instead.
# Keep a pristine tree at $SqliteCache; never rely on build\windows\x64\_deps
# alone, because deleting build\windows wipes it and re-arms the download.
$SqliteVersion = 'sqlite-autoconf-3520000'
$SqliteCache   = Get-Setting 'AICOVE_SQLITE3_SRC' (Join-Path 'F:\aicove-cache\sqlite3-src' $SqliteVersion)
$SqliteDeps    = Join-Path (Split-Path -Parent $PSScriptRoot) "build\windows\x64\_deps\sqlite3-src"
if (-not (Test-Path (Join-Path $SqliteCache 'sqlite3.c'))) {
    Write-Host "note: $SqliteCache is missing sqlite3.c; CMake will fall back to downloading from sqlite.org (slow)." -ForegroundColor Yellow
}
else {
    if (-not (Test-Path (Join-Path $SqliteDeps 'sqlite3.c'))) {
        New-Item -ItemType Directory -Path $SqliteDeps -Force | Out-Null
        Copy-Item (Join-Path $SqliteCache '*') $SqliteDeps -Recurse -Force
        Write-Host "seeded sqlite3 source from cache: $SqliteCache"
    }
    # Belt and braces: tell FetchContent where the source already is.
    $env:FETCHCONTENT_SOURCE_DIR_SQLITE3 = $SqliteCache
}
# -----------------------------------------------------------------------------

$env:PUB_HOSTED_URL            = Get-Setting 'PUB_HOSTED_URL'            'https://pub.flutter-io.cn'
$env:FLUTTER_STORAGE_BASE_URL  = Get-Setting 'FLUTTER_STORAGE_BASE_URL'  'https://storage.flutter-io.cn'
$env:JAVA_HOME                 = $JavaHome
$env:FLUTTER_CMAKE_PATH        = $CMakeExe
$env:FLUTTER_CMAKE_GENERATOR   = 'Ninja'

$extraArgs = "-DCMAKE_TOOLCHAIN_FILE=$($Toolchain.Replace('\','/')) -DCMAKE_BUILD_TYPE=Release -DJAVA_HOME=$($JavaHome.Replace('\','/'))"
$sqliteDir = $env:FETCHCONTENT_SOURCE_DIR_SQLITE3
if ($sqliteDir -and (Test-Path (Join-Path $sqliteDir 'sqlite3.c'))) {
    # FETCHCONTENT_SOURCE_DIR_<NAME> is a CMake cache variable, not an environment
    # variable; it only takes effect when passed with -D. FetchContent then skips
    # the download/populate step entirely.
    $extraArgs = $extraArgs + " -DFETCHCONTENT_SOURCE_DIR_SQLITE3=$($sqliteDir.Replace('\','/'))"
    Write-Host "sqlite3 source pinned to cache: $sqliteDir"
}
$env:FLUTTER_CMAKE_EXTRA_ARGS  = $extraArgs
$env:CFLAGS                    = ''
$env:CXXFLAGS                  = ''
$env:PATH                      = (Join-Path $CMakeHome 'bin') + ';' + $NinjaHome + ';' + $env:PATH

$projectRoot = Split-Path -Parent $PSScriptRoot
Push-Location $projectRoot
try {
    & (Join-Path $FlutterHome 'bin\flutter.bat') build windows --release
    $code = $LASTEXITCODE
}
finally {
    Pop-Location
}

if ($code -ne 0) {
    Write-Host "build failed (exit $code)" -ForegroundColor Red
    exit $code
}

$artifact = Join-Path $projectRoot 'build\windows\x64\runner\aicove_flutter.exe'
$dir = Split-Path -Parent $artifact
$files = Get-ChildItem $dir -Recurse -File
Write-Host ("built {0} ({1} files, {2:N1} MB)" -f $artifact, $files.Count, (($files | Measure-Object Length -Sum).Sum / 1MB)) -ForegroundColor Green
