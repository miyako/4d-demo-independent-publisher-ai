// SetPref -- upsert one Preferences row. Business records are never touched.
#DECLARE($key : Text; $value : Text)
var $sel : cs.PreferencesSelection
$sel:=ds.Preferences.query("prefKey = :1"; $key)
var $row : cs.PreferencesEntity
If ($sel.length>0)
	$row:=$sel.first()
Else
	$row:=ds.Preferences.new()
	$row.prefKey:=$key
End if
$row.prefValue:=$value
var $status : Object:=$row.save()
