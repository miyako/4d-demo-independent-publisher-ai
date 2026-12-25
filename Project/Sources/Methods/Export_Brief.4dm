// Export_Brief -- write a manuscript's readiness brief as HTML into a folder.
// The file is regenerated on every export and contains the persisted status,
// so the document and the application agree after reopening.
#DECLARE($msID : Integer; $folderPath : Text) -> $result : Object
$result:=New object("success"; False; "path"; ""; "message"; "Export did not run.")
var $ms : cs.ManuscriptsEntity:=ds.Manuscripts.get($msID)
If ($ms=Null)
	$result.message:="Select a manuscript before exporting."
	return $result
End if
var $folder : 4D.Folder:=Folder($folderPath)
If (Not($folder.exists))
	var $made : Boolean:=$folder.create()
	If (Not($made))
		$result.message:="Could not create the export folder "+$folderPath+"."
		return $result
	End if
End if
var $fileName : Text:="ReadinessBrief-"+String($ms.ID)+".html"
var $file : 4D.File:=$folder.file($fileName)
var $html : Text:=Brief_HTML($msID)
Try
	$file.setText($html)
Catch
	$result.message:="The readiness brief could not be written."
	return $result
End try
If (Not($file.exists))
	$result.message:="The readiness brief could not be written."
	return $result
End if
$result.success:=True
$result.path:=$file.platformPath
$result.message:="Readiness brief exported: "+$fileName
LogActivity($ms; "Export"; "Readiness brief exported as "+$fileName+".")
return $result
