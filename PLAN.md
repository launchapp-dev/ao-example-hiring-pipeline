# Hiring Pipeline — Example Plan

## Overview

An end-to-end hiring automation pipeline that writes job descriptions, screens incoming resumes, generates tailored interview questions, collects interviewer feedback, and produces structured hiring recommendation memos. Runs daily resume screening on a schedule, with manual approval gates for final hiring decisions.

This example showcases AO as a **business operations automation system** — agents handle the tedious parts of hiring (screening, question generation, report compilation) while humans retain control over high-stakes decisions (who to interview, who to hire).

---

## Agents

| Agent | Model | Role |
|---|---|---|
| **job-architect** | `claude-sonnet-4-6` | Writes and refines job descriptions — defines requirements, qualifications, and evaluation rubrics |
| **resume-screener** | `claude-haiku-4-5` | Fast bulk screening — scores resumes against job requirements, flags top candidates |
| **interview-designer** | `claude-sonnet-4-6` | Generates tailored interview questions based on candidate resume + job requirements |
| **feedback-synthesizer** | `claude-sonnet-4-6` | Collects and synthesizes interviewer scorecards into structured assessments |
| **hiring-advisor** | `claude-opus-4-6` | Senior decision-maker — weighs all evidence, produces hire/pass/next-round recommendation with reasoning |
| **pipeline-reporter** | `claude-haiku-4-5` | Generates pipeline analytics — candidate funnel metrics, time-to-fill, diversity stats |

**Models used:** 3 different models — Haiku for high-volume commodity work (screening, reporting), Sonnet for analytical tasks (JD writing, interview design, feedback synthesis), Opus for the final hiring recommendation.

---

## Phase Pipeline

```
1. write-job-description   (agent)     — job-architect drafts JD from role brief
2. review-job-description  (agent)     — hiring-advisor reviews JD quality
                                         Decision contract: { verdict: approve|rework, reasoning }
   on_verdict:
     rework → write-job-description (refine the JD)
     approve → screen-resumes (advance)
3. screen-resumes          (agent)     — resume-screener scores all candidates
                                         Output: ranked candidate list with scores + reasoning
4. shortlist-decision      (agent)     — hiring-advisor selects interview shortlist
                                         Decision contract: { verdict: advance|rework|fail, shortlist: [...], reasoning }
   on_verdict:
     rework → screen-resumes (re-screen with adjusted criteria)
     fail   → generate-report (no viable candidates)
     advance → generate-questions (proceed with shortlist)
5. generate-questions      (agent)     — interview-designer creates tailored questions per candidate
6. collect-feedback        (manual)    — Human interviewers conduct interviews, enter scorecards
7. synthesize-feedback     (agent)     — feedback-synthesizer aggregates all interviewer scores
8. hiring-recommendation   (agent)     — hiring-advisor produces final hire/pass/next-round memo
                                         Decision contract: { verdict: hire|pass|next-round, candidate, reasoning, compensation_range }
   on_verdict:
     next-round → generate-questions (design next round of questions)
     pass       → generate-report
     hire       → approval-gate
9. approval-gate           (manual)    — Human hiring manager reviews and signs off
10. generate-report        (command)   — Compile pipeline analytics and final report
```

### Key Routing

- **JD review loop** — hiring-advisor can send the job description back for revision (max 3 rework attempts)
- **Shortlist decision** — can rework (adjust screening criteria) or fail (no good candidates, close the req)
- **Hiring recommendation** uses 3 verdicts: hire (advance to approval), pass (reject, report), next-round (more interviews needed)
- **Next-round loop** — if hiring-advisor wants another interview round, loops back to question generation
- **Manual gates** — humans conduct interviews (collect-feedback) and approve final hiring decisions (approval-gate)
- **Fail-fast** — if no viable candidates after screening, pipeline skips directly to report

---

## Workflows

### `full-hiring` (default)
Complete pipeline: JD → review → screen → shortlist → questions → interviews → feedback → recommend → approve → report

