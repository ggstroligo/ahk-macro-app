#Requires AutoHotkey v2.0
#Include motor_spammer.ahk

; Mock controls for Init
ctrls := Map("A", {Value: 1, Text: "A"}, "B", {Value: 1, Text: "B"})
SpammerMotor.Init(ctrls)

; Create two test windows (Notepad)
Run "notepad.exe",,, &pid1
WinWait("ahk_pid " pid1)
hwnd1 := WinExist("ahk_pid " pid1)
WinSetTitle("TEST1", "ahk_id " hwnd1)

Run "notepad.exe",,, &pid2
WinWait("ahk_pid " pid2)
hwnd2 := WinExist("ahk_pid " pid2)
WinSetTitle("TEST2", "ahk_id " hwnd2)

; Register nicknames
SpammerMotor.UpdateNickname("AB", hwnd1)
SpammerMotor.UpdateNickname("MUSA", hwnd2)

; Set send method to Standard for testing (AHI needs driver)
SpammerMotor.SetSendMethod("Standard")

; Register sequence with 500ms interval for immediate start after engine on
SpammerMotor.RegisterSequence("TestMacro", "W:AB, K:A, S:1, W:MUSA, K:B, S:1", 500)

; Start engine
SpammerMotor.StartEngine(100)

; Manualmente disparar a primeira vez para não esperar o timer
SpammerMotor.ExecuteSequence("TestMacro")

MsgBox "Macro iniciada!`n`nObserve:`n1. Foco mudando para o Bloco 1`n2. Letra 'A' sendo digitada`n3. Espera de 2 segundos`n4. Foco mudando para o Bloco 2`n5. Letra 'B' sendo digitada`n`nVerifique os resultados e pressione OK para encerrar os processos."

SpammerMotor.StopEngine()
WinClose("ahk_id " hwnd1)
WinClose("ahk_id " hwnd2)
ExitApp()
