// HandleTaskClick -- complete or reopen the checklist task selected in Form.
#DECLARE($form : Object; $done : Boolean)
var $result : Object
If ($form.selectedTask#Null)
	$result:=Complete_Task($form.selectedTask.ID; $done)
Else
	$result:=New object("success"; False; "message"; "Select a checklist task first.")
End if
$form.statusMessage:=$result.message
If (Not($result.success))
	ALERT($result.message)
End if
Load_Constellation($form)
