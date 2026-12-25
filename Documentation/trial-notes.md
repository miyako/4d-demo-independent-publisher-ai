# Trial notes — Editorial Constellation

Trial: `2026-12-25-independent-publisher` · 4D 21.3 LTS build 100719, macOS arm64.
Trial work window 06:34–06:52 UTC (development finished before the 10:55 UTC
absolute deadline).

## Checkpoints

1. **Read the brief and skills.** Chose a six-table model (stages, manuscripts,
   checklist tasks, editing rounds, activity, preferences) so the brief and the
   checklist are both first-class, persisted documents rather than form state.
2. **Schema.** Wrote `catalog.4DCatalog` through an editor JSON and generated
   the six tables, primary keys, foreign-key indexes and four relations.
3. **Seed.** `Resources/seed/seed.json` is a frozen 5-stage / 5-manuscript /
   18-task snapshot. `SeedIfNeeded` runs in a transaction behind the
   `seed.version` preference and refuses to run again without that marker.
4. **Rules.** `Gate_Status` is the single source of truth for release: in Proof,
   not already released, every required task done, and at least one closed round.
   All blockers are listed, not just the first. `Mark_ReleaseReady` re-checks and
   stamps release; `Complete_Task` locks the checklist once released.
5. **Document.** `Brief_HTML` builds a self-contained readiness brief from the
   same gate calculation; `Export_Brief` writes it atomically and logs the export.
6. **UI.** Three forms: the dark constellation/editorial-brief workspace, the
   submission intake sheet and the five-step guided tour. The form data is
   assembled by project methods so the headless test and the screen share the
   same code path.
7. **Validation and evidence.** See below; evidence copied to the organizer
   directory.

## What happened during validation

| Check | Result |
|---|---|
| Catalog DTD validation | valid (only the expected remote-DTD I/O warning) |
| LSP `check-syntax` on the full workspace | 0 diagnostics after the last change |
| Negative control (deliberately broken file) | 2 diagnostics reported, then removed |
| `CompileTest` | `compile.json`: success, 0 errors |
| `Test_Acceptance` (fresh data) | PASS; `Evidence/runtime/acceptance.json` |
| `Test_Forms` (form load + loaders) | PASS; `Evidence/runtime/forms.json` |
| full 4D GUI capture of each form | PNG written by FORM SCREENSHOT under 4D (not tool4d) |

Bugs found and fixed while validating:

* The catalog relations' destination field pointed at `EditingRounds` for the
  three child tables, so the reverse ORDA attributes (`tasks`, `rounds`,
  `activityLog`) were unknown to the compiler. Corrected the relation
  destinations to `Manuscripts.ID`; the compiler then accepted all reverse
  attributes.
* `<>` is not 4D's not-equal operator — used `#`.
* `Replace string` was right; a doubled quote literal in `EscapeHTML` was the
  real parse error. Changed to `"\""`.
* `Else If` is not 4D syntax on one line; nested `If` blocks replaced it.
* `4D.File.platformPath` returned an HFS-style path that `File()` rejected at
  runtime. The export result now reports `4D.File.path` (POSIX).
* A form-load test accidentally attempted to open the submission dialog in
  tool4d, where form windows are unavailable. The test now covers form loading
  and the data loaders; the dialog itself was captured in full 4D.

## Measured acceptance evidence

`Test_Acceptance` reported:

* blocked before proof completion: "Release is gated. Required task still open:
  Proofread final pages against the typeset PDF";
* after completing the task: "The Salt Harvest is now release-ready.";
* export written to `/PACKAGE/Evidence/runtime/ReadinessBrief-1.html`;
* re-query after reopening the record: release still set, gate locked;
* advancing The Lantern Census into Proof produced a new required proof task and
  the gate immediately refuses release.

The exported HTML recomputes its status from the entity when it is opened, so
the brief agrees with the app on the next run rather than storing a stale
snapshot.

## Limitations and notes

* Human reviews by the actual user and a 4D developer are pending and were not
  simulated.
* Form-window automation of mouse clicks in full 4D was not scripted. The
  acceptance test exercises the same project methods the buttons call; the full
  4D run confirmed that each form opens and populates after `On Load`.
* The three screen images were captured programmatically. This trial did not
  use an image-capable model at any point.
* No AI writing, external document collaboration or distribution features were
  added, per the brief's defer list.
* The optional image endpoint (`llm-pi-ai-openrouter`) was not called; the
  constellation backdrop is original local SVG drawn by a deterministic script.
