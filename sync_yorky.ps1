param (
    [Parameter(Mandatory=$true)]
    [ValidateSet("pull", "push", "get-latest-id")]
    [string]$Action
)

function Resolve-DrivePackage {
    $candidates = @(
        "G:\My Drive\yorky_profile_package.tar.gz",
        (Join-Path $env:USERPROFILE "Google Drive\My Drive\yorky_profile_package.tar.gz"),
        (Join-Path $env:USERPROFILE "GoogleDrive\My Drive\yorky_profile_package.tar.gz")
    )
    try {
        $roots = (Get-PSDrive -PSProvider FileSystem).Root
        foreach ($r in $roots) {
            $c = Join-Path $r "My Drive\yorky_profile_package.tar.gz"
            if ($candidates -notcontains $c) { $candidates += $c }
        }
    } catch {}

    foreach ($cand in $candidates) {
        if (Test-Path $cand) { return $cand }
    }
    # Brief retry in case virtual drive is warming up
    Start-Sleep -Milliseconds 800
    foreach ($cand in $candidates) {
        if (Test-Path $cand) { return $cand }
    }
    return $candidates[0]
}

$DrivePkg = Resolve-DrivePackage
$LocalProfile = "C:\Users\DELL\AppData\Local\hermes\profiles\youtube"
$StateDb = Join-Path $LocalProfile "state.db"
$PythonExe = "C:\Users\DELL\AppData\Local\hermes\hermes-agent\venv\Scripts\python.exe"
$MergeScript = Join-Path $PSScriptRoot "scripts\merge_sessions.py"
$GetLatestScript = Join-Path $PSScriptRoot "scripts\get_latest_session.py"
$TempDir = Join-Path $env:TEMP "yorky_merge_temp"

if ($Action -eq "pull") {
    if (Test-Path $DrivePkg) {
        Write-Host "============================================================" -ForegroundColor Cyan
        Write-Host " [Yorky Sync] Syncing latest sessions from Google Drive..." -ForegroundColor Green
        Write-Host "============================================================" -ForegroundColor Cyan
        
        if (Test-Path $TempDir) { Remove-Item $TempDir -Recurse -Force -ErrorAction SilentlyContinue }
        New-Item -ItemType Directory -Path $TempDir -Force | Out-Null

        try {
            # Extract incoming package to temp (only the profile files)
            tar.exe -xzf $DrivePkg -C $TempDir state.db SOUL.md config.yaml .env memories skills 2>$null
            if (-not (Test-Path (Join-Path $TempDir "state.db"))) {
                # Fallback to full extract if specific args missed anything
                tar.exe -xzf $DrivePkg -C $TempDir
            }
            $IncomingDb = Join-Path $TempDir "state.db"

            if (Test-Path $IncomingDb) {
                if (-not (Test-Path $StateDb)) {
                    if (-not (Test-Path $LocalProfile)) { New-Item -ItemType Directory -Path $LocalProfile -Force | Out-Null }
                    Copy-Item $IncomingDb $StateDb -Force
                    Write-Host " [Yorky Sync] Restored baseline database from Google Drive." -ForegroundColor Green
                } else {
                    # Smart Two-Way SQLite Merge
                    Write-Host " [Yorky Sync] Merging incoming sessions with local chat history..." -ForegroundColor Cyan
                    & $PythonExe $MergeScript $StateDb $IncomingDb
                }
            }

            # Update memories, skills, soul if newer
            foreach ($item in @("SOUL.md", "config.yaml", ".env")) {
                $srcFile = Join-Path $TempDir $item
                $dstFile = Join-Path $LocalProfile $item
                if (Test-Path $srcFile) {
                    if ((-not (Test-Path $dstFile)) -or ((Get-Item $srcFile).LastWriteTime -gt (Get-Item $dstFile).LastWriteTime)) {
                        Copy-Item $srcFile $dstFile -Force
                    }
                }
            }
            foreach ($folder in @("memories", "skills")) {
                $srcFolder = Join-Path $TempDir $folder
                $dstFolder = Join-Path $LocalProfile $folder
                if (Test-Path $srcFolder) {
                    Copy-Item $srcFolder $LocalProfile -Recurse -Force
                }
            }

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
            # If Google Drive already has a package, merge any remote sessions into local first
            if (Test-Path $DrivePkg) {
                tar.exe -xzf $DrivePkg -C $TempDir state.db
                $IncomingDb = Join-Path $TempDir "state.db"
                if (Test-Path $IncomingDb) {
                    Write-Host " [Yorky Sync] Merging any new remote sessions before packaging..." -ForegroundColor Cyan
                    & $PythonExe $MergeScript $StateDb $IncomingDb
                }
            }

            # Package local profile (which now contains all merged sessions)
            Push-Location $LocalProfile
            tar.exe -czf $DrivePkg SOUL.md config.yaml .env memories skills state.db
            Pop-Location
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
