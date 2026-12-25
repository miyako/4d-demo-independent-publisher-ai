# Editorial Constellation

> `4d-demo-independent-publisher-ai` — a fully automated 4D back-office demo built from a business brief.

A 4D back-office app for an independent publisher: manuscripts grouped by editorial stage, an editorial brief beside a checklist, a release gate and an exportable readiness brief.

**Challenge commit:** `1cf77c3c` (original application commit before this README was assembled)
**Brief:** Independent publisher: editorial constellation
**Built:** 2026-12-25 on macOS arm64 with 4D 21.3 LTS (build 100719)

## Screenshots

![Editorial Constellation workspace running in 4D.](docs/screenshots/constellation-app.png)

*Editorial Constellation workspace running in 4D.*
![The five-step guided tour running in 4D.](docs/screenshots/tour-app.png)

*The five-step guided tour running in 4D.*

## Business brief

## 8. Independent publisher: editorial constellation

A small publisher tracks manuscripts, editing rounds and release readiness.
Build submission intake, an editing checklist and a publication-readiness
summary. Consider a constellation of manuscripts grouped by stage, with a
document-like editorial brief alongside the working checklist.

**Acceptance:** Move a sample manuscript through editing, prevent marking
it release-ready while a required proof task is open, complete that task
and export a readiness brief whose status agrees after reopening.
**Defer:** AI writing, external document collaboration and distribution.
**Learning focus:** Completion gates and rich operational documents.

## How this project was created — fully automated, from brief to 4D app

This application was produced in one autonomous run of the **`create-new-application-from-brief`** challenge. A human organizer selected the brief, fixed the isolated workspace, pinned the skillset commit, supplied the runtime, deadline, evidence destination and (optionally) an image-generation provider. From that point, the agent did the design, coding, schema, sample data, tutorial, validation and evidence without manual code edits.

The run followed the challenge's own contract:

1. **Preflight** — initialize Git, inspect the target 4D runtime, record the skillset commit and the supported 4D version.
2. **Sketch and design** — summarize the operator and daily pain, sketch two interaction concepts, pick one, and define the smallest valuable end-to-end workflow.
3. **Build** — create the 4D project (catalog, ORDA data layer, forms, startup method, methods, CSS/SVG), deterministic synthetic sample data, non-destructive startup seeding, and an in-app tutorial.
4. **Validate** — run syntax diagnostics, schema/form checks, a real whole-project compile, and runtime acceptance/reopen tests. Each gate is recorded separately; static previews are labelled as previews.
5. **Hand off** — commit source and trial notes, retain sanitized evidence outside the workspace, and report defects, untested paths and limitations honestly.

### Agent and harness

- **Model:** Particle-1 (`freepi/particle`), served by the FreePi provider. One autonomous agent session per brief.
- **Agent harness:** DeepSeek Harness, FreePi Desktop profile (web GUI session).
- **Independence:** the challenge agent was the sole designer and developer. No coding or design was delegated to other agents or models. The optional image-only endpoint was the only permitted external model use; **0 image-generation calls were made** — all artwork is original local SVG/form design.
- **Run date:** 2026-12-25.
- **Skillset:** `miyako/skills` at commit `449dad8f341018fc8cea612004401faccf2012d1` (branch `miyako-application-brief-skill`).

### Skills referenced

The run was governed by `create-new-application-from-brief` and routed implementation and validation through the canonical 4D skills named in its route table, including:

`create-new-application-from-brief`, `4dproject`, `4dtools`, `4dcomponents`, `4dcatalog`, `4dorda`, `4dstartup`, `4dform`, `4dmethods`, `4dcss`, `polish-ui-pass`, `4dlang`, `4dlsp`, `4dcompile-errors`, `4dcli`, `4dlocalise`, `demo-sample-data`, `demo-data-distribution`, `demo-shareable-repo`.

### Run statistics

Measured from the harness session record for this brief (a single turn):

| Metric | Value |
|---|---|
| Total tokens processed | 8,327,268 |
| — uncached input tokens | 300,359 |
| — cached input tokens (cache read) | 7,932,928 |
| — output tokens | 93,981 |
| Actual working time | 19m 43s (model 17m 57s + tools 1m 46s) |
| Agent steps | 103 |
| Agent turns | 1 |

The **actual working time** is the agent's model time plus tool execution time from the harness statistics, not the elapsed wall-clock duration. Token counts include cached prompt reads that dominate long autonomous runs.

### Validation at handoff

- LSP check-syntax over 29 methods reported 0 diagnostics.
- Whole-project compile success with 0 errors.
- Acceptance test PASS and all three forms load PASS.
- Real 4D GUI captures for all three forms included.

The application documentation, launch instructions, tutorial, design notes and full validation evidence are preserved in this repository. The original project README follows below.

---

# Editorial Constellation

A 4D 21.3 LTS back-office for a small independent publisher. Manuscripts appear
as a constellation grouped by editorial stage; selecting one opens a
document-like **editorial brief** beside its working **checklist**. Release is
protected by a completion gate, and a manuscript's readiness can be exported as
a printable HTML brief.

## Run it

Open `Project/EditorialConstellation.4DProject` in 4D 21.3 LTS (or newer) and
run it. On first launch the sample data is seeded automatically. The main
window is **Editorial Constellation**; **Guided tour** in the header explains
each panel in five steps.

Everything is local. No network, API key or AI provider is used at runtime.

### What you can do

