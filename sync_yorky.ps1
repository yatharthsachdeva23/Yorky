param (
    [Parameter(Mandatory=$true)]
    [ValidateSet("pull", "push", "get-latest-id")]
    [string]$Action
)

$LocalProfile = "C:\Users\DELL\AppData\Local\hermes\profiles\youtube"
$StateDb = Join-Path $LocalProfile "state.db"
$PythonExe = "C:\Users\DELL\AppData\Local\hermes\hermes-agent\venv\Scripts\python.exe"
$GetLatestScript = Join-Path $PSScriptRoot "scripts\get_latest_session.py"

if ($Action -eq "get-latest-id") {
    if (Test-Path $StateDb) {
        & $PythonExe $GetLatestScript $StateDb
    }
    exit 0
}

function Resolve-DrivePackage {
    $primary = "G:\My Drive\yorky_profile_package.tar.gz"
    if (Test-Path $primary) { return $primary }

    $candidates = @(
        (Join-Path $env:USERPROFILE "Google Drive\My Drive\yorky_profile_package.tar.gz"),
        (Join-Path $env:USERPROFILE "GoogleDrive\My Drive\yorky_profile_package.tar.gz")
    )
    foreach ($cand in $candidates) {
        if (Test-Path $cand) { return $cand }
    }

    try {
        $roots = (Get-PSDrive -PSProvider FileSystem).Root
        foreach ($r in $roots) {
            $c = Join-Path $r "My Drive\yorky_profile_package.tar.gz"
            if (Test-Path $c) { return $c }
        }
    } catch {}

    return $primary
}

$DrivePkg = Resolve-DrivePackage
$MergeScript = Join-Path $PSScriptRoot "scripts\merge_sessions.py"
$MergeEnvScript = Join-Path $PSScriptRoot "scripts\merge_env.py"
$TempDir = Join-Path $env:TEMP "yorky_merge_temp"
$SyncStampFile = Join-Path $LocalProfile ".last_sync"

