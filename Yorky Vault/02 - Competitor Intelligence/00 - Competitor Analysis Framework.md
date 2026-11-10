# Competitor Analysis Framework: Recurring Batch Protocol

> **Purpose**: Standardized, repeatable process for auditing JEE competitor channels at fixed intervals. Captures what changed, what worked, what failed, and what we can adopt or avoid. Separate tracks for Direct Competitors (pure JEE strategy/guidance) and Indirect Competitors (counseling, exam analytics, broad mentors with diluted JEE content).
>
> **Owner**: Yorky (Technical YouTube Studio Lead)
> **Cadence**: Every 2–4 weeks per channel (aligned with exam calendar: pre-Mains, post-Mains, pre-Advanced, post-Advanced, board season, drop-season)
> **Artifact**: `competitor_intelligence/{zone}/{slug}/active_insights.md` — living battle card, updated in place (never overwritten, always date-stamped at top)
> **Rule**: Never kill Chrome. Browser-only extraction. No terminal scraping, no yt-dlp, no Python scripts for channel audits.

---

## Phase 0: Pre-Flight (Before Opening Browser)

| Step | Action | Output |
|------|--------|--------|
| 0.1 | Confirm Chrome CDP is alive on port 9222 (`curl -s http://127.0.0.1:9222/json/version`). If down, launch via `./start_chrome_cdp.sh`. | Chrome online |
| 0.2 | Verify the channel is still active/compete-worthy (not discarded, not teaching-only). Check Master Radar classification. | Channel confirmed in scope |
| 0.3 | Read the previous `active_insights.md` (if exists) — capture prior hooks, flaws, subscriber count, last upload date as baseline. | Baseline state recorded |
| 0.4 | Read the vault dossier (if exists) — confirm handle, owner, college verification. | Dossier cross-checked |
| 0.5 | Decide analysis window: "Last N uploads" or "Since date YYYY-MM-DD" (date of last audit). | Window defined |

---

## Phase 1: Channel Health & Metadata (Direct & Indirect — Same)

Navigate to `https://www.youtube.com/@{handle}` and extract via browser inspection (NOT page source scraping — use visible DOM text).

| # | Data Point | Source | Notes |
|---|-----------|--------|-------|
| 1 | Subscriber count (exact from header) | Channel home | Record exact number |
| 2 | Total video count | Channel home | Record exact number |
| 3 | Shorts count | Shorts tab | Record exact number |
| 4 | Creation / joined date | About tab | 'UNAVAILABLE' if no About tab |
| 5 | Owner name + college | About tab + web search | Cross-verify via LinkedIn |
| 6 | Last upload date | /videos tab (Latest sort) | Relative date from YouTube |
| 7 | Upload cadence | /videos tab | Videos/day or videos/week estimate |
| 8 | Channel description / about text | About tab | Copy verbatim |
| 9 | Community tab activity | /posts tab | Posts in last 30 days |
| 10 | Playlists | /playlists tab | Count + themes |

**Change detection**: Compare vs. previous audit. Record delta (subs gained/lost, videos added, cadence shift).

---

## Phase 2: Content Classification (Direct vs. Indirect — Different Rules)

### Direct Competitor Classification Rule
> A channel is **Direct** if >50% of its recent uploads (last 10–15 videos) are pure JEE strategy/guidance/roadmaps/mark-targets/drop-year plans, AND contains **zero subject teaching** (no concept lectures, no chapter-wise problem solving, no subject-specific one-shots).

### Indirect Competitor Classification Rule
> A channel is **Indirect** if 20–49% of recent uploads are JEE strategy/guidance, OR if it contains some teaching but is JEE-adjacent (counseling, JoSAA, college reviews, exam analytics), OR if JEE strategy is mixed with vlogs/lifestyle/motivation below the Direct threshold.

### Not a Competitor (Discard)
> 0–19% JEE strategy, OR pure subject teaching (>50% teaching), OR unrelated domain (NEET, UPSC, placement, entertainment), OR inactive/dormant (>6 months no upload).

**Action**: Extract top 5 videos + top 5 shorts from Popular shelf. Classify each as Strategy / Indirect / Teaching / Vlog-Other. Compute percentages.

---

## Phase 3: Hook Analysis (Direct & Indirect — Different Focus)

### For Direct Competitors: Hook Taxonomy
Extract from top 5 videos + top 5 shorts titles:

