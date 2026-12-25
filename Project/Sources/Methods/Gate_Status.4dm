// Gate_Status -- the release gate for one manuscript.
// A manuscript may be marked release-ready only when it is in Proof, every
// required checklist task is done, and at least one editing round is closed.
// Returns {allowed, blockers, summary, stageCode, stageName}.
#DECLARE($msID : Integer) -> $result : Object
$result:=New object("allowed"; False; "blockers"; New collection(); "summary"; ""; "stageCode"; ""; "stageName"; "")
var $ms : cs.ManuscriptsEntity:=ds.Manuscripts.get($msID)
If ($ms=Null)
	$result.blockers.push("The manuscript could not be found. Refresh and try again.")
	$result.summary:="The manuscript could not be found."
	return $result
End if
var $stage : cs.StagesEntity:=$ms.stage
If ($stage#Null)
	$result.stageCode:=$stage.code
	$result.stageName:=$stage.stageName
Else
	$result.blockers.push("No editorial stage is assigned.")
End if
If ($ms.releaseReady)
	$result.blockers.push("This manuscript is already marked release-ready.")
Else
	If (($result.stageCode#"Proof") & ($result.stageCode#""))
		$result.blockers.push("Advance the manuscript to Proof before release (currently "+$result.stageName+").")
	End if
	var $task : cs.ChecklistTasksEntity
	For each ($task; $ms.tasks)
		If (($task.isRequired=True) & ($task.isDone=False))
			$result.blockers.push("Required task still open: "+$task.taskTitle)
		End if
	End for each
	var $closed : Boolean:=False
	var $round : cs.EditingRoundsEntity
	For each ($round; $ms.rounds)
		If ($round.closedOn#Null)
			$closed:=True
		End if
	End for each
	If (Not($closed))
		$result.blockers.push("Close at least one editing round before release.")
	End if
End if
$result.allowed:=($result.blockers.length=0)
If ($result.allowed)
	$result.summary:="Every required proof gate is clear."
Else
	$result.summary:=$result.blockers.join(" ")
End if
return $result
