// Tour form method -- step navigation for the guided tour. Progress is stored
// in Preferences so an interrupted tour resumes and a finished tour replays
// from the beginning.
var $event : Object:=FORM Event
Case of
	: ($event.code=On Load)
		If (Form.step=Null)
			Form.step:=0
		End if
		If ((Form.step<0) | (Form.step>4))
			Form.step:=0
		End if
		Tour_Show(Form)
	: ($event.code=On Clicked)
		Case of
			: ($event.objectName="btnTourBack")
				If (Form.step>0)
					Form.step:=Form.step-1
				End if
				SetPref("tour.step"; String(Form.step))
				Tour_Show(Form)
			: ($event.objectName="btnTourNext")
				If (Form.step<(Form.total-1))
					Form.step:=Form.step+1
					SetPref("tour.step"; String(Form.step))
					Tour_Show(Form)
				Else
					SetPref("tour.step"; "0")
					SetPref("tour.completed"; "1")
					CANCEL
				End if
			: ($event.objectName="btnTourSkip")
				SetPref("tour.step"; "0")
				SetPref("tour.completed"; "1")
				CANCEL
		End case
End case
