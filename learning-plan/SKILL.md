---
name: learning-plan
description: Build an adaptive, goal-locked study plan for any course, playlist, book, or topic — fixed north-star goal and outcome gates, a dynamic per-session backlog, container/toolchain decisions, and a repeatable session loop. Use when the user wants to plan or restructure self-study of a subject, start a new course or book, convert a syllabus/playlist into a learning path, or replace a rigid schedule with a rolling plan.
---

# Learning Plan

Turn any body of material (course, playlist, book, docs, topic) into a teaching plan built around one fixed goal and a rolling backlog. The plan is not a schedule: dates are never promised; only the goal, the gates, and the coverage are fixed.

## Core stance

- Never produce a full multi-week plan up front. Fixed: goal, gates, coverage, constraints. Dynamic: phase order within limits, unit depth, readings, session pacing, project scope.
- Bias to action: at most one or two clarifying questions at a time, then propose a draft the user can correct.
- Design for a working adult: build-first, one artifact per unit, readings optional, retention over coverage.
- The user's own output is the grading instrument: artifacts, diffs, tests, rubrics — not self-assessment.

## Step 1 — Lock the frame

Collect in one short conversation (propose drafts, don't interrogate):

1. **North-star goal** — one sentence describing what they must be able to DO, not what they will cover. "Finish the course" is not a goal.
2. **Baseline** — existing skills, languages, and known gaps. Map gaps to units, not to whole prerequisite courses.
3. **Budget band** — hours per week as a range, and an expected horizon ("a few months"), never a start-to-finish calendar.
4. **Constraints** — hardware, offline needs, budget (API credits), access locks, devices.
5. **Success test** — the observable demonstration that the goal is met.

Write the result to `MISSION.md` using [the template](references/templates.md#missionmd). Do not proceed past Step 2 until the goal is confirmed by the user.

## Step 2 — Inventory the material

Produce a unit list before planning anything else.

- **Playlists/video courses:** run `scripts/inventory_playlist.sh <url> <out.md>`. The flat listing is usually newest-first; reorder to course order using titles, upload dates, or the official schedule. Fetch per-video chapters/descriptions only for units within the current gate — never fan out over the whole list.
- **Structured courses:** read the syllabus; extract sessions, readings, deliverables, official prerequisites, and deadlines. Separate what the course *requires* from what the topic *actually* requires.
- **Books:** extract the table of contents (PDF: read the TOC pages; EPUB: navigation); record chapter lengths; mark core chapters vs. optional/reference chapters.
- **Other topics:** enumerate sub-skills and check them against the success test; every unit must trace to the goal or be cut.

Unit fields: `id`, `title`, `source`, `effort_h`, `prereqs`, `deliverable`. Effort is a band (e.g. 4–6 h), not an estimate to defend.

## Step 3 — Derive phase gates

Define 3–6 **outcome gates** (not dates). Each gate has:

- a name and the units it covers,
- an **observable pass test** (artifact, test suite, demo, teach-back),
- its prerequisite gate.

Always put a **bridge gate** first when the baseline misses required background: design the shortest path to the first real unit, never a full prerequisite course. Gates are checked when one is in reach, never on a calendar.

## Step 4 — Choose the container and toolchain

Decide once, then stop re-litigating. Defaults:

| Need | Default | Notes |
|---|---|---|
| Content + code + slides + PDF in one container | **Quarto project** | markdown-first, `quarto preview` serves the labs over HTTP |
| Docs only, minimal tooling | MkDocs Material | no notebook execution |
| Notes only | Obsidian vault | cannot run labs or execute code |
| Python environments | `uv` | per-unit isolated envs, user-space installs |
| Practice grading | `pytest` katas | tests grade the learner, not self-report |
| Progress state | `progress.json` + `backlog.yaml` | dashboard renders from these |
| Interactive visuals | single-file HTML consuming the learner's own data | decoration is banned: if it doesn't change a build decision, cut it |
| Slides | Quarto/reveal.js or Marp | do not build PowerPoint by hand |
| Video explainers | Remotion/Motion Canvas, optional | lowest ROI; skip unless a concept resists text+interaction |

Rules: no bespoke LMS; no local model training on hardware that can't support it; prefer API mini-class models with a stated budget; render large media outside the content tree (e.g. `/var/tmp` with a symlink) when the host constrains root disk.

If the `teach`, `learn` (Agent Tutor), `visualizer`, or Jupyter notebook skills are installed, compose with them: `teach` = authoring (MISSION, lessons, learning records), `learn` = spaced retention and quizzes, `visualizer` = house style for explainers. Do not depend on them; degrade gracefully when absent.

## Step 5 — Write the plan artifacts

Create, at minimum:

- `MISSION.md` — goal, why, success test, constraints, budget band.
- Gate board (dashboard page or `index.md`) — gates, pass tests, status. No calendar columns.
- `backlog.yaml` — every unit with prereqs, effort band, deliverable, status.
- `progress.json` — gate status, units done, hours log, last session, recalibration record.

Schemas and a unit-pack checklist are in [references/templates.md](references/templates.md). Generate content **per unit, on demand** — never pre-produce unit packs for units not yet picked.

## Step 6 — Run the session loop

Every session, in order:

1. **Open** — ask only: time available, and mode: `watch` / `build` / `quiz` / `review`. Read `backlog.yaml` + `progress.json`.
2. **Pick** — choose the next ready unit respecting prereqs and the current gate; state why in one line.
3. **Teach** — generate that unit's pack (companion notes, one primary source, one explainer or kata, quiz seeds). Keep it completable in the stated time.
4. **Close** — 3-question retrieval without hints; log the result; update backlog and progress; name the next unlock.
5. **Gate check** — only when a gate is within reach: run its pass test. If it passes, mark it and unlock the next gate; if not, re-plan within the gate.

When a gate nears, run a 10-minute oral-exam round in chat: ask "why X over Y", require tradeoff reasoning, grade against the gate's pass test.

**Recalibrate monthly:** compare hours logged vs. units done, update the horizon estimate, reorder the backlog. Never convert the estimate into promised dates.

## Step 7 — Reject these anti-patterns

- Full-semester plan dumps and week-by-week calendars.
- Watching without producing an artifact.
- Decorative visuals that don't consume real data or change a decision.
- Course fidelity (readings, peer review, quizzes) treated as mandatory when the goal is self-study.
- Re-opening settled tool choices each session.
- Reading lists as obligations; depth over breadth always wins.
- Letting stale backlog items rot — prune, split, or reorder them.

## Quality bar for a unit

The learner ends with: one artifact or diff they produced, one objective check (test, rubric, or demo), three recalled answers, and one named primary source. If any is missing, the unit is not done.

## Resources

- [references/templates.md](references/templates.md) — MISSION, backlog, progress, gate board, unit pack, session log.
- [scripts/inventory_playlist.sh](scripts/inventory_playlist.sh) — playlist inventory via yt-dlp (flat, durations, ids, total runtime).
