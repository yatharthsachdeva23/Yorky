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
    echo   🐕 Launching Yorky [Brand New Chat]...
    echo ============================================================
    echo.
    set "EXTRA_ARGS="
) else if "%CHOICE%"=="3" (
    hermes --profile youtube sessions browse
    goto :POST_CHAT
) else (
    set "LATEST_ID="
    set "LATEST_TITLE="
    for /f "tokens=1* delims=|" %%a in ('powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_yorky.ps1" -Action get-latest-id') do (
        set "LATEST_ID=%%a"
        set "LATEST_TITLE=%%b"
    )
    if not "%LATEST_ID%"=="" (
        echo.
        echo ============================================================
        echo   🐕 Launching Yorky...
        echo   Resuming: "%LATEST_TITLE%"
        echo ============================================================
        echo.
        set "EXTRA_ARGS=--resume %LATEST_ID% --no-restore-cwd"
    ) else (
        echo.
        echo ============================================================
        echo   🐕 Launching Yorky [Starting fresh session]...
        echo ============================================================
        echo.
        set "EXTRA_ARGS="
    )
)

:: Step 3: Run Hermes Yorky session
hermes --profile youtube --accept-hooks --yolo %EXTRA_ARGS%

:POST_CHAT
:: Step 4: Auto-sync updated database and memory back to Google Drive
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_yorky.ps1" -Action push
