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

## ⚖️ Workflow Bifurcation: Direct vs. Indirect Competitor Protocol

Tracked channels in [[00 - Master Competitor Radar]] are divided into Space 1 (Direct) and Space 2 (Indirect). While **Phase 0 (Pre-Flight)** and **Phase 1 (Dynamic Metrics Pulse)** are executed identically for all 39 channels, subsequent analytical depth is strictly bifurcated to maximize efficiency and strategic utility:

```
                  [Tracked Channel Audit Initiated]
                                  │
                                  ▼
                  [Phase 0: Pre-Flight & Baseline]
                  [Phase 1: Dynamic Metrics Pulse]
                  [Phase 2: Upload Delta Isolation]
                                  │
          ┌───────────────────────┴───────────────────────┐
          ▼                                               ▼
[SPACE 1: DIRECT COMPETITORS]                  [SPACE 2: INDIRECT COMPETITORS]
(Peer Mentors & Strategy Creators)             (Macro Authorities, Counselors, EdTech)
          │                                               │
          ▼                                               ▼
[Full 9-Phase Comprehensive Audit]             Is the new content directly related
• Full Packaging Teardown (Phases 3 & 4)       to our channel? (e.g. JEE strategy,
• 4-Bucket Comment Mining (Phase 5)            marks roadmaps, study routines)
• Creator Shifts Tracking (Phase 6)                       │
• Full Spoken Transcript & Retention                      ├──► YES: [Branch A — Full Audit]
  Architecture Teardown (Phase 7)                         │    Run Phases 3 to 7 identical
• Actionable Synthesis & Reservoir (Phase 8)              │    to a Direct Competitor.
                                                          │
                                                          └──► NO: [Branch B — Trend Radar]
                                                               • Skip deep transcript & comments.
                                                               • Scan for breakout trends/topics
                                                                 generating high audience love.
                                                               • Log brief 3-line trend signal.
                                                               • Deeper analysis deferred on-demand
                                                                 ONLY if Yatharth decides to adapt.
```

### 1. Direct Competitor Protocol (Space 1 — Comprehensive Head-to-Head Audit)
* **Scope**: Full, deep execution across **all phases (Phase 0 through Phase 9)**.
* **Why**: Direct competitors compete 1-to-1 for the exact same viewer mindset (JEE score roadmaps, daily routines, drop-year recovery, 45s Shorts). We must achieve tactical superiority on hooks, delivery pacing, student pain points, and counter-positioning.
* **Execution Requirements**:
  - Full packaging teardown (visual contrast, exact 0–5s hook text and spoken opening).
  - 4-Bucket comment mining prioritizing Pain Points (Bucket A) and Topic Requests (Bucket B).
  - Complete spoken transcript extraction and retention analysis (Dimensions A, B, and C).
  - Synthesis into The Steal, The Shield, and deposit into [[03 - Production Intelligence Reservoir]].

### 2. Indirect Competitor Protocol (Space 2 — Selective & Trend-Radar Protocol)
* **Scope**: Phase 0 & Phase 1 for all channels. Subsequent depth is strictly contingent on content relevance:
* **Branch A: Content Directly Related to Our Channel (Full Audit)**:
  - When an indirect creator (e.g. Aman Dhattarwal, MathonGo, Arvind Kalia) publishes a video or Short that directly overlaps with our editorial domain—such as a pure JEE score strategy, realistic daily routine, high-yield chapter roadmap, or study system that Yatharth could also post.
  - **Action**: Run the **Full Comprehensive Audit (Phases 3 to 7)** on that specific upload to capture the packaging, comment demands, and spoken transcript blueprints.
