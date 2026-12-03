# 給 AI 的安裝步驟：BIM MCP（Revit 2024）

你是使用者電腦上的 AI 助手（Claude、ChatGPT／Codex 或 Gemini CLI 都適用）。使用者請你安裝 **BIM MCP（Revit 2024 外掛＋MCP 伺服器）**。請**完全照下面的步驟做**，不要自己改流程。全程用繁體中文、簡單口語跟使用者說明，使用者多半是工地同仁，不熟電腦指令。

圖解教學（給使用者看）：https://seamus0622.github.io/bim-mcp-guide/#r2024

## 開始前

- 這套只能裝在 **Windows**。如果你沒辦法在使用者的電腦上執行 PowerShell 指令（例如 ChatGPT 網頁版、Gemini 網頁版、claude.ai 網頁聊天），請直接告訴使用者：「我沒辦法在你的電腦上執行安裝，請照這個圖解教學自己裝：https://seamus0622.github.io/bim-mcp-guide/#r2024」，然後停止。
- 先確認你是哪一種 AI，後面步驟 6、8 會用到：
  - **Claude**（Claude 桌面版或 Claude Code）
  - **GPT**（ChatGPT 桌面版、Codex app、Codex CLI 或 IDE 擴充）
  - **Gemini**（Gemini CLI）
- 先用一兩句話跟使用者說你要做什麼：確認 Revit 2024 的位置 → 確認 Revit 已關閉 → 下載安裝包（約 78 MB）→ 解壓縮 → 執行 BIM 組的安裝程式 →（Gemini，或沒有 Codex 指令的 GPT）把工具加到你自己 → 告訴他最後要做的事。
- 規則：
  - **2024 版固定裝在 C 槽**（主程式在 `%LOCALAPPDATA%\Programs\BIM-MCP`），因為 BIM 組的安裝程式只支援裝在 `C:\Program Files\Autodesk\Revit 2024` 的 Revit 2024，兩者會在同一個磁碟。不要改安裝位置。
  - **絕對不要強制關閉 Revit**（使用者可能有沒存檔的模型），只能請使用者自己存檔關閉。
  - 不要修改安裝包裡的任何檔案。不要動 AI 設定檔裡其他的 MCP 伺服器設定。
  - 每一步指令執行完，看輸出確認成功再進下一步。需要權限時，請使用者按「允許」。

## 步驟 1：確認 Revit 2024 的位置

```powershell
Test-Path 'C:\Program Files\Autodesk\Revit 2024\Revit.exe'
"C 槽可用空間：{0:N1} GB" -f ((Get-PSDrive C).Free / 1GB)
```

- `False` → 告訴使用者：「BIM 組的 2024 安裝程式只支援裝在 C:\Program Files\Autodesk\Revit 2024 的 Revit 2024，你的電腦找不到，請找 BIM 組。」然後停止。
- 可用空間小於 0.5 GB → 請使用者先清出空間再繼續。

## 步驟 2：確認 Revit 已關閉

```powershell
Get-Process -Name Revit -ErrorAction SilentlyContinue | Select-Object Id, MainWindowTitle
```

- 有輸出 → 請使用者「先存檔，再把所有 Revit 關掉」，等他說好了再跑一次確認，沒有輸出才繼續。

## 步驟 3：下載安裝包

```powershell
$dir = Join-Path $env:USERPROFILE 'BIM-MCP-Setup\R2024'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$zip = Join-Path $dir 'BIM-MCP_R2024_Setup.zip'
curl.exe -L --fail -o $zip 'https://github.com/seamus0622/bim-mcp-guide/releases/latest/download/BIM-MCP_R2024_Setup.zip'
"{0:N1} MB" -f ((Get-Item $zip).Length / 1MB)
```

- 檔案應該大約 78 MB。小於 50 MB 或下載失敗 → 告訴使用者「可能是公司網路擋下載」，請他改用圖解教學手動安裝，然後停止。

