# Hiring Pipeline

AI-powered end-to-end hiring pipeline with resume screening, tailored interview generation, and structured hiring recommendations.

---

## Workflow Diagram

```
                     ┌──────────────────────┐
                     │  write-job-description│ ← job-architect (Sonnet)
                     └──────────┬───────────┘
                                │
                     ┌──────────▼───────────┐
                     │ review-job-description│ ← hiring-advisor (Opus)
                     └──────────┬───────────┘
                     verdict: approve|rework
                         │            │
                    rework ◄───────────┘  (max 3 attempts)
                    approve
                         │
                     ┌───▼──────────────────┐
                     │    screen-resumes     │ ← resume-screener (Haiku)
                     └──────────┬───────────┘
                                │
                     ┌──────────▼───────────┐
                     │   shortlist-decision  │ ← hiring-advisor (Opus)
                     └──────────┬───────────┘
                    verdict: advance|rework|fail
                    │              │         │
                   fail          rework    advance
                    │              │         │
                    │         ┌────┘         │
                    │         └►screen-resumes│
                    │                         │
                    │              ┌──────────▼───────────┐
                    │              │   generate-questions  │ ← interview-designer (Sonnet)
                    │              └──────────┬───────────┘
                    │                         │
                    │              ┌──────────▼───────────┐
                    │              │   collect-feedback    │ ⚑ MANUAL GATE
                    │              └──────────┬───────────┘
                    │                         │
                    │              ┌──────────▼───────────┐
                    │              │  synthesize-feedback  │ ← feedback-synthesizer (Sonnet)
                    │              └──────────┬───────────┘
                    │                         │
                    │              ┌──────────▼───────────┐
                    │              │ hiring-recommendation │ ← hiring-advisor (Opus)
                    │              └──────────┬───────────┘
                    │             verdict: hire|pass|next-round
                    │             │        │         │
                    │            hire     pass  next-round
                    │             │        │         │
                    │    ┌────────▼──┐     │    ┌────┘
                    │    │approval   │     │    └►generate-questions
                    │    │-gate      │⚑ MANUAL   (another round)
                    │    └────────┬──┘
                    │             │
                    └─────────────┤
                                  │
                     ┌────────────▼───────────┐
                     │     generate-report     │ ← bash script
                     └────────────────────────┘
```

---

## Quick Start

```bash
cd examples/hiring-pipeline
ao daemon start

# Run the full hiring pipeline
ao queue enqueue \
  --title "Senior Backend Engineer Search" \
  --description "Open req for Platform team" \
  --workflow-ref full-hiring

# Or just run daily screening
ao workflow run daily-screening
```

The daily resume screening also runs automatically at **8 AM on weekdays** (configurable in `.ao/workflows/schedules.yaml`).

---

## Agents

| Agent | Model | Role |
|---|---|---|
| **job-architect** | `claude-sonnet-4-6` | Writes and refines job descriptions from role briefs |
| **resume-screener** | `claude-haiku-4-5` | Fast bulk scoring of all resumes against the rubric |
| **interview-designer** | `claude-sonnet-4-6` | Generates tailored question packages per candidate |
| **feedback-synthesizer** | `claude-sonnet-4-6` | Aggregates interviewer scorecards into assessments |
| **hiring-advisor** | `claude-opus-4-6` | Reviews JDs, selects shortlists, produces hire recommendations |
| **pipeline-reporter** | `claude-haiku-4-5` | Compiles final pipeline analytics and reports |

**Why 3 models?** Haiku handles high-volume commodity tasks (screening 100s of resumes, running analytics). Sonnet handles analysis and generation. Opus is reserved for the highest-stakes decisions — reviewing the JD and making the final hire call.

---

## How It Works

### 1. Job Description Writing
The `job-architect` reads `roles/sample-role-brief.yaml` and writes a structured JD to `job-descriptions/`. The `hiring-advisor` reviews it and either approves or sends it back for revision (up to 3 rework cycles).

### 2. Resume Screening
The `resume-screener` reads every file in `resumes/` and scores each candidate against five rubric dimensions defined in `config/evaluation-rubric.yaml`:
- **Technical Skills** (30%) — role-specific expertise
- **Relevant Experience** (25%) — scope and relevance of past work
- **Problem Solving** (20%) — evidence of structured thinking
- **Communication** (15%) — clarity and collaboration signals
- **Growth Trajectory** (10%) — progression and learning agility

Results are saved to `reports/screening-results.json` with a ranked list.

### 3. Shortlist Decision
The `hiring-advisor` reviews screening results and decides:
- **advance** — shortlist up to N candidates for interviews
- **rework** — adjust screening criteria and re-run (e.g., calibration was off)
- **fail** — no viable candidates, close the requisition

