@echo off
setlocal
chcp 65001 >nul

set "YORKY_DEVICE=windows_laptop"
set "YORKY_WORKSPACE=C:\Desktop\Antigravity Projects\YouTube Manager"

:: 1. Sync latest chat history from Google Drive
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_yorky.ps1" -Action pull

:: 2. Resolve latest session ID
set "LATEST_ID="
set "LATEST_TITLE="
for /f "tokens=1* delims=|" %%a in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_yorky.ps1" -Action get-latest-id') do (
    set "LATEST_ID=%%a"
    set "LATEST_TITLE=%%b"
)

if not "%LATEST_ID%"=="" goto :DO_RESUME

:: If no previous session exists, start fresh once
echo.
echo ============================================================
echo   🐕 Yorky [Starting fresh session]...
echo ============================================================
echo.
hermes --profile youtube --accept-hooks
goto :POST_CHAT

:DO_RESUME
echo.
echo ============================================================
echo   🐕 Yorky [Sync ^& Resume]
echo   Resuming: "%LATEST_TITLE%"
echo ============================================================
echo.
hermes --profile youtube --accept-hooks --resume %LATEST_ID% --no-restore-cwd

:POST_CHAT
:: 3. Auto-sync back to Google Drive upon chat close
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_yorky.ps1" -Action push
