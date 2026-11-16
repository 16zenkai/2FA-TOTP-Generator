Set sh = CreateObject("WScript.Shell")
Set fso = CreateObject("Scripting.FileSystemObject")
root = fso.GetParentFolderName(fso.GetParentFolderName(WScript.ScriptFullName))
sh.CurrentDirectory = root
sh.Run """" & sh.ExpandEnvironmentStrings("%ProgramFiles%") & "\nodejs\node.exe"" """ & root & "\scripts\server.js""", 0, False
