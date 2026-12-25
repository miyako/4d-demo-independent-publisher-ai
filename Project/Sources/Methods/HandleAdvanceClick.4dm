// HandleAdvanceClick -- move the selected manuscript one editorial stage on.
#DECLARE($form : Object)
var $result : Object
If ($form.selectedID>0)
	$result:=Advance_Stage($form.selectedID)
Else
	$result:=New object("success"; False; "message"; "Select a manuscript first.")
End if
$form.statusMessage:=$result.message
If (Not($result.success))
	ALERT($result.message)
End if
Load_Constellation($form)
