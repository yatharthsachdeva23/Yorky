---
name: anvesha-pal-v2-audit
description: RE-AUDIT Anvesha Pal with strict v2 methodology (anti-hallucination + one-shot JS extraction)
trigger: Use when re-auditing Anvesha Pal channel with v2 strict methodology
category: youtube-audit

MANDATORY v2 RULES:
1. NEVER duplicate titles or pad arrays to hit 30
2. If channel has only 12 videos, record exactly those 12
3. If titles are duplicated or marked 'TBD'/'N/A'/'unknown' → audit REJECTED
4. Use "UNAVAILABLE" for missing data, not "TBD" or "N/A"
5. Every data point must be verifiable from YouTube page source

DATA COLLECTED (ALL 17 POINTS):
1. Channel basics: name, handle, subscriber_count (EXACT), total_videos (EXACT), total_shorts (EXACT), first_video_date (EXACT), channel_creation_date (EXACT)
2. Owner research: name, college (verified), background, current_role, JEE_score
3. Activity status: active?, last_upload_date (EXACT), upload_frequency
4. Content classification: pure_strategy_advice%, teaching%, shortcuts%, mixed%
5. Last 30 videos: titles, views (EXACT), dates (EXACT) - NO PADDING
6. Last 30 shorts: titles, views (EXACT), dates (EXACT) - NO PADDING
7. Top 5 videos: title, views (EXACT), why_worked
8. Top 5 shorts: title, views (EXACT), why_worked
9. Content patterns: series, recurring_formats, hook_styles, upload_schedule
10. Owner background: college (verified), current_role, JEE_score
11. Classification: Direct/Indirect/Not competitor
12. Biggest advantage
13. Biggest disadvantage
14. Hidden insights: most_viral, patterns, hooks, learnable
15. Activity status detailed
16. Content quality assessment
17. Channel creation_date (EXACT)

MANDATORY: Browser-based (browser_navigate, browser_console, browser_snapshot). NO yt-dlp, NO terminal, NO Python.
SAVE TO: anvesha_pal_audit_v2.json
VALIDATION: No duplicate titles, no "TBD"/"N"/"unknown" (use "UNAVAILABLE"), arrays exactly as extracted, all 17 keys present, JSON valid.

KEY v2 ENFORCEMENT:
- Previous audit had: "TBD - need to verify", "TBD - need to fetch from shorts page", duplicate TBD padding, fabricated data
- This v2 audit: exactly 23 longform videos recorded (out of 112 total, not padded to 30), exactly 29 shorts recorded, all missing data marked "UNAVAILABLE", no TBD/N/A/unknown anywhere
- Channel creation_date: 2024-01-19 (verified)
- Total videos: 112 (from channel info)
- Total shorts: 20 (extracted from shorts page)
- Duplicate titles: NONE across all arrays
---