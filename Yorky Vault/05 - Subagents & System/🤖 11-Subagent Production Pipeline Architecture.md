---
tags: [architecture, subagents, pipeline, youtube-automation]
created: 2026-09-11
updated: 2026-10-22
status: canonical
---

# 11-Subagent Pipeline Architecture (Discussed Sept 11, 2026)

## Overview
The 11-subagent pipeline is the end-to-end YouTube management automation system. Each subagent is a specialized leaf agent that handles one aspect of the content pipeline. Anti Gravity is building optimization tooling to reduce per-subagent time from 30min → 5min and enable 5-10 concurrent subagents.

## Subagent Roles (11 Total)

| # | Role | Responsibility | Input | Output |
|---|------|---------------|-------|--------|
| 1 | **Planner** | Content calendar, topic selection, trend analysis | Channel analytics, competitor data, trend signals | Weekly content plan with titles, hooks, CTAs |
| 2 | **Script Writer** | Write hooks, structure, dialogue for Shorts | Planned topics, brand voice guide | Complete scripts with timestamps |
| 3 | **Video Generator** | AI video creation (visuals, captions, pacing) | Scripts, brand assets, style guide | Raw video files (MP4) |
| 4 | **Image Reviewer** | QA thumbnails, graphics, visual consistency | Generated thumbnails, brand specs | Approved/flagged assets |
| 5 | **Video Reviewer** | QA pacing, audio sync, compliance, retention hooks | Generated videos, retention benchmarks | Approved/flagged videos |
| 6 | **Community Analyst** | Comment analysis, sentiment, FAQ extraction | Studio comments, community posts | FAQ list, sentiment report, content gaps |
| 7 | **Community Poster** | Schedule posts, polls, quizzes, video shares | Approved content, calendar | Published/scheduled community posts |
| 8 | **SEO Optimizer** | Titles, descriptions, tags, hashtags, thumbnails | Video metadata, keyword research | Optimized metadata packages |
| 9 | **Scheduler/Uploader** | Data API v3 uploads, premiere scheduling, Shorts feed | Optimized videos + metadata | Published/Scheduled videos |
| 10 | **Analytics Auditor** | Forensic analysis (current pipeline), pattern detection | Studio analytics, DB state | Forensic reports, pattern updates |
| 11 | **Pipeline Orchestrator** | Coordinates all agents, monitors health, retries | Agent status, queue, errors | Pipeline health dashboard |

## Flow Architecture

```
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│  1. Planner │────▶│ 2. Script   │────▶│ 3. Video    │
│  Content    │     │  Writer     │     │  Generator  │
└─────────────┘     └─────────────┘     └──────┬──────┘
                                               │
                    ┌─────────────┐             │
                    │ 11. Orch.   │◀────────────┘
                    │ (Monitor)   │
                    └──────┬──────┘
                           │
        ┌──────────────────┼──────────────────┐
        ▼                  ▼                  ▼
┌─────────────┐     ┌─────────────┐     ┌─────────────┐
│ 4. Img      │     │ 5. Video    │     │ 8. SEO      │
│ Reviewer    │     │ Reviewer    │     │ Optimizer   │
└──────┬──────┘     └──────┬──────┘     └──────┬──────┘
       │                   │                   │
       └───────────────────┼───────────────────┘
                           ▼
                ┌─────────────────┐
                │ 9. Scheduler/   │
                │ Uploader        │
                └────────┬────────┘
                         │
                ┌────────┴────────┐
                ▼                 ▼
       ┌─────────────┐    ┌─────────────┐
       │ 6. Community│    │ 7. Community│
       │ Analyst     │    │ Poster      │
       └─────────────┘    └─────────────┘
```

## Anti Gravity Optimization Targets

### Current State (Pre-Optimization)
- Per-subagent time: ~30 minutes
- Sequential execution only
- Manual coordination needed
- High failure rate on rate limits / CDP issues

### Target State (Post-Optimization)
- Per-subagent time: **5 minutes** (6x speedup)
- **5-10 concurrent subagents** (parallel execution)
- **Batched processing**: Group similar tasks, share CDP sessions
- **Smart retries**: Auto-retry with exponential backoff on CDP/rate limit failures
- **Shared CDP session**: Single browser instance, multiple agents reuse tabs

