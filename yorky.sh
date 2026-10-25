#!/usr/bin/env bash
# Yorky Auto-Sync Launcher for macOS

export PATH="$HOME/.local/bin:$PATH"
export YORKY_DEVICE="macbook_macos"
export YORKY_WORKSPACE="/Users/yatharthsachdeva23/Desktop/Antigravity Projects/Youtube Manager"

DRIVE_DIR="$(ls -d "$HOME"/Library/CloudStorage/GoogleDrive-*/My\ Drive 2>/dev/null | head -n 1)"

if [ -z "$DRIVE_DIR" ]; then
    DRIVE_DIR="$HOME/Google Drive/My Drive"
fi

PKG="$DRIVE_DIR/yorky_profile_package.tar.gz"
PROFILE_DIR="$HOME/.hermes/profiles/youtube"

# 1. PULL: If Google Drive has a newer backup than local state.db, unpack it
if [ -f "$PKG" ]; then
    if [ ! -f "$PROFILE_DIR/state.db" ] || [ "$PKG" -nt "$PROFILE_DIR/state.db" ]; then
        echo "============================================================"
        echo " [Yorky Sync] Newer brain & chat history found on Drive!"
        echo " Pulling updates into local profile..."
        echo "============================================================"
        hermes -p youtube gateway stop >/dev/null 2>&1 || true
        mkdir -p "$PROFILE_DIR"
        tar -xzf "$PKG" -C "$PROFILE_DIR/"
        touch -r "$PKG" "$PROFILE_DIR/state.db"
        echo " [Yorky Sync] Local brain is updated and ready!"
    else
        echo " [Yorky Sync] Local profile is up to date."
    fi
fi

# 2. SESSION MODE PICKER (if no arguments provided)
EXTRA_ARGS=("$@")
if [ $# -eq 0 ]; then
    echo ""
    echo "============================================================"
    echo "  How would you like to chat with Yorky today?"
    echo "============================================================"
    echo "  [1] Start a brand new chat (Press Enter)"
    echo "  [2] Continue latest chat"
    echo "  [3] Browse and pick from previous chats"
    echo "============================================================"
    read -r -p "Enter choice [1/2/3, default=1]: " CHOICE
    
    if [ "$CHOICE" = "2" ]; then
        EXTRA_ARGS=("-c")
    elif [ "$CHOICE" = "3" ]; then
        hermes --profile youtube sessions browse
        # Sync after browse session
        echo "============================================================"
        echo " [Yorky Sync] Chat closed. Syncing updates to Google Drive..."
        echo "============================================================"
        cd "$PROFILE_DIR" && tar -czf "$PKG" SOUL.md config.yaml .env memories skills state.db
        touch -r "$PKG" "$PROFILE_DIR/state.db"
        echo " [Yorky Sync] Synced successfully to Google Drive!"
        exit 0
    else
        EXTRA_ARGS=()
    fi
fi

# 3. RUN: Launch Yorky (with automated permissions and hook acceptance)
hermes --profile youtube --accept-hooks --yolo "${EXTRA_ARGS[@]}"

# 4. PUSH: When chat closes, auto-sync back to Google Drive
if [ -d "$DRIVE_DIR" ]; then
    echo "============================================================"
    echo " [Yorky Sync] Chat closed. Syncing updates to Google Drive..."
    echo "============================================================"
    cd "$PROFILE_DIR" && tar -czf "$PKG" SOUL.md config.yaml .env memories skills state.db
    touch -r "$PKG" "$PROFILE_DIR/state.db"
    echo " [Yorky Sync] Synced successfully to Google Drive!"
fi
