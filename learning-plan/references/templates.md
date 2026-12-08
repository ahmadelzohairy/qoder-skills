# Templates and schemas

Copy these into the target workspace and fill them in. Keep them terse; they are working state, not documentation.

## MISSION.md

```markdown
# Mission

**Goal (what I must be able to do):** <one sentence, observable outcome>

**Why:** <the reason this matters; decisions are judged against this>

**Success test:** <the demonstration that proves the goal is met>

**Baseline:** <languages, tools, prior subjects; known gaps mapped to units>

**Budget band:** <e.g. 5–10 h/week; horizon expectation in months, no dates>

**Constraints:** <hardware limits, offline needs, API budget, access locks, devices>
```

## Gate board (dashboard page)

```markdown
| Gate | Covers | Pass test (observable) | Status |
|---|---|---|---|
| G0 Bridge | units b1–b3 | runs a working <core primitive> with tests | locked |
| G1 Foundations | units 1–6 | builds <artifact> end to end | locked |
| G2 Advanced | units 7–11 | artifact v2 + one measured experiment | locked |
| G3 Evals | units 12–16 | eval report + adverse-case defense | locked |
| G4 Capstone | project | reproducible, evaluated deliverable | optional |
```

No dates. Status values: `locked` / `active` / `passed` / `dropped`.

## backlog.yaml

```yaml
version: 1
units:
  - id: b1
    title: <unit title>
    source: <url | book chapter | section>
    phase: G0
    effort_h: [2, 3]          # band, not a promise
    prereqs: []
    deliverable: <artifact the learner produces>
    status: ready             # locked | ready | active | done | dropped
    mode: build               # watch | build | quiz | review
  - id: 01
    title: <unit title>
    source: https://...
    phase: G1
    effort_h: [4, 6]
    prereqs: [b1]
    deliverable: <small build tied to the goal>
    status: locked
```

Rules: every unit traces to the goal; `locked` is the default; activate only units whose prereqs are `done`; split units that exceed ~6 h.

## progress.json

```json
{
  "goal_confirmed": true,
  "gates": [
    {"id": "G0", "name": "Bridge", "pass_test": "...", "status": "passed", "passed_on": "2026-01-04"}
  ],
  "units_done": ["b1", "b2"],
  "hours_log": [
    {"date": "2026-01-04", "h": 3, "mode": "build", "unit": "b2"}
  ],
  "last_session": {"date": "2026-01-04", "mode": "build", "unit": "b2", "note": "..."},
  "recalibration": {"date": "2026-01-04", "horizon_months": 5, "basis": "3 h/wk actual vs 8 h/wk planned"}
}
```

## TOOLSET.md

```markdown
# Toolset

**Probe:** <date> · platform <os/arch> · host <name> — see probe.txt
**Chosen at:** <date> · **Revisit at:** <gate id or trigger>

## Capabilities → tools

| Capability (what I must DO) | Tool | Status | Fallback | Why |
|---|---|---|---|---|
| <live code loop> | <tool> | installed / to-install / rejected | <alt> | <reason> |

## Skills & extensions

| Skill / plugin | Role | Invocation (auto / user-only) | Verified | Version |
|---|---|---|---|---|
| <name> | <authoring, retention, visuals, ...> | auto | loads | <v> |

Division of labor: <authoring → X; retention → Y; visuals → Z>

## Rejected

- <candidate> — <reason>

## Revisit triggers

- <gate boundary / new machine / capability gap / install failure / pending update>
```

## Skill evaluation rubric

Score each candidate; a `no` on any bold row is a reject.

| Criterion | Question |
|---|---|
| **Mode coverage** | Does it serve a session mode this subject actually uses (watch/build/quiz/review)? |
| **Overlap** | Duplicates or conflicts with an already-installed skill? |
| **Permissions** | What does it run, read, install, or phone home? Third-party CLI execution needs explicit approval. |
| Maintenance | Recent release, known version, public source? |
| Degradation | Do sessions still work if it is absent or breaks? |
| Invocation | Model-invocable or user-only? User-only skills cannot join the automatic loop. |

Record install date, version, and any pending updates in `TOOLSET.md`. Re-verify that installed skills load at every gate boundary.

## Unit pack checklist

Generated on demand, for the picked unit only:

- [ ] Companion notes from the source (transcript with timestamps, or chapter summary)
- [ ] One primary source (the single best reading/video), not a list
- [ ] One artifact task sized to the session's stated time
- [ ] One objective check: pytest kata, rubric, or demo script
- [ ] 3 retrieval questions (answers hidden until asked)
- [ ] Cross-links to the prerequisite units and the next unlock

## Session log entry

```markdown
## 2026-01-04 — unit b2 (build, 3 h)
Did: <artifact/diff produced>
Check: <test pass/fail, rubric score>
Recall: <3 answers, graded ok/shaky/missed>
Next unlock: <unit id>
```

## Gate pass-test patterns

- **Build gate:** artifact runs from a clean checkout; tests pass; learner explains each design choice.
- **Skill gate:** timed cold-start task completed without references.
- **Knowledge gate:** oral exam — "why X over Y", tradeoff reasoning, no notes.
- **Eval gate:** report with baseline vs. improved numbers and a failure analysis.

A gate is passed only by the observable test, never by elapsed time or watched videos.
