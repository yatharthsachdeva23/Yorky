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
set "PYTHON_EXE=C:\Users\DELL\AppData\Local\hermes\hermes-agent\venv\Scripts\python.exe"
if not exist "%PYTHON_EXE%" set "PYTHON_EXE=python"

"%PYTHON_EXE%" "%~dp0scripts\get_latest_session.py" "%LOCALAPPDATA%\hermes\profiles\youtube\state.db" > "%TEMP%\yorky_latest.txt" 2>nul
if exist "%TEMP%\yorky_latest.txt" (
    for /f "usebackq tokens=1* delims=|" %%a in ("%TEMP%\yorky_latest.txt") do (
        set "LATEST_ID=%%a"
        set "LATEST_TITLE=%%b"
    )
    del "%TEMP%\yorky_latest.txt" >nul 2>&1
)

if not "%LATEST_ID%"=="" goto :DO_RESUME

:: If no previous session exists, start fresh once
echo.
echo ============================================================
echo   Yorky [Starting fresh session]...
echo   💡 TIP: Type "exit" to save and auto-sync when finished!
echo ============================================================
echo.
hermes --profile youtube --accept-hooks
goto :POST_CHAT

:DO_RESUME
echo.
echo ============================================================
echo   Yorky [Sync ^& Resume]
echo   Resuming: "%LATEST_TITLE%"
echo   💡 TIP: Type "exit" to save and auto-sync when finished!
echo ============================================================
echo.
hermes --profile youtube --accept-hooks --resume %LATEST_ID% --no-restore-cwd

:POST_CHAT
set "HERMES_EXIT=%ERRORLEVEL%"

:: 3. Auto-sync back to Google Drive IMMEDIATELY upon chat close
echo.
echo ============================================================
echo   Session ended. Syncing latest brain ^& history to Drive...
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
