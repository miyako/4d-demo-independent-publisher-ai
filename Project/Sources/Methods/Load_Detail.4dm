// Load_Detail -- fill the editorial brief, checklist, rounds and gate panel
// for the manuscript currently selected in the constellation.
#DECLARE($form : Object)
var $msID : Integer:=$form.selectedID
If ($msID=Null)
	$msID:=0
End if
var $m : cs.ManuscriptsEntity:=ds.Manuscripts.get($msID)
If ($m=Null)
	$form.detailTitle:="Select a manuscript"
	$form.detailAuthor:=""
	$form.detailGenre:=""
	$form.detailStage:=""
	$form.detailSynopsis:="Choose a manuscript in the constellation to open its editorial brief and working checklist."
	$form.detailWords:=""
	$form.detailTarget:=""
	$form.detailStatus:=""
	$form.detailStamp:=""
	$form.gateAllowed:=False
	$form.gateHeadline:="Nothing selected"
	$form.gateText:="The release gate runs against the selected manuscript."
	$form.tasks:=New collection()
	$form.rounds:=New collection()
	$form.activity:=New collection()
	$form.selectedTask:=Null
	return
End if
var $stageName : Text:="Unassigned"
If ($m.stage#Null)
	$stageName:=$m.stage.stageName
End if
$form.detailTitle:=($m.title#Null ? $m.title : "Untitled")
$form.detailAuthor:=($m.authorName#Null ? $m.authorName : "")
$form.detailGenre:=($m.genre#Null ? $m.genre : "")
$form.detailStage:=$stageName
$form.detailSynopsis:=($m.synopsis#Null ? $m.synopsis : "")
$form.detailWords:=String($m.wordCount)+" words"
$form.detailTarget:=($m.targetDate#Null ? String($m.targetDate; "yyyy-MM-dd") : "")
$form.detailStamp:=($m.readyOn#Null ? "Released "+String($m.readyOn; "yyyy-MM-dd") : "")
$form.tasks:=New collection()
var $task : cs.ChecklistTasksEntity
For each ($task; $m.tasks.orderBy("position"))
	$form.tasks.push(New object( \
		"ID"; $task.ID; \
		"title"; ($task.taskTitle#Null ? $task.taskTitle : ""); \
		"kindText"; ($task.taskKind#Null ? $task.taskKind : ""); \
		"requiredText"; ($task.isRequired ? "Required" : "Optional"); \
		"statusText"; ($task.isDone ? "Done" : "Open"); \
		"isDone"; $task.isDone; \
		"note"; ($task.note#Null ? $task.note : "")))
End for each
$form.rounds:=New collection()
var $round : cs.EditingRoundsEntity
For each ($round; $m.rounds.orderBy("roundNo"))
	var $closedText : Text:="open"
	If ($round.closedOn#Null)
		$closedText:=String($round.closedOn; "yyyy-MM-dd")
	End if
	$form.rounds.push(New object( \
		"roundText"; "Round "+String($round.roundNo); \
		"editorText"; ($round.editorName#Null ? $round.editorName : ""); \
		"closedText"; $closedText; \
		"outcomeText"; ($round.outcome#Null ? $round.outcome : ""); \
		"summaryText"; ($round.summary#Null ? $round.summary : "")))
End for each
$form.activity:=New collection()
var $entry : cs.ActivityLogEntity
For each ($entry; $m.activityLog.orderBy("eventOn desc"))
	$form.activity.push(New object( \
		"whenText"; String($entry.eventOn; "yyyy-MM-dd"); \
		"kindText"; ($entry.eventKind#Null ? $entry.eventKind : ""); \
		"messageText"; ($entry.message#Null ? $entry.message : "")))
End for each
var $gate : Object:=Gate_Status($msID)
$form.gateAllowed:=$gate.allowed
If ($m.releaseReady)
	$form.gateHeadline:="Released"
	$form.detailStatus:="RELEASE READY"
	$form.gateText:="This manuscript passed the release gate"+((($m.readyOn#Null) ? " on "+String($m.readyOn; "yyyy-MM-dd") : ""))+". Its checklist is locked."
Else
	If ($gate.allowed)
		$form.gateHeadline:="Gate clear"
		$form.detailStatus:="READY TO RELEASE"
		$form.gateText:="Every required proof gate is clear. Mark the manuscript release-ready to stamp the release."
	Else
		$form.gateHeadline:="Release gated"
		$form.detailStatus:="NOT READY"
		$form.gateText:=$gate.summary
	End if
End if
// Keep the selected checklist row across reloads by task ID.
If ($form.selectedTaskID=Null)
	$form.selectedTaskID:=0
End if
$form.selectedTask:=Null
var $tRow : Object
For each ($tRow; $form.tasks)
	If ($tRow.ID=$form.selectedTaskID)
		$form.selectedTask:=$tRow
	End if
End for each
