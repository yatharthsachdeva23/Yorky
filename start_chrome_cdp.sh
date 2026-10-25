#!/usr/bin/env bash
# Chrome CDP Remote Debugging Launcher (Port 9222) for macOS

echo "========================================================"
echo "  Chrome CDP Remote Debugging Launcher (Port 9222)"
echo "========================================================"

# 1. Rapidly check if Chrome CDP is already actively listening
if curl -s --connect-timeout 1 http://127.0.0.1:9222/json/version >/dev/null 2>&1; then
    echo "[*] Chrome CDP is ALREADY running and responding on port 9222"
    echo "[+] Safe and ready. No new browser process needed."
    exit 0
fi

CHROME_APP="/Applications/Google Chrome.app/Contents/MacOS/Google Chrome"

if [ ! -f "$CHROME_APP" ]; then
    echo "[!] Error: Google Chrome not found at $CHROME_APP"
    exit 1
fi

echo "[*] Launching Chrome on remote debugging port 9222..."
DEBUG_DIR="$HOME/Library/Application Support/Google/Chrome CDP"
mkdir -p "$DEBUG_DIR"

open -na "/Applications/Google Chrome.app" --args \
    --remote-debugging-port=9222 \
    --user-data-dir="$DEBUG_DIR" \
    --no-first-run \
    --no-default-browser-check \
    "https://studio.youtube.com"

# 2. Poll for port 9222 to become active (up to 8 attempts, 1 second each)
echo "[*] Waiting for CDP port 9222 to initialize..."
for i in {1..8}; do
    sleep 1
    if curl -s --connect-timeout 1 http://127.0.0.1:9222/json/version >/dev/null 2>&1; then
        echo "[+] Chrome CDP port 9222 is ONLINE and READY!"
        echo "[+] YouTube Studio opened: https://studio.youtube.com"
        exit 0
    fi
done

echo "[!] Warning: Chrome was launched, but port 9222 did not respond within 8 seconds."
exit 1