### 4. Interview Packages
The `interview-designer` creates per-candidate interview guides in `interview-packages/`, tailored to each candidate's specific background and gaps. Each package includes warmup, technical, behavioral, situational, and culture questions — with green flag / red flag guidance for each.

### 5. Human Interviews (Manual Gate)
The pipeline pauses here. Interviewers use the generated question guides, then fill in scorecard templates and save them to `feedback/`. Multiple interviewers can submit scorecards for the same candidate.

### 6. Feedback Synthesis
The `feedback-synthesizer` aggregates all scorecards per candidate, surfaces interviewer disagreements, and produces structured assessment reports in `recommendations/`.

### 7. Hiring Recommendation
The `hiring-advisor` (Opus) reviews all assessments and produces a verdict:
- **hire** — extend an offer, includes recommended compensation range
- **pass** — no suitable candidate, close the search
- **next-round** — needs one more interview round; loops back to question generation

### 8. Approval Gate (Manual Gate)
A human hiring manager reviews the recommendation and either approves (pipeline continues to report) or overrides (logs reasoning, pipeline closes).

---

## Decision Contracts

Structured verdicts with required fields — the pipeline enforces these schemas:

| Phase | Verdicts | Required Fields |
|---|---|---|
| review-job-description | approve, rework | verdict, reasoning, feedback |
| shortlist-decision | advance, rework, fail | verdict, reasoning, shortlist (if advance) |
| hiring-recommendation | hire, pass, next-round | verdict, reasoning, compensation_range (if hire) |

---

## Configuration

### Evaluation Rubric — `config/evaluation-rubric.yaml`
Defines the 5 scoring dimensions and their weights. Includes role-type presets:
- `engineering` — higher weight on technical skills and problem-solving
- `product_management` — higher weight on experience and communication
- `sales` — higher weight on communication
- `operations` — balanced across all dimensions

### Pipeline Settings — `config/pipeline-settings.yaml`
| Setting | Default | Description |
|---|---|---|
| `shortlist_size` | 4 | Max candidates to advance to interviews |
| `minimum_score_threshold` | 60 | Minimum score for shortlist eligibility |
| `max_jd_rework_attempts` | 3 | Max JD revision cycles |
| `time_per_interview_minutes` | 60 | Interview length for scheduling guidance |
| `min_interviewers_per_candidate` | 2 | Required before feedback synthesis |

---

## Adding Resumes

Drop markdown files into `resumes/` using this format:

```
resumes/candidate-006.md
```

Include the candidate's experience, skills, education, and any relevant context. The screener handles unstructured format — no specific template required, but including a summary, work history, and technical skills section produces the best results.

---

## Workflows

| Workflow | Description |
|---|---|
| `full-hiring` | Complete end-to-end pipeline |
| `daily-screening` | Screening only — runs on schedule, no interviews |
| `interview-cycle` | Interview loop only — for additional rounds |

---

## AO Features Demonstrated

1. **Decision contracts** — structured hire/pass/next-round verdicts with required reasoning fields
2. **Manual approval gates** — humans conduct interviews and approve final hiring decisions
3. **Phase routing with rework loops** — JD review loop, shortlist rework, multi-round interviews
4. **Scheduled workflows** — daily resume screening runs at 8 AM on weekdays
5. **Multi-model routing** — Haiku for bulk screening, Sonnet for analysis, Opus for decisions
6. **Output contracts** — structured candidate evaluations, interview packages, recommendation memos
7. **Multiple workflows** — full-hiring, daily-screening, interview-cycle for different entry points
8. **Fail-fast routing** — no viable candidates routes directly to report, skipping interviews

---

## Requirements

**No API keys needed** — the pipeline uses local files as the data layer. Sample resumes and a role brief are included so it runs out of the box.

**MCP servers used:**
- `@modelcontextprotocol/server-filesystem` — read/write resumes, JDs, reports (installed via npx)
- `@modelcontextprotocol/server-sequential-thinking` — structured reasoning for hiring-advisor (installed via npx)

**Runtime:** Node.js (for npx MCP servers), Python 3 (for report script), AO daemon

---

## Connecting to Real Systems

This demo uses markdown files as the data layer. For production use:

- **ATS integration** (Greenhouse, Lever, Workday) — configure in `config/pipeline-settings.yaml`
- **Calendar** — connect Google/Outlook Calendar for automated interview scheduling
- **Slack** — configure webhook for pipeline notifications
- **Email** — add an email MCP server to send candidate communications automatically

The agent system prompts include notes on where these integration points would plug in.
