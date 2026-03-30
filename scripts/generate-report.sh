#!/usr/bin/env bash
# generate-report.sh — Compile final pipeline analytics report
# Runs as the last phase in all hiring workflows.
# Reads from: reports/screening-results.json, reports/assessments-summary.json, recommendations/
# Writes to: reports/pipeline-report.md

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(cd "${SCRIPT_DIR}/.." && pwd)"

SCREENING_RESULTS="${PROJECT_ROOT}/reports/screening-results.json"
ASSESSMENTS_SUMMARY="${PROJECT_ROOT}/reports/assessments-summary.json"
RECOMMENDATIONS_DIR="${PROJECT_ROOT}/recommendations"
REPORT_OUT="${PROJECT_ROOT}/reports/pipeline-report.md"
TIMESTAMP=$(date -u +"%Y-%m-%d %H:%M UTC")

echo "==> Generating pipeline report at ${REPORT_OUT}"

# Ensure reports directory exists
mkdir -p "${PROJECT_ROOT}/reports"

# Read screening data if available
TOTAL_SCREENED=0
STRONG_YES=0
YES_COUNT=0
MAYBE_COUNT=0
NO_COUNT=0
SHORTLISTED=0

if [ -f "${SCREENING_RESULTS}" ]; then
  TOTAL_SCREENED=$(python3 -c "
import json, sys
data = json.load(open('${SCREENING_RESULTS}'))
print(len(data) if isinstance(data, list) else data.get('total', 0))
" 2>/dev/null || echo "0")

  STRONG_YES=$(python3 -c "
import json
data = json.load(open('${SCREENING_RESULTS}'))
candidates = data if isinstance(data, list) else data.get('candidates', [])
print(sum(1 for c in candidates if c.get('recommendation') == 'strong-yes'))
" 2>/dev/null || echo "0")

  YES_COUNT=$(python3 -c "
import json
data = json.load(open('${SCREENING_RESULTS}'))
candidates = data if isinstance(data, list) else data.get('candidates', [])
print(sum(1 for c in candidates if c.get('recommendation') == 'yes'))
" 2>/dev/null || echo "0")

  MAYBE_COUNT=$(python3 -c "
import json
data = json.load(open('${SCREENING_RESULTS}'))
candidates = data if isinstance(data, list) else data.get('candidates', [])
print(sum(1 for c in candidates if c.get('recommendation') == 'maybe'))
" 2>/dev/null || echo "0")

  NO_COUNT=$(python3 -c "
import json
data = json.load(open('${SCREENING_RESULTS}'))
candidates = data if isinstance(data, list) else data.get('candidates', [])
print(sum(1 for c in candidates if c.get('recommendation') == 'no'))
" 2>/dev/null || echo "0")
fi

# Count shortlisted (candidates with interview packages generated)
if [ -d "${PROJECT_ROOT}/interview-packages" ]; then
  SHORTLISTED=$(find "${PROJECT_ROOT}/interview-packages" -name "*-questions.md" | wc -l | tr -d ' ')
fi

# Count interviewed (candidates with feedback)
INTERVIEWED=0
if [ -d "${PROJECT_ROOT}/feedback" ]; then
  INTERVIEWED=$(find "${PROJECT_ROOT}/feedback" -name "*.md" | \
    python3 -c "
import sys, os
files = [l.strip() for l in sys.stdin if l.strip()]
candidates = set()
for f in files:
    base = os.path.basename(f)
    parts = base.replace('.md','').split('-')
    if len(parts) >= 2:
        candidates.add('-'.join(parts[:2]))
print(len(candidates))
" 2>/dev/null || echo "0")
fi

# Check for hiring recommendation
RECOMMENDATION_OUTCOME="in-progress"
RECOMMENDED_CANDIDATE=""
if [ -d "${RECOMMENDATIONS_DIR}" ]; then
  REC_FILES=$(find "${RECOMMENDATIONS_DIR}" -name "*-assessment.md" | wc -l | tr -d ' ')
  if [ "${REC_FILES}" -gt 0 ]; then
    RECOMMENDATION_OUTCOME="assessed"
  fi
  # Look for override file (indicates manager declined)
  if [ -f "${RECOMMENDATIONS_DIR}/hiring-manager-override.md" ]; then
    RECOMMENDATION_OUTCOME="passed"
  fi
fi

# Write the report
cat > "${REPORT_OUT}" << REPORT
# Hiring Pipeline Report
Generated: ${TIMESTAMP}

## Executive Summary

$(if [ "${RECOMMENDATION_OUTCOME}" == "in-progress" ]; then echo "Pipeline is currently in progress. This report reflects the state as of report generation."; elif [ "${RECOMMENDATION_OUTCOME}" == "passed" ]; then echo "Pipeline completed. Hiring manager declined the final recommendation. Search is closed."; else echo "Pipeline completed. Final assessments have been produced. Awaiting or completed approval."; fi)

---

## Candidate Funnel

| Stage | Count |
|---|---|
| Total Screened | ${TOTAL_SCREENED} |
| → Strong Yes | ${STRONG_YES} |
| → Yes | ${YES_COUNT} |
| → Maybe | ${MAYBE_COUNT} |
| → No | ${NO_COUNT} |
| **Shortlisted for Interview** | **${SHORTLISTED}** |
| Interviewed | ${INTERVIEWED} |
| Assessed (Feedback Synthesized) | $(find "${RECOMMENDATIONS_DIR}" -name "*-assessment.md" 2>/dev/null | wc -l | tr -d ' ') |

$(if [ "${TOTAL_SCREENED}" -gt 0 ]; then
  ADVANCE_RATE=$(python3 -c "print(f'{(${SHORTLISTED} / ${TOTAL_SCREENED}) * 100:.0f}')" 2>/dev/null || echo "N/A")
  echo "**Screening advance rate:** ${ADVANCE_RATE}% (${SHORTLISTED}/${TOTAL_SCREENED})"
fi)

---

## Screening Distribution

$(if [ -f "${SCREENING_RESULTS}" ]; then
python3 << 'PYEOF'
import json, sys

try:
    data = json.load(open('SCREENING_RESULTS_PATH'))
    candidates = data if isinstance(data, list) else data.get('candidates', [])
    if not candidates:
        print("_No screening data available._")
        sys.exit(0)

    print("| Rank | Candidate | Score | Recommendation |")
    print("|---|---|---|---|")
    ranked = sorted(candidates, key=lambda c: c.get('total_score', 0), reverse=True)
    for i, c in enumerate(ranked, 1):
        name = c.get('name', c.get('candidate_id', f'Candidate {i}'))
        score = c.get('total_score', 'N/A')
        rec = c.get('recommendation', 'N/A')
        print(f"| {i} | {name} | {score} | {rec} |")
except Exception as e:
    print(f"_Could not parse screening results: {e}_")
PYEOF
fi | sed "s|SCREENING_RESULTS_PATH|${SCREENING_RESULTS}|g" || echo "_No screening data available._")

---

## Pipeline Outcome

**Status:** ${RECOMMENDATION_OUTCOME}

$(if [ -d "${RECOMMENDATIONS_DIR}" ] && [ "$(ls "${RECOMMENDATIONS_DIR}"/*.md 2>/dev/null | wc -l)" -gt 0 ]; then
  echo "Assessment reports available in \`recommendations/\`:"
  for f in "${RECOMMENDATIONS_DIR}"/*.md; do
    echo "  - $(basename "$f")"
  done
else
  echo "_No assessment reports generated yet._"
fi)

---

## Pipeline Configuration

- **Shortlist size target:** 4 candidates
- **Minimum screening score:** 60/100
- **Interview time per candidate:** 60 minutes
- **Minimum interviewers required:** 2

---

## Files Generated

\`\`\`
$(find "${PROJECT_ROOT}" -type f \( -name "*.md" -o -name "*.json" \) \
  ! -path "*/PLAN.md" ! -path "*/README.md" ! -path "*/CLAUDE.md" \
  ! -path "*/.ao/*" 2>/dev/null | \
  sed "s|${PROJECT_ROOT}/||" | sort || echo "N/A")
\`\`\`

---

*Report generated by AO hiring-pipeline example.*
*To run this pipeline: \`cd examples/hiring-pipeline && ao daemon start\`*
REPORT

echo "==> Report written to ${REPORT_OUT}"
echo ""
echo "--- Summary ---"
echo "  Total screened:   ${TOTAL_SCREENED}"
echo "  Shortlisted:      ${SHORTLISTED}"
echo "  Interviewed:      ${INTERVIEWED}"
echo "  Pipeline status:  ${RECOMMENDATION_OUTCOME}"
echo "  Report:           ${REPORT_OUT}"