if ($Action -eq "pull") {
    if (Test-Path $DrivePkg) {
        $driveModTime = (Get-Item $DrivePkg).LastWriteTimeUtc.Ticks.ToString()
        $lastSyncTime = if (Test-Path $SyncStampFile) { (Get-Content $SyncStampFile -Raw).Trim() } else { "" }

        if ($driveModTime -eq $lastSyncTime -and (Test-Path $StateDb)) {
            Write-Host " [Yorky Sync] Local profile is already up to date with Google Drive." -ForegroundColor Green
            exit 0
        }

        Write-Host "============================================================" -ForegroundColor Cyan
        Write-Host " [Yorky Sync] Syncing latest sessions from Google Drive..." -ForegroundColor Green
        Write-Host "============================================================" -ForegroundColor Cyan
        
        if (Test-Path $TempDir) { Remove-Item $TempDir -Recurse -Force -ErrorAction SilentlyContinue }
        New-Item -ItemType Directory -Path $TempDir -Force | Out-Null

        try {
            # Extract incoming state.db first, excluding AppleDouble metadata files
            tar.exe -xzf $DrivePkg -C $TempDir --exclude="._*" state.db
            $IncomingDb = Join-Path $TempDir "state.db"
            if ((-not (Test-Path $IncomingDb)) -or ((Get-Item $IncomingDb).Length -lt 1024)) {
                tar.exe -xzf $DrivePkg -C $TempDir --exclude="._*"
            }

            if ((Test-Path $IncomingDb) -and ((Get-Item $IncomingDb).Length -ge 1024)) {
                if (-not (Test-Path $StateDb)) {
                    if (-not (Test-Path $LocalProfile)) { New-Item -ItemType Directory -Path $LocalProfile -Force | Out-Null }
                    Copy-Item $IncomingDb $StateDb -Force
                    & $PythonExe $MergeScript $StateDb $IncomingDb
                    Write-Host " [Yorky Sync] Restored baseline database from Google Drive." -ForegroundColor Green
                } else {
                    Write-Host " [Yorky Sync] Merging incoming sessions with local chat history..." -ForegroundColor Cyan
                    & $PythonExe $MergeScript $StateDb $IncomingDb
                }
            }

            # Extract configs, memories, and skills safely
            tar.exe -xzf $DrivePkg -C $TempDir --exclude="._*" SOUL.md config.yaml .env memories skills 2>$null

            # Update core config files if newer (safe .env merge preserving machine-local bot token)
            foreach ($item in @("SOUL.md", "config.yaml")) {
                $srcFile = Join-Path $TempDir $item
                $dstFile = Join-Path $LocalProfile $item
                if (Test-Path $srcFile) {
                    if ((-not (Test-Path $dstFile)) -or ((Get-Item $srcFile).LastWriteTime -gt (Get-Item $dstFile).LastWriteTime)) {
                        Copy-Item $srcFile $dstFile -Force
                    }
                }
            }
            $srcEnv = Join-Path $TempDir ".env"
            $dstEnv = Join-Path $LocalProfile ".env"
            if (Test-Path $srcEnv) {
                if (Test-Path $dstEnv) {
                    & $PythonExe $MergeEnvScript $srcEnv $dstEnv
                } else {
                    Copy-Item $srcEnv $dstEnv -Force
                }
            }

            # Sync memories and skills efficiently with robocopy
            foreach ($folder in @("memories", "skills")) {
                $srcFolder = Join-Path $TempDir $folder
                $dstFolder = Join-Path $LocalProfile $folder
                if (Test-Path $srcFolder) {
                    robocopy $srcFolder $dstFolder /e /fft /ndl /nfl /njh /njs /nc /ns /np /xo 2>$null | Out-Null
                }
            }

            Set-Content -Path $SyncStampFile -Value (Get-Item $DrivePkg).LastWriteTimeUtc.Ticks.ToString() -Force
            Write-Host " [Yorky Sync] Brain & sessions synchronized with zero data loss!" -ForegroundColor Green
        } catch {
            Write-Host " [Yorky Sync] Pull note: $_" -ForegroundColor Yellow
        } finally {
            if (Test-Path $TempDir) { Remove-Item $TempDir -Recurse -Force -ErrorAction SilentlyContinue }
        }
    } else {
        Write-Host " [Yorky Sync] Google Drive package not reachable. Continuing with local chat history." -ForegroundColor Yellow
    }
} elseif ($Action -eq "push") {
    if (Test-Path $LocalProfile) {
        Write-Host "============================================================" -ForegroundColor Cyan
        Write-Host " [Yorky Sync] Chat closed. Performing two-way merge before push..." -ForegroundColor Yellow
        Write-Host "============================================================" -ForegroundColor Cyan

        if (Test-Path $TempDir) { Remove-Item $TempDir -Recurse -Force -ErrorAction SilentlyContinue }
        New-Item -ItemType Directory -Path $TempDir -Force | Out-Null

        try {
            if (Test-Path $DrivePkg) {
                $driveModTime = (Get-Item $DrivePkg).LastWriteTimeUtc.Ticks.ToString()
                $lastSyncTime = if (Test-Path $SyncStampFile) { (Get-Content $SyncStampFile -Raw).Trim() } else { "" }
                if ($driveModTime -ne $lastSyncTime) {
                    tar.exe -xzf $DrivePkg -C $TempDir --exclude="._*" state.db
                    $IncomingDb = Join-Path $TempDir "state.db"
                    if ((Test-Path $IncomingDb) -and ((Get-Item $IncomingDb).Length -ge 1024)) {
                        Write-Host " [Yorky Sync] Merging any new remote sessions before packaging..." -ForegroundColor Cyan
                        & $PythonExe $MergeScript $StateDb $IncomingDb
                    }
                }
            }

            # Flush SQLite WAL journal into state.db before packaging
            if (Test-Path $StateDb) {
                try {
                    & $PythonExe -c "import sqlite3; c=sqlite3.connect(r'$StateDb', timeout=30); c.execute('PRAGMA wal_checkpoint(TRUNCATE)'); c.close()" 2>$null
                } catch {}
            }

            Push-Location $LocalProfile
            tar.exe -czf $DrivePkg --exclude="._*" SOUL.md config.yaml .env memories skills state.db
            Pop-Location
            Set-Content -Path $SyncStampFile -Value (Get-Item $DrivePkg).LastWriteTimeUtc.Ticks.ToString() -Force
            Write-Host " [Yorky Sync] Successfully pushed combined brain & history to Google Drive!" -ForegroundColor Green
        } catch {
            Write-Host " [Yorky Sync] Push warning: $_" -ForegroundColor Red
        } finally {
            if (Test-Path $TempDir) { Remove-Item $TempDir -Recurse -Force -ErrorAction SilentlyContinue }
        }
    }
} elseif ($Action -eq "get-latest-id") {
    if (Test-Path $StateDb) {
        & $PythonExe $GetLatestScript $StateDb
    }
}
