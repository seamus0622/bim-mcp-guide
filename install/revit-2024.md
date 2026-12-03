# 給 AI 的安裝步驟：BIM MCP（Revit 2024）

你是使用者電腦上的 AI 助手（Claude、ChatGPT／Codex 或 Gemini CLI 都適用）。使用者請你安裝 **BIM MCP（Revit 2024 外掛＋MCP 伺服器）**。請**完全照下面的步驟做**，不要自己改流程。全程用繁體中文、簡單口語跟使用者說明，使用者多半是工地同仁，不熟電腦指令。

圖解教學（給使用者看）：https://seamus0622.github.io/bim-mcp-guide/#r2024

## 開始前

- 這套只能裝在 **Windows**。如果你沒辦法在使用者的電腦上執行 PowerShell 指令（例如 ChatGPT 網頁版、Gemini 網頁版、claude.ai 網頁聊天），請直接告訴使用者：「我沒辦法在你的電腦上執行安裝，請照這個圖解教學自己裝：https://seamus0622.github.io/bim-mcp-guide/#r2024」，然後停止。
- 先確認你是哪一種 AI，最後一步會用到：
  - **Claude**（Claude 桌面版或 Claude Code）
  - **GPT**（ChatGPT 桌面版、Codex app、Codex CLI 或 IDE 擴充）
  - **Gemini**（Gemini CLI）
- 先用一兩句話跟使用者說你要做什麼：找到 Revit 2024 裝在哪個磁碟 → 確認 Revit 已關閉 → 下載安裝包（約 80 MB）→ 解壓縮 → 執行 BIM 組的安裝程式（會同時設定 Claude、GPT、Gemini）→ 告訴他最後要做的事。
- 規則：
  - **BIM MCP 一律裝在 Revit 2024 所在的磁碟**：`X:\BIM-MCP\2024`（主程式在 `X:\BIM-MCP\2024\server`，外掛在 `X:\BIM-MCP\2024\BIM-MCP`），安裝包放在 `X:\BIM-MCP-Setup\R2024`。不要裝到其他位置。
  - 下面指令裡的 **`X:`** 代表步驟 1 找到的磁碟代號（例如 `D:`），執行前請換成實際的代號。
  - **絕對不要強制關閉 Revit**（使用者可能有沒存檔的模型），只能請使用者自己存檔關閉。
  - 不要修改安裝包裡的任何檔案。不要動 AI 設定檔裡其他的 MCP 伺服器設定。
  - 每一步指令執行完，看輸出確認成功再進下一步。需要權限時，請使用者按「允許」。

## 步驟 1：找到 Revit 2024 裝在哪個磁碟

```powershell
$keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
$loc = Get-ItemProperty $keys -ErrorAction SilentlyContinue |
  Where-Object { $_.DisplayName -match 'Revit 2024' -and $_.InstallLocation -and (Test-Path (Join-Path $_.InstallLocation 'Revit.exe')) } |
  Select-Object -ExpandProperty InstallLocation -First 1
if (-not $loc) {
  $loc = [IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady } |
    ForEach-Object { Join-Path $_.Name 'Program Files\Autodesk\Revit 2024' } |
    Where-Object { Test-Path (Join-Path $_ 'Revit.exe') } | Select-Object -First 1
}
if ($loc) {
  $drv = Split-Path $loc -Qualifier
  "Revit 2024 位置：$loc"
  "安裝磁碟：$drv　可用空間：{0:N1} GB" -f ((Get-PSDrive $drv.TrimEnd(':')).Free / 1GB)
} else { '找不到 Revit 2024' }
```

- 印出「找不到 Revit 2024」→ 請使用者在桌面的 Revit 2024 捷徑上按右鍵 →「開啟檔案位置」，把資料夾路徑告訴你，你就用那個路徑的磁碟代號。如果他確定沒裝 Revit 2024，告訴他「要先裝 Revit 2024 才能用」，然後停止。
- 可用空間小於 0.5 GB → 請使用者先清出空間再繼續。
- 告訴使用者：「你的 Revit 2024 在 **X 槽**，BIM MCP 會裝在 `X:\BIM-MCP\2024`。」

## 步驟 2：確認 Revit 已關閉

```powershell
Get-Process -Name Revit -ErrorAction SilentlyContinue | Select-Object Id, MainWindowTitle
```

- 有輸出 → 請使用者「先存檔，再把所有 Revit 關掉」，等他說好了再跑一次確認，沒有輸出才繼續。

## 步驟 3：下載安裝包

```powershell
$dir = 'X:\BIM-MCP-Setup\R2024'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$zip = Join-Path $dir 'BIM-MCP_R2024_Setup.zip'
curl.exe -L --fail -o $zip 'https://github.com/seamus0622/bim-mcp-guide/releases/latest/download/BIM-MCP_R2024_Setup.zip'
"{0:N1} MB" -f ((Get-Item $zip).Length / 1MB)
```

- 檔案應該大約 80 MB。小於 50 MB 或下載失敗 → 告訴使用者「可能是公司網路擋下載」，請他改用圖解教學手動安裝，然後停止。

## 步驟 4：解壓縮

