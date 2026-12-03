Option Explicit

' Copy this file for each additional account.
' Change Account4 below to a new, unique account number.
' The included template uses Account4 because Account1 and Account2
' are already assigned to the main and second account launchers.

Dim WshShell, Fso, Exe, AppData, ProfilePath, Command

Set WshShell = CreateObject("WScript.Shell")
Set Fso = CreateObject("Scripting.FileSystemObject")

Exe = "C:\PATH\TO\LegendsOfIdleon.exe"
AppData = WshShell.ExpandEnvironmentStrings("%APPDATA%")
ProfilePath = AppData & "\IdleOn-Account4"

If Not Fso.FileExists(Exe) Then
    MsgBox "LegendsOfIdleon.exe was not found." & vbCrLf & vbCrLf & _
           "Edit the Exe path near the top of this launcher.", _
           vbCritical, "IdleOn launcher"
    WScript.Quit 1
End If

If Not Fso.FolderExists(ProfilePath) Then
    Fso.CreateFolder ProfilePath
End If

Command = """" & Exe & """ --user-data-dir=""" & ProfilePath & """"
WshShell.Run Command, 1, False
