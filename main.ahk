#Requires AutoHotkey v2.0
#Include motor_spammer.ahk
#SingleInstance Force

; ── Elevação para Administrador ──
; GameGuard roda em nível kernel. Sem admin, UIPI bloqueia todos os inputs virtuais.
if !A_IsAdmin {
    try Run('*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"')
    ExitApp()
}

; ── Verificação de Versão ──
if (VerCompare(A_AhkVersion, "2.0") < 0) {
    MsgBox("Erro: Este script exige AutoHotkey v2.0 ou superior.`nVersão detectada: " A_AhkVersion, "Erro de Versão", "Iconx")
    ExitApp()
}

/**
 * ============================================================================
 * MACRO TOOL PRO v1.4 - Frontend (main.ahk)
 * ============================================================================
 * Interface otimizada:
 * - Seletor de Janelas "Lado a Lado" (Abertas vs Alvo)
 * - Filtro Rígido para processos Ragnarok/Ragexe nativo
 * - Fallback global caso a lista de Alvo esteja vazia
 */

A_IconTip := "Macro Tool Pro - Rodando"
TraySetIcon("shell32.dll", 45)

; DEFINIÇÃO DINÂMICA DE TECLAS
global KeysArray := []
try {
    savedKeys := IniRead("config.ini", "Settings", "Keys", "1, 2, 3, 4, 5, F1, F2, F3, F4, F5")
    for _, k in StrSplit(savedKeys, ",")
        if (Trim(k) != "")
            KeysArray.Push(Trim(k))
} catch {
    ; Falha se config não existir, assumiremos os defaults abaixo
}

if (KeysArray.Length == 0)
    KeysArray := ["1", "2", "3", "4", "5", "F1", "F2", "F3", "F4", "F5"]

global SavedGlobalHK := ""
global CurrentBoundGlobal := ""

try {
    SavedGlobalHK := IniRead("config.ini", "Settings", "GlobalHK", "F12")
} catch {
    SavedGlobalHK := "F12"
}

global ChkBoxes := Map()

; MAPAS GLOBAIS DE JANELAS
global MapAvailable := Map()
global MapSelected := Map()
global ArrAvailableHwnds := []
global ArrSelectedHwnds := []

; REFERÊNCIAS GLOBAIS UI
global MainGui := ""
global LB_Available := "", LB_Selected := ""
global BtnFocus := "", BtnAdd := "", BtnRefresh := "", BtnRemove := ""
global DelayEdit := "", DelayUpDn := "", MethodDDL := "", BtnStatus := ""

global IsWinMgrExpanded := false
global HK_Global := ""

; CORES GLOBAIS
global CLR_BG       := "1a1a2e"
global CLR_BG2      := "16213e"
global CLR_TEXT     := "e0e0e0"
global CLR_DIM      := "888888"
global CLR_ACCENT   := "bb86fc"

BuildMainGui()

