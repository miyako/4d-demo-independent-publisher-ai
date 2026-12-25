// Constellation form method -- one dispatcher for the workspace's buttons and
// list boxes. All business rules live in project methods (Gate_Status,
// Advance_Stage, Mark_ReleaseReady, Complete_Task, Export_Brief) so the same
// code paths can be exercised by the headless acceptance test.
var $event : Object:=FORM Event
Case of
	: ($event.code=On Load)
		Load_Constellation(Form)
	: ($event.code=On Selection Change)
		If ($event.objectName="lbManuscripts")
			If (Form.selected#Null)
				Form.selectedID:=Form.selected.ID
				Form.selectedRow:=Form.selected
				Form.selectedTaskID:=0
				Load_Detail(Form)
			End if
		End if
		If ($event.objectName="lbTasks")
			If (Form.selectedTask#Null)
				Form.selectedTaskID:=Form.selectedTask.ID
			End if
		End if
	: ($event.code=On Clicked)
		Case of
			: ($event.objectName="btnComplete")
				HandleTaskClick(Form; True)
			: ($event.objectName="btnReopen")
				HandleTaskClick(Form; False)
			: ($event.objectName="btnAdvance")
				HandleAdvanceClick(Form)
			: ($event.objectName="btnRelease")
				HandleReleaseClick(Form)
			: ($event.objectName="btnExport")
				HandleExportClick(Form)
			: ($event.objectName="btnNew")
				var $newID : Integer:=Submission_Open(Form)
				If ($newID>0)
					Form.selectedID:=$newID
					Form.statusMessage:="Submission saved at Intake. Add the first checklist tasks below."
					Load_Constellation(Form)
				End if
			: ($event.objectName="btnTour")
				OpenTour
		End case
End case
