SendMode "Input"  ; Recommended for new scripts due to its superior speed and reliability.
SetWorkingDir A_ScriptDir  ; Ensures a consistent starting directory.
;##### Master.ahk
path:="C:\Users\akhare\Apps\ahk"
;Run, "%path%\AutoHotkey\Any2Any\Any2Any.ahk"
Run path . "\AsmitaUitls.ahk"
Run path . "\RightClickDrag.ahk"
ExitApp