BuildMainGui() {
    global MainGui, LB_Available, LB_Selected, BtnFocus, BtnAdd, BtnRefresh, BtnRemove
    global DelayEdit, DelayUpDn, MethodDDL, BtnStatus, ChkBoxes
    global KeysArray, MapAvailable, MapSelected, ArrAvailableHwnds, ArrSelectedHwnds
    global HK_Global, SavedGlobalHK
    
    ; Guarda estado anterior (se houver)
    oldDelay := 50
    oldMethod := 1
    oldChkValues := Map()
    if (MainGui) {
        ; Salva estado de Delay/Método e Checkboxes
        oldDelay := DelayEdit.Value
        oldMethod := MethodDDL.Value
        for key, cb in ChkBoxes
            oldChkValues[key] := cb.Value
        MainGui.Destroy()
    }
    
    MainGui := Gui("+LastFound +MinSize500x620", "Macro Tool Pro v1.4")
    MainGui.BackColor := CLR_BG
    MainGui.MarginX := 25
    MainGui.MarginY := 15
    MainGui.SetFont("s10 c" CLR_TEXT, "Segoe UI")
    SetDarkWindowFrame(MainGui.Hwnd, true)
    
    ; ==============================
    ; HEADER
    ; ==============================
    MainGui.SetFont("s20 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "xm w450 Center", "⚡ Macro Tool Pro")
    MainGui.SetFont("s9 w400 c" CLR_DIM)
    MainGui.Add("Text", "xm w450 Center", "Spammer de Inputs - Edição Ragnarok")
    MainGui.Add("Text", "xm y+10 w450 h2 Background" CLR_ACCENT " 0x10")
    
    ; ==================================
    ; GERENCIADOR LADO A LADO (EXPANSÍVEL)
    ; ==================================
    MainGui.SetFont("s10 Bold c" CLR_TEXT)
    btnToggleWin := MainGui.Add("Button", "xm y+15 w450 h30 Background" CLR_BG2, IsWinMgrExpanded ? "🔼  Ocultar Gerenciador de Janelas (Avançado)" : "🔽  Expandir Gerenciador de Janelas (Avançado)")
    btnToggleWin.OnEvent("Click", (*) => ToggleWinMgr())
    
    if (IsWinMgrExpanded) {
        MainGui.SetFont("s11 Bold c" CLR_ACCENT)
        MainGui.Add("Text", "xm y+15", "🎯  GERENCIADOR DE JANELAS DE JOGO")
        
        MainGui.SetFont("s9 w400 c" CLR_TEXT)
        MainGui.Add("Text", "xm y+5 w200", "Janelas Abertas:")
        MainGui.Add("Text", "x+50 yp w200", "Instâncias Alvo (Macro):")
        
        LB_Available := MainGui.Add("ListBox", "xm y+5 w200 h110 Multi Background" CLR_BG2 " c" CLR_TEXT)
        LB_Available.OnEvent("Change", UpdateBtnStates)
        
        BtnFocus   := MainGui.Add("Button", "x+10 yp+5 w30 h25 +Disabled", "👁")
        BtnFocus.OnEvent("Click", FocusSelected)
        BtnAdd     := MainGui.Add("Button", "xp y+2 w30 h25 +Disabled", "->")
        BtnAdd.OnEvent("Click", AddSelected)
        BtnRefresh := MainGui.Add("Button", "xp y+2 w30 h25", "🔄")
        BtnRefresh.OnEvent("Click", RefreshWindowList)
        BtnRemove  := MainGui.Add("Button", "xp y+2 w30 h25 +Disabled", "<-")
        BtnRemove.OnEvent("Click", RemoveSelected)
        
        LB_Selected := MainGui.Add("ListBox", "x+10 yp-55 w200 h110 Multi Background" CLR_BG2 " c" CLR_TEXT)
        LB_Selected.OnEvent("Change", UpdateBtnStates)
        
        MainGui.SetFont("s8 w400 c" CLR_DIM)
        MainGui.Add("Text", "xm y+5 w450 Center", "* Se a lista 'Instâncias Alvo' estiver vazia, o macro funcionará em TODAS as janelas.")
    }
    
    MainGui.Add("Text", "xm y+10 w450 h1 Background" CLR_DIM " 0x10")
    
    ; ==============================
    ; DELAY
    ; ==============================
    MainGui.SetFont("s11 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "xm y+15", "⏱  DELAY (ms)")
    MainGui.SetFont("s9 w400 c" CLR_TEXT)
    DelayEdit := MainGui.Add("Edit", "xm y+5 w80 h25 Center Number Background" CLR_BG2 " c" CLR_TEXT, oldDelay)
    DelayUpDn := MainGui.Add("UpDown", "Range1-5000", oldDelay)
    MainGui.Add("Text", "x+10 yp+3", "ms (Intervalo constante da skill)")
    
    ; ==============================
    ; MÉTODO DE ENVIO
    ; ==============================
    MainGui.SetFont("s11 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "xm y+15", "📡  MÉTODO DE ENVIO")
    MainGui.SetFont("s9 w400 c" CLR_TEXT)
    MethodDDL := MainGui.Add("DropDownList", "xm y+5 w220 Background" CLR_BG2 " c" CLR_TEXT, ["Driver Interception (AHI)", "Scan Code (Hardware)", "Padrão (SendInput)", "SendPlay (Journal)", "PostMessage (BG)"])
    MethodDDL.Value := oldMethod
    MainGui.SetFont("s8 w400 c" CLR_DIM)
    MainGui.Add("Text", "xm y+3 w450", "* Scan Code é o mais provável de funcionar com anti-cheats.")
    
    MainGui.Add("Text", "xm y+5 w450 h1 Background" CLR_DIM " 0x10")
    
    ; ==============================
    ; TECLAS DE ATIVAÇÃO
    ; ==============================
    MainGui.SetFont("s11 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "xm y+15", "⌨  TECLAS DE ATIVAÇÃO")
    
    BtnAddKey := MainGui.Add("Button", "x+180 yp-5 w100 h25", "➕ Nova Tecla")
    BtnAddKey.OnEvent("Click", PromptAddKey)
    
    MainGui.SetFont("s8 w400 c" CLR_DIM)
    MainGui.Add("Text", "xm y+2 w450", "☐ OFF  │  ☒ Só Tecla  │  ☑ Tecla + Mouse Click")
    
    MainGui.SetFont("s9 w400 c" CLR_TEXT)
    ChkBoxes := Map()
    For Index, KeyName in KeysArray {
        col := Mod(Index - 1, 2)
        posOpts := (Index == 1) ? "xm+10 y+10" : ((col == 0) ? "xm+10 y+5" : "x+130 yp")
        
        cb := MainGui.Add("Checkbox", posOpts " w140 h25 Check3 c" CLR_TEXT, " " KeyName)
        cb.Value := oldChkValues.Has(KeyName) ? oldChkValues[KeyName] : 0
        cb.OnEvent("Click", HandleCheckClick)
        ChkBoxes[KeyName] := cb
    }
    
    ; ==============================
    ; ATALHOS GLOBAIS E AUTOCLICK
    ; ==============================
    MainGui.SetFont("s11 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "xm y+15", "⚙  CONFIGURAÇÕES DE ATALHO")
    
    MainGui.Add("Text", "xm y+5 w120", "Atalho Master (Global):")
    HK_Global := MainGui.Add("Hotkey", "x+10 yp-2 w100", SavedGlobalHK)
    HK_Global.OnEvent("Change", UpdateHotkeysGui)
    
    MainGui.Add("Text", "xm y+10 w450 h1 Background" CLR_DIM " 0x10")

    ; ==============================
    ; STATUS E INÍCIO
    ; ==============================
    MainGui.SetFont("s14 Bold")
    txtStatus := SpammerMotor.IsActive ? "⏸  DESLIGAR MACRO (ON)" : "▶  LIGAR MACRO (OFF)"
    BtnStatus := MainGui.Add("Button", "xm y+20 w450 h50", txtStatus)
    BtnStatus.OnEvent("Click", ToggleMotor)
    
    ; FOOTER
    MainGui.SetFont("s8 w400 c" CLR_DIM)
    MainGui.Add("Text", "xm y+20 w450 Center", "Macro Tool Pro v1.4 │ Anti-Cheat Safe")
    
    MainGui.OnEvent("Close", (*) => ExitApp())
    MainGui.Show("w500 AutoSize")
    
    SpammerMotor.Init(ChkBoxes)
    ApplyHotkeys()
    if (MapAvailable.Count == 0 && MapSelected.Count == 0)
        RefreshWindowList()
    else
        UpdateListsUI()
}

PromptAddKey(*) {
    global KeysArray
    ib := InputBox("Digite a Nova Tecla (Ex: Q, Space, F6, XButton1):", "Adicionar Tecla", "w300 h130")
    if (ib.Result == "Cancel" || Trim(ib.Value) == "")
        return
        
    nk := StrUpper(Trim(ib.Value))
    
    vk := GetKeyVK(nk)
    sc := GetKeySC(nk)
    if (!vk && !sc) {
        MsgBox("Tecla inválida ou não reconhecida pelo AHK: " nk, "Erro", "Iconx")
        return
    }
    
    for existing in KeysArray {
        if (StrUpper(existing) == nk) {
            MsgBox("A tecla '" nk "' já está na lista!", "Aviso", "Icon!")
            return
        }
    }
    
    KeysArray.Push(nk)
    strKeys := ""
    for k in KeysArray
        strKeys .= k ","
    strKeys := RTrim(strKeys, ",")
    try {
        IniWrite(strKeys, "config.ini", "Settings", "Keys")
    }
    
    if (SpammerMotor.IsActive) {
        SpammerMotor.StopEngine()
    }
    
    BuildMainGui()
}


; ============================================================================
; HANDLERS
; ============================================================================

ToggleWinMgr(*) {
    global IsWinMgrExpanded
    IsWinMgrExpanded := !IsWinMgrExpanded
    BuildMainGui()
}

HandleCheckClick(Ctrl, *) {
    ; AHK já ciclou o valor nativamente (0→1→-1→0) ANTES deste evento disparar.
    ; Remapeamos para nosso ciclo: OFF(0) → Keys Only(-1) → Keys+Mouse(1) → OFF(0)
    val := Ctrl.Value
    if (val == 1)           ; AHK pôs 1 (vindo de 0). Queremos: -1 (Keys Only)
        Ctrl.Value := -1
    else if (val == -1)     ; AHK pôs -1 (vindo de 1). Queremos: 0 (OFF)
        Ctrl.Value := 0
    else if (val == 0)      ; AHK pôs 0 (vindo de -1). Queremos: 1 (Keys+Mouse)
        Ctrl.Value := 1
    SpammerMotor.ReloadKey(Ctrl)
}

ToggleMotor(*) {
    global ArrSelectedHwnds, BtnStatus, MethodDDL, DelayEdit
    if (!SpammerMotor.IsActive) {
        ; Play sound immediately for responsiveness
        SoundPlay "sfx/online.mp3"
        
        ; Configura método de envio selecionado
        methods := Map(1, "AHI", 2, "ScanCode", 3, "Standard", 4, "SendPlay", 5, "PostMessage")
        SpammerMotor.SetSendMethod(methods[MethodDDL.Value])
        ; Passa lista de janelas alvo
        SpammerMotor.SetTargetWindows(ArrSelectedHwnds)
        SpammerMotor.StartEngine(DelayEdit.Value)
        if (BtnStatus)
            BtnStatus.Text := "⏸  DESLIGAR MACRO (ON)"
    } else {
        SoundPlay "sfx/offline.mp3"
        SpammerMotor.StopEngine()
        if (BtnStatus)
            BtnStatus.Text := "▶  LIGAR MACRO (OFF)"
    }
}

UpdateHotkeysGui(*) {
    global HK_Global, SavedGlobalHK
    SavedGlobalHK := HK_Global.Value
    
    try IniWrite(SavedGlobalHK, "config.ini", "Settings", "GlobalHK")
    
    ApplyHotkeys()
}

ApplyHotkeys() {
    global SavedGlobalHK, CurrentBoundGlobal
    
    if (CurrentBoundGlobal != "" && CurrentBoundGlobal != SavedGlobalHK) {
        try Hotkey(CurrentBoundGlobal, "Off")
    }
    if (SavedGlobalHK != "") {
        try {
            Hotkey("~" SavedGlobalHK, ToggleMotorHotkey, "On")
            CurrentBoundGlobal := SavedGlobalHK
        } catch as e {
            try {
                Hotkey(SavedGlobalHK, ToggleMotorHotkey, "On") ; fallback sem ~
                CurrentBoundGlobal := SavedGlobalHK
            } catch as e2 {
                MsgBox("Erro ao vincular Atalho Global: " SavedGlobalHK "`n" e2.Message, "Erro", "Iconx")
            }
        }
    }
}

ToggleMotorHotkey(*) {
    static isPressing := false
    if (isPressing)
        return
    isPressing := true
    ToggleMotor()
    ; Aguarda soltar para evitar auto-repeat
    try {
        KeyWait(SavedGlobalHK)
    }
    isPressing := false
}

RefreshWindowList(*) {
    global MapAvailable, MapSelected
    MapAvailable.Clear()
    
    For hwnd in WinGetList() {
        title := WinGetTitle(hwnd)
        Try pName := WinGetProcessName(hwnd)
        pName := pName ?? ""
        
        if (title == "" || InStr(title, "Macro Tool Pro") || title == "Program Manager")
            continue
            
        ; Filtro restrito ao Ragnarok
        isRag := (InStr(title, "Ragnarok") || InStr(pName, "ragexe", false) || InStr(pName, "rag", false))
        if (!isRag)
            continue
            
        if (!MapSelected.Has(hwnd))
            MapAvailable[hwnd] := "[" pName "] " title " (" hwnd ")"
    }
    
    UpdateListsUI()
}

UpdateListsUI() {
    global LB_Available, LB_Selected, MapAvailable, MapSelected
    global ArrAvailableHwnds, ArrSelectedHwnds, IsWinMgrExpanded
    
    ArrAvailableHwnds := []
    itemsA := []
    For hwnd, entry in MapAvailable {
        ArrAvailableHwnds.Push(hwnd)
        itemsA.Push(entry)
    }
    
    ArrSelectedHwnds := []
    itemsS := []
    For hwnd, entry in MapSelected {
        ArrSelectedHwnds.Push(hwnd)
        itemsS.Push(entry)
    }
    
    if (!IsWinMgrExpanded)
        return
        
    try {
        LB_Available.Delete()
        if (itemsA.Length > 0)
            LB_Available.Add(itemsA)
            
        LB_Selected.Delete()
        if (itemsS.Length > 0)
            LB_Selected.Add(itemsS)
            
        UpdateBtnStates()
    }
}

UpdateBtnStates(*) {
    global LB_Available, LB_Selected, BtnFocus, BtnAdd, BtnRemove
    
    valA := LB_Available.Value
    valS := LB_Selected.Value
    
    ; Verifica seleções em ambas as listas
    hasSelA := (valA is Array) ? (valA.Length > 0) : (IsNumber(valA) && valA > 0)
    hasSelS := (valS is Array) ? (valS.Length > 0) : (IsNumber(valS) && valS > 0)
    
    ; Habilita Focus se houver algo selecionado em qualquer lista
    BtnFocus.Enabled := hasSelA || hasSelS
    
    ; Mantém lógica original para Adicionar/Remover
    BtnAdd.Enabled := hasSelA
    BtnRemove.Enabled := hasSelS
}

AddSelected(*) {
    global LB_Available, MapAvailable, MapSelected, ArrAvailableHwnds
    indices := LB_Available.Value
    if (Type(indices) != "Array")
        indices := [indices]
        
    For idx in indices {
        if (idx > 0 && idx <= ArrAvailableHwnds.Length) {
            hwnd := ArrAvailableHwnds[idx]
            MapSelected[hwnd] := MapAvailable[hwnd]
        }
    }
    RefreshWindowList()
}

RemoveSelected(*) {
    global LB_Selected, MapAvailable, MapSelected, ArrSelectedHwnds
    indices := LB_Selected.Value
    if (Type(indices) != "Array")
        indices := [indices]
        
    For idx in indices {
        if (idx > 0 && idx <= ArrSelectedHwnds.Length) {
            hwnd := ArrSelectedHwnds[idx]
            MapSelected.Delete(hwnd)
        }
    }
    RefreshWindowList()
}

FocusSelected(*) {
    global LB_Available, LB_Selected, ArrAvailableHwnds, ArrSelectedHwnds
    
    hwnd := 0
    
    ; Tenta capturar HWND da lista da Esquerda primeiro
    valA := LB_Available.Value
    indicesA := (valA is Array) ? valA : (valA > 0 ? [valA] : [])
    if (indicesA.Length > 0) {
        hwnd := ArrAvailableHwnds[indicesA[1]]
    } 
    ; Se não houver nada na esquerda, tenta na Direita
    else {
        valS := LB_Selected.Value
        indicesS := (valS is Array) ? valS : (valS > 0 ? [valS] : [])
        if (indicesS.Length > 0)
            hwnd := ArrSelectedHwnds[indicesS[1]]
    }

    if (hwnd && WinExist(hwnd)) {
        WinActivate(hwnd)
    }
}

SetDarkWindowFrame(hwnd, boolEnable) {
    if VerCompare(A_OSVersion, "10.0.17763") >= 0 {
        attr := VerCompare(A_OSVersion, "10.0.18985") >= 0 ? 20 : 19
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", hwnd, "int", attr, "int*", boolEnable, "int", 4)
    }
}


