@echo off
setlocal

set "YORKY_DEVICE=windows_laptop"
set "YORKY_WORKSPACE=C:\Desktop\Antigravity Projects\YouTube Manager"

:: Step 1: Check and pull latest updates from Google Drive
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_yorky.ps1" -Action pull

:: Step 2: Determine session mode
:: By default (no arguments), automatically resume the latest chat!
set "MODE=resume"
set "EXTRA_ARGS=%*"

if "%~1"=="--new" set "MODE=new"
if "%~1"=="1" set "MODE=new"
if "%~1"=="--browse" set "MODE=browse"
if "%~1"=="3" set "MODE=browse"
if "%~1"=="--menu" set "MODE=menu"
if "%~1"=="-m" set "MODE=menu"
if "%~1"=="-c" set "MODE=resume"
if "%~1"=="--continue" set "MODE=resume"
if "%~1"=="2" set "MODE=resume"

if "%MODE%"=="menu" (
    echo.
    echo ============================================================
    echo   How would you like to chat with Yorky today?
    echo ============================================================
    echo   [1] Start a brand new chat
    echo   [2] Continue latest chat (Default)
    echo   [3] Browse and pick from previous chats
    echo ============================================================
    set /p "CHOICE=Enter choice [1/2/3, default=2]: "
    if "%CHOICE%"=="1" set "MODE=new"
    if "%CHOICE%"=="3" set "MODE=browse"
    if not "%CHOICE%"=="1" if not "%CHOICE%"=="3" set "MODE=resume"
)

if "%MODE%"=="resume" (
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
        echo   🐕 Launching Yorky (Starting fresh chat)...
        echo ============================================================
        echo.
        set "EXTRA_ARGS="
    )
) else if "%MODE%"=="new" (
    echo.
    echo ============================================================
    echo   🐕 Launching Yorky (New chat session)...
    echo ============================================================
    echo.
    set "EXTRA_ARGS="
) else if "%MODE%"=="browse" (
    hermes --profile youtube sessions browse
    goto :POST_CHAT
)

:: Step 3: Run Hermes Yorky session (with automated permissions and hook acceptance)
hermes --profile youtube --accept-hooks --yolo %EXTRA_ARGS%

:POST_CHAT
:: Step 4: Auto-sync updated database and memory back to Google Drive
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_yorky.ps1" -Action push
