@echo off
REM ===========================================================================
REM  AI Agent 工作坊 (一) — Windows 11 一鍵安裝腳本 / one-command setup (.bat)
REM
REM  安裝並設定整套 AI Agent 工作環境：VS Code、Git、Node.js LTS、uv (Python)、
REM  GitHub CLI、OpenAI Codex CLI，以及常用 VS Code extensions。
REM  Installs and configures the full AI Agent toolchain.
REM
REM  本腳本可重複執行 (idempotent)：已安裝的工具會被跳過。
REM  Safe to re-run: already-installed tools are skipped.
REM
REM  執行方式 / How to run:
REM    - 直接雙擊本檔 / double-click this file, or
REM    - PowerShell:       & "$HOME\Downloads\setup-windows.bat"
REM    - Command Prompt:   "%USERPROFILE%\Downloads\setup-windows.bat"
REM ===========================================================================

setlocal enabledelayedexpansion
chcp 65001 >nul

set "OK_COUNT=0"
set "FAIL_COUNT=0"

echo.
echo ==============================================
echo  AI Agent 工作坊 — Windows 11 安裝開始
echo  AI Agent Workshop — Windows 11 setup
echo ==============================================
echo.

REM ---- 0. 檢查 winget / check winget --------------------------------------
where winget >nul 2>&1
if errorlevel 1 (
  echo [錯誤] 找不到 winget。請先從 Microsoft Store 安裝「應用程式安裝程式 ^(App Installer^)」後再執行本腳本。
  echo [ERROR] winget not found. Install "App Installer" from the Microsoft Store, then re-run this script.
  echo.
  pause
  exit /b 1
)

REM ---- 1. winget 套件 / winget packages -----------------------------------
REM  格式 / format:  call :install_pkg  <winget-id>  <verify-cmd>  <display-name>
call :install_pkg "Microsoft.VisualStudioCode" "code" "VS Code"
call :install_pkg "Git.Git"                    "git"  "Git"
call :install_pkg "OpenJS.NodeJS.LTS"          "node" "Node.js LTS"
call :install_pkg "astral-sh.uv"               "uv"   "uv (Python)"
call :install_pkg "GitHub.cli"                 "gh"   "GitHub CLI"

REM ---- 2. 讓本次視窗找得到新指令 (batch 無法重讀更新後的 PATH) -------------
REM  Prepend well-known install locations so node/npm/code/uv/gh resolve now.
set "PATH=%PATH%;%ProgramFiles%\nodejs;%ProgramFiles%\Git\cmd;%LOCALAPPDATA%\Programs\Microsoft VS Code\bin;%USERPROFILE%\.local\bin;%ProgramFiles%\GitHub CLI"

REM ---- 3. Codex CLI (透過 npm / via npm) ----------------------------------
echo ----------------------------------------------
where codex >nul 2>&1
if not errorlevel 1 (
  echo [Codex CLI] 已安裝，略過 / already installed, skipping.
  call :mark_ok "Codex CLI" "already installed"
) else (
  where npm >nul 2>&1
  if errorlevel 1 (
    echo [錯誤] 找不到 npm，略過 Codex CLI。請確認 Node.js 安裝成功並重開終端機。
    call :mark_fail "Codex CLI" "npm not available"
  ) else (
    echo [Codex CLI] 安裝中… / installing via npm…
    call npm install -g "@openai/codex"
    if errorlevel 1 ( call :mark_fail "Codex CLI" "npm install failed" ) else ( call :mark_ok "Codex CLI" "installed" )
  )
)

REM ---- 4. VS Code extensions ----------------------------------------------
REM  Note: openai.chatgpt is the Codex IDE extension, OpenAI's coding agent.
echo ----------------------------------------------
where code >nul 2>&1
if errorlevel 1 (
  echo [警告] 找不到 code 指令，略過 extensions。請重開終端機後再執行一次本腳本。
  echo [WARN] 'code' not on PATH yet; re-run this script after reopening Terminal.
  call :mark_fail "VS Code extensions" "'code' not on PATH yet"
) else (
  call :install_ext "ms-python.python"
  call :install_ext "ms-toolsai.jupyter"
  call :install_ext "eamodio.gitlens"
  call :install_ext "dbaeumer.vscode-eslint"
  call :install_ext "openai.chatgpt"
)

REM ---- 5. 總結 / summary --------------------------------------------------
echo.
echo ==============================================
echo  安裝結果 / Summary
echo ==============================================
echo   成功 / OK:   !OK_COUNT!
echo   失敗 / FAIL: !FAIL_COUNT!
echo.
if "!FAIL_COUNT!"=="0" (
  echo 全部完成！請「關閉並重新開啟」終端機，再執行「codex」登入 AI Agent。
  echo All done! Close and reopen Terminal, then run 'codex' to sign in.
) else (
  echo 有 !FAIL_COUNT! 項未完成。多數情況下「關閉並重新開啟終端機後再執行一次本腳本」即可解決。
  echo !FAIL_COUNT! item^(s^) incomplete. Usually fixed by reopening Terminal and running this script again.
)
echo.
pause
endlocal
exit /b 0

REM ===========================================================================
REM  子程序 / subroutines
REM ===========================================================================

:install_pkg
REM  %~1 = winget id, %~2 = verify command, %~3 = display name
echo ----------------------------------------------
where %~2 >nul 2>&1
if not errorlevel 1 (
  echo [%~3] 已安裝，略過 / already installed, skipping.
  call :mark_ok "%~3" "already installed"
  goto :eof
)
echo [%~3] 安裝中… / installing…
winget install --id %~1 --exact --silent --accept-source-agreements --accept-package-agreements
where %~2 >nul 2>&1
if errorlevel 1 (
  call :mark_fail "%~3" "install reported, command not found yet (可能需重開終端機)"
) else (
  call :mark_ok "%~3" "installed"
)
goto :eof

:install_ext
REM  %~1 = extension id
echo [extension] %~1 …
call code --install-extension %~1 --force >nul
if errorlevel 1 ( call :mark_fail "ext: %~1" "install failed" ) else ( call :mark_ok "ext: %~1" "installed" )
goto :eof

:mark_ok
set /a OK_COUNT+=1
echo   [OK]   %~1 - %~2
goto :eof

:mark_fail
set /a FAIL_COUNT+=1
echo   [FAIL] %~1 - %~2
goto :eof
