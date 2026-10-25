@echo off
setlocal

set "YORKY_DEVICE=windows_laptop"
set "YORKY_WORKSPACE=C:\Desktop\Antigravity Projects\YouTube Manager"

:: Step 1: Check and pull latest updates from Google Drive
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_yorky.ps1" -Action pull

:: Step 2: Determine session mode
set "EXTRA_ARGS=%*"

if "%~1"=="" (
    echo.
    echo ============================================================
    echo   How would you like to chat with Yorky today?
    echo ============================================================
    echo   [1] Start a brand new chat (Press Enter)
    echo   [2] Continue latest chat
    echo   [3] Browse and pick from previous chats
    echo ============================================================
    set /p "CHOICE=Enter choice [1/2/3, default=1]: "
    
    if "%CHOICE%"=="2" (
        set "EXTRA_ARGS=-c"
    ) else if "%CHOICE%"=="3" (
        hermes --profile youtube sessions browse
        goto :POST_CHAT
    ) else (
        set "EXTRA_ARGS="
    )
)

:: Step 3: Run Hermes Yorky session (with automated permissions and hook acceptance)
hermes --profile youtube --accept-hooks --yolo %EXTRA_ARGS%

:POST_CHAT
:: Step 4: Auto-sync updated database and memory back to Google Drive
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0sync_yorky.ps1" -Action push
