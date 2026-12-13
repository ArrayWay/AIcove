# AIcove portable uninstaller.
#
# Lives next to aicove_flutter.exe in a portable deployment. Double-click the
# 「卸载 AIcove」shortcut, or run this file, to stop the app, remove the program
# files, and optionally keep the data folder for a later reinstall.
#
# This is for the portable folder only. An installed copy (the Inno Setup
# package) has its own uninstaller in Settings > Apps, and its data lives
# outside the install folder, so this script would leave that data behind.
#
# Usage:
#   powershell -NoProfile -ExecutionPolicy Bypass -File "卸载 AIcove.ps1"
#     -Yes              uninstall and delete the data folder, no prompt
#     -KeepData         uninstall and keep the data folder, no prompt
#     -Check            print the plan, change nothing
#     -InstallShortcut  (re)create the shortcut next to this file

[CmdletBinding()]
param(
    [switch]$Yes,
    [switch]$KeepData,
    [switch]$Check,
    [switch]$InstallShortcut
)

$ErrorActionPreference = 'Stop'

$appDir = $PSScriptRoot
$exePath = Join-Path $appDir 'aicove_flutter.exe'
$dataDir = Join-Path $appDir 'data'
$profileDir = Join-Path $env:APPDATA 'flutter.aicove'
$configFile = Join-Path $profileDir 'storage.json'
$shortcutPath = Join-Path $appDir '卸载 AIcove.lnk'
$powershellExe = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'
$cmdExe = Join-Path $env:SystemRoot 'System32\cmd.exe'
$self = $PSCommandPath

function Write-Plan([string]$Text) {
    Write-Host "  $Text"
}

function New-UninstallShortcut {
    $shell = New-Object -ComObject WScript.Shell
    $link = $shell.CreateShortcut($shortcutPath)
    $link.TargetPath = $powershellExe
    $link.Arguments = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File "' + $self + '"'
    $link.WorkingDirectory = $appDir
    $link.IconLocation = $exePath + ',0'
    $link.Description = '卸载 AIcove'
    $link.Save()
    Write-Host "已创建快捷方式：$shortcutPath"
}

# A scheduled batch does the last step: a folder cannot delete the script that
# is still being read out of it, and the data folder may be held for a moment by
# a process that is still exiting.
function Start-DeferredCleanup([string[]]$Lines) {
    $tempCmd = Join-Path $env:TEMP ('aicove-uninstall-' + [guid]::NewGuid().ToString('N') + '.cmd')
    $body = @('@echo off') + $Lines + @('del /f /q "' + $tempCmd + '"')
    [System.IO.File]::WriteAllLines($tempCmd, $body, [System.Text.Encoding]::Default)
    Start-Process -FilePath $cmdExe -ArgumentList '/c', ('"' + $tempCmd + '"') -WindowStyle Hidden
}

if (-not (Test-Path -LiteralPath $exePath) -and -not $InstallShortcut) {
    Write-Host "找不到 aicove_flutter.exe，请把这个脚本放回程序文件夹里运行：$appDir" -ForegroundColor Red
    exit 1
}

if ($InstallShortcut) {
    New-UninstallShortcut
    exit 0
}

# A data folder picked in Settings > 数据存放位置 lives outside the program
# folder, and only the settings file knows where it is.
$customData = $null
if (Test-Path -LiteralPath $configFile) {
    try {
        $setting = (Get-Content -LiteralPath $configFile -Raw | ConvertFrom-Json).data_directory
        if ($setting -and (Test-Path -LiteralPath $setting -PathType Container) -and
            ($setting.TrimEnd('\') -ne $appDir.TrimEnd('\'))) {
            $customData = $setting
        }
    }
    catch {
        Write-Host "读取 $configFile 失败，按默认数据位置处理：$_"
    }
}

if (-not $Yes -and -not $KeepData -and -not $Check) {
    Add-Type -AssemblyName System.Windows.Forms | Out-Null
    $message = @"
要卸载 AIcove 吗？

$appDir

是：卸载并删除数据（data 文件夹）
否：卸载，保留 data 文件夹，以后重装可以接着用
取消：什么都不做
"@
    if ($customData) {
        $message = $message + @"

数据存放在：$customData
"@
    }
    $answer = [System.Windows.Forms.MessageBox]::Show($message, '卸载 AIcove', 'YesNoCancel', 'Warning')
    switch ($answer) {
        'Yes' { }
        'No' { $KeepData = $true }
        default { Write-Host '已取消。'; exit 0 }
    }
}

$running = @(Get-Process -Name 'aicove_flutter' -ErrorAction SilentlyContinue)

Write-Host '卸载 AIcove'
Write-Host ''
if ($running.Count -gt 0) { Write-Plan "结束 $($running.Count) 个正在运行的实例" }
if ($KeepData) {
    Write-Plan "删除程序文件，保留 $dataDir"
}
else {
    Write-Plan "删除整个程序文件夹 $appDir"
    if (Test-Path -LiteralPath $profileDir) { Write-Plan "删除设置文件夹 $profileDir" }
    if ($customData) { Write-Plan "删除自定义数据文件夹 $customData" }
}

if ($Check) {
    Write-Host ''
    Write-Host '仅检查：未做任何修改。'
    exit 0
}

if ($running.Count -gt 0) {
    $running | ForEach-Object { $_.CloseMainWindow() | Out-Null }
    Start-Sleep -Seconds 2
    Get-Process -Name 'aicove_flutter' -ErrorAction SilentlyContinue |
    Stop-Process -Force -ErrorAction SilentlyContinue
    Start-Sleep -Seconds 1
}

if ($KeepData) {
    Get-ChildItem -LiteralPath $appDir -Force |
    Where-Object { $_.Name -ne 'data' -and $_.FullName -ne $self } |
    ForEach-Object {
        Remove-Item -LiteralPath $_.FullName -Recurse -Force -ErrorAction SilentlyContinue
    }
    Start-DeferredCleanup @('del /f /q "' + $self + '"')
    Write-Host ''
    Write-Host "已卸载，数据保留在 $dataDir" -ForegroundColor Green
}
else {
    if (Test-Path -LiteralPath $profileDir) {
        Remove-Item -LiteralPath $profileDir -Recurse -Force -ErrorAction SilentlyContinue
    }
    if ($customData) {
        Remove-Item -LiteralPath $customData -Recurse -Force -ErrorAction SilentlyContinue
    }
    $removeDir = 'rmdir /s /q "' + $appDir + '"'
    $retryDir = 'if exist "' + $appDir + '" (ping -n 4 127.0.0.1 >nul & rmdir /s /q "' + $appDir + '")'
    Start-DeferredCleanup @($removeDir, $retryDir)
    Write-Host ''
    Write-Host "已卸载，程序文件夹会在一两秒内删除完毕：$appDir" -ForegroundColor Green
}
