param (
    [Parameter(Mandatory=$true)]
    [ValidateSet("pull", "push")]
    [string]$Action
)

$DrivePkg = "G:\My Drive\yorky_profile_package.tar.gz"
$LocalProfile = "C:\Users\DELL\AppData\Local\hermes\profiles\youtube"
$StateDb = Join-Path $LocalProfile "state.db"

if ($Action -eq "pull") {
    if (Test-Path $DrivePkg) {
        $pullNeeded = $false
        if (-not (Test-Path $StateDb)) {
            $pullNeeded = $true
        } else {
            $driveTime = (Get-Item $DrivePkg).LastWriteTime
            $localTime = (Get-Item $StateDb).LastWriteTime
            if ($driveTime -gt $localTime.AddSeconds(5)) {
                $pullNeeded = $true
            }
        }

        if ($pullNeeded) {
            Write-Host "============================================================" -ForegroundColor Cyan
            Write-Host " [Yorky Sync] Newer chat history found on Google Drive!" -ForegroundColor Green
            Write-Host " Pulling latest brain & sessions into local profile..." -ForegroundColor Green
            Write-Host "============================================================" -ForegroundColor Cyan
            
            $gatewayWasRunning = $false
            $gwProc = Get-Process -Name python, pythonw -ErrorAction SilentlyContinue | Where-Object {
                $cmd = (Get-CimInstance Win32_Process -Filter "ProcessId = $($_.Id)" -ErrorAction SilentlyContinue).CommandLine
                $cmd -match 'hermes.*--profile\s+youtube\s+gateway'
            }
            if ($gwProc) {
                Write-Host " [Yorky Sync] Pausing background gateway for clean database restore..." -ForegroundColor Gray
                & hermes --profile youtube gateway stop | Out-Null
                $gatewayWasRunning = $true
            }

            if (-not (Test-Path $LocalProfile)) { New-Item -ItemType Directory -Path $LocalProfile -Force | Out-Null }
            tar.exe -xzf $DrivePkg -C $LocalProfile

            if ($gatewayWasRunning) {
                Write-Host " [Yorky Sync] Resuming background gateway..." -ForegroundColor Gray
                & hermes --profile youtube gateway start | Out-Null
            }

            Write-Host " [Yorky Sync] Brain restored and ready!" -ForegroundColor Green
        } else {
            Write-Host " [Yorky Sync] Local profile is up to date." -ForegroundColor Gray
        }
    }
} elseif ($Action -eq "push") {
    if (Test-Path $LocalProfile) {
        Write-Host "============================================================" -ForegroundColor Cyan
        Write-Host " [Yorky Sync] Chat closed. Syncing updates to Google Drive..." -ForegroundColor Yellow
        Write-Host "============================================================" -ForegroundColor Cyan
        Push-Location $LocalProfile
        try {
            tar.exe -czf $DrivePkg SOUL.md config.yaml .env memories skills state.db
            Write-Host " [Yorky Sync] Successfully synced to Google Drive!" -ForegroundColor Green
        } catch {
            Write-Host " [Yorky Sync] Warning: Could not update package: $_" -ForegroundColor Red
        } finally {
            Pop-Location
        }
    }
}
