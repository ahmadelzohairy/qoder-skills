---
name: learning-plan
description: Build an adaptive, goal-locked study plan for any course, playlist, book, or topic — fixed north-star goal and outcome gates, a dynamic per-session backlog, environment probing plus skill/plugin onboarding chosen per subject, and a repeatable session loop. Use when the user wants to plan or restructure self-study of a subject, start a new course or book, convert a syllabus/playlist into a learning path, or replace a rigid schedule with a rolling plan.
---

# Learning Plan

Turn any body of material (course, playlist, book, docs, topic) into a teaching plan built around one fixed goal and a rolling backlog. The plan is not a schedule: dates are never promised; only the goal, the gates, and the coverage are fixed.

## Core stance

- Never produce a full multi-week plan up front. Fixed: goal, gates, coverage, constraints. Dynamic: phase order within limits, unit depth, readings, session pacing, project scope — and the toolchain and skills, which are discovered per subject, never assumed from a prior plan.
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

Write the result to `MISSION.md` using [the template](references/templates.md#missionmd). Do not proceed until the goal is confirmed by the user.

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

## Step 4 — Onboard the environment dynamically

Never copy a previous plan's stack. Probe what exists, derive what the subject demands, then choose and record. Do this once per plan, and re-check at each gate boundary or when a capability gap appears.

**4a. Probe the host.** Run `scripts/probe_environment.sh > probe.txt`. It reports platform, OS, RAM, cores, disk, elevation, GPU, package managers, runtimes, document/math/slide tools, media tools, native graphics libs, containers, browsers, notebooks. Coverage is full on Linux/macOS and partial elsewhere; where a line is unavailable it prints `unknown` or `missing` — never guess. Also confirm which machine will actually run the session work: the plan may be made on one host and executed on another, so probe the execution host too.

**4b. Derive capabilities from the subject, not products.** Ask what the learner must DO, then list capabilities: live coding loop, notebook exploration, math typesetting, diagrams, interactive visual, video/audio source material, writing feedback, spoken-language practice, hardware access, objective assessment. Each capability has several possible tools; pick per capability.

**4c. Match capabilities to the probe.** Prefer installed tools that work; flag gaps as user-approved installs through the platform's own package manager, user-space where elevation is unavailable. Do not assume an OS, shell, or filesystem convention — read them from the probe. For each choice record rationale and a fallback. Some reusable patterns (choose, don't default):

- **Container:** one per plan. Markdown + code + slides + PDF → Quarto (or MkDocs Material); notes-first → Obsidian; notebook-heavy → a repo of `.ipynb` + Jupyter; docs/writing → a plain git repo or static site.
- **Environment isolation:** language-specific (e.g. `uv` per unit for Python) or none when the subject has no runnable code.
- **Objective grading:** tests when artifacts are code; rubrics, demo scripts, or checklists when they are not.
- **State:** `progress.json` + `backlog.yaml` is a lightweight default, not a mandate; adapt fields to the subject.
- **Media:** slides and visuals only if a capability needs them; large artifacts rendered outside the content tree (e.g. a scratch directory on a larger volume, symlinked back) when disk is tight.

Universal rules regardless of stack: every visual must consume the learner's own data (decoration banned); no bespoke LMS; no local training on unsupported hardware; API budgets stated up front.

**4d. Onboard skills and extensions.** First enumerate what is installed (skills list, plugins, MCP catalog). If a discovery capability exists — e.g. a `find-skills` skill, plugin marketplace, or extension search — search it for the subject's session modes; otherwise inspect installed ones only. Evaluate each candidate with the rubric in [references/templates.md](references/templates.md#skill-evaluation-rubric); reject anything redundant, unmaintained, permission-hungry, or overlapping another skill. Propose a short list with roles and division of labor, install only what the user approves, verify each loads, and note pending updates. Compose with what exists (authoring, retention/quizzing, visuals, notebooks) without depending on any single skill — every session must degrade gracefully if one is absent.

**4e. Record and freeze.** Write `TOOLSET.md`: probe summary, capability→tool table, skills + roles, rejected candidates with reasons, and revisit triggers. Then stop re-litigating mid-gate.

## Step 5 — Write the plan artifacts

Create, at minimum:

- `MISSION.md` — goal, why, success test, constraints, budget band.
- `TOOLSET.md` — probe summary, capability→tool choices, skills + roles, revisit triggers.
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

**Recalibrate monthly:** compare hours logged vs. units done, update the horizon estimate, reorder the backlog. Never convert the estimate into promised dates. At each gate boundary, re-check `TOOLSET.md`: re-probe on a new machine, confirm installed skills still load, and fill any capability gap the gate exposed.

## Step 7 — Reject these anti-patterns

- Full-semester plan dumps and week-by-week calendars.
- Watching without producing an artifact.
- Decorative visuals that don't consume real data or change a decision.
- Course fidelity (readings, peer review, quizzes) treated as mandatory when the goal is self-study.
- Re-opening settled tool choices each session — or the inverse: copying an earlier plan's stack onto a new subject without probing.
- Bulk-installing skills or plugins without evaluation against the rubric and explicit user approval.
- Reading lists as obligations; depth over breadth always wins.
- Letting stale backlog items rot — prune, split, or reorder them.

## Quality bar for a unit

The learner ends with: one artifact or diff they produced, one objective check (test, rubric, or demo), three recalled answers, and one named primary source. If any is missing, the unit is not done.

## Resources

- [references/templates.md](references/templates.md) — MISSION, TOOLSET, backlog, progress, gate board, unit pack, session log, skill-evaluation rubric.
- [scripts/probe_environment.sh](scripts/probe_environment.sh) — read-only host capability report (platform, GPU, elevation, runtimes, docs/media tools, graphics libs, containers).
- [scripts/inventory_playlist.sh](scripts/inventory_playlist.sh) — playlist inventory via yt-dlp (flat, durations, ids, total runtime).
