---
tags: [analytics, normalization, performance-metrics, velocity, formula]
created: 2026-10-20
updated: 2026-10-20
version: 1.0.0
status: active
---

# 📊 Video Performance Normalization Formula

> [!IMPORTANT] Expert-Validated Standard
> This is the **single source of truth** for comparing video performance across different ages on this channel. Discard all previous formulas (piecewise exponential, linear ramp, etc.).

---

## 🎯 Core Formula: Logarithmic Saturation Velocity ($V_{norm}$)

For **historical catalog comparison** (any video > 48h old):

$$
V_{norm} = \frac{\text{Total Views}}{\ln(\text{Age in Days} + e)}
$$

Where $e \approx 2.71828$ (Euler's number).

### Why This Works
- **Sub-linear dampening**: Older videos get progressively less penalty per additional day
- **No arbitrary asymptote**: Doesn't assume "growth stops at 48h" or "99% done by day 30"
- **Mathematically sound**: Logarithmic growth matches real-world content saturation curves
- **Passes the test case**: 9-day/370-views = 150.4 vs 190-day/480-views = 91.2 (correctly identifies 9-day as 65% stronger)

### Interpretation Thresholds (Channel Baselines)
| $V_{norm}$ Range | Performance Tier |
|------------------|------------------|
| > 300 | Breakout / Viral |
| 150–300 | Strong / Above Median |
| 75–150 | Average |
| 30–75 | Below Average |
| < 30 | Underperforming / Dead |

*Baselines derived from 111 shorts catalog. Update quarterly.*

---

## 🚀 New Shorts (0–48h): Milestone Tracking + Quality Gates

**NEVER project lifetime views from < 48h data.** Extrapolation from small fractions produces wild false positives/negatives.

### Fixed Milestone Checkpoints
| Timepoint | Metrics to Capture | Purpose |
|-----------|-------------------|---------|
| **T+6h** | Views, VVSA | Early seed performance |
| **T+24h** | Views, VVSA, APV | First algorithmic push signal |
| **T+48h** | Views, VVSA, APV, Shares | Primary benchmark (replaces old "Day2_Velocity") |

### Quality Gates (Algorithmic Health Indicators)
| Metric | Threshold | Meaning |
|--------|-----------|---------|
| **VVSA** (Viewed vs Swiped Away) | $\ge 70\%$ | Feed push eligible |
| **APV** (Avg % Viewed) | $\ge 85\%$ (<30s) / $\ge 70\%$ (>45s) | Retention health |
| **Shares/Views** | $\ge 1\%$ | Viral coefficient signal |

### New Short Evaluation Protocol
1. **At each milestone**: Compare views to channel historical distribution at same age
2. **At T+24h**: If VVSA < 70% → unlikely to get major feed push
3. **At T+48h**: Final milestone view count = baseline for $V_{norm}$ tracking going forward
4. **Content Modality Tag**: Classify immediately as `alert` or `search_evergreen` (different long-tail curves)

---

## 🏷️ Content Modality Classification

| Modality | Examples | Long-Tail Curve | $V_{norm}$ Applicability |
|----------|----------|-----------------|---------------------------|
| **alert** | "Result Out", "Admit Card Released", "Registration Open" | Sharp 48h spike → flatline | Standard $V_{norm}$ works |
| **search_evergreen** | "Forgot Password Reset", "Category Certificate Fix", "Cutoff Calculator" | Slow build, multi-year accumulation | $V_{norm}$ **underestimates** true velocity; flag for separate tracking |
| **campus_identity** | "DTU Techfest", "Raj Soin Hall Tour", "Celebrity at DTU" | Steady search + browse | Standard $V_{norm}$ works |

> **Rule**: Every short MUST be tagged with `content_modality` at ingest. This determines which comparison cohort it's measured against.

---

## 📋 Usage Protocol for Yorky

**When Yatharth asks "How is video X performing?":**

1. **If video < 48h old**: Report milestone views (6h/24h/48h) + VVSA + APV. **No lifetime projection.**
2. **If video > 48h old**: Compute $V_{norm} = \frac{Views}{\ln(Days + e)}$
3. **Compare to channel baselines** (table above) and **modality-specific cohort median**
4. **State explicitly**: "Calculated via $V_{norm} = Views / \ln(Days + e)$"
5. **Never** use raw views, views/day, or any other metric for cross-age comparison

---

## 🔧 Implementation (PostgreSQL)

```sql
-- Function
CREATE OR REPLACE FUNCTION v_norm(total_views BIGINT, age_days DOUBLE PRECISION)
RETURNS DOUBLE PRECISION AS $$
BEGIN
    RETURN total_views / LN(age_days + EXP(1));
END;
$$ LANGUAGE plpgsql IMMUTABLE;

-- View for all shorts
CREATE OR REPLACE VIEW short_performance_norm AS
SELECT 
    s.video_id,
    s.title,
    s.published_at,
    pm.views,
    EXTRACT(DAY FROM (NOW() AT TIME ZONE 'UTC' - s.published_at))::DOUBLE PRECISION AS age_days,
    v_norm(pm.views, EXTRACT(DAY FROM (NOW() AT TIME ZONE 'UTC' - s.published_at))::DOUBLE PRECISION) AS v_norm,
    s.content_modality
FROM shorts s
JOIN performance_metrics pm ON s.video_id = pm.video_id
WHERE pm.views IS NOT NULL;
```

---

## 🔍 Content Performance Diagnostic Protocol (Genre vs. Execution Failure)

> [!IMPORTANT] Cohort Cross-Check Law
> **Never condemn an entire content genre or topic based on a single video's poor performance without running a channel-wide cohort cross-check.**

### Diagnostic Decision Flow:
When a video underperforms or reports low $V_{norm}$, never jump to premature conclusions (e.g. claiming *"aspirants don't care about counselling"* or *"news shorts are dead"*). Always query the database to compare against other videos published in that same content bucket:

1. **Execution Failure vs. Topic Viability**:
   - If other videos in the genre succeed with healthy $V_{norm}$ and VVSA $\ge 70\%$, the failure is purely **execution-driven**:
     - Generic, uncompelling title (e.g. *"MOST IMP TIPS Part 3"*)
     - Weak curiosity/urgency hook in the opening 3 seconds
     - Lack of human face/presence on screen
     - Low initial retention (APV < 70%)
2. **Genre / Shelf-Life Reality (Content Modality)**:
   - If all videos in the bucket flatline, verify content modality:
     - **Time-sensitive event alerts** (e.g. *"JAC Round 1 Result Out"*) expire within 24–48 hours and naturally produce flat lifetime curves.
     - **Search / evergreen topics** compound steadily over months and years.
3. **Action Rule for Yorky**:
   - Always isolate packaging, title, hook, and retention variables from underlying topic interest before making strategic recommendations on content topics.

---

## 📝 Changelog

| Date | Change |
|------|--------|
| 2026-10-20 | Created — Expert-validated replacement for flawed piecewise exponential formula |
| 2026-10-20 | Added Content Performance Diagnostic Protocol (Cohort Cross-Check Law) |
