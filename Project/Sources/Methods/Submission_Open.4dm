// Submission_Open -- modal intake form. Returns the new manuscript ID, or 0
// when the editor cancelled. The caller refreshes and selects the new record.
#DECLARE($caller : Object) -> $id : Integer
$id:=0
var $data : Object:=New object( \
	"newTitle"; ""; \
	"newAuthor"; ""; \
	"newGenre"; ""; \
	"newWordCount"; 0; \
	"newTargetDate"; Current date+30; \
	"newSynopsis"; ""; \
	"createdID"; 0; \
	"message"; "Fields marked * are required. New submissions enter at Intake.")
var $win : Integer
$win:=Open form window("Submission"; Plain form window)
SET WINDOW RECT(400; 200; 920; 640)
DIALOG("Submission"; $data)
CLOSE WINDOW($win)
If ($data.createdID#Null)
	$id:=$data.createdID
End if
return $id
