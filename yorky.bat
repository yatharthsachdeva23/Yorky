@echo off
setlocal
chcp 65001 >nul

set "YORKY_DEVICE=windows_laptop"
set "YORKY_WORKSPACE=C:\Desktop\Antigravity Projects\YouTube Manager"

:: Step 1: Check and pull latest updates from Google Drive
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_yorky.ps1" -Action pull

:: Step 2: Interactive Session Menu
set "CHOICE="

if "%~1"=="1" set "CHOICE=1"
if "%~1"=="--new" set "CHOICE=1"
if "%~1"=="2" set "CHOICE=2"
if "%~1"=="-c" set "CHOICE=2"
if "%~1"=="--continue" set "CHOICE=2"
if "%~1"=="3" set "CHOICE=3"
if "%~1"=="--browse" set "CHOICE=3"

if "%CHOICE%"=="" (
    echo.
    echo ============================================================
    echo   How would you like to chat with Yorky today?
    echo ============================================================
    echo   [1] Start a brand new chat
    echo   [2] Continue latest chat (Default)
    echo   [3] Browse and pick from previous chats
    echo ============================================================
    set /p "CHOICE=Enter choice [1/2/3, default=2]: "
)

if "%CHOICE%"=="1" (
    echo.
    echo ============================================================
    echo   Launching Yorky [Brand New Chat]...
    echo ============================================================
    echo.
    set "EXTRA_ARGS="
) else if "%CHOICE%"=="3" (
    hermes --profile youtube sessions browse
    goto :POST_CHAT
) else (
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
    if not "%LATEST_ID%"=="" (
        echo.
        echo ============================================================
        echo   Launching Yorky...
        echo   Resuming: "%LATEST_TITLE%"
        echo   💡 TIP: Type "exit" to save and auto-sync when finished!
        echo ============================================================
        echo.
        set "EXTRA_ARGS=--resume %LATEST_ID% --no-restore-cwd"
    ) else (
        echo.
        echo ============================================================
        echo   Launching Yorky [Starting fresh session]...
        echo   💡 TIP: Type "exit" to save and auto-sync when finished!
        echo ============================================================
        echo.
        set "EXTRA_ARGS="
    )
)

:: Step 3: Run Hermes Yorky session
cd /d "%~dp0"
hermes --profile youtube --accept-hooks %EXTRA_ARGS%

:POST_CHAT
set "HERMES_EXIT=%ERRORLEVEL%"

:: Step 4: Auto-sync updated database and memory back to Google Drive IMMEDIATELY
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
