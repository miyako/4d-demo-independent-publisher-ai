// SeedIfNeeded -- deterministic, idempotent, non-destructive first-run seed.
// Contract:
//  * A stored seed.version marker means the database was seeded before; never seed again.
//  * Existing business data without a marker is preserved (adopted, not overwritten).
//  * All rows are created inside one transaction; a failed seed leaves no partial data.
// Returns True only when this call inserted the fixtures.
#DECLARE() -> $seeded : Boolean
$seeded:=False
If (GetPref("seed.version")#"")
	return False
End if
If (ds.Manuscripts.getCount()>0)
	SetPref("seed.skipped"; "existing-data")
	return False
End if
var $file : 4D.File:=File("/RESOURCES/seed/seed.json")
If (Not($file.exists))
	return False
End if
var $seed : Object
Try
	$seed:=JSON Parse($file.getText())
Catch
	return False
End try
var $ok : Boolean:=True
var $status : Object
var $stages : Object:=New object()
var $manuscripts : Object:=New object()
var $s : Object
var $m : Object
var $t : Object
var $r : Object
var $a : Object
var $stage : cs.StagesEntity
var $ms : cs.ManuscriptsEntity
var $task : cs.ChecklistTasksEntity
var $round : cs.EditingRoundsEntity
var $activity : cs.ActivityLogEntity
var $pos : Integer
var $i : Integer
START TRANSACTION
// Stages first: manuscript rows link to them by code.
For each ($s; $seed.stages)
	$stage:=ds.Stages.new()
	$stage.code:=$s.code
	$stage.stageName:=$s.name
	$stage.position:=$s.position
	$stage.accent:=$s.accent
	$stage.gateNote:=$s.gateNote
	$status:=$stage.save()
	If ($status.success)
		$stages[$s.code]:=$stage
	Else
		$ok:=False
	End if
End for each
// Manuscripts, then their children (checklist, rounds, activity).
For each ($m; $seed.manuscripts)
	$ms:=ds.Manuscripts.new()
	$ms.title:=$m.title
	$ms.authorName:=$m.author
	$ms.genre:=$m.genre
	$ms.stage:=$stages[$m.stage]
	$ms.wordCount:=$m.wordCount
	$ms.targetDate:=Current date+$m.targetOffsetDays
	$ms.synopsis:=$m.synopsis
	$ms.releaseReady:=False
	$ms.seedKey:=$m.key
	If ($m.readyOnOffset#Null)
		$ms.readyOn:=Current date+$m.readyOnOffset
	End if
	$status:=$ms.save()
	If (Not($status.success))
		$ok:=False
	Else
		$manuscripts[$m.key]:=$ms
		$pos:=0
		For each ($t; $m.tasks)
			$pos:=$pos+1
			$task:=ds.ChecklistTasks.new()
			$task.manuscript:=$ms
			$task.taskTitle:=$t.title
			$task.taskKind:=$t.kind
			$task.isRequired:=$t.required
			$task.isDone:=$t.done
			$task.position:=$pos
			$task.note:=$t.note
			If ($t.done)
				$task.completedOn:=Current date-1
			End if
			$status:=$task.save()
			If (Not($status.success))
				$ok:=False
			End if
		End for each
		For each ($r; $m.rounds)
			$round:=ds.EditingRounds.new()
			$round.manuscript:=$ms
			$round.roundNo:=$r.roundNo
			$round.editorName:=$r.editor
			$round.openedOn:=Current date+$r.openedOffset
			If ($r.closedOffset#Null)
				$round.closedOn:=Current date+$r.closedOffset
			End if
			$round.outcome:=$r.outcome
			$round.summary:=$r.summary
			$status:=$round.save()
			If (Not($status.success))
				$ok:=False
			End if
		End for each
		For each ($a; $m.activity)
			$activity:=ds.ActivityLog.new()
			$activity.manuscript:=$ms
			$activity.eventOn:=Current date+$a.offset
			$activity.eventKind:=$a.kind
			$activity.message:=$a.message
			$status:=$activity.save()
			If (Not($status.success))
				$ok:=False
			End if
		End for each
		// releaseReady is seeded last so the release manuscript keeps its flag.
		If ($m.releaseReady)
			$ms.releaseReady:=True
			$status:=$ms.save()
			If (Not($status.success))
				$ok:=False
			End if
		End if
	End if
End for each
If ($ok)
	SetPref("seed.version"; String($seed.seedVersion))
	SetPref("seed.at"; String(Current date))
	VALIDATE TRANSACTION
	$seeded:=True
Else
	CANCEL TRANSACTION
	$seeded:=False
End if
return $seeded
