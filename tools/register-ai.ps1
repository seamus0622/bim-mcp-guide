# 豐譽營造 BIM 組 － 把已安裝的 MCP 加到 GPT（ChatGPT 桌面版／Codex）或 Gemini CLI
# 用法：
#   powershell -NoProfile -ExecutionPolicy Bypass -File register-ai.ps1 -Ai codex
#   powershell -NoProfile -ExecutionPolicy Bypass -File register-ai.ps1 -Ai gemini -Product autocad
# 會自動找這台電腦已經裝好的 BIM MCP（Revit）和 AutoCAD MCP，原設定檔會先備份。
param(
    [Parameter(Mandatory = $true)][ValidateSet('codex', 'gemini')][string]$Ai,
    [ValidateSet('revit', 'autocad', 'all')][string]$Product = 'all'
)

$ErrorActionPreference = 'Continue'
try { [Console]::OutputEncoding = [Text.Encoding]::UTF8 } catch { }
$stamp = Get-Date -Format 'yyyyMMdd-HHmmss'
$utf8 = New-Object Text.UTF8Encoding($false)
function Ok($m)   { Write-Host "  $m" -ForegroundColor Green }
function Warn($m) { Write-Host "  $m" -ForegroundColor Yellow }
function Fail($m) { Write-Host "`n  失敗：$m" -ForegroundColor Red; exit 1 }

$aiName = if ($Ai -eq 'codex') { 'GPT（ChatGPT 桌面版／Codex）' } else { 'Gemini CLI' }
Write-Host "把 MCP 加到 $aiName" -ForegroundColor Cyan

$drives = @([IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady } | ForEach-Object { $_.Name })

# ---------- 找已安裝的 MCP ----------
$servers = @()
if ($Product -eq 'revit' -or $Product -eq 'all') {
    $cands = @()
    foreach ($d in $drives) { $cands += (Join-Path $d 'BIM-MCP\server\bim-mcp.exe') }
    $cands += (Join-Path $env:LOCALAPPDATA 'Programs\BIM-MCP\bim-mcp.exe')
    $exe = $cands | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if ($exe) {
        $servers += [pscustomobject]@{ Name = 'bim-mcp'; Label = 'BIM MCP（Revit）'; Command = $exe; Args = @(); Env = [ordered]@{} }
        Ok "找到 BIM MCP（Revit）：$exe"
    } elseif ($Product -eq 'revit') {
        Fail '找不到 BIM MCP（Revit）主程式。請先完成 Revit 的安裝（INSTALL.cmd 或 安裝.cmd）。'
    }
}
if ($Product -eq 'autocad' -or $Product -eq 'all') {
    $py = $drives | ForEach-Object { Join-Path $_ 'AutoCAD-MCP\python\python.exe' } | Where-Object { Test-Path -LiteralPath $_ } | Select-Object -First 1
    if ($py) {
        $work = Join-Path ([Environment]::GetFolderPath('MyDocuments')) 'AutoCAD-MCP'
        New-Item -ItemType Directory -Force -Path $work | Out-Null
        $envs = [ordered]@{
            AUTOCAD_MCP_BACKEND        = 'auto'
            ALLOWED_PATHS              = $work
            TOOL_PROFILE               = 'lean'
            DISCOVERY_MODE             = 'off'
            FASTMCP_CHECK_FOR_UPDATES  = 'off'
            FASTMCP_SHOW_SERVER_BANNER = 'false'
        }
        $servers += [pscustomobject]@{ Name = 'autocad'; Label = 'AutoCAD MCP'; Command = $py; Args = @('-I', '-c', 'from server import main; main()'); Env = $envs }
        Ok "找到 AutoCAD MCP：$py"
    } elseif ($Product -eq 'autocad') {
        Fail '找不到 AutoCAD MCP。請先完成 AutoCAD 的安裝（INSTALL.cmd）。'
    }
}
if ($servers.Count -eq 0) { Fail '這台電腦還沒有裝 BIM MCP 或 AutoCAD MCP，請先完成安裝。' }

