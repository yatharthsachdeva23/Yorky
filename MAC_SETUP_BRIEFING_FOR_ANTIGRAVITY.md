# Complete Setup & Handover Briefing for Antigravity on Mac

> **Role for Antigravity (Mac):** You are Antigravity on the user's macOS machine. Read this entire document carefully. It contains the complete technical briefing, context, and exact execution commands to configure **Yorky** (the user's AI YouTube Manager) and the entire workspace on this Mac.

---

## 1. What is Yorky and This Workspace?

- **Yorky** is an autonomous YouTube Production & Competitor Intelligence Agent powered by **Hermes Agent CLI** under the profile name `youtube`.
- Yorky manages:
  1. **Competitor Intelligence Radar**: 25 JEE/EdTech competitor channels (16 Direct, 6 Indirect, 3 Pipeline).
  2. **11-Subagent Autonomous Video Production Pipeline**: Complete scriptwriting, hook research, visual layout, and thumbnail analysis architecture.
  3. **Obsidian Vault (`Yorky Vault/`)**: A rich knowledge graph of competitor audits, radar tables, and system docs.
- **The User's Goal**: Run Yorky seamlessly on both Windows and this Mac **without a paid VPS** and **without keeping Windows running**. Both laptops must share identical persona, long-term memory, skills, and chat history.

---

## 2. System Architecture & Dual-Laptop Sync Model

The system is separated into two parts:

```
┌────────────────────────────────────────────────────────────────────────┐
│                        Google Drive (Cloud)                           │
│                                                                        │
│  📁 YouTube Manager (Workspace)     📦 yorky_profile_package.tar.gz    │
│     • Competitor JSON audits            • state.db (91k+ messages)    │
│     • Python scripts                   • SOUL.md (Persona)           │
│     • Yorky Vault (Obsidian)           • memories/MEMORY.md          │
│     • yorky.bat & yorky.sh             • skills/ & .env              │
└───────────────────────────────────┬────────────────────────────────────┘
                                    │
           ┌────────────────────────┴────────────────────────┐
           ▼                                                 ▼
┌───────────────────────┐                         ┌───────────────────────┐
│     Windows PC        │                         │       macOS           │
│ Workspace: Local      │                         │ Workspace: Local      │
│ Profile: AppData/Local│                         │ Profile: ~/.hermes/   │
└───────────────────────┘                         └───────────────────────┘
```

1. **The Workspace (`YouTube Manager`)**:
   - Mirrored continuously via Google Drive for Desktop.
   - On macOS, it lives at: `~/Library/CloudStorage/GoogleDrive-<email>/My Drive/YouTube Manager/`.
2. **The Profile & Brain (`~/.hermes/profiles/youtube/`)**:
   - Contains SQLite database `state.db` (471 MB optimized), persona `SOUL.md`, `memories/MEMORY.md`, and `skills/`.
   - **Why it is not live-synced during chat**: To prevent SQLite lock collisions (`state.db-wal` conflicts).
   - **How it syncs**: It is packaged into `yorky_profile_package.tar.gz` in Google Drive root (`My Drive/yorky_profile_package.tar.gz`).
   - The launcher script `./yorky.sh` automatically pulls newer versions before starting a chat, and auto-pushes updates upon chat exit.

---

## 3. Step-by-Step Execution Plan for Mac Antigravity

Antigravity, please execute or guide the user through the following exact steps:

### Step 3.1: Locate Google Drive on this Mac
Find the local mount path for Google Drive. In Terminal:
```bash
GDRIVE_DIR=$(ls -d "$HOME"/Library/CloudStorage/GoogleDrive-*/My\ Drive 2>/dev/null | head -n 1)
echo "Google Drive found at: $GDRIVE_DIR"
```
*(If empty, check `~/Google Drive/My Drive` or verify the user has installed Google Drive for Desktop and signed in).*

