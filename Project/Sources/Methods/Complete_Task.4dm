// Complete_Task -- close or reopen one checklist task.
// Released manuscripts are locked: reopening a task after release is refused
// so the release gate cannot silently disagree with the flagged record.
#DECLARE($taskID : Integer; $done : Boolean) -> $result : Object
$result:=New object("success"; False; "message"; ""; "taskID"; $taskID)
var $task : cs.ChecklistTasksEntity:=ds.ChecklistTasks.get($taskID)
If ($task=Null)
	$result.message:="The checklist task could not be found."
	return $result
End if
var $ms : cs.ManuscriptsEntity:=$task.manuscript
If (($ms#Null) & ($ms.releaseReady=True))
	$result.message:="This manuscript is already released. Its checklist is locked; start a revision round instead."
	return $result
End if
If ($done)
	$task.isDone:=True
	$task.completedOn:=Current date
	$result.message:="Task completed: "+$task.taskTitle
Else
	$task.isDone:=False
	$task.completedOn:=Null
	$result.message:="Task reopened: "+$task.taskTitle
End if
var $status : Object:=$task.save()
If (Not($status.success))
	$result.message:="Could not save the task: "+String($status.statusText)
	return $result
End if
If ($ms#Null)
	LogActivity($ms; "Task"; $result.message)
End if
$result.success:=True
return $result
