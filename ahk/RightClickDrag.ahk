#SingleInstance force
#Include %A_ScriptDir%

SetWinDelay 2
CoordMode "Mouse"
return

CloseEdgeRightClickMenu()
{
    if (WinActive("ahk_exe msedge.exe"))
    {
        Curtitle:= WinGetTitle("A")
        if (!Curtitle)
            SendInput "{Alt}"
    }
}

~RButton::
{
    StartTime := A_TickCount ;PAS saving current time

    if (A_Cursor == "SizeWE" ||  A_Cursor == "SizeNS" || A_Cursor == "SizeNESW" || A_Cursor == "SizeNWSE")
    {
        ; Get the initial mouse position and window id, and
        ; abort if the window is maximized.
        KDE_X1:=0, KDE_Y1:=0, KDE_id:=0
        MouseGetPos &KDE_X1,&KDE_Y1,&KDE_id
        KDE_Win:=WinGetMinMax("ahk_id " . KDE_id)
        If (KDE_Win)
            return
        ; Get the initial window position and size.
        KDE_WinX1:=0,KDE_WinY1:=0,KDE_WinW:=0,KDE_WinH:=0
        WinGetPos &KDE_WinX1, &KDE_WinY1, &KDE_WinW, &KDE_WinH, "ahk_id " . KDE_id
        ; Define the window region the mouse is currently in.
        ; The four regions are Up and Left, Up and Right, Down and Left, Down and Right.
        If (KDE_X1 < KDE_WinX1 + KDE_WinW / 2)
            KDE_WinLeft := 1
        Else
            KDE_WinLeft := -1
        If (KDE_Y1 < KDE_WinY1 + KDE_WinH / 2)
            KDE_WinUp := 1
        Else
            KDE_WinUp := -1
        Loop
        {
            KDE_Button := GetKeyState("RButton","P") ; Break if button has been released.
            If (KDE_Button == 0)
            {
                ;PAS if it's drag then supress right click menu with ESC
                if ((A_TickCount - StartTime)>300)
                {
                    KeyWait "RButton"
                    SendInput "{Alt}"
                    CloseEdgeRightClickMenu()
                }
                break
            }
            MouseGetPos &KDE_X2,&KDE_Y2 ; Get the current mouse position.
            ; Get the current window position and size.
            WinGetPos &KDE_WinX1, &KDE_WinY1, &KDE_WinW, &KDE_WinH, "ahk_id " . KDE_id
            KDE_X2 -= KDE_X1 ; Obtain an offset from the initial mouse position.
            KDE_Y2 -= KDE_Y1
            ; Then, act according to the defined region.
            WinMove                KDE_WinX1 + (KDE_WinLeft+1)/2*KDE_X2  ; X of resized window
                                    , KDE_WinY1 +   (KDE_WinUp+1)/2*KDE_Y2  ; Y of resized window
                                    , KDE_WinW  -     KDE_WinLeft  *KDE_X2  ; W of resized window
                                    , KDE_WinH  -       KDE_WinUp  *KDE_Y2  ; H of resized window
                                    ,"ahk_id " . KDE_id
            KDE_X1 := (KDE_X2 + KDE_X1) ; Reset the initial position for the next iteration.
            KDE_Y1 := (KDE_Y2 + KDE_Y1)
        }
    }else
    {
        ActualN := MonitorGet(1, &MonitorLeft, &MonitorTop, &MonitorRight, &MonitorBottom)
        resolution := MonitorRight * MonitorBottom
        minResolution := 1920*1080
        if (resolution < minResolution)
        {
            return
        }
        ; Get the initial mouse position and window id, and
        ; abort if the window is maximized.
        MouseGetPos &KDE_X1,&KDE_Y1,&KDE_id
        KDE_Win:= WinGetMinMax("ahk_id " . KDE_id)
        If (KDE_Win)
        {
            Return
        }


        ; Get the initial window position.
        WinGetPos &KDE_WinX1, &KDE_WinY1, &KDE_WinW, &KDE_WinH,"ahk_id " . KDE_id
        Loop
        {
            ; PAS Changing LButton to RButton
            KDE_Button:=GetKeyState("RButton","P") ; Break if button has been released.
            If (KDE_Button == 0)
            {
                ;PAS if it's drag then supress right click menu with Alt
                if ((A_TickCount - StartTime)>300)
                {
                    KeyWait "RButton"
                    SendInput "{Alt}"
                    CloseEdgeRightClickMenu()
                }
                break
            }
            MouseGetPos &KDE_X2,&KDE_Y2 ; Get the current mouse position.
            KDE_X2 -= KDE_X1 ; Obtain an offset from the initial mouse position.
            KDE_Y2 -= KDE_Y1
            KDE_WinX2 := (KDE_WinX1 + KDE_X2) ; Apply this offset to the window position.
            KDE_WinY2 := (KDE_WinY1 + KDE_Y2)
            try
            {
                WinMove KDE_WinX2, KDE_WinY2, , , "ahk_id " . KDE_id ; Move the window to the new position.
            }
            catch
            {
                ;well what to do if we can't find window
            }


        }
    }

}
