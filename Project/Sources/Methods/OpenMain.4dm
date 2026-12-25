// OpenMain -- open the constellation workspace in a non-blocking window.
#DECLARE()
var $win : Integer
$win:=Open form window("Constellation"; Plain form window)
SET WINDOW RECT(60; 40; 1460; 860)
DIALOG("Constellation"; New object("selectedID"; 0; "selectedTaskID"; 0); *)
