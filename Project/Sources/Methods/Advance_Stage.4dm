// Advance_Stage -- move one manuscript to the next editorial stage.
// The Release column is reachable only through Mark_ReleaseReady, which runs
// the gate. Entering Proof adds the required final-page proof task when the
// manuscript has none yet, so the gate always has something real to check.
#DECLARE($msID : Integer) -> $result : Object
$result:=New object("success"; False; "message"; ""; "manuscriptID"; $msID)
var $ms : cs.ManuscriptsEntity:=ds.Manuscripts.get($msID)
If ($ms=Null)
	$result.message:="The manuscript could not be found."
	return $result
End if
If ($ms.releaseReady)
	$result.message:="This manuscript is already released. Start a revision round instead."
	return $result
End if
var $stage : cs.StagesEntity:=$ms.stage
If ($stage=Null)
	$result.message:="The manuscript has no editorial stage."
	return $result
End if
var $nextSel : cs.StagesSelection:=ds.Stages.query("position > :1"; $stage.position).orderBy("position")
If ($nextSel.length=0)
	$result.message:="This manuscript is already in the final stage."
	return $result
End if
var $next : cs.StagesEntity:=$nextSel.first()
If ($next.code="Release")
	$result.message:="Release is reachable only through the release gate. Use Mark release-ready."
	return $result
End if
$ms.stage:=$next
var $status : Object:=$ms.save()
If (Not($status.success))
	$result.message:="Could not save the stage change: "+String($status.statusText)
	return $result
End if
// Entering Proof: guarantee the required proof task exists.
If ($next.code="Proof")
	var $hasProof : Boolean:=False
	var $task : cs.ChecklistTasksEntity
	For each ($task; $ms.tasks)
		If (($task.taskKind="Proof") & ($task.isRequired=True))
			$hasProof:=True
		End if
	End for each
	If (Not($hasProof))
		var $newTask : cs.ChecklistTasksEntity:=ds.ChecklistTasks.new()
		$newTask.manuscript:=$ms
		$newTask.taskTitle:="Proofread final pages against the typeset PDF"
		$newTask.taskKind:="Proof"
		$newTask.isRequired:=True
		$newTask.isDone:=False
		$newTask.position:=$ms.tasks.length+1
		$newTask.note:="Added automatically when the manuscript entered Proof."
		var $taskStatus : Object:=$newTask.save()
		If (Not($taskStatus.success))
			$result.message:="The manuscript moved, but the proof task could not be created."
			return $result
		End if
	End if
End if
LogActivity($ms; "Stage"; "Moved to "+$next.stageName+".")
$result.success:=True
$result.message:=$ms.title+" moved to "+$next.stageName+"."
return $result
