# Create Desktop Shortcut for Yorky with Custom Mascot Icon
$WshShell = New-Object -ComObject WScript.Shell

$ProjectDir = "C:\Desktop\Antigravity Projects\YouTube Manager"
$YorkyBat = Join-Path $ProjectDir "yorky.bat"
$YorkyIco = Join-Path $ProjectDir "yorky.ico"

# Clean up any old or duplicate shortcuts first
$DesktopDirs = @(
    [Environment]::GetFolderPath("Desktop"),
    "C:\Users\DELL\Desktop",
    "C:\Desktop"
) | Select-Object -Unique | Where-Object { Test-Path $_ }

foreach ($dir in $DesktopDirs) {
    # Remove old duplicate if exists
    $oldDuplicate = Join-Path $dir "Yorky (Resume Latest).lnk"
    if (Test-Path $oldDuplicate) {
        Remove-Item $oldDuplicate -Force -ErrorAction SilentlyContinue
    }

    # Create the single official Yorky Desktop App Shortcut
    $shortcutPath = Join-Path $dir "Yorky.lnk"
    $shortcut = $WshShell.CreateShortcut($shortcutPath)
    $shortcut.TargetPath = $YorkyBat
    $shortcut.WorkingDirectory = $ProjectDir
    if (Test-Path $YorkyIco) {
        $shortcut.IconLocation = "$YorkyIco,0"
    }
    $shortcut.Description = "Yorky - AI YouTube Manager"
    $shortcut.Save()
    Write-Host "Created single Desktop shortcut: $shortcutPath" -ForegroundColor Green
}
