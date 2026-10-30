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

### Task B: Competitor Channel Audits (Sequential Mode: Strictly 1 Subagent at a Time)
* **🚨 TWO-MODE DELEGATION & HANDLE PASSING MANDATE (Zero Guesswork / No Made-Up Handles)**:
  - **Yorky's Handle Rule**: Yorky must pass a direct handle to a subagent ONLY if Yorky is 100% sure and has personally confirmed it via YouTube search (`https://www.youtube.com/results?search_query=<channel_name>+jee+channel`). If not 100% confirmed, Yorky **MUST pass ONLY the creator name**, NEVER a guessed or made-up handle.
  - **Subagent Modes**:
    * **Direct Handle Mode**: If an explicit verified handle is passed, subagent navigates directly to `https://www.youtube.com/@<handle>` and audits.
    * **Discovery Mode**: If only a creator name is passed, subagent MUST FIRST navigate to `https://www.youtube.com/results?search_query=<creator_name>+jee+channel`, inspect top results to verify the authentic creator and subscriber count, extract the real handle, and audit that verified channel.
  - **Strict Tool Bans for Subagents**:
    * ❌ NO `search_files` on local repo code.
    * ❌ NO dumping raw HTML and writing Python scripts to parse YouTube's obfuscated internal JSON (`twoColumnBrowseResultsRenderer`).
    * ❌ NO repeating failing `browser_console` queries in a loop.
* **Concurrency**: Strictly **ONE subagent at a time** (Sequential only). Never fan out parallel subagents.
* **Why Sequential is Mandatory Here**: Interacts with the active browser UI (`browser_navigate`), prevents tab clashing, avoids YouTube public rate limiting (429 errors), and requires user inspection/approval after each channel.
* **Turn-Budget Hard Limit (Finish by Turn 12)**: Subagents have a 50-turn cap. They MUST finish within 12 turns using the embedded one-shot JS extractors.
* **Strict Tool Prohibitions**:
  1. ❌ **NO `terminal` commands** (`find`, `grep`, `curl`, `python3`).
  2. ❌ **NO `search_files` for web information** (`search_files` is local hard drive only; use `search_web` for LinkedIn/college).
  3. ❌ **NO per-row DOM loops** (`.[0]`, `.[1]`, etc.). Subagents must execute the one-shot extraction script in a single console call.

### 🔬 Subagent Delegation Context Specification (Mac & Windows Unified Protocol)
> [!IMPORTANT] Root Cause Defense (Direct vs Subagent Execution)
> YouTube is an SPA (Single Page App). Static tools (`web_extract`) receive unhydrated, empty HTML shells. Subagents fail when they lack dynamic hydration logic or use fragile CSS selectors.
> Every competitor audit subagent MUST be given this explicit 5-point execution contract in its context:

```json
{
  "tool_protocol": "Live Chrome CDP (browser_navigate + browser_console) ONLY. Absolutely NO web_extract or static HTML scrapers on YouTube. write_file is explicitly authorized for competitor_intelligence/audited/{channel_slug}.json.",
  "hydration_protocol": "1) Navigate -> 2) window.scrollTo(0, 3000) -> 3) Wait 3-5s for network idle and Polymer grid hydration -> 4) Extract.",
  "extraction_method": "innerText line parsing from rendered items (more stable than fragile Polymer class selectors) with regex text fallback.",
  "failure_recovery": "If extracted items count == 0: 1) Scroll to 5000px and wait 3s, 2) Try regex on document.body.innerText, 3) If still empty, use browser_snapshot. NEVER loop or call local search_files.",
  "verification_step": "After write_file, execute read_file on competitor_intelligence/audited/{channel_slug}.json to verify all 17 keys exist and no TBD/NA values exist before reporting completion."
}
```

### Embedded 12-Turn Delegation Workflow
Yorky must ALWAYS embed the step-by-step turn sequence and the exact JS snippets directly into the `context` parameter of `delegate_task`:
1. **Turn 1-2**: About Page (`browser_navigate` + `browser_console` -> accept "Joined Month Year" immediately).
2. **Turn 3-5**: Videos Tab (`browser_navigate` -> `window.scrollTo(0, 3000)` -> One-Shot JS extraction).
3. **Turn 6-8**: Shorts Tab (`browser_navigate` -> `window.scrollTo(0, 3000)` -> One-Shot JS extraction using `ytd-reel-item-renderer, ytd-rich-item-renderer:has(a[href*="/shorts/"])`).
4. **Turn 9**: External Verification (`search_web` for LinkedIn/college/JEE score).
5. **Turn 10-11**: File Save & Exit (`write_file` directly to `competitor_intelligence/audited/{channel_handle}.json` with zero "TBD"s, then report).

