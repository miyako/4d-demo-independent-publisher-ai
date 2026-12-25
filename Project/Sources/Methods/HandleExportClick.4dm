// HandleExportClick -- export the selected manuscript's readiness brief to the
// project's Exports folder, then refresh the activity trail.
#DECLARE($form : Object)
var $result : Object
If ($form.selectedID>0)
	$result:=Export_Brief($form.selectedID; "/PACKAGE/Exports")
Else
	$result:=New object("success"; False; "message"; "Select a manuscript first.")
End if
$form.statusMessage:=$result.message
If (Not($result.success))
	ALERT($result.message)
End if
Load_Constellation($form)