* **Branch B: Other / Non-Core Content (High-Level Trend Radar & Brief Logging)**:
  - For broad counseling spreadsheets, multi-hour subject lectures, campus reviews, fest vlogs, or general tech/career videos:
  - **Zero Deep Teardown**: Do **NOT** transcribe multi-hour lectures, parse 30+ comments, or execute deep retention chunking.
  - **High-Level Trend Scan**: Simply scan whether any video/topic is generating massive viral traction ($VSR > 2\times$), breakout buzz, or intense audience appreciation.
  - **Strategic Purpose**: Identify compelling cultural trends, relatable hooks, or high-resonance themes that deviate slightly from our core focus, but which Yatharth could occasionally adapt into a high-reach, relatable video or Short to capture top-of-funnel discovery.
  - **Brief Logging**: Record only a concise 3-line entry in the delta log:
    * *Title & Link*: Video title, URL, and VSR.
    * *Trend Driver*: What is resonating with the audience / why is it blowing up?
    * *Potential Relatable Angle*: How Yatharth could selectively adapt this trend for our channel.
  - **On-Demand Deep Teardown**: Deep transcript extraction and retention breakdown are **deferred**. If and only if Yatharth decides to move forward with producing a video on that specific trend, Yorky revisits that video on demand to execute a deep Phase 7 audit.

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

## Phase 2: Upload Delta Isolation & Prior Audit Trajectory Review

### 1. New Upload Delta Isolation (Since Last Audit)
Instead of re-analyzing old popular videos from 3 years ago, isolate strictly what was published **between [Last Audit Date] and [Today]**:

1. Navigate to `/videos?view=0&sort=dd` (Latest uploads) and `/shorts` (Latest shorts).
2. Collect uploads published since the last audit date.
3. **Early Exit Rule**: If **zero new uploads** exist since last audit, log `"No new uploads since [Date] — Channel Dormant"`, update `last_checked` date, and proceed to the Trajectory Review below.
4. If new uploads exist, record for each:
   - Video Title & URL
   - Publish date & duration
   - Current views & Views-to-Subscriber Ratio ($VSR = \text{Views} / \text{Subscribers}$)
5. **Workflow Routing Check (Bifurcation Trigger)**:
   - **Direct Competitor (Space 1)**: Proceed immediately with full comprehensive execution through Phase 3 to Phase 8.
   - **Indirect Competitor (Space 2)**:
     - *Directly related to our channel (strategy/roadmaps)*: Proceed with full audit (Phases 3 to 8).
     - *Non-core content (lectures, campus fests, counseling lists)*: Execute **Branch B (High-Level Trend Radar)**. Log brief 3-line trend signal and conclude; defer deep teardown until Yatharth chooses to adapt the trend.

---

### 2. Prior Audit Trajectory & Extremities Review (Abnormal Growth vs. Stagnation Flop)
In addition to capturing new uploads, Yorky must track the performance trajectory of the breakout videos analyzed in the **previous audit cycle**:

> [!IMPORTANT] Anti-Hallucination Rule: Title & URL Logging Mandate
> Yorky must **always record the exact Video Title and URL** of previously audited videos in the audit logs—**never rely on date alone**. This guarantees zero ambiguity, prevents agent hallucination, and enables instant direct browser navigation without re-scrolling.

* **Check Baseline Delta**: Re-check views from previous audit count ($X$) to current count ($Y$) across the elapsed 15–30 day interval (pull $X$ from the existing Vault dossier or prior snapshot).
* **Baseline Context Rule (Long-Form vs. Shorts Subscribers)**: When evaluating Extremities on a long-form video, compare its views against **both** total subscriber $VSR$ **and** the channel's established long-form Top-5 / recent baseline. On channels with Shorts-driven subscriber counts (e.g., 470K subs where Top-5 long-form videos are 48K–67K), a 135K long-form upload ($0.29\times$ subscriber VSR) is a **Top-5 Long-Form Breakout**, NOT a flop.
* **Normal Expansion (Standard Shelf-Life)**:
  - If views followed standard YouTube decay (steady plateauing after initial subscriber consumption) $\rightarrow$ Mark as `Normal Expansion / Standard Shelf-Life`. No action needed.
* **The Extremities (When Performance Deviates Dramatically from Expectations)**:
  - Whenever a prior audited video experiences an extreme deviation, Yorky must diagnose the root cause:
  
