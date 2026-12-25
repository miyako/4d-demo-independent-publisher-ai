// HandleReleaseClick -- run the release gate for the selected manuscript and
// show every blocking reason when it refuses.
#DECLARE($form : Object)
var $result : Object
If ($form.selectedID>0)
	$result:=Mark_ReleaseReady($form.selectedID)
Else
	$result:=New object("success"; False; "message"; "Select a manuscript first."; "blockers"; New collection())
End if
$form.statusMessage:=$result.message
If (Not($result.success))
	var $detail : Text:=$result.message
	If ($result.blockers.length>0)
		$detail:=$detail+Char(10)+Char(10)+"• "+$result.blockers.join(Char(10)+"• ")
	End if
	ALERT($detail)
End if
Load_Constellation($form)
