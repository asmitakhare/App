#SingleInstance force
OrgClipboard:=""
;***************************************Google***************************************************
/* 
#g::
{
    CopyToClipboard()
    ;AutoTrim
    A_Clipboard := Trim(A_Clipboard)
    InvokeBrowser(A_Clipboard)
    RestoreClipboard()
}
;----------------------------copy windows title-------------------------------------
#c::
{
    CaptureTitle()
}
#!c::
{
    CaptureTitle()
    if (IsUrl(A_Clipboard))
        run (A_Clipboard)
}
;----------------------------copy windows text-------------------------------------
#+c::
{
    VarSetStrCapacity(&OutputVar, 1024)
    OutputVar:=WinGetText("A")
    A_Clipboard:=OutputVar
}
*/
CaptureTitle()
{
    A_Clipboard:=WinGetTitle("A")
    A_Clipboard:=RegExReplace(A_Clipboard,"\s*-\s*(?:.(?!-))+$","")
}
IsUrl(data){
    return RegExMatch(data,"https?:\/\/.*")
}
InvokeBrowser(data)
{
    if (IsUrl(data))
        run (%data%)
    else
        run ("https://www.google.com/search?q=`"" . data . "`"")
    return
}
;************************************************************************************************

;Active Directory
GetAccountNameFromEmail(email)
{
    ;ComObjError(false)
    objWMI := ComObjGet("winmgmts:\\.\root\directory\LDAP")
    objUsers := objWMI.ExecQuery("SELECT DS_sAMAccountName FROM ds_user where DS_mail = '" . email . "'")

    if (objUsers.Count > 0) {
        return objUsers.ItemIndex(0).DS_sAMAccountName
    }
    return ""
}

GetAccountNameFromDisplayName(displayName)
{
    ;ComObjError(false)
    objWMI := ComObjGet("winmgmts:\\.\root\directory\LDAP")
    objUsers := objWMI.ExecQuery("SELECT DS_sAMAccountName FROM ds_user where DS_displayName= '" . displayName . "'")

    if (objUsers.Count != 0) {
        return objUsers.ItemIndex(0).DS_sAMAccountName
    }
    return ""
}
GetDisplayNameFromEmail(email)
{
    ;ComObjError(false)
    objWMI := ComObjGet("winmgmts:\\.\root\directory\LDAP")
    objUsers := objWMI.ExecQuery("SELECT DS_displayName FROM ds_user where DS_mail = '" . email . "'")

    if (objUsers.Count != 0) {
        return objUsers.ItemIndex(0).DS_displayName
    }
    return ""
}
GetDisplayNameFromAccount(accountName)
{
    ;ComObjError(false)
    objWMI := ComObjGet("winmgmts:\\.\root\directory\LDAP")
    objUsers := objWMI.ExecQuery("SELECT DS_displayName FROM ds_user where DS_sAMAccountName = '" . accountName . "'")

    if (objUsers.Count != 0) {
        return objUsers.ItemIndex(0).DS_displayName
    }
    return ""
}

GetTextInput()
{
      ;MsgBox, The attempt to copy text onto the A_Clipboard failed.
      Gui ("+LastFound +OwnDialogs +AlwaysOnTop")
      text:= InputBox ("Copy attempt failed.","The attempt to copy the text has failed. Please enter text manually.","W420 H125")
      if (text!="")
      {
         return text
      } else
      {
         return ""
      }
}
SendStringThroughClipboardPaste(data)
{
    OrgClipboard:=A_Clipboard
    A_Clipboard:=""
    A_Clipboard:=data
    SendInput ("{CtrlDown}v{CtrlUp}")
    ClipWait (2)
    Sleep (500)
    A_Clipboard:=OrgClipboard
}
CaptureClipboard(c,prompt:=true)
{
    BackupClipboard()
    A_Clipboard:=""
	SendInput ("{CTRLDOWN}c{CTRLUP}")

    if (ClipWait(2)==0)
    {
        RestoreClipboard()
        if (prompt){
            text:=GetTextInput()
        }
        if(text=="")
        {
            return false
        }
        else
        {
            A_Clipboard:= text
            return true
        }
   }
    ;Trim the spaces
   A_Clipboard:= Trim(A_Clipboard)
    return true
}
PasteFromClipboard()
{
   SendInput ("{CTRLDOWN}v{CTRLUP}")
   ClipWait (2)
}
BackupClipboard()
{
    OrgClipboard:=A_Clipboard
}
RestoreClipboard()
{
    ;Restore A_Clipboard
    A_Clipboard:= OrgClipboard
    ClipWait (2)
}
CopyToClipboard(prompt:=true)
{
    return CaptureClipboard("c",prompt)
}

CutToClipboard(prompt:=true){
   return CaptureClipboard("x",prompt)
}
SelectLine()
{
    SendInput ("{End}{ShiftDown}{Home}{ShiftUp}")
}
SelectAll()
{
    SendInput ("^a")
}


SearchBrowserAndTab(txt, ntab)
{

    Send ("{CtrlDown}f{CtrlUp}")
    sleep (1000)
    Send (%txt%)
    Sleep (100)
    Send (1)
    Send ("{BackSpace}")
    sleep (500)
    Send ("{Enter}")
    sleep (500)
	send ("{Esc}")
    loop (ntab)
    {
        send ("{Tab}")
        Sleep (200)
    }
    Sleep (200)
}

WindowClickCenter(Title)
{
    SetTitleMatchMode (1)
    ;This function waits for the window to show up and get non-white element of the screen.
    ;it is a simulation of wait till window is load.

    if (WinWaitActive (Title,"" ,10)!=0)
    {
        MsgBox ("WinWait timed out.")
        return
    }
	WinActivate (Title)
    X:=0, Y:=0, Width:=0, Height=0
	WinGetPos ( &X, &Y, &Width, &Height, "A")
    MouseClick ("Left", Width/2, Height/2)
}
 WinWaitLoad(Title)
 {
    SetTitleMatchMode (1)
    ;This function waits for the window to show up and get non-white element of the screen.
    ;it is a simulation of wait till window is load.

    if (WinWaitActive (Title,"",10)==0)
    {
        MsgBox ("WinWait timed out.")
        return
    }
	WinActivate ("%Title%")
    X:=0, Y:=0, Width:=0, Height=0
	WinGetPos ( &X, &Y, &Width, &Height, "A")
	count:=0
	Loop
	{

		color:=PixelGetColor (Width/2, Height/2)
		color1:=PixelGetColor (Width/4, Height/2)
		color2:=PixelGetColor (Width/2, Height/4)
		color3:=PixelGetColor (Width/4, Height/4)
		if (!(color=0xFFFFFF && color1=0xFFFFFF && color2=0xFFFFFF && color3=0xFFFFFF ) || count>10)
		{
			Title:=WinGetTitle("A")
            return Title
		}
		count:=count+1
		Sleep (1000)
	}
 }

 RunWaitOne(command) {
    ; WshShell object: http://msdn.microsoft.com/en-us/library/aew9yb99
    shell := ComObject("WScript.Shell")
    ; Execute a single command via cmd.exe
    exec := shell.Exec("%A_ComSpec%  /C " command)
    ; Read and return the command's output
    result := exec.StdOut.ReadAll()
	;shell:= nothing
	return result
}

RunWaitMany(commands) {
    shell := ComObject("WScript.Shell")
    ; Open cmd.exe with echoing of commands disabled
    exec := shell.Exec("%A_ComSpec%  /Q /K echo off")
    ; Send the commands to execute, separated by newline
    exec.StdIn.WriteLine(commands "`nexit")  ; Always exit at the end!
    ; Read and return the output of all commands
	result :=exec.StdOut.ReadAll()
    return result
}
GetIPAndHost(str)
{
   ;thehub.corp.emc.com
   ;10.99.248.17
   datatype:="NONE"

   if (RegExMatch(str,"^(([0-9]|[1-9][0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-5])\.){3}([0-9]|[1-9][0-9]|1[0-9]{2}|2[0-4][0-9]|25[0-5])$")>0)
   {
       datatype:="IP"
   }
   else if (RegExMatch(str,"(?=^.{4,253}$)(^((?!-)[a-zA-Z0-9-^@]{1,63}(?<!-)\.)+[a-zA-Z^@]{2,63}(.*)?\.(com|net|info|edu|io|org|biz|gov|mil|name|tv|us|mobi)$)")>0)
   {
       datatype:="HOSTNAME"
   }
   else
   {
       return ""
   }

   command:= "nslookup " . str
   result:=RunWaitOne(command)
   resultList := StrSplit (result, "`r,`n")
   if (resultList[0]<7)
   {
        return "Non-existent domain"
   }
   nameline := resultList[0]-3
   ipline := resultList[0]-2

   nameList:=StrSplit(resultList[%nameline%], %A_Space%)
   ipList:=StrSplit(resultList[%ipline%], %A_Space%)

   if "Non-existent domain"
   if (datatype="IP")
   {
       return nameList[nameList[0]]
   }
   else  (datatype="HOSTNAME")
   {
       return ipList[ipList[0]]
   }
   return ""

}