| Extremity Type | Observed Phenomenon | Diagnostic Mandate (Find the Root Cause) | Reservoir Action |
|:---|:---|:---|:---|
| **Extremity A: Exponential Explosion (Mega-Hit Outlier)** | Video did not plateau; views exploded exponentially far beyond expected range ($VSR$ doubled/tripled into long-tail recommendations). | **Why did it explode?**<br>1. *Evergreen Search Pull*: Did high-intent search terms sustain ongoing traffic?<br>2. *Seasonal Trigger*: Did exam calendar timing (e.g. forms released, 60-day mark) create fresh urgency?<br>3. *Algorithmic Retention*: Did high completion rates trigger broad browse recommendations? | Route the viral trigger into [[03 - Production Intelligence Reservoir\|The Steal Pool]] for Yatharth to adapt. |
| **Extremity B: Catastrophic Flop (Stagnation Outlier)** | Video crashed immediately after the initial subscriber pop; views fell far below the creator's standard baseline ($VSR \ll 0.3\times$). | **Why did it fail so badly?**<br>1. *Bait-and-Switch Falloff*: Did the body fail to deliver on the hook, causing instant 10s viewer drop-off?<br>2. *Audience Fatigue / Rejection*: Did comments roast the advice as repetitive, toxic, or unhelpful?<br>3. *Perishable Angle*: Was the concept outdated or irrelevant to current student concerns? | Route the documented failure mode into [[03 - Production Intelligence Reservoir\|The Shield Pool]] to protect Yatharth from making the same mistake. |

---

### 3. Top-5 All-Time / Popular Benchmark & Velocity Check (Macro Horizon)
In every recurring audit, Yorky must also perform a rapid macro health check by inspecting the creator's `/videos?view=0&sort=p` (Popular sort, limited strictly to the **Top 5 Highest Performing Videos**):

* **Check 1: New Entrant in Top 5 (Mega-Breakout Alert)**:
  - Has any newly published video (from the last 1–3 months) cracked the channel's all-time Top 5?
  - *Strategic Meaning*: If yes, the creator has unlocked a structural viral breakthrough that outperformed years of channel history.
  - *Action*: Flag immediately in the battle card and prioritize for a deep Phase 7 transcript teardown.
* **Check 2: Velocity / Resurgence in Existing Top 5**:
  - Compare view counts of the established Top 5 videos against the last audit ($X \rightarrow Y$).
  - Did any older evergreen video suddenly accelerate ($2\times$ or $3\times$ higher growth than typical mature back-catalog trickle)?
  - *Diagnostic Mandate*: Why did this mature video suddenly resurge? (e.g., YouTube algorithmic recirculation, seasonal exam deadline surge, or high search volume for a specific chapter).
* **If Top-5 is Stable**:
  - If the Top 5 list is unchanged and mature views are ticking up normally, mark as `Top-5 Benchmark Stable` and proceed. Keep this check lean—never audit beyond the Top 5.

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

Navigate to the top-performing new upload and mine comments into four distinct buckets organized by analytical priority:

* **Comment Sampling Rule (Scale-Adaptive Extraction)**:
  * **Small Creators / Low-Volume Videos**: Mine **all available comments** (even if there are only a handful). On smaller channels, genuine students frequently leave specific questions, anxieties, and topic requests with high signal.
  * **Large Creators / High-Volume Videos (1,000+ Comments)**: Do not scrape or read the entire thread. Sample **~50 mixed comments** (combining top-engaged and recent comments) to capture the overall audience pulse and demand without token bloat.

### 🌟 High-Priority Core Signals (Highest Strategic Value)
1. **Bucket A: Aspirant Pain Points (Primary Focus)**: Real student anxieties, emotional bottlenecks, and prep roadblocks (*"Bhaiya, marks stuck at 120 in Allen mocks"*, *"Backlogs piling up in Organic Chemistry"*). Directly fuels Yatharth's upcoming empathetic hooks.
2. **Bucket B: Topic Requests (Primary Focus)**: Exact, verified content demands directly begged by active viewers (*"Please make a video on how to revise Class 11 in 30 days"*, *"Formula sheet for modern physics please"*). Instantly feeds Subagent 1's content pipeline.

