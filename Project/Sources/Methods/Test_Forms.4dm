// Test_Forms -- load each form and walk the workspace data loaders headlessly.
// This catches broken .4DForm JSON and missing object names without a display.
var $lines : Text:=""
var $ok : Boolean:=True
SeedIfNeeded()
var $name : Text
var $names : Collection:=New collection("Constellation"; "Submission"; "Tour")
For each ($name; $names)
	Try
		FORM LOAD($name)
		$lines:=$lines+"loaded "+$name+Char(Line feed)
	Catch
		$ok:=False
		$lines:=$lines+"FAILED to load "+$name+" -- "+Char(Line feed)
	End try
End for each
// Walk the Constellation data loaders with a real manuscript and task.
var $form : Object:=New object("selectedID"; 0; "selectedTaskID"; 0; "statusMessage"; "")
Load_Constellation($form)
$lines:=$lines+"manuscripts="+String($form.manuscripts.length)+" rows; selectedID="+String($form.selectedID)+Char(Line feed)
If ($form.manuscripts.length#5)
	$ok:=False
End if
If ($form.selectedID>0)
	Load_Detail($form)
	$lines:=$lines+"detail="+$form.detailTitle+" | gate="+$form.gateHeadline+" | tasks="+String($form.tasks.length)+" | rounds="+String($form.rounds.length)+" | activity="+String($form.activity.length)+Char(Line feed)
Else
	$ok:=False
	$lines:=$lines+"no manuscript selected after load"+Char(Line feed)
End if
// Tour content and submission open (cancelled programmatically by CANCEL is not
// possible headless, so only the data builders are exercised here).
var $tour : Object:=New object("step"; 0; "total"; 5)
Tour_Show($tour)
If ($tour.stepTitle="")
	$ok:=False
	$lines:=$lines+"tour step has no title"+Char(Line feed)
Else
	$lines:=$lines+"tour step: "+$tour.stepTitle+Char(Line feed)
End if
// The submission dialog itself needs a displayed window, so it is not
// opened here; its save logic is covered by compile plus the manual GUI run.
var $status : Text:="FAIL"
If ($ok)
	$status:="PASS"
End if
File("/PACKAGE/Evidence/runtime/forms.txt").setText($lines)
File("/PACKAGE/Evidence/runtime/forms.json").setText(JSON Stringify(New object("passed"; $ok; "notes"; $lines)))
File("/PACKAGE/Exports/forms-probe.4DformLoad.txt").setText($lines)
LOG EVENT(Into system standard outputs; $status+Char(Line feed))
QUIT 4D