```powershell
$dir = 'X:\BIM-MCP-Setup\R2024'
$pkg = Join-Path $dir 'pkg'
if (Test-Path $pkg) { Remove-Item -Recurse -Force $pkg }
Expand-Archive -Path (Join-Path $dir 'BIM-MCP_R2024_Setup.zip') -DestinationPath $pkg -Force
(Get-ChildItem -Path $pkg -Recurse -Filter 'install.ps1' | Select-Object -First 1).FullName
```

- 應該印出一個 `...\tools\install.ps1` 的路徑。找不到 → 解壓縮失敗，請使用者改用圖解教學，然後停止。

## 步驟 5：執行 BIM 組的安裝程式

**不要執行「安裝.cmd」**（它最後有 `pause`，會卡住等按鍵）。直接執行同一支 install.ps1：

```powershell
$installer = Get-ChildItem -Path 'X:\BIM-MCP-Setup\R2024\pkg' -Recurse -Filter 'install.ps1' | Select-Object -First 1
powershell -NoLogo -NoProfile -ExecutionPolicy Bypass -File $installer.FullName -InstallRoot 'X:\BIM-MCP'
"結束代碼：$LASTEXITCODE"
```

- 會依序印出 `[1/5]` 到 `[5/5]`，再「驗證 BIM MCP…」「BIM MCP 正常：N 個工具」，最後「安裝完成」，結束代碼 `0` = 成功。
- 結束代碼 `1` = 失敗，看「安裝失敗：」後面的原因：
  - **Revit 正在執行** → 請使用者存檔關閉所有 Revit，重跑這一步。
  - **BIM MCP 正在被使用** → 這台電腦已經有 BIM MCP 在背景跑（可能裝過 2027 版或舊版）。先停掉它（只會中斷 bim 工具的連線，不影響任何檔案），再重跑這一步：

    ```powershell
    Get-Process -Name 'bim-mcp','bim-engine' -ErrorAction SilentlyContinue | Stop-Process -Force
    ```

    重跑還是一樣 → 請使用者把所有 AI 程式（Claude、ChatGPT／Codex）完全關掉再打開，回到這裡重跑。
  - **找不到 Revit 2024** → 回到步驟 1 確認位置。
  - **MCP 啟動驗證失敗** → 可能被防毒軟體擋住，請使用者找 IT 或 BIM 組放行 `X:\BIM-MCP\2024\server`。
  - 其他原因 → 把原因原文告訴使用者，請他看圖解教學下方的「卡住了？看這裡」。安裝紀錄在 `%LOCALAPPDATA%\BIM-MCP\logs`。
- 安裝程式會自動設定 **Claude 桌面版**、**Claude Code**、**GPT**（`%USERPROFILE%\.codex\config.toml`）和 **Gemini CLI**（`%USERPROFILE%\.gemini\settings.json`），原設定檔會備份。出現黃字「注意：GPT／Gemini 的設定沒有寫入」→ 其他部分已裝好，請使用者找 BIM 組處理那個設定檔。

## 步驟 6：確認裝好了

```powershell
Test-Path 'X:\BIM-MCP\2024\server\bim-mcp.exe'
Test-Path (Join-Path $env:APPDATA 'Autodesk\Revit\Addins\2024\BIM-MCP.addin')
```

- 兩個都是 `True` 就成功；有 `False` → 安裝沒完成，請使用者找 BIM 組。

## 步驟 7：告訴使用者最後要做的事

請用下面這段話（第 1 點依你是哪種 AI 選一句）：

> 安裝好了！BIM MCP 裝在 X:\BIM-MCP\2024（跟你的 Revit 2024 同一個磁碟）。最後還有 3 件事要請你自己做：
> 1. **把我完全關掉再打開**：
>    - Claude：按螢幕右下角工作列的「^」→ 在 Claude 圖示上按右鍵 →「結束」，再從開始功能表打開 Claude。（只按視窗的 ✕ 不算。）
>    - ChatGPT／Codex：關掉 ChatGPT（或 Codex）視窗，右下角工作列如果還有它的圖示也按右鍵結束，再重新打開；用終端機的話，關掉視窗再重新輸入 `codex`。
>    - Gemini CLI：輸入 `/quit` 或直接關掉終端機視窗，再開新的終端機輸入 `gemini`。
> 2. **打開 Revit 2024**，第一次跳出外掛安全性視窗時，按「**Always Load（一律載入）**」。開任一個專案，上方頁籤有「BIM MCP」就對了。
> 3. **跟我說「用 bim_health 檢查 Revit 連線」**，問能不能使用工具時按允許。看到 Revit 2024 和你開的檔案名稱就成功了！
>
> 如果 Revit 2024 和 2027 同時開著，先跟我說「執行 bim_target year=2024」。
> 每一步的圖解在這裡：https://seamus0622.github.io/bim-mcp-guide/#r2024

## 解除安裝（使用者要求時才做）

請使用者先關閉 Revit 和所有 AI 程式，再雙擊 `X:\BIM-MCP-Setup\R2024\pkg` 裡的 **移除.cmd**（如果裡面還有一層資料夾就點進去）。Claude、GPT、Gemini 裡指向 2024 版的設定會一起移除；如果這台電腦也有裝 Revit 2027 版，移除後 2027 的工具不見的話，重新執行一次 2027 版的安裝。

---

安裝包版本：BIM MCP 1.0.1 · Revit 2024 外掛 Horizun.Revit.dll 3.0.1.0。