| Hook Type | Example | View Multiplier vs. Subs | Repeatable? |
|-----------|---------|--------------------------|-------------|
| Loss aversion / Mistake warning | "5 JEE MISTAKES You'll Do" | | Yes/No |
| Brutally honest reality check | "JEE ROADMAP Brutally Honest" | | Yes/No |
| Material rationalization | "Only Material I Solved" | | Yes/No |
| Timeline urgency | "Last 60 Days Roadmap" | | Yes/No |
| Authority guest / topper interview | "HC Verma Podcast" | | Yes/No |
| "Exposed" / controversy framing | "M*nzil Series Exposed" | | Yes/No |
| Chapter/tier ranking | "Ranking JEE Physics Chapters" | | Yes/No |
| Outcome hook | "AIR Under 1000" | | Yes/No |
| Numbered list | "3 Things", "5 Steps" | | Yes/No |
| Personal story / journey | "My JEE Journey" | | Yes/No |
| Solution hook | "Here's How I FIXED IT" | | Yes/No |
| Urgency hook | "Do THIS in Last X Days" | | Yes/No |

**For each hook**: Note view count, subscriber multiplier (views/subs), whether it's a repeatable format (used 2+ times).

### For Indirect Competitors: Hook Taxonomy (JEE-Adjacent Only)
Same taxonomy, but only for JEE-strategy portion of content. Also capture:
- Counseling hooks (JoSAA, CSAB, branch selection, cutoffs)
- College review hooks (IIT life, campus tour, placement packages)
- Exam analytics hooks (marks vs percentile, shift analysis)
- Motivational hooks (drop year comeback, average student to IIT)

---

## Phase 4: Flaws & Gaps (Direct & Indirect — Same Structure)

Extract from the channel's recent content and channel page:

| Category | What to Look For | Example |
|----------|-----------------|---------|
| Upload consistency | Long gaps, burst-then-silent, irregular schedule | "7–12 month gaps" |
| Shorts presence | Zero shorts, under 5 shorts, low shorts views | "Only 1 short" |
| Production quality | Thumbnail standardization, audio, editing | "No thumbnail standard" |
| Community engagement | Posts, polls, replies to comments | "No community posts" |
| Metadata sparsity | Missing dates, missing view counts, missing descriptions | "All shorts lack dates" |
| Content dilution | Vlogs/lifestyle/teaching mixed into JEE strategy | "Kota vlog dilutes strategy" |
| Monetization clarity | No clear funnel, no affiliate, no course | "No monetization visible" |
| Audience targeting | Unclear who the video is for (freshers vs droppers vs rankers) | "Mixed audience" |

---

## Phase 5: Lessons for Our Scripts (Direct vs. Indirect — Different Application)

### For Direct Competitors: Adopt / Adapt / Avoid

| What They Do | Our Action | Why |
|-------------|-----------|-----|
| Hook that works (e.g., "Only Material I Solved") | ADAPT — use minimalist material framing | High view multiplier on small channel |
| Repeatable format (e.g., "This is EASY" 4+ times) | ADOPT — systematize into template | Proven repeatable |
| Topper interview / authority guest | ADOPT — feature DTU/NIT toppers | Outperforms solo talks |
| "Exposed" framing on rivals | AVOID — controversy risks brand safety | Not our positioning |
| Loss-aversion mistake hook | ADAPT — "Mistakes that Ruined Prep" | Converts well for average students |

### For Indirect Competitors: Monitor / Extract / Ignore

| What They Do | Our Action | Why |
|-------------|-----------|-----|
| Counseling hooks (JoSAA, cutoffs) | MONITOR — track their counseling timing | Reveals exam-calendar content gaps we can fill |
| College review / placement content | EXTRACT — college selection is JEE-adjacent demand | Aspirants care about post-JEE outcomes |
| Exam analytics (marks vs percentile) | MONITOR — data-driven content performs well | High-intent search traffic |
| Teaching content (>20%) | IGNORE — zero-teaching rule for us | Not our genre |
| Vlog/lifestyle dilution | IGNORE — not our brand | Weakens JEE positioning |

---

## Phase 6: Comment & Reaction Sampling (Direct & Indirect — Same)

Open 2–3 top-performing recent videos (not all — sample). Navigate to video page, scroll comments, extract:

| Data Point | How to Extract | Notes |
|-----------|---------------|-------|
| Top comment themes | Read first 20–30 comments | What are aspirants asking? |
| Complaint patterns | Look for "but", "however", "confused" | Pain points |
| Request patterns | "Make video on X", "Please cover Y" | Content demand |
| Praise patterns | "Helped me", "Best video" | What resonates |
| Question patterns | "What about X?", "Is Y enough?" | Information gaps |

**Record**: Video title, URL, comment count, top 3 comment themes, top 2 requests, top 1 complaint.

