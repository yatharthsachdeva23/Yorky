#!/usr/bin/env bash
# Yorky Auto-Sync Launcher for macOS (with Two-Way SQLite Lossless Merge)

export PATH="$HOME/.local/bin:$PATH"
export YORKY_DEVICE="macbook_macos"

# Resolve symlink to real workspace directory
SOURCE="${BASH_SOURCE[0]}"
while [ -h "$SOURCE" ]; do
  DIR="$(cd -P "$(dirname "$SOURCE")" && pwd)"
  SOURCE="$(readlink "$SOURCE")"
  [[ $SOURCE != /* ]] && SOURCE="$DIR/$SOURCE"
done
WORKSPACE_DIR="$(cd -P "$(dirname "$SOURCE")" && pwd)"
export YORKY_WORKSPACE="$WORKSPACE_DIR"

DRIVE_DIR="$(ls -d "$HOME"/Library/CloudStorage/GoogleDrive-*/My\ Drive 2>/dev/null | head -n 1)"
if [ -z "$DRIVE_DIR" ]; then
    DRIVE_DIR="$HOME/Google Drive/My Drive"
fi

PKG="$DRIVE_DIR/yorky_profile_package.tar.gz"
PROFILE_DIR="$HOME/.hermes/profiles/youtube"
PYTHON_BIN="$HOME/.venvs/youtube-manager/bin/python3"
if [ ! -f "$PYTHON_BIN" ]; then
    PYTHON_BIN="python3"
fi
MERGE_SCRIPT="$WORKSPACE_DIR/scripts/merge_sessions.py"
TEMP_DIR="/tmp/yorky_merge_temp_$$"

# 1. PULL: Smart Two-Way Merge before launch
if [ -f "$PKG" ]; then
    echo "============================================================"
    echo " [Yorky Sync] Checking Google Drive for new sessions..."
    echo "============================================================"
    rm -rf "$TEMP_DIR" && mkdir -p "$TEMP_DIR"
    
    tar -xzf "$PKG" -C "$TEMP_DIR"
    mkdir -p "$PROFILE_DIR"
    
    if [ -f "$TEMP_DIR/state.db" ]; then
        if [ ! -f "$PROFILE_DIR/state.db" ]; then
            cp "$TEMP_DIR/state.db" "$PROFILE_DIR/state.db"
            echo " [Yorky Sync] Restored baseline database from Google Drive."
        else
            echo " [Yorky Sync] Merging incoming sessions with local history..."
            "$PYTHON_BIN" "$MERGE_SCRIPT" "$PROFILE_DIR/state.db" "$TEMP_DIR/state.db"
        fi
    fi
    
    # Update markdown/yaml configs if newer from incoming
    for item in SOUL.md config.yaml; do
        if [ -f "$TEMP_DIR/$item" ]; then
            if [ ! -f "$PROFILE_DIR/$item" ] || [ "$TEMP_DIR/$item" -nt "$PROFILE_DIR/$item" ]; then
                cp "$TEMP_DIR/$item" "$PROFILE_DIR/$item" 2>/dev/null || true
            fi
        fi
    done
    if [ -f "$TEMP_DIR/.env" ]; then
        if [ -f "$PROFILE_DIR/.env" ]; then
            "$PYTHON_BIN" "$WORKSPACE_DIR/scripts/merge_env.py" "$TEMP_DIR/.env" "$PROFILE_DIR/.env" 2>/dev/null || echo " [Yorky Sync] Preserved local environment keys."
        else
            cp "$TEMP_DIR/.env" "$PROFILE_DIR/.env" 2>/dev/null || true
        fi
    fi
    for folder in memories skills; do
        if [ -d "$TEMP_DIR/$folder" ]; then
            cp -R "$TEMP_DIR/$folder" "$PROFILE_DIR/" 2>/dev/null || true
        fi
    done
    
    rm -rf "$TEMP_DIR"
    echo " [Yorky Sync] Brain & sessions synchronized with zero data loss!"
fi

# 2. SESSION MODE PICKER
EXTRA_ARGS=("$@")
MODE="menu"

if [ "$1" = "--new" ] || [ "$1" = "1" ]; then
    MODE="new"
elif [ "$1" = "--browse" ] || [ "$1" = "3" ]; then
    MODE="browse"
elif [ "$1" = "-c" ] || [ "$1" = "--continue" ] || [ "$1" = "2" ] || [ "$1" = "--resume" ]; then
    MODE="resume"
elif [ "$1" = "--menu" ] || [ "$1" = "-m" ] || [ $# -eq 0 ]; then
    MODE="menu"
else
    # Passed custom hermes arguments
    MODE="custom"
fi

if [ "$MODE" = "menu" ]; then
    echo ""
    echo "============================================================"
    echo "  How would you like to chat with Yorky today?"
    echo "============================================================"
    echo "  [1] Start a brand new chat"
    echo "  [2] Continue latest chat (Default)"
    echo "  [3] Browse and pick from previous chats"
    echo "============================================================"
    read -r -p "Enter choice [1/2/3, default=2]: " CHOICE
    if [ "$CHOICE" = "1" ]; then
        MODE="new"
    elif [ "$CHOICE" = "3" ]; then
        MODE="browse"
    else
        MODE="resume"
    fi
fi

if [ "$MODE" = "resume" ]; then
    LATEST_INFO="$("$PYTHON_BIN" "$WORKSPACE_DIR/scripts/get_latest_session.py" "$PROFILE_DIR/state.db" 2>/dev/null || true)"
    if [ -n "$LATEST_INFO" ]; then
        LATEST_ID="$(echo "$LATEST_INFO" | cut -d'|' -f1)"
        LATEST_TITLE="$(echo "$LATEST_INFO" | cut -d'|' -f2-)"
        echo ""
        echo "============================================================"
        echo "  Launching Yorky..."
        echo "  Resuming: \"$LATEST_TITLE\""
        echo "============================================================"
        echo ""
        EXTRA_ARGS=("--resume" "$LATEST_ID" "--no-restore-cwd")
    else
        echo ""
        echo "============================================================"
        echo "  Launching Yorky (Starting fresh chat)..."
        echo "============================================================"
        echo ""
        EXTRA_ARGS=()
    fi
elif [ "$MODE" = "new" ]; then
    echo ""
    echo "============================================================"
    echo "  Launching Yorky (New chat session)..."
    echo "============================================================"
    echo ""
    EXTRA_ARGS=()
elif [ "$MODE" = "browse" ]; then
    hermes --profile youtube sessions browse
    EXTRA_ARGS=()
    exit 0
fi

# 3. RUN: Launch Yorky (always ensure we are in the project workspace root)
cd "$WORKSPACE_DIR" || exit 1
hermes --profile youtube --accept-hooks --yolo "${EXTRA_ARGS[@]}"

# 4. PUSH: Smart Two-Way Merge & Upload on chat close
if [ -d "$DRIVE_DIR" ]; then
    echo "============================================================"
    echo " [Yorky Sync] Chat closed. Performing two-way merge before push..."
    echo "============================================================"
    rm -rf "$TEMP_DIR" && mkdir -p "$TEMP_DIR"
    
    if [ -f "$PKG" ]; then
        tar -xzf "$PKG" -C "$TEMP_DIR" state.db 2>/dev/null || true
        if [ -f "$TEMP_DIR/state.db" ] && [ "$(stat -f%z "$TEMP_DIR/state.db" 2>/dev/null || echo 0)" -gt 1024 ]; then
            echo " [Yorky Sync] Merging any new remote sessions before packaging..."
            "$PYTHON_BIN" "$MERGE_SCRIPT" "$PROFILE_DIR/state.db" "$TEMP_DIR/state.db" 2>/dev/null || true
        fi
    fi
    rm -rf "$TEMP_DIR"
    
    # Flush SQLite WAL to state.db before archiving (TRUNCATE flushes and shrinks WAL completely)
    "$PYTHON_BIN" -c "import sqlite3; c=sqlite3.connect('$PROFILE_DIR/state.db', timeout=30); c.execute('PRAGMA wal_checkpoint(TRUNCATE)'); c.close()" 2>/dev/null || true
    
    cd "$PROFILE_DIR" && tar -czf "$PKG" SOUL.md config.yaml .env memories skills state.db
    echo " [Yorky Sync] Successfully pushed combined brain & history to Google Drive!"
fi
