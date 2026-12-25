// Row_FromManuscript -- project one manuscript into a list-box row object.
// Shared by the constellation loader and the automated acceptance checks.
#DECLARE($m : cs.ManuscriptsEntity) -> $row : Object
var $open : Integer:=0
var $requiredTotal : Integer:=0
var $requiredDone : Integer:=0
var $total : Integer:=0
var $doneTotal : Integer:=0
var $task : cs.ChecklistTasksEntity
For each ($task; $m.tasks)
	$total:=$total+1
	If ($task.isDone)
		$doneTotal:=$doneTotal+1
	End if
	If ($task.isRequired)
		$requiredTotal:=$requiredTotal+1
		If ($task.isDone)
			$requiredDone:=$requiredDone+1
		Else
			$open:=$open+1
		End if
	End if
End for each
var $stage : cs.StagesEntity:=$m.stage
var $stageName : Text:="Unassigned"
var $stageCode : Text:=""
var $stagePosition : Integer:=0
var $accent : Text:="#7FB3D5"
If ($stage#Null)
	$stageName:=$stage.stageName
	$stageCode:=$stage.code
	$stagePosition:=$stage.position
	If ($stage.accent#Null)
		$accent:=$stage.accent
	End if
End if
var $status : Text:="Editing"
If ($m.releaseReady)
	$status:="Release ready"
Else
	If ($open>0)
		$status:="Gate: "+String($open)+" required open"
	End if
End if
var $target : Text:=""
If ($m.targetDate#Null)
	$target:=String($m.targetDate; "yyyy-MM-dd")
End if
$row:=New object( \
	"ID"; $m.ID; \
	"title"; ($m.title#Null ? $m.title : "Untitled"); \
	"author"; ($m.authorName#Null ? $m.authorName : ""); \
	"stageName"; $stageName; \
	"stageCode"; $stageCode; \
	"stagePosition"; $stagePosition; \
	"accent"; $accent; \
	"statusText"; $status; \
	"readyText"; ($m.releaseReady ? "Released" : "In progress"); \
	"progressText"; String($requiredDone)+" of "+String($requiredTotal)+" required tasks done"; \
	"requiredOpen"; $open; \
	"requiredTotal"; $requiredTotal; \
	"requiredDone"; $requiredDone; \
	"doneTotal"; $doneTotal; \
	"total"; $total; \
	"targetText"; $target)
return $row
