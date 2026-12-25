// Mark_ReleaseReady -- run the release gate and, only if it is clear, set the
// release flag, stamp the date and move the manuscript to the Release stage.
#DECLARE($msID : Integer) -> $result : Object
$result:=New object("success"; False; "message"; ""; "blockers"; New collection(); "manuscriptID"; $msID)
var $gate : Object:=Gate_Status($msID)
If (Not($gate.allowed))
	$result.message:="Release is gated. "+$gate.summary
	$result.blockers:=$gate.blockers
	return $result
End if
var $ms : cs.ManuscriptsEntity:=ds.Manuscripts.get($msID)
var $releaseSel : cs.StagesSelection:=ds.Stages.query("code = :1"; "Release")
If ($releaseSel.length=0)
	$result.message:="The Release stage is missing from the workflow."
	return $result
End if
$ms.stage:=$releaseSel.first()
$ms.releaseReady:=True
$ms.readyOn:=Current date
var $status : Object:=$ms.save()
If (Not($status.success))
	$result.message:="Could not save the release: "+String($status.statusText)
	return $result
End if
LogActivity($ms; "Release"; "Marked release-ready after every required gate was cleared.")
$result.success:=True
$result.message:=$ms.title+" is now release-ready."
return $result
