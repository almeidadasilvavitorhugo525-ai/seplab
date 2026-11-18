' Volux - abre o sistema como aplicativo (janela propria, sem barra do navegador).
' Liga o servidor em segundo plano se ele ainda nao estiver rodando.
' Uso: Volux.vbs            -> sistema principal
'      Volux.vbs tv.html    -> painel TV (abre maximizado)
Option Explicit

Const URL_BASE = "http://localhost:3000/"
Const URL_CHECK = "http://localhost:3000/api/network-info"

Dim WShell, FSO, pasta, navegador, i, pagina, URL_APP, janela
pagina = "separacao-pedidos_1.html"
If WScript.Arguments.Count > 0 Then pagina = WScript.Arguments(0)
URL_APP = URL_BASE & pagina
janela = " --window-size=1400,900"
If pagina = "tv.html" Then janela = " --start-maximized"
Set WShell = CreateObject("WScript.Shell")
Set FSO = CreateObject("Scripting.FileSystemObject")
pasta = FSO.GetParentFolderName(WScript.ScriptFullName)

Function ServidorRodando()
  Dim http
  ServidorRodando = False
  On Error Resume Next
  Set http = CreateObject("MSXML2.ServerXMLHTTP")
  http.setTimeouts 1000, 1000, 1000, 1000
  http.Open "GET", URL_CHECK, False
  http.Send
  If Err.Number = 0 Then
    If http.Status = 200 Then ServidorRodando = True
  End If
  On Error GoTo 0
End Function

' --- Banco de dados (MySQL do XAMPP): liga antes do servidor, se ainda nao estiver ligado ---
Const XAMPP = "C:\xampp"
Function MySQLRodando()
  MySQLRodando = False
  If FSO.FileExists(XAMPP & "\mysql\bin\mysqladmin.exe") Then
    MySQLRodando = (WShell.Run("""" & XAMPP & "\mysql\bin\mysqladmin.exe"" -u root -h 127.0.0.1 --connect-timeout=2 ping", 0, True) = 0)
  End If
End Function

If Not ServidorRodando() And FSO.FileExists(XAMPP & "\mysql\bin\mysqld.exe") Then
  If Not MySQLRodando() Then
    WShell.Run "cmd /c cd /d """ & XAMPP & """ && mysql\bin\mysqld --defaults-file=mysql\bin\my.ini --standalone", 0, False
    For i = 1 To 30
      WScript.Sleep 500
      If MySQLRodando() Then Exit For
    Next
    If Not MySQLRodando() Then
      MsgBox "O banco de dados (MySQL do XAMPP) nao ligou." & vbCrLf & _
             "O Volux vai abrir mesmo assim e salvar so no arquivo data.json." & vbCrLf & _
             "Abra o XAMPP, clique em Start no MySQL e depois reinicie o Volux.", vbExclamation, "Volux"
    End If
  End If
End If

If Not ServidorRodando() Then
  If Not FSO.FolderExists(pasta & "\node_modules") Then
    WShell.Run "cmd /c cd /d """ & pasta & """ && npm.cmd install", 1, True
  End If
  WShell.Run "cmd /c cd /d """ & pasta & """ && node server.js", 0, False
  For i = 1 To 20
    WScript.Sleep 500
    If ServidorRodando() Then Exit For
  Next
  If Not ServidorRodando() Then
    MsgBox "Nao foi possivel iniciar o servidor do Volux." & vbCrLf & _
           "Verifique se o Node.js esta instalado.", vbExclamation, "Volux"
    WScript.Quit 1
  End If
End If

navegador = ""
If FSO.FileExists(WShell.ExpandEnvironmentStrings("%ProgramFiles(x86)%") & "\Microsoft\Edge\Application\msedge.exe") Then
  navegador = WShell.ExpandEnvironmentStrings("%ProgramFiles(x86)%") & "\Microsoft\Edge\Application\msedge.exe"
ElseIf FSO.FileExists(WShell.ExpandEnvironmentStrings("%ProgramFiles%") & "\Microsoft\Edge\Application\msedge.exe") Then
  navegador = WShell.ExpandEnvironmentStrings("%ProgramFiles%") & "\Microsoft\Edge\Application\msedge.exe"
ElseIf FSO.FileExists(WShell.ExpandEnvironmentStrings("%ProgramFiles%") & "\Google\Chrome\Application\chrome.exe") Then
  navegador = WShell.ExpandEnvironmentStrings("%ProgramFiles%") & "\Google\Chrome\Application\chrome.exe"
End If

If navegador <> "" Then
  WShell.Run """" & navegador & """ --app=" & URL_APP & janela, 1, False
Else
  WShell.Run URL_APP
End If
