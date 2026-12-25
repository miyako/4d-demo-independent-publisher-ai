// Test_Acceptance -- the brief's acceptance scenario, end to end, against a
// fresh scratch data file. Run with a --data path that does not exist yet and
// --create-data. Writes Evidence/runtime/acceptance.json and prints PASS.
#DECLARE()
var $errors : Collection:=New collection()
var $notes : Collection:=New collection()
var $m : cs.ManuscriptsEntity
var $task : cs.ChecklistTasksEntity
var $proofTask : cs.ChecklistTasksEntity
var $result : Object
var $gate : Object
var $file : 4D.File
var $html : Text
Try
	SeedIfNeeded()
Catch
	$errors.push("Seed threw an error.")
End try
If (ds.Manuscripts.all().length # 5)
	$errors.push("Expected 5 seeded manuscripts, found "+String(ds.Manuscripts.getCount()))
End if
If (ds.ChecklistTasks.all().length # 18)
	$errors.push("Expected 18 seeded checklist tasks, found "+String(ds.ChecklistTasks.getCount()))
End if
If (ds.Stages.all().length # 5)
	$errors.push("Expected 5 seeded stages, found "+String(ds.Stages.getCount()))
End if
// 1. Agitate the gate: The Salt Harvest is in Proof with one required proof task open.
$m:=ds.Manuscripts.query("seedKey = :1"; "salt").first()
If ($m=Null)
	$errors.push("The Salt Harvest fixture is missing.")
Else
	var $saltID : Integer:=$m.ID
	$gate:=Gate_Status($saltID)
	If ($gate.allowed)
		$errors.push("Gate should be closed while the required proof task is open.")
	End if
	For each ($task; $m.tasks)
		If (($task.taskKind="Proof") & ($task.isRequired=True) & ($task.isDone=False))
			$proofTask:=$task
		End if
	End for each
	If ($proofTask=Null)
		$errors.push("The open required proof task was not found.")
	Else
		$result:=Mark_ReleaseReady($saltID)
		If ($result.success)
			$errors.push("Release was allowed while a required proof task was open.")
		Else
			$notes.push("Blocked before proof completion: "+$result.message)
		End if
		$m:=ds.Manuscripts.get($saltID)
		If ($m.releaseReady)
			$errors.push("releaseReady must stay false after a refused release.")
		End if
		// 2. Complete the required proof task.
		$result:=Complete_Task($proofTask.ID; True)
		If (Not($result.success))
			$errors.push("Could not complete the proof task: "+$result.message)
		End if
		$gate:=Gate_Status($saltID)
		If (Not($gate.allowed))
			$errors.push("Gate still blocked after the proof task was completed: "+$gate.summary)
		End if
		// 3. Release.
		$result:=Mark_ReleaseReady($saltID)
		If (Not($result.success))
			$errors.push("Release failed after the proof task was completed: "+$result.message)
		Else
			$notes.push("Released: "+$result.message)
		End if
		$m:=ds.Manuscripts.get($saltID)
		If (Not($m.releaseReady))
			$errors.push("releaseReady is false after a successful release.")
		End if
		If (($m.stage=Null) || ($m.stage.code#"Release"))
			$errors.push("Released manuscript is not in the Release stage.")
		End if
		If ($m.readyOn=Null)
			$errors.push("Released manuscript has no release date.")
		End if
		// 4. Export the readiness brief; check the document agrees with the record.
		$result:=Export_Brief($saltID; "/PACKAGE/Evidence/runtime")
		If (Not($result.success))
			$errors.push("Export failed: "+$result.message)
		Else
			$file:=File($result.path)
			If (($file=Null) || (Not($file.exists)))
				$errors.push("The exported brief file is missing.")
			Else
				$html:=$file.getText()
				If (Position("RELEASE READY"; $html)=0)
					$errors.push("The exported brief does not say RELEASE READY.")
				End if
				If (Position("The Salt Harvest"; $html)=0)
					$errors.push("The exported brief is missing the manuscript title.")
				End if
				$notes.push("Export written: "+$result.path)
			End if
		End if
		// 5. Reopen simulation: re-read persisted rows and confirm they still agree.
		$m:=ds.Manuscripts.query("seedKey = :1"; "salt").first()
		If (($m=Null) || (Not($m.releaseReady)))
			$errors.push("After reopening, the release flag is not persisted.")
		Else
			$gate:=Gate_Status($m.ID)
			If ($gate.allowed)
				$errors.push("After reopening, a released manuscript should be locked, not open.")
			End if
			$notes.push("Reopened record is still release ready; gate is locked.")
		End if
		// 6. A released checklist is locked.
		$result:=Complete_Task($proofTask.ID; False)
		If ($result.success)
			$errors.push("A task could be reopened on a released manuscript.")
		End if
	End if
End if
// 7. Move a sample manuscript through editing: Copyedit -> Proof adds the required proof task.
$m:=ds.Manuscripts.query("seedKey = :1"; "lantern").first()
If ($m=Null)
	$errors.push("The Lantern Census fixture is missing.")
Else
	$result:=Advance_Stage($m.ID)
	If (Not($result.success))
		$errors.push("Advance failed: "+$result.message)
	Else
		$m:=ds.Manuscripts.get($m.ID)
		If (($m.stage=Null) || ($m.stage.code#"Proof"))
			$errors.push("Advance did not land in Proof.")
		End if
		$gate:=Gate_Status($m.ID)
		If ($gate.allowed)
			$errors.push("The advanced manuscript should be gated by its new required proof task.")
		Else
			$notes.push("Advanced to Proof and gated: "+$gate.summary)
		End if
	End if
End if
// 8. Seeding is idempotent: a second call must not duplicate data.
If (SeedIfNeeded())
	$errors.push("SeedIfNeeded returned True on a second call.")
End if
If (ds.Manuscripts.all().length # 5)
	$errors.push("Seed duplicated manuscripts; count is "+String(ds.Manuscripts.getCount()))
End if
var $report : Object:=New object( \
	"test"; "Test_Acceptance"; \
	"passed"; ($errors.length=0); \
	"checkedAt"; String(Current date; "yyyy-MM-dd")+" "+String(Current time); \
	"notes"; $notes; \
	"errors"; $errors)
File("/PACKAGE/Evidence/runtime/acceptance.json").setText(JSON Stringify($report; *))
If ($errors.length=0)
	LOG EVENT(Into system standard outputs; "PASS"+Char(Line feed))
Else
	LOG EVENT(Into system standard outputs; "FAIL: "+$errors.join(" | ")+Char(Line feed))
End if
QUIT 4D
