---
tags: [skills, architecture, hermes, yorky]
created: 2026-09-20
updated: 2026-10-09
status: active
---

# ⚙️ Yorky Active Skills Architecture (Hermes Profile `youtube`)

> [!SUCCESS] Consolidated Umbrella Architecture
> Hermes operates on **2 unified, high-performance umbrella skills** for profile `youtube`. All legacy, fragmented sub-skills have been cleanly consolidated into these two master systems to maximize agent context efficiency and eliminate redundant tool loading.

---

## 🏛️ Unified Skills Architecture

```text
HERMES PROFILE "YOUTUBE"
       │
       ├── 1. yorky-agent (system)
       │      ├── Pillar 1: Communication Persona (Direct answers, Hinglish, zero fluff)
       │      ├── Pillar 2: Auto-Learning Protocol (Vault sync, memory vs skills)
       │      └── Pillar 3: Dev Environment (Chrome CDP port 9222, PostgreSQL youtube_shorts)
       │
       └── 2. youtube-shorts-studio (youtube-studio)
              ├── Pillar 1: Creative Production (Google Flow 3x10s clips, timeline assembly, thumbnails)
              └── Pillar 2: Forensic Analytics (Pure CDP extraction, comment mining, subagent orchestration)
```

---

## 📦 Master Skill 1: `yorky-agent` (System Core)

* **Registered Path**: `C:\Users\DELL\AppData\Local\hermes\profiles\youtube\skills\system\yorky-agent`
* **Category**: `system`
* **Operational Scope**:
  1. **Communication Persona**: Professional, direct, terminal-style communication for CLI and Telegram. Instant direct answers before action.
  2. **Auto-Learning Protocol** ([[🧠 Yorky Auto-Learning Protocol]]): Extracts learnings after each task. Dual-commits decisions to [[🧠 Yatharth Persona & Decision Scenarios]] and `MEMORY.md`.
  3. **Shared Infrastructure**: Single source of truth for Chrome CDP (port 9222, Profile 8, `ChromeDebugProfile`) and PostgreSQL (`youtube_shorts` on port 5432).

---

## 🎬 Master Skill 2: `youtube-shorts-studio` (Studio Engine)

* **Registered Path**: `C:\Users\DELL\AppData\Local\hermes\profiles\youtube\skills\youtube-studio\youtube-shorts-studio`
* **Category**: `youtube-studio`
* **Operational Scope**:
  1. **Google Flow Production Pipeline**:
     - 3x10s sequential generation (Medium → Close-Up → Medium) in a single session.
     - Timeline stitching protocol without external rendering ([[🎞️ Google Flow Timeline Assembly]]).
     - Exact high-res image extraction via preview panel CDP swap ([[📥 Google Images Thumbnail Download Workflow]]).
     - Master avatar consistency and dark studio environment lighting ([[👤 Master Avatar & Studio Anchor]]).
  2. **Forensic Database & Analytics Engine**:
     - 3-stage pure CDP WebSocket extraction, normalization, and PostgreSQL commit ([[⚡ Pure CDP Pipeline Architecture]]).
     - Headless comment mining and audience intelligence ([[💬 Audience Comment Intelligence]]).
     - 11-subagent orchestration and validation gates ([[🤖 Subagent Delegation Protocol]]).

---

## 📊 Status Verification

* **Runtime CLI Check**: `hermes --profile youtube skills list`
* **Active Registered Skills**: `2 local — 2 enabled, 0 disabled`
* **Health**: `100% verified, 0 broken references, 0 redundancies`

See also: [[🏠 Studio Command Center]] • [[⚡ Google Flow Master Guide]] • [[🧠 Yorky Auto-Learning Protocol]]
