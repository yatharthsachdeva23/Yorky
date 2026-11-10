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

## Phase 5: 4-Bucket Comment Mining (On New Breakout Uploads)

Navigate to the top-performing new upload, scroll the top 20–30 comments, and mine into four distinct buckets organized by analytical priority:

### 🌟 High-Priority Core Signals (Highest Strategic Value)
1. **Bucket A: Aspirant Pain Points (Primary Focus)**: Real student anxieties, emotional bottlenecks, and prep roadblocks (*"Bhaiya, marks stuck at 120 in Allen mocks"*, *"Backlogs piling up in Organic Chemistry"*). Directly fuels Yatharth's upcoming empathetic hooks.
2. **Bucket B: Topic Requests (Primary Focus)**: Exact, verified content demands directly begged by active viewers (*"Please make a video on how to revise Class 11 in 30 days"*, *"Formula sheet for modern physics please"*). Instantly feeds Subagent 1's content pipeline.

### 🔍 Secondary Creative Signals (Supporting Context)
3. **Bucket C: Creator Appreciation (Positive Resonance)**: Specific elements viewers praise and connect with (*"Thank you for showing realistic 8-hour study instead of fake 16 hours"*, *"Loved the breakdown table at 3:15"*). Reveals what creative formats generate audience loyalty.
4. **Bucket D: Creator Criticisms / Disagreements (Negative Pushback)**: Viewer skepticism, counter-arguments, and flaws exposed by students (*"Cengage is completely unrealistic for 2 months"*, *"Too much promotion for your paid test series"*). Exposes gaps for Yatharth to provide the honest alternative.

---

## Phase 6: Competitor Moves & Ecosystem Shift Detection

Check for strategic pivots since the last audit:
- Did they launch an owned course, test series, or mentorship app (e.g. OITS, RankBoost mentorship)?
- Did they start a new recurring challenge series (e.g. "Winter Arc", "90-Day Challenge")?
- Did they shift collaboration networks or bring guest authority toppers?

---

## Phase 7: Actionable Intelligence Synthesis & Subagent Execution Loop

This is where competitor intelligence translates directly into views and subscribers for Yatharth's channel (`@yatharthsachdeva23`). Synthesize findings from Phases 1–6 into immediate deliverables:

### 1. The Strategy Synthesis Matrix
| Output Type | Input Source | Concrete Extraction Rule | Example from Audit |
|:---|:---|:---|:---|
| **The Steal (Adapt & Adopt)** | Phase 3 (Winning Hooks) + Phase 4 (Patterns) | Take the core high-retention structural format ($VSR > 1.2\times$) and adapt it with Yatharth's authentic DTU IT perspective. | *Competitor's "13 Chapters for 200 Marks" ($1.5\times VSR$) ➔ Adapt into "The 10 High-Yield Chapters That Actually Clear Jan Mains Cutoff".* |
| **The Shield (Avoid & Counter)** | Phase 4 (Deductions) + Phase 5 (Bucket D: Criticisms) | Isolate student complaints or competitor blind spots. Formulate an honest counter-narrative that builds authority. | *Students roasted competitor's "17-Hour Daily Study Plan" as toxic and fake ➔ Yatharth produces "The Honest 7-Hour Schedule for Droppers (Zero Burnout)".* |
| **The Demand Capture** | Phase 5 (Bucket B: Topic Requests + Bucket A: Pain Points) | Extract the #1 repeatedly begged question in the comments. Since the competitor ignored it, Yatharth answers it directly. | *20+ comments asked "How to revise Class 11 while studying Class 12" ➔ Produce an immediate 45-second actionable roadmap Short.* |

### 2. The 11-Subagent Handoff Protocol
Once the synthesis is complete, the intelligence is passed directly into Yatharth's production pipeline:
* **Handoff to Subagent 1 (Content Planner)**:
  - Deliver 3 prioritized Shorts concepts based on Bucket A (Pain Points) and Bucket B (Topic Requests).
  - Deliver target exam angle (e.g. January Attempt urgency, high-yield physics).
* **Handoff to Subagent 2 (Script Writer)**:
  - Deliver tested 0–5s hook formula (verbatim text overlay pattern + opening sentence structure).
  - Inject the student's exact vocabulary mined from the comments to maximize psychological resonance.
* **Handoff to Subagent 4 (Thumbnail & Visual Designer)**:
  - Deliver thumbnail composition blueprint (high contrast, proof elements, scorecard framing).

### 3. The Closed-Loop Validation Engine
The intelligence cycle is not finished when the audit is saved. It forms an ongoing closed-loop:
1. **Action Trigger**: Subagents produce and publish the counter-video or adapted Short.
2. **Performance Benchmarking**: In the next bi-weekly pulse, track Yatharth's Short performance vs. the competitor's original video.
3. **Loop Closure**: If Yatharth's Short achieves higher retention / view multiplier, the hook formula is permanently cataloged in `PROVEN_HOOK_TEMPLATES.md`. If it underperforms, the deduction is refined in Yorky's Auto-Learning Protocol.

---

## Phase 8: Output Generation & Living Battle Card Update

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
