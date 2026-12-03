# 給 AI 的安裝步驟：AutoCAD MCP

你是使用者電腦上的 AI 助手（Claude、ChatGPT／Codex 或 Gemini CLI 都適用）。使用者請你安裝 **AutoCAD MCP（豐譽版）**。請**完全照下面的步驟做**，不要自己改流程。全程用繁體中文、簡單口語跟使用者說明，使用者多半是工地同仁，不熟電腦指令。

圖解教學（給使用者看）：https://seamus0622.github.io/bim-mcp-guide/#acad

## 開始前

- 這套只能裝在 **Windows**，而且要 **AutoCAD 2024 以上的完整版（LT 版不能用）**。如果你沒辦法在使用者的電腦上執行 PowerShell 指令（例如 ChatGPT 網頁版、Gemini 網頁版、claude.ai 網頁聊天），請直接告訴使用者：「我沒辦法在你的電腦上執行安裝，請照這個圖解教學自己裝：https://seamus0622.github.io/bim-mcp-guide/#acad」，然後停止。
- 先確認你是哪一種 AI，後面會用到：
  - **Claude**（Claude 桌面版或 Claude Code）
  - **GPT**（ChatGPT 桌面版、Codex app、Codex CLI 或 IDE 擴充）
  - **Gemini**（Gemini CLI）
- **重要：BIM 組的 AutoCAD 安裝程式在 Claude 開著的時候不會安裝。** 所以：
  - 你是 **Claude** → 你只能幫使用者準備到最後一步，最後要請他把你關掉、自己按兩下開始安裝（步驟 5A）。
  - 你是 **GPT／Gemini** → 請使用者先把 Claude 完全關掉（如果有開），你就能從頭裝到好（步驟 5B）。
- 先用一兩句話跟使用者說你要做什麼：找到 AutoCAD 裝在哪個磁碟 → 下載安裝包（約 58 MB）→ 解壓縮 → 執行安裝 →（GPT／Gemini）把工具加到你自己 → 告訴他最後要做的事。
- 規則：
  - **AutoCAD MCP 一律裝在 AutoCAD 所在的磁碟**：`X:\AutoCAD-MCP`，安裝包放在 `X:\BIM-MCP-Setup\AutoCAD`。不要裝到其他位置。
  - 不要修改安裝包裡的任何檔案。不要動 AI 設定檔裡其他的 MCP 伺服器設定。
  - 每一步指令執行完，看輸出確認成功再進下一步。需要權限時，請使用者按「允許」。
  - 下面指令裡的 **`X:`** 代表步驟 1 找到的磁碟代號（例如 `D:`），執行前請換成實際的代號。

## 步驟 1：找到 AutoCAD 裝在哪個磁碟

```powershell
$locs = @()
Get-ChildItem 'HKLM:\SOFTWARE\Autodesk\AutoCAD' -ErrorAction SilentlyContinue | ForEach-Object {
  Get-ChildItem $_.PSPath -ErrorAction SilentlyContinue | ForEach-Object {
    $p = (Get-ItemProperty $_.PSPath -ErrorAction SilentlyContinue).AcadLocation
    if ($p -and (Test-Path (Join-Path $p 'acad.exe'))) { $locs += $p }
  }
}
if (-not $locs) {
  $locs = [IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady } | ForEach-Object {
    Get-ChildItem (Join-Path $_.Name 'Program Files\Autodesk') -Directory -Filter 'AutoCAD 20*' -ErrorAction SilentlyContinue |
      Where-Object { Test-Path (Join-Path $_.FullName 'acad.exe') } | ForEach-Object { $_.FullName }
  }
}
$loc = $locs | Sort-Object | Select-Object -Last 1
if ($loc) {
  $drv = Split-Path $loc -Qualifier
  "AutoCAD 位置：$loc"
  "安裝磁碟：$drv　可用空間：{0:N1} GB" -f ((Get-PSDrive $drv.TrimEnd(':')).Free / 1GB)
} else { '找不到 AutoCAD 完整版' }
```

