#Requires AutoHotkey v2.0
#Include motor_spammer.ahk

/**
 * ============================================================================
 * MACRO TOOL PRO - Frontend (main.ahk)
 * ============================================================================
 * Design Premium com Foco em Experiência do Usuário (UX/UI).
 * Implementa Dark Mode Nativo e Estética Moderna.
 */

; CONFIGURAÇÕES TÉCNICAS INICIAIS
; ----------------------------------------------------------------------------
A_IconTip := "Macro Tool Pro - Rodando"
TraySetIcon("shell32.dll", 45) ; Ícone de Desktop/Computador

; DEFINIÇÃO DINÂMICA DE TECLAS (Simplesmente adicione aqui para expandir a UI)
KeysArray := ["1", "2", "3", "4", "5", "F1", "F2", "F3", "F4", "F5"]
global ChkBoxes := Map()

; CORES E ESTÉTICA
Color_Background := "121212"    ; Fundo Dark Profundo
Color_Text       := "E0E0E0"    ; Texto Off-White (menos cansaço visual)
Color_Accent     := "BB86FC"    ; Lilás Vibrante (Acento Premium)
Color_Success    := "03DAC6"    ; Teal para Status ON
Color_Danger     := "CF6679"    ; Rosa para Status OFF

; CRIAÇÃO DA INTERFACE (GUI)
; ----------------------------------------------------------------------------
MainGui := Gui("+LastFound", "Macro Tool Pro - v1.1 SPAMMER")
MainGui.BackColor := Color_Background
MainGui.SetFont("s10 c" Color_Text, "Segoe UI")

; Aplicar Dark Mode na Barra de Título (Win10 e Win11)
SetDarkWindowFrame(MainGui.Hwnd, true)

; --- HEADER ---
MainGui.SetFont("s14 Bold c" Color_Accent)
MainGui.Add("Text", "w300 Center", "Macro Tool Pro")
MainGui.SetFont("s8 w400 c" Color_Text)
MainGui.Add("Text", "wp Center", "Configurações de Spam Nativo")
MainGui.Add("Text", "w280 h1 Background" Color_Text " 0x10") ; Linha Divisória

; --- CONTROLES GLOBAIS ---
MainGui.SetFont("s10 Bold")
MainGui.Add("Text", "x20 y+15", "DELAY (ms):")
DelayEdit := MainGui.Add("Edit", "x+10 yp-3 w60 Center cBlack", "50")
DelayUpDn := MainGui.Add("UpDown", "Range1-5000", 50)

; --- GRID DE TECLAS (GERAÇÃO DINÂMICA) ---
MainGui.Add("GroupBox", "x15 y+15 w270 h140 c" Color_Accent, " Teclas de Ativação ")
MainGui.SetFont("s9")

; Lógica de Grid: 2 colunas
For Index, KeyName in KeysArray {
    ; Alterna entre colunas
    col := Mod(Index - 1, 2)
    row := Floor((Index - 1) / 2)
    
    posX := 30 + (col * 130)
    posY := 125 + (row * 25)
    
    ; Cria a CheckBox Tri-State (v2 usa Check3)
    ; 0: Desligado | 1: Marcado (Teclas + Mouse) | -1: Indeterminado (Apenas Teclas)
    cb := MainGui.Add("Checkbox", "x" posX " y" posY " Check3 c" Color_Text, KeyName)
    cb.Value := 0
    cb.OnEvent("Click", HandleCheckClick)
    
    ; Armazena no Mapa Global para o Motor acessar
    ChkBoxes[KeyName] := cb
}

; --- BOTÃO DE STATUS ---
MainGui.SetFont("s11 Bold")
BtnStatus := MainGui.Add("Button", "x40 y+30 w220 h40 Default", "STATUS: DESLIGADO")
BtnStatus.SetFont("c" Color_Danger) ; Nota: Botões nativos ignoram 'c' em algumas versões, mas tentamos.
BtnStatus.OnEvent("Click", ToggleMotor)

; Exibe a GUI
MainGui.Show("w300 h350")

; --- INICIALIZAÇÃO DO MOTOR ---
SpammerMotor.Init(ChkBoxes)

; LÓGICA DE EVENTOS (HANDLERS)
; ----------------------------------------------------------------------------

HandleCheckClick(Ctrl, *) {
    ; No AHK v2 para Check3, os estados são: 0 (Off), 1 (Checked), -1 (Gray/Indeterminate)
    ; Ciclo Windows Padrão: 0 -> 1 -> -1 -> 0
    ; Queremos Ciclo Premium: 0 -> -1 (Teclas) -> 1 (Todas) -> 0 (Off)
    
    CurrentWindowsVal := Ctrl.Value
    If (CurrentWindowsVal == 1)      ; Era 0 -> Windows foi pra 1. Destino real: -1.
        Ctrl.Value := -1
    Else If (CurrentWindowsVal == -1) ; Era 1 -> Windows foi pra -1. Destino real: 0.
        Ctrl.Value := 0
    Else If (CurrentWindowsVal == 0)  ; Era -1 -> Windows foi pra 0. Destino real: 1.
        Ctrl.Value := 1

    SpammerMotor.ReloadKey(Ctrl)
}

ToggleMotor(*) {
    if (!SpammerMotor.IsActive) {
        Val := DelayEdit.Value
        SpammerMotor.StartEngine(Val)
        BtnStatus.Text := "STATUS: LIGADO (ON)"
        BtnStatus.Opt("+Background" Color_Success " cWhite")
    } else {
        SpammerMotor.StopEngine()
        BtnStatus.Text := "STATUS: DESLIGADO"
        BtnStatus.Opt("+Background" Color_Danger " cWhite")
    }
}

; FUNÇÃO AUXILIAR: DARK MODE FRAME
SetDarkWindowFrame(hwnd, boolEnable) {
    if VerCompare(A_OSVersion, "10.0.17763") >= 0 {
        attr := VerCompare(A_OSVersion, "10.0.18985") >= 0 ? 20 : 19
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", hwnd, "int", attr, "int*", boolEnable, "int", 4)
    }
}

; FECHAR APP
MainGui.OnEvent("Close", (*) => ExitApp())