# ---------- Codex（ChatGPT 桌面版、Codex app、Codex CLI、IDE 擴充共用同一個設定檔）----------
function Lit([string]$v) {
    if ($v.Contains("'")) { Fail "路徑裡有單引號，無法寫入設定：$v" }
    return "'" + $v + "'"
}
if ($Ai -eq 'codex') {
    $dir = if ($env:CODEX_HOME) { $env:CODEX_HOME } else { Join-Path $env:USERPROFILE '.codex' }
    $f = Join-Path $dir 'config.toml'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $text = ''
    if (Test-Path -LiteralPath $f) {
        Copy-Item -LiteralPath $f "$f.bak-$stamp"
        $text = [IO.File]::ReadAllText($f)
    }
    $lines = @($text -split "`r?`n")
    foreach ($s in $servers) {
        # 移除舊的同名設定區塊（[mcp_servers.名稱] 和 [mcp_servers.名稱.xxx]）
        $out = New-Object System.Collections.Generic.List[string]
        $skip = $false
        $pat = '^\s*\[\s*mcp_servers\.("?)' + [regex]::Escape($s.Name) + '\1\s*(\]|\.)'
        foreach ($l in $lines) {
            if ($l -match '^\s*\[') { $skip = ($l -match $pat) }
            if (-not $skip) { $out.Add($l) }
        }
        while ($out.Count -gt 0 -and $out[$out.Count - 1].Trim() -eq '') { $out.RemoveAt($out.Count - 1) }
        $argList = @($s.Args | ForEach-Object { Lit $_ }) -join ', '
        $out.Add('')
        $out.Add("[mcp_servers.$($s.Name)]")
        $out.Add("command = $(Lit $s.Command)")
        $out.Add("args = [$argList]")
        $out.Add('startup_timeout_sec = 60')
        $out.Add('tool_timeout_sec = 600')
        if ($s.Env.Count -gt 0) {
            $out.Add('')
            $out.Add("[mcp_servers.$($s.Name).env]")
            foreach ($k in $s.Env.Keys) { $out.Add("$k = $(Lit $s.Env[$k])") }
        }
        $lines = @($out)
        Ok "已加入 $($s.Label)"
    }
    [IO.File]::WriteAllText($f, (($lines -join "`r`n") + "`r`n"), $utf8)
    Ok "已寫入 $f（原檔已備份）"
    if (Get-Command codex -ErrorAction SilentlyContinue) {
        Write-Host "`n  Codex 目前的 MCP 清單：" -ForegroundColor Cyan
        & codex mcp list
    }
}

# ---------- Gemini CLI ----------
if ($Ai -eq 'gemini') {
    $dir = Join-Path $env:USERPROFILE '.gemini'
    $f = Join-Path $dir 'settings.json'
    New-Item -ItemType Directory -Force -Path $dir | Out-Null
    $o = $null
    if (Test-Path -LiteralPath $f) {
        $raw = [IO.File]::ReadAllText($f)
        Copy-Item -LiteralPath $f "$f.bak-$stamp"
        if ($raw.Trim()) {
            try { $o = $raw | ConvertFrom-Json } catch { Fail "看不懂 $f 的內容，沒有修改。請找 BIM 組手動設定。" }
        }
    }
    if ($null -eq $o) { $o = New-Object psobject }
    if (-not ($o.PSObject.Properties.Name -contains 'mcpServers') -or $null -eq $o.mcpServers) {
        $o | Add-Member -Force -NotePropertyName 'mcpServers' -NotePropertyValue (New-Object psobject)
    }
    foreach ($s in $servers) {
        $entry = [ordered]@{ command = $s.Command; args = @($s.Args); timeout = 600000 }
        if ($s.Env.Count -gt 0) { $entry.env = [pscustomobject]$s.Env }
        if ($o.mcpServers.PSObject.Properties.Name -contains $s.Name) { $o.mcpServers.PSObject.Properties.Remove($s.Name) }
        $o.mcpServers | Add-Member -NotePropertyName $s.Name -NotePropertyValue ([pscustomobject]$entry)
        Ok "已加入 $($s.Label)"
    }
    [IO.File]::WriteAllText($f, ($o | ConvertTo-Json -Depth 50), $utf8)
    Ok "已寫入 $f（原檔已備份）"
    if (Get-Command gemini -ErrorAction SilentlyContinue) {
        Write-Host "`n  Gemini CLI 目前的 MCP 清單：" -ForegroundColor Cyan
        & gemini mcp list
    }
}

Write-Host "`n完成！請把 $aiName 完全關掉再打開，新的工具才會出現。" -ForegroundColor Green
exit 0
