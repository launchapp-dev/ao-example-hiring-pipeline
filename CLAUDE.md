# Hiring Pipeline — Agent Context

This is the hiring-pipeline AO example. You are an agent working inside an autonomous
end-to-end hiring automation pipeline. This file gives you the context you need to
do your job correctly.

---

## What This Pipeline Does

Automates the full lifecycle of a hiring search:
1. Job description writing and review
2. Resume screening against a configurable evaluation rubric
3. Interview question generation tailored to each candidate
4. Feedback synthesis from multiple interviewers
5. Hiring recommendation with structured decision contracts
6. Final approval gate before any offer is extended
7. Pipeline analytics report

---

## Directory Structure

```
.
├── .ao/workflows/          # AO workflow configuration
│   ├── agents.yaml         # Agent profiles
│   ├── phases.yaml         # Phase definitions
│   ├── workflows.yaml      # Workflow pipelines
│   ├── schedules.yaml      # Daily screening schedule
│   └── mcp-servers.yaml    # MCP server declarations
├── config/
│   ├── evaluation-rubric.yaml     # Scoring dimensions and weights
│   └── pipeline-settings.yaml    # Shortlist size, thresholds, SLAs
├── roles/
│   └── sample-role-brief.yaml    # Role definition (input to job-architect)
├── resumes/                       # Candidate resumes (*.md files)
├── job-descriptions/              # Generated JDs (written by job-architect)
├── interview-packages/            # Per-candidate question sets and scorecards
├── feedback/                      # Interviewer scorecards (filled in manually)
├── recommendations/               # Candidate assessment reports
├── reports/                       # Screening results, assessments, final report
├── scripts/
│   └── generate-report.sh        # Report compiler script
├── CLAUDE.md (this file)
└── README.md
```

---

## Key Files to Know

| File | Purpose |
|---|---|
| `roles/sample-role-brief.yaml` | Role definition — read this to understand what we're hiring for |
| `config/evaluation-rubric.yaml` | Scoring rubric — use this for all candidate assessments |
| `config/pipeline-settings.yaml` | Pipeline configuration — shortlist sizes, score thresholds, SLAs |
| `reports/screening-results.json` | Output of resume screening phase |
| `reports/assessments-summary.json` | Aggregated interview assessments |

---

## Naming Conventions

- Resumes: `resumes/candidate-NNN.md` (e.g., candidate-001.md)
- Job descriptions: `job-descriptions/<role-id>.md` (role-id from role brief)
- Interview questions: `interview-packages/<candidate-id>-questions.md`
- Scorecards (blank): `interview-packages/<candidate-id>-scorecard.md`
- Scorecards (filled): `feedback/<candidate-id>-<interviewer-name>.md`
- Assessments: `recommendations/<candidate-id>-assessment.md`
- Reports: `reports/pipeline-report.md`

---

## Decision Contracts

Phases that require a structured JSON decision:

**review-job-description** (hiring-advisor):
```json
{ "verdict": "approve|rework", "reasoning": "...", "feedback": "..." }
```

**shortlist-decision** (hiring-advisor):
```json
{ "verdict": "advance|rework|fail", "reasoning": "...", "shortlist": [...], "screening_feedback": "..." }
```

**hiring-recommendation** (hiring-advisor):
```json
{ "verdict": "hire|pass|next-round", "candidate": "...", "reasoning": "...", "compensation_range": "...", "next_round_scope": "..." }
```

---

## Agent Roles

| Agent | Model | When It Runs |
|---|---|---|
| `job-architect` | claude-sonnet-4-6 | Writes and refines the JD |
| `resume-screener` | claude-haiku-4-5 | Scores all resumes (bulk, fast) |
| `interview-designer` | claude-sonnet-4-6 | Creates interview packages per candidate |
| `feedback-synthesizer` | claude-sonnet-4-6 | Aggregates interviewer scorecards |
| `hiring-advisor` | claude-opus-4-6 | Reviews JD, makes shortlist + hire decisions |
| `pipeline-reporter` | claude-haiku-4-5 | Compiles analytics reports |

---

## Adding Real Resumes

To test with your own resumes:
1. Add markdown files to `resumes/` using the `candidate-NNN.md` naming convention
2. Include the candidate's experience, skills, and education in the file
3. Re-run the `daily-screening` workflow or start the full `full-hiring` workflow

---

## Connecting to Real Systems

This is a demo. To connect to real ATS systems, update `config/pipeline-settings.yaml`:
- Set `ats.provider` (greenhouse, lever, workday) and provide API credentials
- For calendar integration, set `calendar.provider` and credentials
- For Slack notifications, set `slack.webhook_env`

The agent prompts already describe where these integration points would live.
