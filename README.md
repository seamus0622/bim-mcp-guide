# BIM MCP 安裝（Revit 2027）

讓 Claude 可以直接操作 Revit 2027。

## 同仁請看這裡：最快的安裝方法

把下面這句話貼給你電腦上的 Claude（Claude 桌面版，要能在你電腦上執行指令）：

```
請幫我安裝 BIM MCP：https://github.com/seamus0622/bim-mcp-guide ，照 README 裡「給 Claude 的安裝步驟」做。
```

會裝在**跟你的 Revit 2027 同一個磁碟**（例如 Revit 在 D 槽，就裝到 `D:\BIM-MCP`）。Claude 問「允許執行嗎？」時按允許。裝完照 Claude 的提示做 3 件事：完全結束 Claude 再打開、開 Revit 2027 按「Always Load」、跟 Claude 說「用 bim_health 檢查 Revit」。

想自己看圖一步一步裝，或 Claude 沒辦法幫你裝：
**圖解教學 → https://seamus0622.github.io/bim-mcp-guide/**

安裝包下載（手動安裝用）：[BIM-MCP_R2027_Setup.zip](https://github.com/seamus0622/bim-mcp-guide/releases/latest/download/BIM-MCP_R2027_Setup.zip)

---

## 給 Claude 的安裝步驟

Claude，使用者請你安裝 BIM MCP（Revit 2027 外掛＋MCP 伺服器）。請**完全照下面的步驟做**，不要自己改流程。全程用繁體中文、簡單口語跟使用者說明，使用者多半是工地同仁，不熟電腦指令。

### 開始前

- 這套只能裝在 **Windows**。如果你沒辦法在使用者的電腦上執行 PowerShell 指令（例如只是網頁聊天），請直接告訴使用者：「我沒辦法在你的電腦上執行安裝，請照這個圖解教學自己裝：https://seamus0622.github.io/bim-mcp-guide/」，然後停止。
- 先用一兩句話跟使用者說你要做什麼：找到 Revit 2027 裝在哪個磁碟 → 確認 Revit 已關閉 → 下載安裝包（約 76 MB）→ 解壓縮 → 執行 BIM 組的安裝程式 → 告訴他最後要做的 3 件事。
- 規則：
  - **BIM MCP 一律裝在 Revit 2027 所在的磁碟**：`<磁碟>:\BIM-MCP`，安裝包放在 `<磁碟>:\BIM-MCP-Setup`。不要裝到其他位置。
  - **絕對不要強制關閉 Revit**（使用者可能有沒存檔的模型），只能請使用者自己存檔關閉。
  - 不要修改安裝包裡的任何檔案。
  - 不要動 Claude 設定檔裡其他的 MCP 伺服器設定，安裝程式會自己處理 bim-mcp 那一項。
  - 每一步指令執行完，看輸出確認成功再進下一步。
  - 下面指令裡的 **`X:`** 代表步驟 1 找到的磁碟代號（例如 `D:`），執行前請換成實際的代號。

### 步驟 1：找到 Revit 2027 裝在哪個磁碟

```powershell
$keys = 'HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Uninstall\*','HKLM:\SOFTWARE\WOW6432Node\Microsoft\Windows\CurrentVersion\Uninstall\*'
$loc = Get-ItemProperty $keys -ErrorAction SilentlyContinue |
  Where-Object { $_.DisplayName -match 'Revit 2027' -and $_.InstallLocation -and (Test-Path (Join-Path $_.InstallLocation 'Revit.exe')) } |
  Select-Object -ExpandProperty InstallLocation -First 1
if (-not $loc) {
  $loc = [IO.DriveInfo]::GetDrives() | Where-Object { $_.DriveType -eq 'Fixed' -and $_.IsReady } |
    ForEach-Object { Join-Path $_.Name 'Program Files\Autodesk\Revit 2027' } |
    Where-Object { Test-Path (Join-Path $_ 'Revit.exe') } | Select-Object -First 1
}
if ($loc) {
  $drv = Split-Path $loc -Qualifier
  $free = (Get-PSDrive $drv.TrimEnd(':')).Free / 1GB
  "Revit 2027 位置：$loc"
  "安裝磁碟：$drv　可用空間：{0:N1} GB" -f $free
} else { '找不到 Revit 2027' }
```

- 印出「找不到 Revit 2027」→ 請使用者確認有沒有裝 Revit 2027。他可以在桌面的 Revit 2027 捷徑上按右鍵 →「開啟檔案位置」，把資料夾路徑告訴你，你就用那個路徑的磁碟代號。如果他確定沒裝 Revit 2027，告訴他「要先裝 Revit 2027 才能用」，然後停止。
- 可用空間小於 0.5 GB → 請使用者先清出空間再繼續。
- 告訴使用者：「你的 Revit 2027 在 **X 槽**，BIM MCP 會裝在 `X:\BIM-MCP`。」

### 步驟 2：確認 Revit 已關閉

```powershell
Get-Process -Name Revit -ErrorAction SilentlyContinue | Select-Object Id, MainWindowTitle
```

- 有輸出 → 請使用者「先存檔，再把所有 Revit 關掉」，等他說好了再跑一次這個指令確認，沒有輸出才繼續。

### 步驟 3：下載安裝包

```powershell
$dir = 'X:\BIM-MCP-Setup'
New-Item -ItemType Directory -Force -Path $dir | Out-Null
$zip = Join-Path $dir 'BIM-MCP_R2027_Setup.zip'
curl.exe -L --fail -o $zip 'https://github.com/seamus0622/bim-mcp-guide/releases/latest/download/BIM-MCP_R2027_Setup.zip'
"{0:N1} MB" -f ((Get-Item $zip).Length / 1MB)
```

- 檔案應該大約 76 MB。小於 50 MB 或下載失敗 → 告訴使用者「可能是公司網路擋下載」，請他改用圖解教學手動安裝：https://seamus0622.github.io/bim-mcp-guide/ ，然後停止。
- 建立資料夾時出現「拒絕存取」→ 這台電腦不允許在 X 槽根目錄建資料夾，請使用者找 BIM 組，然後停止。
- 安裝包**不能放在 Windows 暫存資料夾（%TEMP%）**，安裝程式會拒絕從暫存資料夾執行。

### 步驟 4：解壓縮

```powershell
$dir = 'X:\BIM-MCP-Setup'
$pkg = Join-Path $dir 'pkg'
if (Test-Path $pkg) { Remove-Item -Recurse -Force $pkg }
Expand-Archive -Path (Join-Path $dir 'BIM-MCP_R2027_Setup.zip') -DestinationPath $pkg -Force
$installer = Get-ChildItem -Path $pkg -Recurse -Filter 'install.ps1' | Select-Object -First 1
$installer.FullName
```

- 應該印出一個 `...\install.ps1` 的路徑。找不到 → 解壓縮失敗，請使用者改用圖解教學，然後停止。

### 步驟 5：執行 BIM 組的安裝程式

**不要執行 INSTALL.cmd**（它最後有 `pause`，會卡住等按鍵）。直接執行同一支 install.ps1，並指定裝到 Revit 所在的磁碟：

```powershell
$dir = 'X:\BIM-MCP-Setup'
$installer = Get-ChildItem -Path (Join-Path $dir 'pkg') -Recurse -Filter 'install.ps1' | Select-Object -First 1
powershell -NoProfile -ExecutionPolicy Bypass -File $installer.FullName -InstallRoot 'X:\BIM-MCP'
"結束代碼：$LASTEXITCODE"
```

- 會依序印出 `[1/6]` 到 `[6/6]`，最後「安裝完成」，結束代碼 `0` = 成功。
- 結束代碼 `1` = 失敗，看「安裝失敗：」後面的原因：
  - **偵測到 Revit 正在執行** → 請使用者存檔關閉所有 Revit，重跑這一步。
  - **BIM MCP 伺服器正在執行（Claude 開著）** → 這台電腦以前裝過，舊的伺服器還在背景跑。先停掉它（只會中斷 bim 工具的連線，不影響任何檔案），再重跑這一步：

    ```powershell
    Get-Process -Name 'bim-mcp','bim-engine' -ErrorAction SilentlyContinue | Where-Object { $_.Path -like 'X:\BIM-MCP\*' } | Stop-Process -Force
    ```

    重跑還是一樣的錯誤 → 請使用者從工作列右下角 ^ → Claude 圖示按右鍵 →「結束」把 Claude 完全關掉，再打開 Claude 回到這個對話，你再重跑這一步。
  - **安裝包不完整，缺少…** → 可能被防毒軟體刪掉，請使用者找 BIM 組。
  - 其他原因 → 把原因原文告訴使用者，請他看圖解教學下方的「卡住了？看這裡」：https://seamus0622.github.io/bim-mcp-guide/#faq
- 外掛會裝在 `X:\BIM-MCP\2027\BIM-MCP`、伺服器在 `X:\BIM-MCP\server`。安裝程式會自動把 bim-mcp 加進 Claude 桌面版的設定（原設定檔會備份成 `.bak_日期`），有裝 Claude Code 也會一起加。

### 步驟 6：確認裝好了

```powershell
Test-Path 'X:\BIM-MCP\server\bim-mcp.exe'
Test-Path (Join-Path $env:APPDATA 'Autodesk\Revit\Addins\2027\BIM-MCP.addin')
Select-String -Path (Join-Path $env:APPDATA 'Claude\claude_desktop_config.json') -Pattern 'bim-mcp' -Quiet
```

- 三個都是 `True` 就成功。前兩個有 `False` → 安裝沒完成，請使用者找 BIM 組。第三個是 `False`，可能是從 Microsoft Store 裝的 Claude（安裝程式會改另一個位置的設定），先繼續步驟 7，重開後看不到 bim 工具再請使用者看圖解教學的常見問題。

### 步驟 7：告訴使用者最後 3 件事

安裝程式改不了正在執行中的 Claude，所以最後這幾步一定要使用者自己做。請用這段話（可以照抄，X 換成實際磁碟代號）：

> 安裝好了！BIM MCP 裝在 X:\BIM-MCP（跟你的 Revit 同一個磁碟）。最後還有 3 件事要請你自己做：
> 1. **完全結束 Claude 再打開**：按螢幕右下角工作列的「^」→ 在 Claude 圖示上按右鍵 →「結束」，然後從開始功能表重新打開 Claude。（只按視窗的 ✕ 不算，一定要從右下角結束。）
> 2. **打開 Revit 2027**，跳出外掛安全性視窗時，按「**Always Load（一律載入）**」。開任一個專案，上方頁籤最右邊有「BIM MCP」就對了。
> 3. **回到 Claude 開一個新對話**，輸入「用 bim_health 檢查 Revit」，Claude 問能不能使用工具時按允許。看到 Revit 2027 和你開的檔案名稱就成功了！
>
> 每一步的圖解在這裡：https://seamus0622.github.io/bim-mcp-guide/#step-6

### 解除安裝（使用者要求時才做）

請使用者先關閉 Revit 並完全結束 Claude，再雙擊 `X:\BIM-MCP-Setup\pkg` 裡的 **UNINSTALL.cmd**（如果裡面還有一層資料夾就點進去）。

---

安裝包版本：Revit 2027 外掛 Horizun.Revit.dll 3.0.1.0 · MCP 伺服器 bim-mcp.exe 1.0.1.0 · 打包 2026-11-25。引擎元件為 Apache License 2.0。