1. **Read the constellation** — the left list is ordered by stage. Each row
   shows title, author, stage and a gate hint such as `Gate: 1 required open`.
2. **Work the checklist** — select a task in the editorial brief and press
   *Complete task* or *Reopen task*. Required tasks are the ones the release
   gate checks.
3. **Advance a stage** — moves a manuscript one stage forward (Intake →
   Developmental edit → Copyedit → Proof → Release). Entering Proof adds a
   required proof task.
4. **Pass the release gate** — *Mark release-ready* refuses while any required
   task is open, while there is no closed editing round, or while the manuscript
   is not in Proof. The brief lists every blocker. Once released, the checklist
   locks and the release stamp is stored.
5. **Export a readiness brief** — writes
   `Exports/ReadinessBrief-<ID>.html` next to the project. The file shows the
   same gate status, blockers, checklist and rounds as the app; the status is
   recomputed from the stored data so it agrees after reopening the app.
6. **Add a submission** — *New submission* validates title, author and word
   count, creates the manuscript at Intake and seeds three standard intake
   tasks.

### The sample acceptance path

Select **The Salt Harvest** (Proof). Its required task
"Proofread final pages against the typeset PDF" is open. Press *Mark
release-ready*: the gate refuses and names the blocker. Complete that task,
press *Mark release-ready* again: the manuscript is stamped release-ready and
the checklist locks. Export the readiness brief. Quit and reopen: the stamp,
checklist and brief status are unchanged.

## Project layout

| Path | Purpose |
|---|---|
| `Project/Sources/Forms/Constellation` | Main workspace: constellation list + editorial brief, checklist, rounds, gate, actions |
| `Project/Sources/Forms/Submission` | Submission intake dialog |
| `Project/Sources/Forms/Tour` | Five-step guided tour |
| `Project/Sources/Methods` | Workflow rules and data loads (see below) |
| `Project/Sources/catalog.4DCatalog` | Six tables and four relations |
| `Resources/seed/seed.json` | Frozen seed: 5 stages, 5 manuscripts, 18 tasks, rounds and activity |
| `Resources/Images/constellation.svg` | Original local vector backdrop (no external model used) |
| `Tools/build_forms.py` | Deterministic source of the three `.4DForm` files |
| `Documentation/trial-notes.md` | Build and validation record |

### Data model

`Stages` — workflow positions with a gate note. `Manuscripts` — one record per
submission, linked to its stage. `ChecklistTasks` — the working checklist, with
`isRequired` and `isDone`. `EditingRounds` — round number, editor, dates,
outcome and summary. `ActivityLog` — append-only audit trail. `Preferences` —
small key/value store for the tour.

`ChecklistTasks`, `EditingRounds` and `ActivityLog` join to `Manuscripts`; each
`Manuscripts` row joins to one `Stages` row. Relations give the ORDA names
`manuscript`, `tasks`, `rounds`, `activityLog` and `stage`/`manuscripts`.

### Rule code

| Method | Role |
|---|---|
| `Gate_Status` | computes allowed/blocked plus every blocker for one manuscript |
| `Mark_ReleaseReady` | re-checks the gate, stamps `releaseReady`/`readyOn`, logs it |
| `Complete_Task` / `Advance_Stage` | checklist edits (locked once released) and stage moves |
| `Export_Brief` / `Brief_HTML` | builds and writes the HTML readiness brief from stored data |
| `SeedIfNeeded` | one-time transactional seed, idempotent and refuses to duplicate |
| `Load_Constellation` / `Load_Detail` | build form state from ORDA rows |
| `Submission_Open` | modal intake form; returns the new manuscript ID |
| `OpenTour` / `Tour_Show` | guided tour and its five steps |
| `Handle*Click` | small UI adapters over the rule methods above |

The form methods only dispatch `FORM Event`; they preserve user-visible status
in `Form.statusMessage`, and use an alert for a refused action.

## Validation and tests

From this directory, with the installed tool4d:

```sh
TOOL4D="/Applications/4D 21.3 LTS (100719)/tool4d.app/Contents/MacOS/tool4d"

# compile
"$TOOL4D" --project "$PWD/Project/EditorialConstellation.4DProject" \
  --startup-method=CompileTest --dataless --skip-onstartup

# acceptance run, fresh data file
rm -f Data/acceptance.4DD Data/acceptance.4DIndx Data/acceptance.journal
"$TOOL4D" --project "$PWD/Project/EditorialConstellation.4DProject" \
  --data "$PWD/Data/acceptance.4DD" --create-data \
  --startup-method=Test_Acceptance --skip-onstartup

# form-load and data-loader test
"$TOOL4D" --project "$PWD/Project/EditorialConstellation.4DProject" \
  --data "$PWD/Data/forms.4DD" --create-data \
  --startup-method=Test_Forms --skip-onstartup
```

`Test_Acceptance` drives the same project methods the buttons call. It checks
the five-stage/18-task seed, the blocked release, the release after completing
the proof task, the exported brief's contents, persistence on re-query, the
locked checklist, stage advance into Proof and seed idempotence. It writes
`Evidence/runtime/acceptance.json` and `ReadinessBrief-1.html`.

`Test_Forms` loads all three forms, walks the constellation/detail loaders and
fills the tour. Results are in `Evidence/runtime/forms.json`.

Sanitized copies of the validation logs, screenshots and the exported brief
live in `Evidence/`; a copy is also stored outside the workspace in the
organizer's evidence directory.
