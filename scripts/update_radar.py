import re

rule_insertion = """> **Unrelated Channel Discard Rule**: If any candidate channel is evaluated and is neither a Direct Competitor (JEE strategy, marks roadmaps, drop-year turnarounds, peer mentors) nor an Indirect Competitor (official counseling, exam analytics, broad college roadmaps), IMMEDIATELY DISCARD IT into `.archive/wrong_audits/` (or reject and purge). Never pollute the active radar or dossiers with non-competitors.
"""

new_pipeline = """## ⏳ Pipeline / Candidate Channels to Audit (Target Universe Expansion)
*Vetted candidate channels queued for browser audit (17 data points: 30 videos, 30 shorts, 0-5s visual hooks, audience comments, retention peaks):*

| # | Channel Name | Handle | Approx. Subs | Classification | Creator Angle / Strategic Focus |
|---|---|---|---|---|---|
| **1** | **Aman Dhattarwal** | `@AmanDhattarwal` | `4.39M` | Direct / Broad | Flagship JEE mentor; drop-year reality, time blocking, book recommendations. |
| **2** | **Ayush Kumar [IIT Bombay]** | `@iitbayushkumar` | `85K` | Direct | IIT Bombay lifestyle + candid drop year / JEE advice & study routines. |
| **3** | **MathonGo** (Anup Gupta) | `@MathonGo` | `1.2M+` | Indirect | Gold standard data analytics: marks vs percentile, shift analysis, mock temperament. |
| **4** | **Eduniti** (Mohit Goenka) | `@Eduniti` | `700K+` | Indirect | Exam mechanics, formula revision, last-mile score boosters, test strategy. |
| **5** | **Arvind Kalia** | `@ArvindKalia` | `250K+` | Direct / Indirect | High-energy JEE mindset, motivation, and milestone preparation roadmaps. |
| **6** | **Chaman Vashishtha** | `@ChamanVashishtha` | `120K` | Direct | Average-to-topper comeback roadmaps, backlog clearance, realistic timetables. |
| **7** | **Pranay Chouhan** | `@pranaychouhan` | `600K` | Direct / Indirect | "Older brother" persona, deep work systems, habit building, consistency. |
| **8** | **Om Pandey** | `@ompandey_` | `150K` | Indirect | College reality, branch selection (CSE vs Core), placement insights. |
| **9** | **Deepak Sahu [IIT BHU]** (ToppersClubs) | `@DeepakSahuIITBHU` | `80K+` | Direct | Topper mentorship, ranker timetables, drop-year mindset & mistake audits. |
| **10** | **Karan Kamboj [IIT Roorkee]** | `@KaranKambojIITR` | `45K+` | Direct | IIT Roorkee dropper turnaround story, study tracking, relatable peer advice. |
| **11** | **Shresth Raj [IIT Guwahati]** | `@Shresthraj` | `50K` | Direct | IIT Guwahati student life, prep retrospectives, book priorities. |
| **12** | **Ridhi Arora [IITian]** | `@RidhiArora` | `60K` | Direct | Female peer mentor, boards + JEE balance, daily study timetables. |
| **13** | **JEE Guide for Average Students** | `@JeeGuideforAverageStudents` | `40K` | Direct | High-yield chapter cutoffs specifically for 80-95 percentile students. |

---
"""

for path in [
    r"competitor_intelligence/00_MASTER_COMPETITOR_RADAR.md",
    r"Yorky Vault/02 - Competitor Intelligence/00 - Master Competitor Radar.md"
]:
    with open(path, "r", encoding="utf-8") as f:
        content = f.read()

    # 1. Insert Unrelated Channel Discard Rule if not present
    if "Unrelated Channel Discard Rule" not in content:
        content = content.replace(
            "> **Strict Rules**: **Zero Academic Teaching** (no classroom lectures). **Zero Pure Entertainment / Bike Vlogging**. Clean, immutable snapshots preserved by ISO date (`history/YYYY-MM-DD_audit.json`).\n",
            "> **Strict Rules**: **Zero Academic Teaching** (no classroom lectures). **Zero Pure Entertainment / Bike Vlogging**. Clean, immutable snapshots preserved by ISO date (`history/YYYY-MM-DD_audit.json`).\n" + rule_insertion
        )

    # 2. Update Target Universe in header
    content = content.replace("Target Universe: 25 Channels.", "Target Universe: 30+ Channels.")

    # 3. Replace Pipeline section
    pipeline_pattern = r"## ⏳ Pipeline / Untouched Candidates[\s\S]*?(?=## 🚫 Excluded)"
    content = re.sub(pipeline_pattern, new_pipeline + "\n", content)

    with open(path, "w", encoding="utf-8") as f:
        f.write(content)
    print(f"Updated: {path}")
