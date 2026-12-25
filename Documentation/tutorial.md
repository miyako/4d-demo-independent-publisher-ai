# Tutorial — from submission to a release-ready brief

This walkthrough uses the seeded sample **The Salt Harvest**. The same flow is
available in the app from **Guided tour** in the header.

## 1. Start at the constellation

Open the project in 4D and run it. The **Constellation** window appears with
the dark star field, the manuscript list on the left and the cream editorial
brief on the right. Six fields in the brief always describe the selected
manuscript: title, author and genre; stage, word count and target date; a
release/stage stamp; the synopsis; then the working checklist, editing rounds
and a gate card.

The list is ordered by stage. A manuscript in Proof with an open required task
shows `Gate: 1 required open` in its status column.

## 2. Select The Salt Harvest

Select **The Salt Harvest** in the list. Its brief shows the Proof stage, the
synopsis and three editing rounds. The checklist contains a required task,
**Proofread final pages against the typeset PDF**, with an open status. The
gate card reads **Release gated** and names that task as the blocker.

## 3. Try to release too early

Press **Mark release-ready**. Nothing is stamped. An alert explains why, and
the status line at the bottom of the brief repeats the message. The gate
checks all four conditions and lists every failing one:

* the manuscript must be in the Proof stage;
* at least one editing round must be closed;
* every required checklist task must be done;
* it must not already be released.

## 4. Complete the required proof task

Click the proof task row, then press **Complete task**. The row's status
changes to Done and the gate card turns to **Gate clear — READY TO RELEASE**.

## 5. Release and lock

Press **Mark release-ready** again. The record is stamped with today's date,
the stage moves to Release, and the gate card reports that the release is
locked. A released manuscript's checklist can no longer be changed; **Complete
task** and **Reopen task** refuse with a message.

## 6. Export the readiness brief

Press **Export brief**. A printable HTML file is written to the project's
`Exports` folder as `ReadinessBrief-<ID>.html`. It contains the same title,
stage, word count, gate status, checklist and rounds that the app shows. Its
status is recomputed from the stored record when you open it.

## 7. Reopen and check

Quit and relaunch the app. The Salt Harvest is still at Release with its
release stamp and a locked checklist. Export or open the brief again — the
status still says RELEASE READY. That agreement after reopen is the acceptance
condition.

## 8. Other things to try

* Select **The Lantern Census** (Copyedit) and press **Advance stage** twice:
  entering Proof creates a new required proof task and the gate refuses until
  it is completed.
* Press **New submission** to add a manuscript. Title, author and a word count
  above zero are required. The manuscript enters at Intake with three standard
  intake tasks.
* Press **Guided tour** to resume or replay the five-step tour.