### Step 3.2: Verify Hermes Agent CLI Installation
Check if Hermes is installed:
```bash
which hermes
```
If not installed, install it via:
```bash
curl -fsSL https://raw.githubusercontent.com/hermes-agent/hermes-agent/main/install.sh | bash
# or: pip install hermes-agent
```
Ensure `hermes` is accessible in `$PATH`.

### Step 3.3: Unpack Yorky's Brain (`yorky_profile_package.tar.gz`)
Extract the packaged profile into `~/.hermes/profiles/youtube/`:
```bash
# 1. Create target profile directory
mkdir -p "$HOME/.hermes/profiles/youtube"

# 2. Locate archive
GDRIVE_DIR=$(ls -d "$HOME"/Library/CloudStorage/GoogleDrive-*/My\ Drive 2>/dev/null | head -n 1)
ARCHIVE="$GDRIVE_DIR/yorky_profile_package.tar.gz"

# 3. Unpack archive
tar -xzf "$ARCHIVE" -C "$HOME/.hermes/profiles/youtube/"

# 4. Verify contents
ls -la "$HOME/.hermes/profiles/youtube/"
```
**Expected files in `~/.hermes/profiles/youtube/`:**
- `state.db` (~471 MB SQLite database containing 91k+ messages and 800+ sessions)
- `SOUL.md` (Yorky's system persona and speaking tone)
- `memories/` (Contains `MEMORY.md` with master competitor radar and subagent specs)
- `skills/` (YouTube research, audit, and analysis tool skills)
- `config.yaml` & `.env` (API keys and model configuration)

### Step 3.4: Make Launcher Executable
In the workspace folder, ensure `yorky.sh` has execution permissions:
```bash
GDRIVE_DIR=$(ls -d "$HOME"/Library/CloudStorage/GoogleDrive-*/My\ Drive 2>/dev/null | head -n 1)
chmod +x "$GDRIVE_DIR/YouTube Manager/yorky.sh"
```
*(Optional convenience)*: Symlink `yorky.sh` to `/usr/local/bin/yorky` so the user can simply type `yorky` anywhere in terminal:
```bash
sudo ln -sf "$GDRIVE_DIR/YouTube Manager/yorky.sh" /usr/local/bin/yorky
```

### Step 3.5: Configure Obsidian
1. User installs Obsidian for macOS ([obsidian.md](https://obsidian.md)).
2. In Obsidian: click **"Open folder as vault"**.
3. Select: `$GDRIVE_DIR/YouTube Manager/Yorky Vault`.
4. Verify notes open properly (especially `00 - Master Competitor Radar.md` and `🤖 11-Subagent Production Pipeline Architecture.md`).

---

## 4. How the Launcher (`yorky.sh`) Operates

When the user runs `yorky` or `./yorky.sh`:
1. **Pre-Chat Check**:
   - Compares timestamps between `My Drive/yorky_profile_package.tar.gz` and local `~/.hermes/profiles/youtube/state.db`.
   - If Google Drive has a newer backup (from a recent Windows session), it automatically pulls and unpacks it in 2 seconds.
2. **Session Prompt**:
   - `[1] Start a brand new chat` (Default on Enter)
   - `[2] Continue latest chat` (Passes `-c` to resume the active conversation)
   - `[3] Browse past chats` (Opens interactive session browser `hermes sessions browse`)
3. **Post-Chat Auto-Sync**:
   - As soon as Yorky closes, `yorky.sh` compresses `state.db`, `memories/`, `skills/`, and `SOUL.md` into `yorky_profile_package.tar.gz` on Google Drive.
   - Google Drive Desktop uploads it in the background.

---

## 5. Verification Commands for Antigravity (Mac)

Run these checks to confirm total setup health:
```bash
# 1. Check Hermes profile recognition
hermes --profile youtube profile show

# 2. Check session store integrity
hermes --profile youtube sessions stats

# 3. Test launch with dry-run or version
hermes --profile youtube --version
```

Once all three commands succeed, inform the user that Yorky is fully restored, synchronized, and ready for work on Mac!
