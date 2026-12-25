// Brief_HTML -- render one manuscript's editorial readiness brief as a
// self-contained, printable HTML document. The status line is computed from
// the same persisted fields the gate uses, so reopening the app shows it again.
#DECLARE($msID : Integer) -> $html : Text
var $ms : cs.ManuscriptsEntity:=ds.Manuscripts.get($msID)
var $gate : Object:=Gate_Status($msID)
var $title : Text:="Untitled"
var $author : Text:=""
var $genre : Text:=""
var $synopsis : Text:=""
var $stageName : Text:=""
var $target : Text:=""
var $readyOn : Text:=""
var $status : Text:="NOT READY FOR RELEASE"
var $statusClass : Text:="gated"
If ($ms#Null)
	$title:=($ms.title#Null ? $ms.title : "Untitled")
	$author:=($ms.authorName#Null ? $ms.authorName : "")
	$genre:=($ms.genre#Null ? $ms.genre : "")
	$synopsis:=($ms.synopsis#Null ? $ms.synopsis : "")
	If ($ms.stage#Null)
		$stageName:=$ms.stage.stageName
	End if
	If ($ms.targetDate#Null)
		$target:=String($ms.targetDate; "yyyy-MM-dd")
	End if
	If ($ms.readyOn#Null)
		$readyOn:=String($ms.readyOn; "yyyy-MM-dd")
	End if
	If ($ms.releaseReady)
		$status:="RELEASE READY"
		$statusClass:="ready"
	End if
End if
$html:="<!DOCTYPE html>"+Char(10)
$html:=$html+"<html lang=\"en\"><head><meta charset=\"utf-8\">"+Char(10)
$html:=$html+"<title>"+EscapeHTML($title)+" - Editorial readiness brief</title>"+Char(10)
$html:=$html+"<style>"+Char(10)
$html:=$html+"body{margin:0;background:#0d1424;color:#e9e6df;font-family:Georgia,'Times New Roman',serif;}"+Char(10)
$html:=$html+"main{max-width:760px;margin:40px auto;background:#f6f1e6;color:#1d2433;padding:56px 64px;box-shadow:0 20px 60px rgba(0,0,0,.45);}"+Char(10)
$html:=$html+"h1{font-size:34px;line-height:1.1;margin:0 0 6px;}"+Char(10)
$html:=$html+"h2{font-size:13px;letter-spacing:.18em;text-transform:uppercase;border-bottom:1px solid #cfc5af;padding-bottom:6px;margin:34px 0 12px;color:#5c5342;}"+Char(10)
$html:=$html+".kicker{font-family:Arial,sans-serif;font-size:11px;letter-spacing:.22em;text-transform:uppercase;color:#8a7c5f;}"+Char(10)
$html:=$html+".meta{font-family:Arial,sans-serif;font-size:12px;color:#5c5342;}"+Char(10)
$html:=$html+".badge{display:inline-block;font-family:Arial,sans-serif;font-size:12px;font-weight:bold;letter-spacing:.12em;padding:8px 14px;border-radius:999px;margin:18px 0;}"+Char(10)
$html:=$html+".ready{background:#0f7a55;color:#fff;}.gated{background:#a5332f;color:#fff;}"+Char(10)
$html:=$html+"table{width:100%;border-collapse:collapse;font-family:Arial,sans-serif;font-size:13px;}"+Char(10)
$html:=$html+"th,td{text-align:left;padding:9px 8px;border-bottom:1px solid #ded5c3;vertical-align:top;}"+Char(10)
$html:=$html+"th{color:#5c5342;font-size:11px;letter-spacing:.08em;text-transform:uppercase;}"+Char(10)
$html:=$html+".done{color:#0f7a55;font-weight:bold;}.open{color:#a5332f;font-weight:bold;}"+Char(10)
$html:=$html+".note{font-style:italic;color:#5c5342;font-size:13px;}"+Char(10)
$html:=$html+"footer{margin-top:40px;font-family:Arial,sans-serif;font-size:11px;color:#8a7c5f;border-top:1px solid #cfc5af;padding-top:12px;}"+Char(10)
$html:=$html+"</style></head><body><main>"+Char(10)
$html:=$html+"<div class=\"kicker\">Editorial Constellation / Readiness Brief</div>"+Char(10)
$html:=$html+"<h1>"+EscapeHTML($title)+"</h1>"+Char(10)
$html:=$html+"<div class=\"meta\">"+EscapeHTML($author)+" &middot; "+EscapeHTML($genre)+" &middot; Stage: "+EscapeHTML($stageName)+" &middot; Target: "+EscapeHTML($target)+"</div>"+Char(10)
$html:=$html+"<div class=\"badge "+$statusClass+"\">"+$status+"</div>"+Char(10)
If ($ms#Null)
	$html:=$html+"<p class=\"note\">"+EscapeHTML($synopsis)+"</p>"+Char(10)
End if
$html:=$html+"<h2>Gate assessment</h2>"+Char(10)
$html:=$html+"<p>"+EscapeHTML($gate.summary)+"</p>"+Char(10)
$html:=$html+"<h2>Checklist</h2><table><thead><tr><th>Task</th><th>Kind</th><th>Requirement</th><th>Status</th><th>Note</th></tr></thead><tbody>"+Char(10)
var $task : cs.ChecklistTasksEntity
If ($ms#Null)
	For each ($task; $ms.tasks.orderBy("position"))
		var $cls : Text:="open"
		var $label : Text:="Open"
		If ($task.isDone)
			$cls:="done"
			$label:="Done"
		End if
		$html:=$html+"<tr><td>"+EscapeHTML($task.taskTitle)+"</td><td>"+EscapeHTML(($task.taskKind#Null ? $task.taskKind : ""))+"</td><td>"+($task.isRequired ? "Required" : "Optional")+"</td><td class=\""+$cls+"\">"+$label+"</td><td>"+EscapeHTML(($task.note#Null ? $task.note : ""))+"</td></tr>"+Char(10)
	End for each
End if
$html:=$html+"</tbody></table>"+Char(10)
$html:=$html+"<h2>Editing rounds</h2><table><thead><tr><th>Round</th><th>Editor</th><th>Closed</th><th>Outcome</th><th>Summary</th></tr></thead><tbody>"+Char(10)
var $round : cs.EditingRoundsEntity
If ($ms#Null)
	For each ($round; $ms.rounds.orderBy("roundNo"))
		var $closedText : Text:="open"
		If ($round.closedOn#Null)
			$closedText:=String($round.closedOn; "yyyy-MM-dd")
		End if
		$html:=$html+"<tr><td>"+String($round.roundNo)+"</td><td>"+EscapeHTML(($round.editorName#Null ? $round.editorName : ""))+"</td><td>"+$closedText+"</td><td>"+EscapeHTML(($round.outcome#Null ? $round.outcome : ""))+"</td><td>"+EscapeHTML(($round.summary#Null ? $round.summary : ""))+"</td></tr>"+Char(10)
	End for each
End if
$html:=$html+"</tbody></table>"+Char(10)
$html:=$html+"<footer>Exported "+String(Current date; "yyyy-MM-dd")+" at "+String(Current time)+". "+("Release stamp: "+$readyOn)+". Generated by Editorial Constellation.</footer>"+Char(10)
$html:=$html+"</main></body></html>"+Char(10)
return $html