### Optimization Techniques (Anti Gravity's Approach)
1. **Batched CDP calls**: Group navigation/extraction across agents
2. **Shared WebSocket**: Single CDP WebSocket reused across agents
3. **Pre-computed payloads**: Template payloads with variable injection
4. **Parallel verification**: Verify multiple shorts simultaneously
5. **Smart queue**: Priority queue with dependency resolution (e.g., Script Writer → Video Generator)

## Integration Points

### With Current Pipeline
- **Forensic Analyzer (Agent 10)** = Current short analysis pipeline (build_payload.py + ingest + verify)
- **SEO Optimizer (Agent 8)** = Title template selection, keyword density, tag optimization
- **Scheduler/Uploader (Agent 9)** = Data API v3 upload + community post scheduling
- **Community Analyst (Agent 6)** = Current comments extraction + sentiment + FAQ extraction

### Data Contracts (Between Agents)
| From → To | Contract |
|-----------|----------|
| Planner → Script Writer | `{topic, hook_type, target_duration, cta, keywords[]}` |
| Script Writer → Video Generator | `{script, scenes[], visual_cues[], audio_cues[]}` |
| Video Generator → Reviewers | `{video_path, duration, thumbnail_path, metadata}` |
| SEO Optimizer → Scheduler | `{title, description, tags[], hashtags[], thumbnail, schedule_time}` |
| Scheduler → Community Poster | `{post_type, content, media_path, schedule_time}` |
| Community Analyst → Planner | `{faq_topics, sentiment_trends, content_gaps[]}` |

## Deployment Phases

### Phase 1: Foundation (Current)
- [x] Forensic Analyzer working (build_payload.py + ingest + verify)
- [x] Comments extraction (studio_cdp_helper.py)
- [x] Title template mapping
- [x] Verification pipeline

### Phase 2: Core Automation (Next)
- [ ] Script Writer agent (template-based)
- [ ] Video Generator (AI video API integration)
- [ ] SEO Optimizer (template + keyword injection)
- [ ] Scheduler/Uploader (Data API v3 + community posts)

### Phase 3: Concurrency & Scale
- [ ] Orchestrator with queue + dependency graph
- [ ] Shared CDP session manager
- [ ] Parallel agent execution (5-10 concurrent)
- [ ] Smart retry / circuit breaker

### Phase 4: Intelligence Layer
- [ ] Planner with trend analysis
- [ ] Community Analyst → Planner feedback loop
- [ ] Auto-scaling based on queue depth

## Current Status (Sept 11, 2026)

| Agent | Status | Notes |
|-------|--------|-------|
| 1. Planner | 📋 Designed | Needs trend API integration |
| 2. Script Writer | 📋 Designed | Template-based, needs brand voice training |
| 3. Video Generator | 📋 Designed | AI video API (Runway/Veo/Sora) integration pending |
| 4. Image Reviewer | 📋 Designed | CLIP-based scoring + brand compliance |
| 5. Video Reviewer | 📋 Designed | Retention curve analysis + compliance check |
| 6. Community Analyst | ✅ Working | Comments extraction + sentiment + FAQ |
| 7. Community Poster | 🟡 Partial | Hybrid CDP+PyAutoGUI, needs scheduling |
| 8. SEO Optimizer | 🟡 Partial | Template + keyword injection working |
| 9. Scheduler/Uploader | 🟡 Partial | Data API v3 upload works, scheduling needs work |
| 10. Analytics Auditor | ✅ Working | Forensic pipeline (build_payload.py) |
| 11. Orchestrator | 📋 Designed | Queue + dependency graph + health monitor |

## Anti Gravity's Optimization Tool (In Progress)

**Goal**: Reduce 30min/subagent → 5min/subagent, enable 5-10 concurrent

**Approach**:
1. **Batch CDP operations**: Navigate once, extract all tabs for multiple videos in single session
2. **Template payloads**: Pre-built JSON skeletons with variable slots
3. **Parallel verification**: Verify 5-10 shorts simultaneously via UNION ALL batch
4. **Shared WebSocket**: Single CDP connection reused across agents
5. **Smart queue**: Priority + dependency resolution (topological sort)

**Deliverable**: Python package/module that wraps the current pipeline into concurrent-friendly interface.

## Integration with Current Pipeline

The current `build_payload.py` + `studio_cdp_helper.py` + `ingest_short_forensic.py` + `verify_short.py` IS Agent 10 (Analytics Auditor). This is production-ready.

Next steps:
1. Wrap current pipeline as callable class/function for Orchestrator
2. Add `studio_cdp_helper.py --mode batch_extract` for multiple videos
5. Add concurrent verification: `python verify_batch.py 100 110`