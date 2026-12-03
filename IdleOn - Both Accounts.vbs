Option Explicit

Dim WshShell, Fso, Exe, AppData, Profile1, Profile2, Command

Set WshShell = CreateObject("WScript.Shell")
Set Fso = CreateObject("Scripting.FileSystemObject")

Exe = "C:\PATH\TO\LegendsOfIdleon.exe"
AppData = WshShell.ExpandEnvironmentStrings("%APPDATA%")
Profile1 = AppData & "\IdleOn-Account1"
Profile2 = AppData & "\IdleOn-Account2"

If Not Fso.FileExists(Exe) Then
    MsgBox "LegendsOfIdleon.exe was not found." & vbCrLf & vbCrLf & _
           "Edit the Exe path near the top of this launcher.", _
           vbCritical, "IdleOn launcher"
    WScript.Quit 1
End If

If Not Fso.FolderExists(Profile1) Then Fso.CreateFolder Profile1
If Not Fso.FolderExists(Profile2) Then Fso.CreateFolder Profile2

Command = """" & Exe & """ --user-data-dir=""" & Profile1 & """"
WshShell.Run Command, 1, False

' This is a startup delay, not proof that the first game is fully loaded.
WScript.Sleep 5000

Command = """" & Exe & """ --user-data-dir=""" & Profile2 & """"
WshShell.Run Command, 1, False