- 印出「找不到 AutoCAD 完整版」→ 請使用者在桌面的 AutoCAD 捷徑上按右鍵 →「開啟檔案位置」，把資料夾路徑告訴你。資料夾裡有 `acad.exe` 才是完整版，只有 `acadlt.exe` 是 LT 版（不能用，請他找 BIM 組）。確定沒裝 AutoCAD 就停止。
- 路徑裡的年份小於 2024（例如 AutoCAD 2023）→ 告訴使用者「BIM 組只測過 2024 以上」，問他要不要繼續。
- 可用空間小於 0.5 GB → 請使用者先清出空間再繼續。
- 告訴使用者：「你的 AutoCAD 在 **X 槽**，AutoCAD MCP 會裝在 `X:\AutoCAD-MCP`。」

## 步驟 2：下載安裝包

```powershell
$dir = 'X:\BIM-MCP-Setup\AutoCAD'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$zip = Join-Path $dir 'AutoCAD-MCP_Setup.zip'
curl.exe -L --fail -o $zip 'https://github.com/seamus0622/bim-mcp-guide/releases/latest/download/AutoCAD-MCP_Setup.zip'
"{0:N1} MB" -f ((Get-Item $zip).Length / 1MB)
```

- 檔案應該大約 58 MB。小於 40 MB 或下載失敗 → 告訴使用者「可能是公司網路擋下載」，請他改用圖解教學手動安裝，然後停止。
- 建立資料夾時出現「拒絕存取」→ 請使用者找 BIM 組，然後停止。

## 步驟 3：解壓縮

```powershell
$dir = 'X:\BIM-MCP-Setup\AutoCAD'
$pkg = Join-Path $dir 'pkg'
if (Test-Path $pkg) { Remove-Item -Recurse -Force $pkg }
Expand-Archive -Path (Join-Path $dir 'AutoCAD-MCP_Setup.zip') -DestinationPath $pkg -Force
(Get-ChildItem -Path $pkg -Recurse -Filter 'INSTALL.cmd' | Select-Object -First 1).FullName
```

- 應該印出一個 `...\INSTALL.cmd` 的路徑（解壓縮檔案很多，要等一下）。找不到 → 解壓縮失敗，請使用者改用圖解教學，然後停止。

## 步驟 4：（GPT／Gemini）確認 Claude 沒有開著

你是 Claude → 跳到步驟 5A。

```powershell
Get-Process -Name 'Claude' -ErrorAction SilentlyContinue | Select-Object Id, Path
```

- 有輸出 → 請使用者「從右下角工作列的 ^ → Claude 圖示按右鍵 →『結束』，把 Claude 完全關掉」（有開 Claude Code 的終端機也關掉），等他說好了再跑一次確認。

## 步驟 5A：你是 Claude → 準備好，請使用者自己按兩下

建立一個「開始安裝.cmd」，並幫使用者打開資料夾：

