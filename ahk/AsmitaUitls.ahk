#Requires AutoHotkey v2
#SingleInstance force
#Include %A_ScriptDir%
#Include .\Framework\Framework.ahk
SetTitleMatchMode 1

:oc:$field::
:oc:$fields::
:oc:$fld::
:oc:$col::
{
    data:=
    (
    "SELECT EntityDefinition.QualifiedApiName, QualifiedApiName, DataType
    FROM FieldDefinition
    WHERE QualifiedApiName IN `(''`)"

    )
    SendStringThroughClipboardPaste(data)
    SendInput "{Up}{End}{Left 2}"
}
:oc:$table::
:oc:$tables::
:oc:$tab::
{
    data:=
    (
    "SELECT EntityDefinition.QualifiedApiName, QualifiedApiName, DataType
    FROM FieldDefinition
    WHERE EntityDefinition.QualifiedApiName IN `(''`)"

    )
    SendStringThroughClipboardPaste(data)
    SendInput "{Up}{End}{Left 2}"
}

#q::
{
    ;~ if  (SubStr(A_ThisHotkey, 1, 1) != "+" )
    ;~ {
        ;~ CopyToClipboard()
    ;~ }
    data := A_Clipboard
    data:= RegExReplace(data, "\s*,\s*", "`r`n")   ; support comma

    data :=Trim(data,"`r`n") ; remove extra lines above and below
    data := StrReplace(data, "'", "''")
    array:= StrSplit(data, ["`s","`t","`r","`n"] ,,3)
    if(array.Length>0)
    {
        surroundChar := ""
        var := array[1]
        ;if (!IsNumber(var))
        ;{
            surroundChar := "'"
        ;}

        data:= RegExReplace(data, "`r`n",  surroundChar . "," . "" . surroundChar) ;replace new lines with surround char and newline
        data:= RegExReplace(data, "^", "(" . surroundChar)   ; replace beginning with paranthesis
        data:= RegExReplace(data, "$", surroundChar . ")")    ; replace beginning with paranthesis
        data:= " " . "IN"  . " " data . " "
        SendStringThroughClipboardPaste(data)
    }
}



;************************************  Window on top  *****************************************************
#Space::
{
    active_id := WinGetID("A")
    ExStyle:=WinGetExStyle("A")
    Curtitle:=WinGetTitle("A")

    Ico :=   A_ScriptDir . "\icon\pin2_red.ico"
    hIcon := DllCall( "LoadImage", "UInt",0, "Str","Ico", "UInt",1, "UInt",0, "UInt",0, "UInt","0x10" )
    ON_TOP_MARK_STR := "[*On Top*] "
    title:=""
    if (ExStyle & 0x8)  ; 0x8 is WS_EX_TOPMOST. i.e. window is already on top
    {
        ;refresh the icon
        SendMessage 0x80, 0, 0,, "ahk_id" .  active_id
        SendMessage 0x80, 1, 0,, "ahk_id" .  active_id

        ;parse the windwow title

        OnTopMarkStrLength:= StrLen(ON_TOP_MARK_STR)
        TitleBeginsWith:= SubStr(Curtitle,1,OnTopMarkStrLength)
        if(TitleBeginsWith==ON_TOP_MARK_STR)
        {
            OrgTitle :=  SubStr(Curtitle,OnTopMarkStrLength+1)
            title := OrgTitle
        }
    }
    else
    {
        ; this is for Calibre window's inputbox
        Gui ("+LastFound +OwnDialogs +AlwaysOnTop") ;put window on top
        WinSetStyle "+0x800000", "A"
        ;refresh the icon
         SendMessage 0x80, 0, hIcon,, "ahk_id" .  active_id
         SendMessage 0x80, 1, hIcon,, "ahk_id" . active_id
        Newtitle:=""
        if WinActive("ahk_class Qt5QWindowIcon") ;Asking for title for Calibre image window.
        {
            Newtitle:=InputBox ("Window, Please enter new title", "w380 h120", A_Clipboard)
        }else
        {
            OrgTitle := Curtitle
        }
        if ( Newtitle!="")
        {
            title := ON_TOP_MARK_STR . Newtitle
        } else
        {
           title := ON_TOP_MARK_STR . OrgTitle
        }

    }

    WinActivate "ahk_id " . active_id
    WinWaitActive "ahk_id " . active_id
    WinSetTitle  title
    WinSetAlwaysOnTop -1, "A" ; toggles always on top state!

    ;Clipboard:=orgTitle

}