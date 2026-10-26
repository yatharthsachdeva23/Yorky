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
* **🚨 MANDATORY PRE-DISPATCH PHASE 0 (Zero Guesswork / No Pipeline Shortcuts)**:
  Before dispatching ANY subagent for a competitor channel, Yorky MUST ALWAYS navigate to https://www.youtube.com/results?search_query=<channel_name>+jee+channel in the browser, verify the true JEE creator channel from live search results, and extract the exact verified handle (e.g. @mohitgoenka99, @ArvindKaliaOfficial). NEVER dispatch a subagent with an unverified or guessed handle from a markdown table.
* **Concurrency**: Strictly **ONE subagent at a time** (Sequential only). Never fan out parallel subagents.
* **Why Sequential is Mandatory Here**: Interacts with the active browser UI (`browser_navigate`), prevents tab clashing, avoids YouTube public rate limiting (429 errors), and requires user inspection/approval after each channel.
* **Turn-Budget Hard Limit (Finish by Turn 12)**: Subagents have a 50-turn cap. They MUST finish within 12 turns using the embedded one-shot JS extractors.
* **Strict Tool Prohibitions**:
  1. ❌ **NO `terminal` commands** (`find`, `grep`, `curl`, `python3`).
  2. ❌ **NO `search_files` for web information** (`search_files` is local hard drive only; use `search_web` for LinkedIn/college).
  3. ❌ **NO per-row DOM loops** (`.[0]`, `.[1]`, etc.). Subagents must execute the one-shot extraction script in a single console call.

### Embedded 12-Turn Delegation Template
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
