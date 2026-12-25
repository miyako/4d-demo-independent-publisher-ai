// Submission form method -- validate and save a new manuscript at Intake.
// The new record also receives the three standard intake checklist tasks so
// every manuscript starts with a working, gated checklist.
var $event : Object:=FORM Event
Case of
	: ($event.code=On Load)
		If (Form.message=Null)
			Form.message:="Fields marked * are required. New submissions enter at Intake."
		End if
	: ($event.code=On Clicked)
		Case of
			: ($event.objectName="btnCancel")
				CANCEL
			: ($event.objectName="btnSave")
				var $title : Text:=Trim(String(Form.newTitle))
				var $author : Text:=Trim(String(Form.newAuthor))
				If ($title="")
					Form.message:="A title is required."
				Else
					If ($author="")
						Form.message:="An author name is required."
					Else
						If (Form.newWordCount<=0)
							Form.message:="Enter an estimated word count greater than zero."
						Else
							var $stageSel : cs.StagesSelection:=ds.Stages.query("code = :1"; "Intake")
							If ($stageSel.length=0)
								Form.message:="The Intake stage is missing from the workflow."
							Else
								var $ms : cs.ManuscriptsEntity:=ds.Manuscripts.new()
								$ms.title:=$title
								$ms.authorName:=$author
								$ms.genre:=Trim(String(Form.newGenre))
								$ms.stage:=$stageSel.first()
								$ms.wordCount:=Form.newWordCount
								If (Form.newTargetDate#Null)
									$ms.targetDate:=Form.newTargetDate
								Else
									$ms.targetDate:=Current date+30
								End if
								$ms.synopsis:=String(Form.newSynopsis)
								$ms.releaseReady:=False
								var $status : Object:=$ms.save()
								If (Not($status.success))
									Form.message:="The submission could not be saved. Nothing was created."
								Else
									var $pos : Integer:=0
									var $task : cs.ChecklistTasksEntity
									var $taskStatus : Object
									// 1. Manuscript file received (done)
									$pos:=$pos+1
									$task:=ds.ChecklistTasks.new()
									$task.manuscript:=$ms
									$task.taskTitle:="Manuscript file received"
									$task.taskKind:="Admin"
									$task.isRequired:=True
									$task.isDone:=True
									$task.position:=$pos
									$task.completedOn:=Current date
									$task.note:="Logged at submission intake."
									$taskStatus:=$task.save()
									// 2. Submission agreement signed
									$pos:=$pos+1
									$task:=ds.ChecklistTasks.new()
									$task.manuscript:=$ms
									$task.taskTitle:="Submission agreement signed"
									$task.taskKind:="Rights"
									$task.isRequired:=True
									$task.isDone:=False
									$task.position:=$pos
									$task.note:="Send the standard short-form agreement."
									$taskStatus:=$task.save()
									// 3. Editorial read and recommendation
									$pos:=$pos+1
									$task:=ds.ChecklistTasks.new()
									$task.manuscript:=$ms
									$task.taskTitle:="Editorial read and recommendation"
									$task.taskKind:="Edit"
									$task.isRequired:=True
									$task.isDone:=False
									$task.position:=$pos
									$task.note:="Assign two readers."
									$taskStatus:=$task.save()
									LogActivity($ms; "Intake"; "Submission received through the intake form.")
									Form.createdID:=$ms.ID
									Form.message:="Saved. The submission is now at Intake."
									ACCEPT
								End if
							End if
						End if
					End if
				End if
		End case
End case