#### Mandatory One-Shot JS Snippets to Embed in Delegation Context:
* **Videos**:
  ```javascript
  (() => {
    const items = Array.from(document.querySelectorAll('ytd-rich-grid-media, ytd-rich-item-renderer:has(a[href*="/watch"])')).slice(0, 30);
    if (items.length > 0) {
      return items.map((el, i) => {
        const titleEl = el.querySelector('#video-title') || el.querySelector('a#video-title-link');
        const spans = el.querySelectorAll('#metadata-line span, span.inline-metadata-item');
        const linkEl = el.querySelector('a#video-title-link') || el.querySelector('a#thumbnail');
        return { position: i + 1, title: titleEl ? (titleEl.getAttribute('title') || titleEl.textContent.trim()) : 'UNAVAILABLE', views_exact: spans.length > 0 ? spans[0].textContent.trim() : 'UNAVAILABLE', date: spans.length > 1 ? spans[1].textContent.trim() : 'UNAVAILABLE', url: linkEl ? linkEl.href : 'UNAVAILABLE' };
      }).filter(v => v.title && v.title !== 'UNAVAILABLE');
    }
    return Array.from(document.querySelectorAll('a#video-title-link, a#video-title')).filter(a => a.href && a.href.includes('/watch')).slice(0, 30).map((a, i) => ({ position: i + 1, title: a.getAttribute('title') || a.textContent.trim(), views_exact: 'UNAVAILABLE', date: 'UNAVAILABLE', url: a.href }));
  })()
  ```
* **Shorts** (CRITICAL: Never query `ytd-rich-grid-media` or `ytd-reel-video-renderer` on `/shorts`):
  ```javascript
  (() => {
    const items = Array.from(document.querySelectorAll('ytd-reel-item-renderer, ytd-rich-item-renderer:has(a[href*="/shorts/"])')).slice(0, 30);
    if (items.length > 0) {
      return items.map((el, i) => {
        const titleEl = el.querySelector('span#video-title') || el.querySelector('#video-title') || el.querySelector('a#thumbnail');
        const linkEl = el.querySelector('a[href*="/shorts/"]') || el.querySelector('a#thumbnail');
        const viewsEl = el.querySelector('#metadata-line span, span.ytd-reel-item-renderer, .view-count');
        return { position: i + 1, title: titleEl ? (titleEl.getAttribute('title') || titleEl.textContent.trim()) : 'UNAVAILABLE', views_exact: viewsEl ? viewsEl.textContent.trim() : 'UNAVAILABLE', date: 'UNAVAILABLE', url: linkEl ? linkEl.href : 'UNAVAILABLE' };
      }).filter(s => s.title && s.title !== 'UNAVAILABLE');
    }
    return Array.from(document.querySelectorAll('a[href*="/shorts/"]')).filter(a => (a.getAttribute('title') || a.textContent.trim()).length > 3).slice(0, 30).map((a, i) => ({ position: i + 1, title: a.getAttribute('title') || a.textContent.trim(), views_exact: 'UNAVAILABLE', date: 'UNAVAILABLE', url: a.href }));
  })()
  ```

---

## 🚫 Absolute Prohibitions

1. **NO Probing `/json/new`**: Never allow subagents to test CDP with `curl /json/new`. It creates orphan `about:blank` tabs.
2. **NO Exploratory File Browsing**: Subagents must not run `ls -la`, `find`, or read unrelated files.
3. **NO Polling Loops or Sleep Commands**: Trust the system async completion signal:  
   `[ASYNC DELEGATION BATCH COMPLETE — deleg_{ID}]`
4. **NO Manual Chrome Launch or Process Killing**: Subagents must never call `taskkill` or execute `chrome.exe`.

See also: [[⚙️ Active Skills Architecture]] • [[🔬 Pure CDP Pipeline Architecture]] • [[📜 Historical Session Learnings]]
