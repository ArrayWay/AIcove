# 把上游 kuobibulaien/AIcove 的更新同步到本 fork（群聊基线）。
#
# 只做准备，不做合并：拉取上游、列出本地 main 还没有的上游提交、
# 标出一个 upstream/pending 参考点，最后写入报告文件。
# 挑哪几条、怎么解冲突由人决定，见 AGENTS.md「上游同步」。
#
# 用法（在 AIcove 仓库根目录）：
#   powershell -NoProfile -ExecutionPolicy Bypass -File tool/sync_upstream.ps1
#   powershell -NoProfile -ExecutionPolicy Bypass -File tool/sync_upstream.ps1 -Report scratch/upstream-sync.txt
#
# 可选 -Releases：同时查询上游最新 GitHub Release，提示版本号该定成多少。

[CmdletBinding()]
param(
    [string]$UpstreamUrl = 'https://github.com/kuobibulaien/AIcove.git',
    [string]$Report,
    [switch]$Releases
)

$ErrorActionPreference = 'Stop'
$nl = [Environment]::NewLine

function Invoke-Git {
    param([string[]]$GitArgs, [switch]$AllowFail)
    # 注意：git 会把进度/提示写到 stderr，PowerShell 5.1 在 $ErrorActionPreference='Stop'
    # 下会把 stderr 当成终止性错误。这里临时放宽，只按退出码判断成败。
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & git @GitArgs 2>&1
        $code = $LASTEXITCODE
    } finally {
        $ErrorActionPreference = $prev
    }
    if ($code -ne 0 -and -not $AllowFail) {
        throw "git $($GitArgs -join ' ') 失败（退出码 $code）：$out"
    }
    return $out
}

function Write-Section {
    param([string]$Title)
    Write-Host ''
    Write-Host "== $Title" -ForegroundColor Cyan
}

# 仓库根目录：$PSScriptRoot 是 AIcove/tool，往上一层即仓库根。
$root = Split-Path -Parent $PSScriptRoot
Push-Location $root
try {
    $current = (Invoke-Git -GitArgs @('rev-parse', '--abbrev-ref', 'HEAD'))
    if ($current -ne 'main') {
        throw "当前在分支 '$current'，先在 main 上同步。"
    }
    $dirty = Invoke-Git -GitArgs @('status', '--porcelain', '--untracked-files=no') -AllowFail
    if ($dirty) {
        throw "工作树有未提交改动，先提交或 stash：" + $nl + ($dirty -join $nl)
    }

    $remotes = Invoke-Git -GitArgs @('remote')
    if ($remotes -notcontains 'upstream') {
        Write-Section "添加 remote upstream -> $UpstreamUrl"
        Invoke-Git -GitArgs @('remote', 'add', 'upstream', $UpstreamUrl) | Out-Null
        Write-Host '  已添加'
    }

    Write-Section '拉取上游'
    # 不拉 tags：本仓库是浅克隆，--tags 会触发大量历史传输，
    # 在 GitHub 上容易 SSL_ERROR_SYSCALL 中断。需要 tag 时单独 git fetch --tags。
    $fetchArgs = @('-c', 'http.postBuffer=524288000', 'fetch', '--no-tags', '--quiet', 'upstream', 'main')
    $fetched = $false
    for ($i = 1; $i -le 3 -and -not $fetched; $i++) {
        try {
            Invoke-Git -GitArgs $fetchArgs | Out-Null
            $fetched = $true
        } catch {
            if ($i -eq 3) { throw }
            Write-Host "  第 $i 次拉取失败，重试…" -ForegroundColor Yellow
            Start-Sleep -Seconds 2
        }
    }
    Write-Host '  完成'

    $local = (Invoke-Git -GitArgs @('rev-parse', '--short', 'main'))
    $remote = (Invoke-Git -GitArgs @('rev-parse', '--short', 'upstream/main'))
    Write-Host "  main=$local  upstream/main=$remote"

    $pending = @(Invoke-Git -GitArgs @('log', '--oneline', 'main..upstream/main') -AllowFail)
    $count = $pending.Count
    Write-Section "上游有 $count 条提交本地 main 还没有"
    if ($count -eq 0) {
        Write-Host '  已是最新，无需同步。' -ForegroundColor Green
    } else {
        $pending | ForEach-Object { Write-Host "  $_" }
    }

    # 参考点：解析冲突时对齐到这里，不要直接 merge 进 main。
    if ($count -gt 0) {
        Invoke-Git -GitArgs @('tag', '-f', 'upstream/pending', 'upstream/main') | Out-Null
        Write-Host ''
        Write-Host '  已把 upstream/pending 标到 upstream/main，核对单条改动用：' -ForegroundColor DarkGray
        Write-Host '    git show <短哈希>' -ForegroundColor DarkGray
    }

    $version = $null
    if ($Releases) {
        Write-Section '上游最新 Release'
        $gh = Get-Command gh -ErrorAction SilentlyContinue
        if (-not $gh) {
            Write-Host '  没找到 gh，跳过。' -ForegroundColor Yellow
        } else {
            $latest = & gh release list --repo kuobibulaien/AIcove --limit 1 2>&1
            Write-Host "  $latest"
            if ("$latest" -match 'v(\d+\.\d+\.\d+)') {
                $up = $Matches[1]
                $version = $up
                Write-Host ''
                Write-Host "  上游是 v$up；本 fork 下一版要高于它，例如 $up-fork.1 或抬高原版本号，" -ForegroundColor Yellow
                Write-Host '  否则用户更新检查会认为上游版本更新。' -ForegroundColor Yellow
            }
        }
    }

    if ($Report) {
        $lines = New-Object System.Collections.Generic.List[string]
        $lines.Add("# 上游同步报告 $(Get-Date -Format 'yyyy-MM-dd HH:mm')")
        $lines.Add('')
        $lines.Add("main=$local upstream/main=$remote 待挑提交=$count")
        if ($version) { $lines.Add("上游最新 Release=v$version") }
        $lines.Add('')
        if ($count -gt 0) { $pending | ForEach-Object { $lines.Add("- $_") } }
        $dir = Split-Path -Parent $Report
        if ($dir -and -not (Test-Path $dir)) { New-Item -ItemType Directory -Force -Path $dir | Out-Null }
        Set-Content -Path $Report -Value $lines -Encoding UTF8
        Write-Host ''
        Write-Host "  报告已写入 $Report"
    }

    Write-Host ''
    if ($count -gt 0) {
        Write-Host '下一步：逐条看 git show，用 git cherry-pick -x <哈希> 挑需要的改动，' -ForegroundColor Green
        Write-Host '冲突时按群聊基线的写法解决，然后跑测试再打包。' -ForegroundColor Green
    }
}
finally {
    Pop-Location
}