### 🔍 Secondary Creative Signals (Supporting Context)
3. **Bucket C: Creator Appreciation (Positive Resonance)**: Specific elements viewers praise and connect with (*"Thank you for showing realistic 8-hour study instead of fake 16 hours"*, *"Loved the breakdown table at 3:15"*). Reveals what creative formats generate audience loyalty.
4. **Bucket D: Creator Criticisms / Disagreements (Negative Pushback)**: Viewer skepticism, counter-arguments, and flaws exposed by students (*"Cengage is completely unrealistic for 2 months"*, *"Too much promotion for your paid test series"*). Exposes gaps for Yatharth to provide the honest alternative.

---

## Phase 6: Competitor Moves & Ecosystem Shift Detection

Check for significant strategic pivots, business model changes, or content shifts since the last audit.

> [!NOTE] Illustrative Scope (Non-Exhaustive)
> The items below are representative examples to guide observation, but detection is **not limited to these alone**. Track any meaningful shift in how the creator operates, monetizes, or positions themselves in the ecosystem.

* **Product & Monetization Pivots (Examples)**:
  - Launching an owned course, test series, mentorship platform, or study app (e.g., *Oxygen Invincible Test Series*, *RankBoost Mentorship*, *selfpadhai.in*).
  - Introducing new affiliate arrangements, brand sponsorships, paid Telegram groups, or merchandise.
* **Content Programming & Series Shifts (Examples)**:
  - Starting or sunsetting recurring challenge formats (e.g., *"Winter Arc"*, *"90-Day Jan Attempt Roadmap"*, *"Score Booster Challenge"*).
  - Sudden format experiments (e.g., pivoting to livestreams, podcasts, reaction videos, or study-with-me marathons).
* **Network, Authority & Collaboration Changes (Examples)**:
  - Bringing new guest educators, coaching faculty, or national toppers (e.g., HC Verma podcast, AIR 1 interviews).
  - Joining or leaving creator collectives, coaching tie-ups (e.g., PW, Unacademy partnerships), or agency networks.
* **Audience & Funnel Redirection (Examples)**:
  - Pushing aggressive off-platform funnels (e.g., WhatsApp channels, pinned Google Forms, Discord servers).
  - Any other notable strategic move that signals a shift in the creator's operational direction.

---

## Phase 7: Full Transcript Extraction & Retention Architecture (Beyond the Hook)

> [!IMPORTANT] The Retention Philosophy: The Hook Attracts, The Transcript Retains
> In Phases 3 & 4, we analyzed the click packaging and the opening 0–5 second hook (the "advertisement" that drives CTR). 
> 
> However, **viewer retention, watch time, and subscriber loyalty are determined entirely by the substance of the whole video**. If the advice is superficial, inaccurate, or unstructured, the viewer drops off immediately regardless of how viral the hook was. 
> 
> In Phase 7, we fetch the **full spoken transcript** of the breakout video/Short and analyze its retention architecture and value delivery.

### 1. Transcript Retrieval Protocol
- Open the breakout video/Short via browser CDP.
- Open YouTube's built-in transcript drawer (`...` ➔ *Show transcript*) or extract CC subtitles.
- Extract the complete timestamped spoken text into the audit record.

### 2. The Three Core Dimensions of Transcript Analysis
Every transcript is audited across three essential dimensions:

#### Dimension A: Factuality, Depth & Value Substance (Are they actually telling something good?)
1. **Core Recommendation / Framework**: What exact study technique, chapter list, question target, or routine is the creator recommending?
2. **Substance vs. Fluff Ratio**: Is the advice concrete, mathematical, and actionable (e.g., *"Solve 45 questions of 2021–2024 Mains PYQs in 90-minute blocks"*), or is it generic motivational filler (*"Believe in yourself and work hard"* )?
3. **Accuracy & Realism Check**: Is the advice factually sound for JEE, or is it setting students up for failure (e.g. promoting 18-hour impossible timetables or claiming 200+ in 10 days from zero)?