---

## Phase 7: Competitor Move Detection (Since Last Audit)

Compare current state vs. previous `active_insights.md`:

| Change Type | What to Check | Significance |
|-------------|--------------|--------------|
| New hook format | New title pattern not seen before | Potential trend |
| Upload cadence change | More/less frequent than before | Strategy shift |
| Content mix shift | More teaching, more vlogs, more strategy | Reclassification risk |
| New series launched | Recurring title format (e.g., "X Days Challenge") | Template worth copying |
| Monetization launch | New affiliate, course, membership | Business model shift |
| Collab pattern change | New partners, network shifts | Audience cross-pollination |
| Subscriber spike | Sudden gain/loss | Viral video or controversy |

---

## Phase 8: Output — Update `active_insights.md`

**File path**: `competitor_intelligence/{zone}/{slug}/active_insights.md`

**Required sections**:
1. Classification (Direct/Indirect/Not-a-Competitor) + rationale
2. Channel health delta (subs, videos, cadence vs. last audit)
3. Hooks that work (with view counts, multipliers, repeatable flag)
4. Flaws / gaps
5. Lessons for our scripts (Adopt / Adapt / Avoid table)
6. Comment/reaction insights (if sampled)
7. Competitor moves since last audit
8. Last updated date (ISO format)

**Formatting rules**:
- Single pipe `| ` delimiters in tables
- Escaped wikilinks: `[[Channel Name\|Open Dossier]]`
- No blank lines in tables
- Date-stamped header: `*Living battle card — updated YYYY-MM-DD*`
- No approximations — exact counts only

---

## Phase 9: Post-Audit Sync (Obsidian Vault)

After updating `active_insights.md`:

| Step | Action |
|------|--------|
| 9.1 | If vault dossier exists for channel, sync classification + subscriber count + last audit date |
| 9.2 | If no vault dossier exists AND channel is active competitor, create dossier in `Yorky Vault/02 - Competitor Intelligence/{Direct,Indirect} Competitors/{Name}.md` |
| 9.3 | Update `00 - Master Competitor Radar.md` table row (handle, subs, last audit, strategic advantage) if changed |
| 9.4 | If classification changed (Direct↔Indirect or discarded), move channel row between tables and update header counts |
| 9.5 | If discarded, move JSON to `.archive/wrong_audits/` and add to Discarded Channels Log |

---

## Appendix A: Channel-Specific Execution Checklist

**Direct Competitors (sample list)**:
- [ ] RankBoost Shubham Kumar Sah (@RanKBoosTsShubhamKumar) — Direct
- [ ] Being IITian (@BeingIITian) — Direct (reclassified)
- [ ] JEE Guide for Average Students (@JeeGuideforAverageStudents) — Direct
- [ ] JEEcompassPKB (@JEEcompassPKB) — Direct
- [ ] IITian Bros (@IITianBros) — Direct

**Indirect Competitors (sample list)**:
- [ ] Nishant Jindal (@realnishantjindal) — Indirect
- [ ] Pathshala by Nova (@PathshalaByNova) — Indirect
- [ ] We Won Academy (@WeWonAcademy) — Indirect
- [ ] Snehit Mishra (@snehitmishra) — Indirect
- [ ] MathonGo (@mathongo) — Indirect

---

## Appendix B: Anti-Hallucination Rules

1. **Never pad arrays** — if channel has 3 shorts, record exactly 3
2. **Never duplicate titles** — each video/short listed once
3. **Use 'UNAVAILABLE'** for missing data, never 'TBD'/'N/A'/'unknown'
4. **Record exact subscriber counts** — no approximations like '15K+'
5. **Verify JSON exists on disk** before marking audit complete
6. **Browser-only** — `browser_navigate`, `browser_console`, `browser_snapshot`, `search_web`. No terminal, no Python, no yt-dlp for channel audits.

---

## Appendix C: Frequency Guide by Exam Calendar

| Period | Cadence | Focus |
|--------|---------|-------|
| Pre-Mains (Oct–Dec) | Weekly | Roadmap hooks, attempt strategies, last-month plans |
| Mains (Jan–Apr) | Bi-weekly | Paper analysis, cutoffs, marks vs percentile |
| Post-Mains (Apr–May) | Monthly | Advanced prep, drop-year content, counseling |
| Pre-Advanced (May–Jun) | Weekly | Advanced strategy, rank predictions, last-days plans |
| Board season (Feb–Mar) | Monthly | Board + JEE balance, school critique |
| Drop season (Jun–Aug) | Weekly | Dropper roadmaps, comeback plans, restart content |
