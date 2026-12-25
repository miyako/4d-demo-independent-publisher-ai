// LogActivity -- append an entry to a manuscript's editorial timeline.
// Silently returns when the manuscript is missing so callers stay simple.
#DECLARE($manuscript : cs.ManuscriptsEntity; $kind : Text; $message : Text)
If ($manuscript=Null)
	return
End if
var $entry : cs.ActivityLogEntity:=ds.ActivityLog.new()
$entry.manuscript:=$manuscript
$entry.eventOn:=Current date
$entry.eventKind:=$kind
$entry.message:=$message
var $status : Object:=$entry.save()