#### Dimension B: Narrative Pacing & Retention Architecture (How do they keep viewers watching?)
1. **The Bridge (Seconds 5 to 15)**: How smoothly does the creator transition from the shock hook into the core thesis without losing momentum?
2. **Information Chunking & Pattern Interrupts**: How is the body divided? Does the creator use numbered steps, visual resets, or change vocal inflection every 15–20 seconds to prevent cognitive fatigue?
3. **The Payoff / Climax**: Does the video actually deliver on the promise made in the title and hook, or is the payoff withheld/anticlimactic?
4. **Retention Anchors vs. Retention Leaks**:
   - **Retention Anchors (What kept them)**: Transparent personal anecdotes, clean structured lists, counter-intuitive reality checks.
   - **Retention Leaks (Where they drop off)**: Rambling tangents, sudden mid-video sponsorship plugs, repetitive restatements.

#### Dimension C: Yatharth Persona & Perspective Alignment (The Q&A Protocol)
> [!IMPORTANT] Absolute Persona Primacy: External Advice Never Overrides Yatharth
> Competitor videos often contain strong opinions, study timetables, or resource recommendations. Yorky must **never adopt competitor opinions blindly** or contradict Yatharth's established philosophy. All transcript intelligence is benchmarked against Yatharth's worldview via the dedicated space: **[[04 - Q&A with Yatharth]]**.

During transcript analysis, Yorky handles topics through two distinct protocols:
* **Case 1: Yatharth's Stance is Already Known**:
  - Check Yatharth's master knowledge base in [[🧠 Yatharth Persona & Decision Scenarios]] (and [[🎭 Channel Persona & Bhaiya DNA]]).
  - Evaluate whether the competitor offers a genuinely new angle, empirical proof, or unique phrasing that could improve or expand Yatharth's stance.
  - *Action*: If a compelling update is identified, Yorky logs a **Stance Update Proposal** in `[[04 - Q&A with Yatharth]]`. If not, keep Yatharth's stance unchanged (no Q&A row needed).
* **Case 2: Yatharth's Stance is Unknown / Unrecorded**:
  - If the competitor presents advice on a topic where Yatharth's personal opinion is not yet logged, Yorky **never invents or assumes** Yatharth's take.
  - *Action*: Yorky extracts the competitor's core thesis and logs a **Stance Clarification Query** in `[[04 - Q&A with Yatharth]]` for Yatharth to answer asynchronously in his free time.
  - *(Note: Logging to `04 - Q&A with Yatharth` is **conditional** — only add entries when a transcript actually surfaces a Case 1 or Case 2 dilemma; do not force empty or artificial Q&A rows.)*
* **The Final Verdict Rule**:
  - `[APPROVED]`: Angle is verified and moves to the Steal Pool in `[[03 - Production Intelligence Reservoir]]`.
  - `[MODIFIED]`: Yatharth provides his nuanced take, which guides future scripting.
  - `[REJECTED]`: Angle is dropped completely or converted into a counter-narrative for the Shield Pool.

---

## Phase 8: Actionable Intelligence Synthesis & Subagent Execution Loop

This is where competitor intelligence translates directly into views and subscribers for Yatharth's channel (`@yatharthsachdeva23`). Synthesize findings from Phases 1–7 (Hook + Substance + Audience Reaction) into immediate deliverables:

### 1. The Strategy Synthesis Matrix
| Output Type | Input Source | Concrete Extraction Rule | Example from Audit |
|:---|:---|:---|:---|
| **The Steal (Adapt & Adopt)** | Phase 3 (Hooks) + Phase 7 (Transcript Substance) | Take the winning hook structure AND the best transcript delivery format, adapting it with Yatharth's authentic DTU IT perspective. | *Competitor's "13 Chapters for 200 Marks" ($1.5\times VSR$) ➔ Adapt into "The 10 High-Yield Chapters That Actually Clear Jan Mains Cutoff" using their clean chunking format.* |
| **The Shield (Avoid & Counter)** | Phase 4 (Deductions) + Phase 5 (Criticisms) + Phase 7 (Retention Leaks) | Isolate student complaints, fluff in transcripts, or competitor blind spots. Formulate an honest counter-narrative that builds authority. | *Students roasted competitor's "17-Hour Daily Study Plan" as toxic and fake ➔ Yatharth produces "The Honest 7-Hour Schedule for Droppers (Zero Burnout)".* |
| **The Demand Capture** | Phase 5 (Bucket B: Topic Requests + Bucket A: Pain Points) | Extract the #1 repeatedly begged question in the comments. Since the competitor ignored it, Yatharth answers it directly. | *20+ comments asked "How to revise Class 11 while studying Class 12" ➔ Produce an immediate 45-second actionable roadmap Short.* |