```powershell
$dir = 'X:\BIM-MCP-Setup\AutoCAD'
$cmd = "@echo off`r`nfor /r `"%~dp0pkg`" %%f in (INSTALL.cmd) do if exist `"%%f`" call `"%%f`" -InstallRoot `"X:\AutoCAD-MCP`"`r`n"
[IO.File]::WriteAllText((Join-Path $dir '開始安裝.cmd'), $cmd, [Text.Encoding]::ASCII)
explorer.exe $dir
```

然後**一次**把下面這段話告訴使用者（X 換成實際磁碟代號），因為他關掉你之後你就不能再說話了：

> 都準備好了！因為安裝時 Claude 不能開著，接下來請你自己做：
> 1. **把 Claude 完全結束**：按螢幕右下角工作列的「^」→ 在 Claude 圖示上按右鍵 →「結束」。（只按視窗的 ✕ 不算。）
> 2. 在剛剛幫你打開的資料夾（X:\BIM-MCP-Setup\AutoCAD），**按兩下「開始安裝.cmd」**。
> 3. 等黑色視窗跑完 [1/5] 到 [5/5]，看到綠字「安裝完成」，按任意鍵關掉。出現紅字的話，照圖解教學的「卡住了？看這裡」處理。
> 4. **重新打開 Claude**，打開 AutoCAD 和一張圖，問我「AutoCAD 連上了嗎？」。
>
> 要讓我開圖、另存、匯出的檔案，請先複製到「文件\AutoCAD-MCP」資料夾。
> 圖解在這裡：https://seamus0622.github.io/bim-mcp-guide/#acad

到這裡就結束，不用做步驟 5B 之後的步驟。

## 步驟 5B：你是 GPT／Gemini → 直接安裝

**不要執行 INSTALL.cmd**（它最後有 `pause`，會卡住等按鍵）。直接執行同一支 install.ps1，並指定裝到 AutoCAD 所在的磁碟：

```powershell
$installer = Get-ChildItem -Path 'X:\BIM-MCP-Setup\AutoCAD\pkg' -Recurse -Filter 'install.ps1' | Select-Object -First 1
powershell -NoProfile -ExecutionPolicy Bypass -File $installer.FullName -InstallRoot 'X:\AutoCAD-MCP'
"結束代碼：$LASTEXITCODE"
```

- 會依序印出 `[1/5]` 到 `[5/5]`，最後「安裝完成」，結束代碼 `0` = 成功。
- 結束代碼 `1` = 失敗，看「安裝失敗：」後面的原因：
  - **Claude 還開著** → 回到步驟 4。
  - **AutoCAD MCP 伺服器正在執行** → 這台電腦以前裝過，舊的還在背景跑。請使用者把所有 AI 程式（Claude、ChatGPT／Codex、Gemini CLI 的終端機）完全關掉，但**你自己也會被關掉**，所以請他之後自己去 `X:\BIM-MCP-Setup\AutoCAD\pkg` 按兩下 INSTALL.cmd。
  - **執行環境無法啟動** → 可能被防毒軟體擋住，請使用者找 IT 或 BIM 組放行 `X:\AutoCAD-MCP`。
  - 其他原因 → 把原因原文告訴使用者，請他看圖解教學下方的「卡住了？看這裡」。

## 步驟 6：把工具加到你自己（GPT／Gemini）

```powershell
$f = 'X:\BIM-MCP-Setup\register-ai.ps1'
curl.exe -L --fail -o $f 'https://seamus0622.github.io/bim-mcp-guide/tools/register-ai.ps1'
powershell -NoProfile -ExecutionPolicy Bypass -File $f -Ai codex -Product autocad
```

- `-Ai` 後面填 `codex`（GPT）或 `gemini`。最後印出「完成！」就好了。這支程式會把 `autocad` 加到 `%USERPROFILE%\.codex\config.toml` 或 `%USERPROFILE%\.gemini\settings.json`，設定跟 Claude 版一樣（只能存取「文件\AutoCAD-MCP」資料夾），原檔會先備份。

## 步驟 7：告訴使用者最後要做的事

請用下面這段話（第 1 點依你是哪種 AI 選一句）：

> 安裝好了！AutoCAD MCP 裝在 X:\AutoCAD-MCP（跟你的 AutoCAD 同一個磁碟）。最後請你：
> 1. **把我完全關掉再打開**：
>    - ChatGPT／Codex：關掉 ChatGPT（或 Codex）視窗，右下角工作列如果還有它的圖示也按右鍵結束，再重新打開；用終端機的話，關掉視窗再重新輸入 `codex`。
>    - Gemini CLI：輸入 `/quit` 或直接關掉終端機視窗，再開新的終端機輸入 `gemini`。
> 2. **打開 AutoCAD 和一張圖**，問我「AutoCAD 連上了嗎？」，問能不能使用工具時按允許。
>
> 要讓我開圖、另存、匯出的檔案，請先複製到「文件\AutoCAD-MCP」資料夾。
> 圖解在這裡：https://seamus0622.github.io/bim-mcp-guide/#acad

## 解除安裝（使用者要求時才做）

請使用者先完全結束 Claude，再雙擊 `X:\BIM-MCP-Setup\AutoCAD\pkg` 裡的 **UNINSTALL.cmd**（如果裡面還有一層資料夾就點進去）。用 GPT／Gemini 的話，再把 `config.toml`／`settings.json` 裡的 `autocad` 設定刪掉。

---

安裝包版本：AutoCAD MCP 豐譽版（離線安裝包，2026-12-03）· autocad-mcp-pro 1.8.0（MIT）· 已實測 AutoCAD 2024 完整版。
