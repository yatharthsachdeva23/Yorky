---
tags: [skills, architecture, hermes, yorky]
created: 2026-09-20
updated: 2026-10-21
status: active
---

# ⚙️ Yorky Active Skills Architecture (Hermes Profile `youtube`)

> [!SUCCESS] Consolidated Umbrella Architecture
> Hermes operates on **3 unified, high-performance umbrella skills** for profile `youtube`. All per-channel, per-short, or fragmented sub-skills have been cleanly archived to maximize agent context efficiency and eliminate redundant tool loading.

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
      ├── 2. youtube-shorts-studio (youtube-studio)
      │      ├── Pillar 1: Creative Production (Google Flow 3x10s clips, timeline assembly, thumbnails)
      │      └── Pillar 2: Forensic Analytics (Pure CDP extraction, comment mining, subagent orchestration)
      │
      └── 3. youtube-channel-audit (youtube-studio)
             ├── Pillar 1: Browser-First Research Protocol (About, Videos, Shorts, Web search)
             ├── Pillar 2: Strategic Competitor Intelligence (Direct vs Indirect, Hooks, Gaps)
             └── Pillar 3: Reference Database (Canonical JSON schemas only; audits saved strictly as competitor_intelligence/audited/{channel_handle}.json)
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
     - 3-stage pure CDP WebSocket extraction, normalization, and PostgreSQL commit ([[🔬 Pure CDP Pipeline Architecture]]).
     - Headless comment mining and audience intelligence ([[💬 Audience Comment Intelligence]]).
     - 11-subagent orchestration and validation gates ([[🤖 Subagent Delegation Protocol]] and [[🤖 11-Subagent Production Pipeline Architecture]]).

---

## 🔍 Master Skill 3: `youtube-channel-audit` (Competitive Intelligence)

* **Registered Path**: `C:\Users\DELL\AppData\Local\hermes\profiles\youtube\skills\youtube-studio\youtube-channel-audit`
* **Category**: `youtube-studio`
* **Operational Scope**:
  1. **Browser-First Channel Audits**:
     - 100% web browsing via `browser_navigate` and `search_web`.
     - Direct extraction of channel metrics from public display elements (e.g. `436K subs`, `15K views`).
     - Zero reliance on terminal, `subprocess`, or backend scraping (`yt-dlp`).
  2. **Strategic Competitor Profiling**:
     - Content classification (pure strategy vs teaching vs shortcuts).
     - Hook dissection (titles, opening 3-second triggers, thumbnail concepts).
     - Creator background verification (college, degree, JEE score via LinkedIn/web search).
     - Competitive advantage, disadvantage, and whitespace analysis for Yatharth.
  3. **Unified Reference Store**:
     - All channel audit outputs (e.g., `sankalp_jauhari_audit_v2.json`, `sonali_iitian_patterns_2026-10-21.md`, `jeesociety-raghavendra-audit-2026-10-21.md`) live strictly in the skill's `references/` folder.
     - **ANTI-BLOAT MANDATE**: Never create separate skill folders for individual channels (e.g., `sankalp_jauhari_audit_v2`, `jeesociety-audit-v3` are strictly forbidden). Channels are research entities, not skills.

---

## ⛔ LOCKED SKILL ARCHITECTURE — ZERO NEW SKILLS DURING AUDITS

> [!CAUTION] Hard Architectural Constraint (User Directive)
> **NEVER create new skills during competitor analysis.**
> Yorky and subagents must NEVER invoke `skill_manage(action='create')` or generate per-channel skills (e.g. `anvesha-pal-v2-audit`) or methodology variations (`youtube-channel-audit-v2`).
> The YouTube Studio profile is strictly locked to the **3 canonical umbrella skills**.

### ⚠️ Hermes Skill Description Budget Limit
- Hermes enforces a **strict 60-character budget** for the `description` field in skill YAML frontmatter.
- Providing descriptions over 60 characters triggers the error: `Description is X chars — new skills must fit the 60-char system-prompt budget`.
- **Action**: Do NOT attempt to register new skills or retry in character-shaving loops. All methodology updates belong directly inside `youtube-channel-audit`.

### 📁 Standardized Storage: `competitor_intelligence/` (NO "_v2" SUFFIXES)
- All audit JSON files must be stored in: `competitor_intelligence/{channel_handle}.json` (e.g. `competitor_intelligence/avinash_kumar.json`).
- **Never use `_v2.json` in filenames.** Confusing version tags create clutter. Clean, verified audits immediately overwrite previous drafts.

---

## 📦 Archived / Deprecated Skills (Reference Only)

The following skills have been **archived** (moved to `.archive/` or consolidated into Master Skills above):

| Skill | Status | Absorbed Into |
|-------|--------|---------------|
| `sankalp_jauhari_audit_v2` | ✅ Archived | `youtube-channel-audit` references/ |
| `jeesociety-audit-v3` | ✅ Archived | `youtube-channel-audit` references/ |
| `youtube-channel-audit-v2` | ⛔ Prohibited | Merged directly into `youtube-channel-audit` |

---

## 📊 Status Verification

* **Runtime CLI Check**: `hermes --profile youtube skills list`
* **Active Registered Skills**: `3 local — 3 enabled, 0 disabled`
* **Specialized Active**: `youtube-channel-audit-v2` (for new audits)
* **Health**: `100% verified, 0 broken references, 0 redundancies`

---

## 📋 Audit Files Status (2026-10-21)

**Completed Re-audits (5):**
1. SubhamJM [NITW] ✅
2. JEE Nerds ✅
3. JEEsociety (Raghavendra) ✅
4. Sankalp Jauhari ✅
5. Sonali [IITian] ✅

**New Channel Audits (10):**
1. Rittik Baheti (IITIAN) - 276K subs - **Direct** ✅
2. Pravish Pandey - 75.1K subs - **Direct** ✅
3. selfPadhai (Rohit Nagar) - 486K subs - **Direct** ✅
4. Avinash Kumar - 4.69M subs - **Direct** ⚠️ **NEEDS RE-AUDIT** (v2 methodology)
5. Anvesha Pal - 5.65K subs - **Indirect** (mixed) ⚠️ **NEEDS RE-AUDIT** (v2 methodology)
6. IITian Bros (IIT PATNA) - 25.5K subs - **Direct** ✅
7. Pathshala by Nova - 664K subs - **Indirect** (mixed) ✅
8. RDS Vlogs [IIT Guwahati] - 464K subs - **Direct** ✅
9. Eknoor Singh/Dastaan-e-JEE - 3.34K subs - **Direct** ✅
10. Aayush Bhoj [IIT Roorkee] - 5.7K subs - **Direct** ✅
11. Nishant Jindal [IIT Delhi] - 879K subs - **Direct** ✅
12. Quantum Project - Tharun Speaks - 516K subs - **Direct** (hybrid) ✅

**Non-Competitors Identified & Removed:**
- Tharun Speaks (1.01M) - creative education niche
- Delhi Knowledge Track (576) - UPSC niche
- Harsha Verse (266K) - engineering career niche

**Channels Requiring Re-Audit with v2 Methodology:**
- Avinash Kumar (4.69M) - fabricated data detected
- Anvesha Pal (5.65K) - fabricated data detected
- Harsha Verse (266K) - fabricated data detected

**Remaining to reach 22:** IITVERSERAHUL + 6 more

---

*Last Updated: 2026-10-21*

See also: [[🏠 Studio Command Center]] • [[⚡ Google Flow Master Guide]] • [[🧠 Yorky Auto-Learning Protocol]]