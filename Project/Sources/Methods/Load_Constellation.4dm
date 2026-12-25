// Load_Constellation -- rebuild the constellation list box from the database,
// keep the current selection by manuscript ID, then refresh the detail pane.
#DECLARE($form : Object)
var $rows : Collection:=New collection()
var $released : Integer:=0
var $openRequired : Integer:=0
var $m : cs.ManuscriptsEntity
var $row : Object
For each ($m; ds.Manuscripts.all().orderBy("stageID, title"))
	$row:=Row_FromManuscript($m)
	$rows.push($row)
	If ($m.releaseReady)
		$released:=$released+1
	End if
	$openRequired:=$openRequired+$row.requiredOpen
End for each
$form.manuscripts:=$rows
$form.summaryText:=String($rows.length)+" manuscripts  ·  "+String($released)+" release ready  ·  "+String($openRequired)+" required tasks open"
If ($form.selectedID=Null)
	$form.selectedID:=0
End if
var $selected : Object:=Null
var $r : Object
For each ($r; $rows)
	If ($r.ID=$form.selectedID)
		$selected:=$r
	End if
End for each
If (($selected=Null) & ($rows.length>0))
	$selected:=$rows[0]
	$form.selectedID:=$selected.ID
End if
$form.selectedRow:=$selected
$form.selected:=$selected
Load_Detail($form)
