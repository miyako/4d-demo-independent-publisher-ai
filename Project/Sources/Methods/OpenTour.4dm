// OpenTour -- open the guided tour as a separate non-blocking window.
#DECLARE()
var $win : Integer
$win:=Open form window("Tour"; Plain form window)
SET WINDOW RECT(450; 190; 950; 640)
DIALOG("Tour"; New object("step"; Num(GetPref("tour.step"))); *)
