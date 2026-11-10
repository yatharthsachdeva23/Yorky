# Competitor Analysis Framework: Recurring Batch Protocol

> **Purpose**: Standardized, streamlined execution protocol for auditing tracked JEE competitor channels at recurring intervals. Focuses strictly on **Dynamic Delta & Aspirant Demand**—capturing new uploads, breakout hooks, audience comments, and script takeaways.
>
> **Core Directives**:
> 1. **Static Data is One-Time Only**: Creation date, joined date, owner background, college pedigree, and channel bio are permanently recorded in the initial vault dossier. **Never re-check or re-scrape static fields during recurring audits.**
> 2. **No Re-Classification**: All tracked channels are already classified into Space 1 (Direct) or Space 2 (Indirect) in [[00 - Master Competitor Radar]]. **Never re-run classification formulas or re-extract all-time popular videos.**
> 3. **Browser-Only Execution**: Always use active Chrome session on port 9222. Never kill Chrome. No terminal scrapers, no yt-dlp.
>
> **Owner**: Yorky (Technical YouTube Studio Lead)  
> **Cadence**: Bi-weekly pulses, monthly deep-dives, exam-event flash spikes.  
> **Artifact**: `competitor_intelligence/{zone}/{slug}/active_insights.md` & `history/{YYYY-MM-DD}_delta.json`

---

## Phase 0: Pre-Flight & Baseline Retrieval

| Step | Action | Output |
|:---|:---|:---|
| 0.1 | Confirm Chrome CDP is alive on port 9222 (`curl -s http://127.0.0.1:9222/json/version`). | Chrome online |
| 0.2 | Read existing channel dossier in `Yorky Vault/02 - Competitor Intelligence/{zone}/` to load known handle and baseline subscriber/video count. | Baseline state loaded |
| 0.3 | Read previous `active_insights.md` or last `history/*_delta.json` to note last audit date. | Analysis window defined (Date of last audit → Today) |

---

## Phase 1: Dynamic Metrics Pulse (Delta Since Last Audit)

Navigate to `https://www.youtube.com/@{handle}`. Inspect header via browser DOM (no static fields):

| # | Dynamic Metric | Source | Purpose |
|:---|:---|:---|:---|
| 1 | **Subscriber Count** | Channel header | Measure subscriber growth / loss delta ($+\Delta$ subs) |
| 2 | **Total Video Count** | Channel header | Detect long-form upload delta ($+\Delta$ videos) |
| 3 | **Shorts Count** | Shorts tab | Detect Shorts upload delta ($+\Delta$ shorts) |
| 4 | **Last Upload Timestamp** | /videos (Latest sort) | Confirm activity status (Active vs. Dormant) |
| 5 | **Active Cadence** | /videos & /shorts | Calculate current upload frequency (e.g. 2 videos/week) |

---

## Phase 2: Upload Delta Isolation (New Content Only)

Instead of re-analyzing old popular videos from 3 years ago, isolate strictly what was published **since the last audit date**:

1. Navigate to `/videos?view=0&sort=dd` (Latest uploads) and `/shorts` (Latest shorts).
2. Collect uploads published between **[Last Audit Date]** and **[Today]**.
3. **Early Exit Rule**: If **zero new uploads** exist since last audit, log `"No new uploads since [Date] — Channel Dormant"`, update `last_checked` date, and conclude audit. Do not spend time analyzing unchanged channels.
4. If new uploads exist, record for each:
   - Video Title & URL
   - Publish date & duration
   - Current views & Views-to-Subscriber Ratio ($VSR = \text{Views} / \text{Subscribers}$)

---

## Phase 3: Packaging & Visual Data Extraction (Objective Observation)

Extract all packaging, visual, and performance data as it exists, without preconceptions or error-hunting. Record raw evidence first:

1. **Title & Copy Data**:
   - Exact verbatim title, casing, punctuation, and keyword structure.
   - Identified format (e.g. chapter cutoff, timeline urgency, resource sufficiency check).
2. **Visual & Thumbnail Composition**:
   - Primary focal point (text vs. face vs. scorecard graphic vs. book cover).
   - Color hierarchy and contrast (background vs. foreground readability).
   - Facial framing (serious eye contact, candid vs. exaggerated).
3. **0–5 Second Opening Elements**:
   - Exact verbatim on-screen text overlay in the opening frame.
   - Exact verbatim opening spoken line.
   - Presenter setting & physical cues (desk, pacing, whiteboard, notes).
   - Pacing (cuts per second in the first 5 seconds).
4. **Performance Metrics**:
   - Views, publish timestamp, and calculated Views-to-Subscriber Ratio ($VSR = \text{Views} / \text{Subscribers}$).

---

## Phase 4: Pattern Analysis & Conditional Deductions (Flaws or Mistakes, If Any)

> [!IMPORTANT] Guardrail: Do NOT Actively Hunt for Mistakes
> An audit is not a flaw-finding witch hunt. Never presume the creator made an error or force a negative critique. 
> 
> **First analyze all extracted data objectively**. From that data analysis, **deduce** whether there are any possible shortcomings, bottlenecks, or mistakes—**strictly if the evidence warrants it**.

1. **When Content Performs Well ($VSR \ge 1.0\times$) & Positive Audience Response**:
   - Document the winning formula and why it resonated. Do not fabricate flaws where none exist.
2. **When Content Underperforms ($VSR < 0.3\times$) or Audience Shows Friction**:
   - Objectively deduce possible contributing factors based strictly on the data:
     * *Packaging Mismatch*: Did the title promise something the content or thumbnail failed to deliver?
     * *Audience Disconnect*: Did the topic stray from core JEE strategy (e.g. diluting into random vlogs or non-exam topics)?
     * *Audience Friction*: Did comment mining reveal student complaints (e.g. perceived course promotion, unrealistic schedules, or overly dense material)?
