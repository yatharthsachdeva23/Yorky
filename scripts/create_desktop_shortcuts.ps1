# Create Dedicated Desktop Shortcuts for Yorky
$WshShell = New-Object -ComObject WScript.Shell

$ProjectDir = "C:\Desktop\Antigravity Projects\YouTube Manager"
$ResumeBat = Join-Path $ProjectDir "yorky_resume.bat"
$NewBat = Join-Path $ProjectDir "yorky_new.bat"
$SyncIco = Join-Path $ProjectDir "assets\yorky_sync.ico"
$NewIco = Join-Path $ProjectDir "assets\yorky_new.ico"

$DesktopDirs = @(
    [Environment]::GetFolderPath("Desktop"),
    "C:\Users\DELL\Desktop",
    "C:\Desktop"
) | Select-Object -Unique | Where-Object { Test-Path $_ }

foreach ($dir in $DesktopDirs) {
    # 1. Clean up old single/unlabeled shortcuts
    foreach ($old in @("Yorky.lnk", "Yorky App.lnk")) {
        $p = Join-Path $dir $old
        if (Test-Path $p) { Remove-Item $p -Force -ErrorAction SilentlyContinue }
    }

    # 2. Button 1: Yorky - Resume Latest (with sync icon badge!)
    $resumePath = Join-Path $dir "Yorky - Resume Latest.lnk"
    $resumeSc = $WshShell.CreateShortcut($resumePath)
    $resumeSc.TargetPath = $ResumeBat
    $resumeSc.WorkingDirectory = $ProjectDir
    if (Test-Path $SyncIco) {
        $resumeSc.IconLocation = "$SyncIco,0"
    }
    $resumeSc.Description = "Yorky - Sync & Resume Latest Chat"
    $resumeSc.Save()
    Write-Host "Created: $resumePath" -ForegroundColor Green

    # 3. Button 2: Yorky - New Chat (with new chat icon badge!)
    $newPath = Join-Path $dir "Yorky - New Chat.lnk"
    $newSc = $WshShell.CreateShortcut($newPath)
    $newSc.TargetPath = $NewBat
    $newSc.WorkingDirectory = $ProjectDir
    if (Test-Path $NewIco) {
        $newSc.IconLocation = "$NewIco,0"
    }
    $newSc.Description = "Yorky - Start Brand New Chat"
    $newSc.Save()
    Write-Host "Created: $newPath" -ForegroundColor Green
}
