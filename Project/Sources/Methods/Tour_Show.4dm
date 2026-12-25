// Tour_Show -- resolve the current tour step into display fields.
#DECLARE($form : Object)
var $steps : Collection:=New collection( \
	New object("title"; "Welcome to Editorial Constellation"; "body"; "This desk tracks every manuscript from submission intake through editing rounds to a gated release."+Char(10)+Char(10)+"The left column is the constellation: one row per manuscript, grouped by editorial stage. The right side is the editorial brief and the working checklist for the selected manuscript."); \
	New object("title"; "Read the constellation"; "body"; "Select a manuscript in the left list. Its stage, synopsis, target date and readiness appear in the editorial brief on the right."+Char(10)+Char(10)+"Rows with an open required task say so in the Status column."); \
	New object("title"; "Work the checklist"; "body"; "Select a checklist row, then press Complete task or Reopen task. Required tasks are the ones the release gate checks."+Char(10)+Char(10)+"Try it with The Salt Harvest: its required proof task is still open."); \
	New object("title"; "Respect the release gate"; "body"; "Press Mark release-ready while a required proof task is open and the gate will refuse, naming every blocker."+Char(10)+Char(10)+"Complete the required proof task, then press Mark release-ready again. The manuscript moves to Release and its checklist locks."); \
	New object("title"; "Export and reopen"; "body"; "Press Export readiness brief to write a printable HTML brief into the Exports folder."+Char(10)+Char(10)+"Quit and reopen the application: the released manuscript keeps its release stamp and checklist. Use New submission any time to add a manuscript at Intake."))
$form.total:=$steps.length
$form.stepTitle:=$steps[$form.step].title
$form.stepBody:=$steps[$form.step].body
$form.stepLabel:="Step "+String($form.step+1)+" of "+String($steps.length)
