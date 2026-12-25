// GetPref -- read a value from the small Preferences key/value table.
// Returns "" when the key has never been stored.
#DECLARE($key : Text) -> $value : Text
var $sel : cs.PreferencesSelection
$sel:=ds.Preferences.query("prefKey = :1"; $key)
If ($sel.length>0)
	$value:=String($sel.first().prefValue)
Else
	$value:=""
End if