### `daily-screening`
Subset pipeline for scheduled runs: screen-resumes → shortlist-decision → generate-report
Used for daily intake of new resumes against open positions.

### `interview-cycle`
Subset for running additional interview rounds: generate-questions → collect-feedback → synthesize-feedback → hiring-recommendation

---

## Schedule

```yaml
daily-screen:
  cron: "0 8 * * 1-5"       # 8 AM, weekdays
  workflow_ref: daily-screening
  description: "Daily resume screening for open positions"
```

---

## MCP Servers

- **filesystem** — read/write resumes, job descriptions, interview questions, reports
- **sequential-thinking** — used by hiring-advisor for structured reasoning through candidate evaluations

---

## Supporting Files

```
examples/hiring-pipeline/
├── .ao/workflows/
│   ├── agents.yaml
│   ├── phases.yaml
│   ├── workflows.yaml
│   ├── schedules.yaml
│   └── mcp-servers.yaml
├── config/
│   ├── evaluation-rubric.yaml     # Scoring criteria (technical, cultural, experience, etc.)
│   └── pipeline-settings.yaml     # Shortlist size, interview rounds, approval thresholds
├── roles/
│   └── sample-role-brief.yaml     # Example role brief to kick off the pipeline
├── resumes/                       # Incoming resumes (sample data included)
│   ├── candidate-001.md
│   ├── candidate-002.md
│   ├── candidate-003.md
│   ├── candidate-004.md
│   └── candidate-005.md
├── job-descriptions/              # Generated JDs
├── interview-packages/           # Generated question sets per candidate
├── feedback/                     # Interviewer scorecards (filled in during manual phase)
├── recommendations/              # Hiring recommendation memos
├── reports/                      # Pipeline analytics
├── scripts/
│   └── generate-report.sh        # Compile pipeline metrics into final report
├── PLAN.md
├── CLAUDE.md
└── README.md
```

---

## AO Features Demonstrated

1. **Decision contracts** — structured hire/pass/next-round verdicts with required reasoning fields
2. **Manual approval gates** — humans conduct interviews and approve final hiring decisions
3. **Phase routing with rework loops** — JD review loop, shortlist rework, multi-round interviews
4. **Scheduled workflows** — daily resume screening during business days
5. **Multi-model routing** — Haiku for bulk screening, Sonnet for analysis, Opus for decisions
6. **Output contracts** — structured candidate evaluations, interview packages, recommendation memos
7. **Multiple workflows** — full-hiring, daily-screening, interview-cycle for different use cases
8. **Fail-fast routing** — no viable candidates skips directly to report generation

---

## Design Decisions

- **No real ATS integration** — this is a demo. Resumes are markdown files in `resumes/`. The README notes where you'd plug in Greenhouse, Lever, or Workday APIs.
- **Manual interview phase** — interviews happen in the real world. The `collect-feedback` phase is manual — it pauses the pipeline and waits for humans to enter scorecards into `feedback/`.
- **Opus for hiring recommendation only** — expensive model reserved for the highest-stakes decision. Haiku handles commodity screening work.
- **Multi-round support** — the next-round verdict loops back to question generation, enabling as many interview rounds as needed without separate workflows.
- **Sample data included** — 5 realistic sample resumes and a role brief so the pipeline runs out of the box without any setup.
- **Evaluation rubric is configurable** — scoring weights for technical skills, experience, culture fit, etc. are in `config/evaluation-rubric.yaml`, not hardcoded in agent prompts.

---

## README Outline

1. One-liner: "AI-powered hiring pipeline with resume screening, interview generation, and structured hiring recommendations"
2. Workflow diagram (ASCII showing the phase flow with decision branches and manual gates)
3. Quick start: `cd examples/hiring-pipeline && ao daemon start`
4. Agent roster table
5. How screening works (rubric-based scoring)
6. Decision contracts explained (hire/pass/next-round)
7. Manual gates (where humans participate)
8. Configuration (evaluation rubric, pipeline settings)
9. Adding real resumes (replacing sample data)
10. AO features demonstrated
11. Requirements (no API keys needed — uses sample data)