3. **Deduction Standard**:
   - If no mistakes are observed, explicitly state: *"Execution clean; no major flaws deduced."*
   - If a shortcoming is deduced from data, articulate it as an objective lesson to avoid.

---

## Phase 5: Actionable Takeaways for Yatharth's Channel

Direct translation for upcoming production:

| Strategy Type | Definition | Example Application |
|:---|:---|:---|
| **The Steal (Adapt / Adopt)** | High-performing format or hook that worked well on their audience | If their "13 Chapters for 200 Marks" hit $1.5\times VSR$, adapt into a 45-second high-yield cutoff Short for `@yatharthsachdeva23`. |
| **The Shield (Avoid)** | A mistake, weak packaging, or viewer complaint they suffered | If their 20-minute video felt like promo spam for a paid course, provide the transparent, free solution. |

---

## Phase 6: 4-Bucket Comment Mining (On New Breakout Uploads)

Navigate to the top-performing new upload, scroll the top 20–30 comments, and mine into four distinct buckets organized by analytical priority:

### 🌟 High-Priority Core Signals (Highest Strategic Value)
1. **Bucket A: Aspirant Pain Points (Primary Focus)**: Real student anxieties, emotional bottlenecks, and prep roadblocks (*"Bhaiya, marks stuck at 120 in Allen mocks"*, *"Backlogs piling up in Organic Chemistry"*). Directly fuels Yatharth's upcoming empathetic hooks.
2. **Bucket B: Topic Requests (Primary Focus)**: Exact, verified content demands directly begged by active viewers (*"Please make a video on how to revise Class 11 in 30 days"*, *"Formula sheet for modern physics please"*). Instantly feeds Subagent 1's content pipeline.

### 🔍 Secondary Creative Signals (Supporting Context)
3. **Bucket C: Creator Appreciation (Positive Resonance)**: Specific elements viewers praise and connect with (*"Thank you for showing realistic 8-hour study instead of fake 16 hours"*, *"Loved the breakdown table at 3:15"*). Reveals what creative formats generate audience loyalty.
4. **Bucket D: Creator Criticisms / Disagreements (Negative Pushback)**: Viewer skepticism, counter-arguments, and flaws exposed by students (*"Cengage is completely unrealistic for 2 months"*, *"Too much promotion for your paid test series"*). Exposes gaps for Yatharth to provide the honest alternative.

---

## Phase 7: Competitor Move & Ecosystem Shift Detection

Check for strategic pivots since last audit:
- Did they launch an owned course, test series, or mentorship app?
- Did they start a new recurring challenge series (e.g. "Winter Arc", "90-Day Challenge")?
- Did they change their collaboration network or bring guest toppers?

---

## Phase 8: Output Generation

1. **Save Delta Snapshot**:
   - Write to `competitor_intelligence/{zone}/{slug}/history/{YYYY-MM-DD}_delta.json`.
2. **Update Living Battle Card**:
   - Prepend date-stamped section in `competitor_intelligence/{zone}/{slug}/active_insights.md`.
3. **Sync Obsidian Vault Dossier**:
   - Update `subscribers`, `last_audit` date, and append the latest delta takeaways in `Yorky Vault/02 - Competitor Intelligence/{Direct,Indirect} Competitors/{Channel Name}.md`.

---

## 🔄 The 6-Month Rolling Drift Rule (Classification Transition Protocol)

Classification in the Master Radar is sticky and protected against temporary seasonal shifts (e.g., festival vlogs or short-term exam result reactions do not trigger reclassification). 

A channel's classification can **ONLY** be modified if a fundamental perspective shift is proven across a **continuous 6-month observation window** (evaluating all delta audit logs recorded over that 6-month period):

| Scenario | 6-Month Observation Criteria | Action & Transition |
|:---|:---|:---|
| **Direct ➔ Indirect** | A Direct Competitor consistently uploads `<50%` pure strategy roadmaps over 6 continuous months, drifting into broad college counseling, campus reviews, or lifestyle vlogs. | Reclassify to Space 2 in [[00 - Master Competitor Radar]]. Move markdown file to `Indirect Competitors/`. |
| **Indirect ➔ Direct** | An Indirect Competitor pivots to `>50%` pure JEE score strategy/roadmaps with zero classroom teaching sustained over 6 continuous months. | Promote to Space 1 in [[00 - Master Competitor Radar]]. Move markdown file to `Direct Competitors/`. |
| **Active ➔ Discarded** | An active competitor publishes zero JEE-relevant content (`<20%` strategy floor) across 6 continuous months, pivots entirely to an unrelated domain (jobs, music, tech), or stays completely dormant with zero uploads for >6 months. | Move to `🗑️ Discarded Channels Log` in [[00 - Master Competitor Radar]]. Move folder to `.archive/wrong_audits/`. |

> [!WARNING] Single Audits Never Trigger Transition
> An agent running a bi-weekly or monthly audit must **NEVER** reclassify a channel based on recent uploads from a single cycle. Transition requires a full 6-month historical trail of delta logs confirming the permanent change.

---

## Appendix: Anti-Hallucination & Efficiency Guardrails

1. **Never re-scrape static bio or college details** — they do not change.
2. **Never re-run classification formulas on routine audits** — Direct vs. Indirect is fixed in Master Radar unless the 6-Month Rolling Drift threshold is reached.
3. **Exact subscriber numbers only** — read live header numbers (e.g., `88K`, `31K`), no approximations.
4. **Zero-Delta Early Exit** — if 0 new uploads since last audit date, record status as stable and move to next channel immediately.