## 步驟 4：解壓縮

```powershell
$dir = Join-Path $env:USERPROFILE 'BIM-MCP-Setup\R2024'
$pkg = Join-Path $dir 'pkg'
if (Test-Path $pkg) { Remove-Item -Recurse -Force $pkg }
Expand-Archive -Path (Join-Path $dir 'BIM-MCP_R2024_Setup.zip') -DestinationPath $pkg -Force
(Get-ChildItem -Path $pkg -Recurse -Filter 'install.ps1' | Select-Object -First 1).FullName
```

- 應該印出一個 `...\tools\install.ps1` 的路徑。找不到 → 解壓縮失敗，請使用者改用圖解教學，然後停止。

## 步驟 5：執行 BIM 組的安裝程式

**不要執行「安裝.cmd」**（它最後有 `pause`，會卡住等按鍵）。直接執行同一支 install.ps1：

```powershell
$installer = Get-ChildItem -Path (Join-Path $env:USERPROFILE 'BIM-MCP-Setup\R2024\pkg') -Recurse -Filter 'install.ps1' | Select-Object -First 1
powershell -NoLogo -NoProfile -ExecutionPolicy Bypass -File $installer.FullName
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
  - **找不到 Revit 2024** → 同步驟 1，請使用者找 BIM 組。
  - **MCP 啟動驗證失敗** → 可能被防毒軟體擋住，請使用者找 IT 或 BIM 組放行 `%LOCALAPPDATA%\Programs\BIM-MCP`。
  - 其他原因 → 把原因原文告訴使用者，請他看圖解教學下方的「卡住了？看這裡」。安裝紀錄在 `%LOCALAPPDATA%\BIM-MCP\logs`。
- 安裝程式會自動設定 **Claude 桌面版**、**Claude Code**，以及有 `codex` 指令的 **Codex**。

## 步驟 6：把工具加到你自己（只有 GPT／Gemini 要做）

- 你是 **Claude** → 跳過這一步。
- 你是 **GPT（ChatGPT／Codex）**或 **Gemini CLI** → 執行下面指令（`-Ai` 後面填 `codex` 或 `gemini`）。GPT 就算上一步已經顯示「完成：Codex」也可以再跑一次，會加上比較長的啟動等待時間：

```powershell
$f = Join-Path $env:USERPROFILE 'BIM-MCP-Setup\register-ai.ps1'
curl.exe -L --fail -o $f 'https://seamus0622.github.io/bim-mcp-guide/tools/register-ai.ps1'
powershell -NoProfile -ExecutionPolicy Bypass -File $f -Ai codex -Product revit
```

- 最後印出「完成！」就好了。

## 步驟 7：確認裝好了

```powershell
Test-Path (Join-Path $env:LOCALAPPDATA 'Programs\BIM-MCP\bim-mcp.exe')
Test-Path (Join-Path $env:APPDATA 'Autodesk\Revit\Addins\2024\BIM-MCP.addin')
```

- 兩個都是 `True` 就成功；有 `False` → 安裝沒完成，請使用者找 BIM 組。

## 步驟 8：告訴使用者最後要做的事

請用下面這段話（第 1 點依你是哪種 AI 選一句）：

> 安裝好了！最後還有 3 件事要請你自己做：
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

請使用者先關閉 Revit 和所有 AI 程式，再雙擊 `%USERPROFILE%\BIM-MCP-Setup\R2024\pkg` 裡的 **移除.cmd**（如果裡面還有一層資料夾就點進去）。注意：移除程式會把 Claude／Codex 裡的 `bim-mcp` 設定整個拿掉，如果這台電腦也有裝 Revit 2027 版，移除後要重新執行一次 2027 版的安裝。

---

安裝包版本：BIM MCP 1.0.1 · Revit 2024 外掛 Horizun.Revit.dll 3.0.1.0。
