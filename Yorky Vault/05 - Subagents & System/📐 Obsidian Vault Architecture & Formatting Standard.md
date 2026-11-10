---
tags: [obsidian, vault_architecture, formatting_standard, rules, subagents]
created: 2026-11-05
updated: 2026-11-05
---

# 📐 Obsidian Vault Architecture & Formatting Standard

> **Connected System Hubs**: [[00 - Master Competitor Radar]] • [[🤖 Subagent Delegation Protocol]] • [[⚙️ Active Skills Architecture]] • [[🧠 Yorky Auto-Learning Protocol]]

> [!IMPORTANT] Mandatory Formatting Standard for Yorky & Subagents
> This document defines the exact structural, syntactical, and organizational rules for reading, creating, and modifying files inside `Yorky Vault/`.
> Failure to follow these rules corrupts Obsidian graph view, breaks Markdown table rendering, and introduces duplicate or displaced files.

---

## 🏛️ 1. Two-Tier System Architecture

| Tier | Directory | Purpose | File Types |
| :--- | :--- | :--- | :--- |
| **Data Engine Layer** | `competitor_intelligence/` | Raw JSON telemetry, dated snapshots, machine parsers | `.json`, `active_insights.md` |
| **Knowledge Vault Layer** | `Yorky Vault/` | Human-readable dossiers, strategy hubs, interlinked graph | `.md` with YAML frontmatter |

* **Rule**: Never dump raw 30KB JSON files inside `Yorky Vault/`.
* **Rule**: Master Competitor Radar lives strictly in **one place**:  
  `Yorky Vault/02 - Competitor Intelligence/00 - Master Competitor Radar.md`.  
  *(Do NOT maintain or create any duplicate `competitor_intelligence/00_MASTER_COMPETITOR_RADAR.md`).*

---

## 📊 2. Master Competitor Radar Markdown Table Rules

Markdown table parsers are extremely sensitive to delimiter syntax. Follow these exact rules:

### A. Single Pipe Delimiter Only
* **CORRECT**: Every row must start with `| ` and end with ` |`.
  ```markdown
  | **Channel Name** | `@handle` | College / Profile | `100K subscribers` | 2026-11-05 | Strategic Advantage | [[Channel Name\|Open Dossier]] |
  ```
* ❌ **WRONG**: Never use double pipes (`||`) or triple pipes (`|||`):
  ```markdown
  || **Channel Name** | `@handle` | ...  <-- WRONG! Breaks table parsing.
  ```

### B. Escaped Wikilink Pipes in Tables (`\|`)
* In Markdown, the pipe character `|` is a table column separator.
* If you write `[[Channel Name|Open Dossier]]`, the parser interprets `|` as a column split, turning a 7-column table into an 8-column table with a broken layout.
* **CORRECT**: Always escape the wikilink pipe with a single backslash:
  ```markdown
  [[Channel Name\|Open Dossier]]
  ```
* ❌ **WRONG**:
  * `[[Channel Name|Open Dossier]]` *(unescaped: creates an extra column)*
  * `[[Channel Name\\|Open Dossier]]` *(over-escaped: renders visible backslashes in Obsidian)*
  * `[[Channel Name\\\\|Open Dossier]]` *(corrupted escape drift)*

### C. Strict 7-Column Structure
Both Space 1 and Space 2 tables must have exactly 7 columns:
1. `Channel Name` (bolded: `**Name**`)
2. `Handle` (code-formatted: `` `@handle` ``)
3. `College / Profile` or `College / Authority`
4. `Subscribers` (code-formatted: `` `100K subscribers` ``)
5. `Last Audit` (`YYYY-MM-DD`)
6. `Strategic Advantage` (concise 1–2 sentence summary)
7. `Dossier Link` (`[[Channel Name\|Open Dossier]]`)

### D. Pipeline & Queue Hygiene
* The `## ⏳ Pipeline / Candidate Channels to Audit` table is **only for pending candidate channels**.
* When a channel is audited and moved to Space 1, Space 2, or Discarded:
  * **Delete its row from Pipeline**.
  * Never mark rows as `"Already Active"` or `"Already Discarded"` inside the Pipeline table.
* Channels that are excluded (e.g. teaching platforms, UPSC channels) belong in `## 🗑️ Discarded Channels Log`, not in Pipeline.

---

## 🗂️ 3. Folder Placement & Dossier Hygiene

### A. Folder Mapping
* **Direct Competitors** (>50% pure JEE strategy, 0% teaching) →  
  `Yorky Vault/02 - Competitor Intelligence/Direct Competitors/{Channel Name}.md`
* **Indirect Competitors** (20–40% strategy, counseling, material reviews, exam analytics) →  
  `Yorky Vault/02 - Competitor Intelligence/Indirect Competitors/{Channel Name}.md`
* **Discarded Channels** (0% strategy, vlogging, teaching platforms, wrong exam) →  
  Log in `## 🗑️ Discarded Channels Log` in the Master Radar. No active dossier in Direct or Indirect.

### B. Reclassification Hygiene
When a channel is reclassified (e.g., from Direct to Indirect):
1. **Move the `.md` file** between the folders using standard file move (`shutil.move` / `mv`).
2. **Never leave orphan duplicate files** in the previous folder.
3. Update the YAML `tags:` field to reflect the new classification.

---

## 📝 4. Dossier Frontmatter (YAML) Standard

Every competitor dossier in `Yorky Vault/02 - Competitor Intelligence/` must start with valid YAML frontmatter:

```markdown
---
tags: [competitor, direct_competitor, jee_ecosystem]
channel_name: "Channel Name"
handle: "@handle"
subscribers: "100K subscribers"
college: "College / Pedigree"
status: active
updated: YYYY-MM-DD
---

# 🎯 Competitor Dossier: Channel Name

> **Parent Hub**: [[00 - Master Competitor Radar]]
> **Classification**: **Direct Competitor** | **Handle**: `@handle` | **Audience**: `100K subscribers` | **Pedigree**: `College / Pedigree`

---

## Strategic Advantage
...

## Strategic Disadvantage
...

## Top 5 Videos (by views)
...

## Top 5 Shorts (by views)
...

## Winning Hooks to Borrow
...

## Flaws to Avoid
...
```

* For Indirect Competitors, use `tags: [competitor, indirect_competitor, jee_ecosystem]`.
* Always include `jee_ecosystem` to preserve graph network clustering.

---

## ⚡ 5. Summary Quick Reference for Yorky

1. **Before writing to Master Radar**: Run `read_file` to get the fresh content.
2. **Writing a row**: Use single `| `, exactly 7 columns, and `[[Dossier\|Open Dossier]]`.
3. **Writing a dossier**: Save to `Direct Competitors/` or `Indirect Competitors/` matching the classification.
4. **Header counts**: Keep counts synchronized with actual rows:
   `> **Total Active Competitors Tracked**: **{Total} Channels Audited** (**{Direct} Direct**, **{Indirect} Indirect**), **{Discarded} Not a Competitor / Discarded (archived)**, **{Queue} Channels in Queue**.`