### 2. Deposit into the Central Production Intelligence Reservoir
> [!IMPORTANT] Architectural Decoupling: Zero Direct Subagent Push
> Under NO circumstances does a competitor audit push data directly into the 11-subagent pipeline or trigger subagents during an audit run. Competitor surveillance and content production operate on completely independent schedules.

Instead of a real-time push, Yorky deposits the synthesized findings into the **dedicated common workspace**:
📁 **[[03 - Production Intelligence Reservoir]]** (`Yorky Vault/02 - Competitor Intelligence/03 - Production Intelligence Reservoir.md`).

The audit appends findings to three dedicated sections in the Reservoir:
1. **The Demand Pool (Section 1)**: Appends new verified student topic requests and pain points mined from Bucket A & B.
2. **The Steal Pool (Section 2 & 3)**: Appends verified winning hook copy, 0–5s visual overlays, and transcript retention blueprints ($VSR > 1.2\times$).
3. **The Shield Pool (Section 4)**: Appends documented competitor pitfalls, toxic timetable claims, or audience friction points to guard against.

### 3. Future Production Consumption by Subagent 1 (Async Pull Model)
When the 11-Subagent Production Pipeline is invoked in the future on its own production schedule:
- **Subagent 1 (Content Planner)** independently opens [[03 - Production Intelligence Reservoir]] to inspect the highest-priority topic demands and proven hook templates.
- **Subagent 2 (Script Writer)** pulls transcript pacing blueprints and student pain vocabularies directly from the Reservoir.
- **No Direct Connection**: The Reservoir serves as the permanent, accessible buffer connecting surveillance intelligence with creative production.

---

## Phase 9: Output Generation & Multi-Tier Storage Architecture

Every completed audit strictly routes its findings into three dedicated storage tiers:

### 1. Dedicated Channel-Specific Forensic Space (Per-Channel File System)
Each tracked competitor owns a permanent isolated directory: `competitor_intelligence/{zone}/{slug}/`:
* **Raw JSON Snapshot**: Save full machine-readable delta to `competitor_intelligence/{zone}/{slug}/history/{YYYY-MM-DD}_delta.json`.
* **Living Battle Card**: Prepend a date-stamped tactical summary to `competitor_intelligence/{zone}/{slug}/active_insights.md` documenting new uploads, views, $VSR$, hook formulas, and comment signals specific to that channel.

### 2. Dedicated Channel-Specific Vault Dossier (Obsidian Knowledge Base)
Each competitor has its individual markdown profile in `Yorky Vault/02 - Competitor Intelligence/{Direct Competitors,Indirect Competitors}/{Channel Name}.md`:
* Update frontmatter `subscribers`, `updated` date, and current upload counts.
* Prepend the latest audit takeaways, packaging observations, and top-5 trajectory checks directly into that competitor's dedicated note.

### 3. Decoupled Shared Intelligence Buffers (Cross-Channel Aggregation)
* **Production Pipeline Buffer**: Vetted topic demands (Bucket B), winning 0–5s hooks, transcript pacing blueprints, and competitor pitfalls are deposited into **[[03 - Production Intelligence Reservoir]]** for future production batches.
* **Persona & Editorial Buffer**: Any unresolved stance dilemma where Yatharth's perspective is needed is logged into **[[04 - Q&A with Yatharth]]** for asynchronous review.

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
