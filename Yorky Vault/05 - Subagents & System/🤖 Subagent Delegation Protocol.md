---
tags: [subagents, delegation, safety, rules]
created: 2026-09-20
updated: 2026-10-22
---

# 🤖 Subagent Delegation Protocol

> [!CAUTION] Strict Subagent Guardrails
> Unconstrained subagents can cause Chrome crashes, memory leaks, and 50-turn iteration exhaustion. These rules are non-negotiable.

---

## 📋 Task-Specific Concurrency & Execution Rules

### Task A: YouTube Shorts Forensics (Parallel Mode: Up to 5 Concurrent Subagents)
* **Concurrency**: Up to **5 parallel subagents** allowed simultaneously.
* **Why Parallel is Safe Here**: Uses headless pure CDP WebSocket connections on independent background tabs (`/json/new`), atomic PostgreSQL transactions with `ON CONFLICT`, and zero window/tab UI fighting.
* **The 1-Turn Command Rule**: Pass exact pre-built commands directly in the goal:
  ```bash
  python scripts/extract_short_pure_cdp.py {video_id} {short_id}
  python scripts/build_payload.py {video_id} {short_id}
  python scripts/ingest_short_forensic.py {short_id}
  ```

---

### Task B: Competitor Channel Audits (Unified Consensus Protocol)
* **Execution Model**: **Concurrent Autonomous Multi-Subagent Architecture** (Parallel batch execution: up to 5 subagents simultaneously).
* **Why Autonomous Subagent is Mandatory**:
  - Protects Yorky's main orchestrator session from **200k+ token context explosion** and **NVIDIA NIM HTTP 429 rate limits**.
  - Subagents operate in isolated sandboxes, executing Discovery Search -> Scraping -> Title Math -> 34-Key Provisioning & Radar Update in **8–12 turns**.
* **Safe Concurrency Guards**:
  - **Batch Sizing**: Dispatch in batches of up to 5 parallel subagents using `delegate_task(tasks=[...])` (matching Hermes `max_concurrent_children: 5`).
  - **Isolated Directory Output**: Subagents write Files 1–5 to their unique `{slug}/` and `{channel_name}.md` paths with zero file contention.
  - **Atomic Radar Re-Read**: Before updating `00 - Master Competitor Radar.md`, subagents call `read_file` to get the latest state and check for deduplication before appending.
* **Zero Made-Up Handles (Phase 0 Search)**:
  - Subagent navigates directly to `https://www.youtube.com/results?search_query=<creator_name>+jee+channel`.
  - Runs tested card extractor: `document.querySelectorAll('ytd-channel-renderer, ytd-search-channel-renderer')`.
  - Confirms creator identity, matches subscriber tier, and locks in the canonical `@handle`.
* **Standardized One-Shot CDP Extraction**:
  - `ytd-rich-item-renderer` + `innerText.split('\n')` with 3-second hydration sleep.
  - Videos: detects timestamp line, parses title, exact views, upload date, URL.
  - Shorts: line 0 = title, line 1 = views, URL.
  - About: regex on `document.body.innerText` for exact join date and lifetime views.
* **Title-Based Classification (3-Tier Rule)**:
  - **Direct Competitor**: >50% pure JEE strategy, blueprints, roadmaps, peer interviews.
  - **Indirect Competitor**: 20% to 40% JEE strategy mixed with subject teaching/counseling/lifestyle.
  - **Not a Competitor**: 0% strategy, coaching conglomerate (PW, Allen, Motion, eSaral), or wrong exam. Discard immediately.
* **Subagent Model Tier**:
  - **Model**: `nvidia/nemotron-3.5-super-vl-120b-a12b` (SUPER tier). Eliminates 30B lightning hallucinations and schema drift.
* **Tool Whitelist**: `browser_exec`, `web_search`, `write_file`, `read_file`.
  - Browser Automation: `browser_exec(code="...")` with Python harness helpers: `goto_url(url)`, `wait(seconds)`, and `js(expression)`.
  - **Single Tab Rule**: Always use `goto_url(url)` to navigate within the CURRENT tab. NEVER call `new_tab()`, as background tabs pause YouTube Polymer grid hydration and truncate extracted counts. (Note: `browser_console` and `browser_navigate` do not exist in Hermes; use `browser_exec`).
* **Strict Tool Prohibitions (Instant Discard/Termination)**:
  - ❌ **NO `web_extract`** (blocked by YouTube with 401 Auth Required).
  - ❌ **NO `terminal` commands** (`curl`, `python3`, `bash`, `ls -la`).
  - ❌ **NO `execute_code`** (no custom Python AST parsing of raw HTML).
  - ❌ **NO `search_files`** (web research only via `web_search`).
* **Mandatory 17-Field Schema Contract**:
  - `channel_basics`, `owner_research`, `activity_status`, `content_classification`, `last_30_videos`, `last_30_shorts`, `top_5_videos`, `top_5_shorts`, `content_patterns`, `owner_background`, `classification`, `biggest_advantage`, `biggest_disadvantage`, `hidden_insights`, `activity_status_detailed`, `content_quality_assessment`, `channel_creation_date`.
  - No invented keys (e.g., `country`, `profile_picture_url` are FORBIDDEN).
* **Validation Step**: Subagent must perform `read_file` on its generated output JSON to verify all 17 keys exist before reporting completion.

---

## 🚫 Absolute Prohibitions

1. **NO Probing `/json/new`**: Never allow subagents to test CDP with `curl /json/new`. It creates orphan `about:blank` tabs.
2. **NO Exploratory File Browsing**: Subagents must not run `ls -la`, `find`, or read unrelated files.
3. **NO Polling Loops or Sleep Commands**: Trust the system async completion signal:  
   `[ASYNC DELEGATION BATCH COMPLETE — deleg_{ID}]`
4. **NO Manual Chrome Launch or Process Killing**: Subagents must never call `taskkill` or execute `chrome.exe`.

See also: [[⚙️ Active Skills Architecture]] • [[🔬 Pure CDP Pipeline Architecture]] • [[📜 Historical Session Learnings]] • [[📐 Obsidian Vault Architecture & Formatting Standard]]
