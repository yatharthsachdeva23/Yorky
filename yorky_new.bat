@echo off
setlocal
chcp 65001 >nul

set "YORKY_DEVICE=windows_laptop"
set "YORKY_WORKSPACE=C:\Desktop\Antigravity Projects\YouTube Manager"

:: 1. Sync latest chat history from Google Drive
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_yorky.ps1" -Action pull

echo.
echo ============================================================
echo   🐕 Yorky [Brand New Chat]
echo   Starting a clean conversation...
echo ============================================================
echo.

:: 2. Launch new Hermes session
echo   💡 TIP: Type "exit" to save & auto-sync when finished!
echo ============================================================
echo.
hermes --profile youtube --accept-hooks
set "HERMES_EXIT=%ERRORLEVEL%"

:: 3. Auto-sync back to Google Drive IMMEDIATELY upon chat close
echo.
echo ============================================================
echo   🐕 Session ended. Syncing latest brain & history to Drive...
echo ============================================================
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_yorky.ps1" -Action push

if %HERMES_EXIT% NEQ 0 (
    echo.
    echo ============================================================
    echo   [Note] Yorky exited with code: %HERMES_EXIT%
    echo ============================================================
    echo   Press any key to close this window...
    pause >nul
)
