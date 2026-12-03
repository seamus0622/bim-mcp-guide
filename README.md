# 豐譽營造 BIM 組 － MCP 安裝

讓 AI（Claude、GPT、Gemini）直接操作 Revit 和 AutoCAD。

**圖解教學（先選軟體 → 版本 → AI）：https://seamus0622.github.io/bim-mcp-guide/**

## 最快的安裝方法：貼一句話給你的 AI

依你要裝的軟體，把對應的那句話貼給你電腦上的 AI（Claude 桌面版、ChatGPT 桌面版／Codex、Gemini CLI 都可以；**網頁版不行**）：

| 要裝的 | 貼給 AI 的話 |
|---|---|
| Revit 2027 | `請幫我安裝 Revit 2027 的 BIM MCP：https://github.com/seamus0622/bim-mcp-guide/blob/main/install/revit-2027.md ，照裡面的步驟做。` |
| Revit 2024 | `請幫我安裝 Revit 2024 的 BIM MCP：https://github.com/seamus0622/bim-mcp-guide/blob/main/install/revit-2024.md ，照裡面的步驟做。` |
| AutoCAD（2024 以上完整版） | `請幫我安裝 AutoCAD MCP：https://github.com/seamus0622/bim-mcp-guide/blob/main/install/autocad.md ，照裡面的步驟做。` |

AI 問「允許執行嗎？」時按允許，最後照它說的做。

## 安裝包下載（手動安裝用）

| 軟體 | 安裝包 | 裝在哪裡 | 支援的 AI |
|---|---|---|---|
| Revit 2027 | [BIM-MCP_R2027_Setup.zip](https://github.com/seamus0622/bim-mcp-guide/releases/latest/download/BIM-MCP_R2027_Setup.zip) | 跟 Revit 2027 同一個磁碟（`X:\BIM-MCP`） | Claude 自動設定；GPT、Gemini 另外加 |
| Revit 2024 | [BIM-MCP_R2024_Setup.zip](https://github.com/seamus0622/bim-mcp-guide/releases/latest/download/BIM-MCP_R2024_Setup.zip) | C 槽（Revit 2024 必須在 `C:\Program Files`） | Claude、Codex 自動設定；Gemini 另外加 |
| AutoCAD 2024 以上 | [AutoCAD-MCP_Setup.zip](https://github.com/seamus0622/bim-mcp-guide/releases/latest/download/AutoCAD-MCP_Setup.zip) | 跟 AutoCAD 同一個磁碟（`X:\AutoCAD-MCP`） | Claude 自動設定；GPT、Gemini 另外加 |

「另外加」用這支小程式：[tools/register-ai.ps1](tools/register-ai.ps1)（圖解教學裡有一鍵複製的指令）。

---

## 給 Claude 的安裝步驟

（給之前拿到舊版說明的 AI）如果使用者叫你照「給 Claude 的安裝步驟」安裝：先問他要裝 **Revit 2027**、**Revit 2024** 還是 **AutoCAD**，再打開對應的檔案照做：

- Revit 2027 → [install/revit-2027.md](install/revit-2027.md)
- Revit 2024 → [install/revit-2024.md](install/revit-2024.md)
- AutoCAD → [install/autocad.md](install/autocad.md)

沒有特別說的話，預設是 Revit 2027。
