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
