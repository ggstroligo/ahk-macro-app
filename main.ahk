#Requires AutoHotkey v2.0
#Include motor_spammer.ahk
#SingleInstance Force

; ── Elevação para Administrador ──
if !A_IsAdmin
{
    try
    {
        Run('*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"')
    }
    catch
    {
        MsgBox("O script precisa de privilégios de administrador para funcionar.")
        ExitApp()
    }
}

/**
 * ============================================================================
 * MACRO TOOL PRO v2.0 - Premium Edition (Stability Update)
 * ============================================================================
 */

A_IconTip := "Macro Tool Pro - Rodando"
; Ícone inicial será definido no BuildMainGui

; DEFINIÇÃO DINÂMICA DE TECLAS (Carregamento do INI)
global KeysArray := []
try
{
    savedKeys := IniRead("config.ini", "Settings", "Keys", "1,2,3,4,5,F1,F2,F3,F4,F5")
    for _, k in StrSplit(savedKeys, ",")
    {
        if (Trim(k) != "")
        {
            KeysArray.Push(Trim(k))
        }
    }
}
catch
{
    KeysArray := ["1", "2", "3", "4", "5", "F1", "F2", "F3", "F4", "F5"]
}

global SavedGlobalHK := "F12"
try 
{
    SavedGlobalHK := IniRead("config.ini", "Settings", "GlobalHK", "F12")
}
catch
{
    ; Default F12
}
global CurrentBoundGlobal := ""

; ESTADO GLOBAL UI
global MainGui := ""
global TabCtrl := ""
global MapAvailable := Map()
global MapSelected := Map()
global ArrAvailableHwnds := []
global ArrSelectedHwnds := []
global ChkBoxes := Map()
global SidebarButtons := []
global LV_Buffs := ""
global LV_Gear := ""

; CORES GLOBAIS
global CLR_BG       := "0f0f1b"
global CLR_SIDEBAR  := "161625"
global CLR_CARD     := "1c1c30"
global CLR_TEXT     := "e0e0e0"
global CLR_DIM      := "888888"
global CLR_ACCENT   := "bb86fc"

; Permitir arrastar a janela
OnMessage(0x0201, WM_LBUTTONDOWN)

BuildMainGui()

BuildMainGui()
{
    global MainGui, TabCtrl, ChkBoxes, KeysArray, SavedGlobalHK, SidebarButtons
    global LB_Available, LB_Selected, BtnFocus, BtnAdd, BtnRefresh, BtnRemove
    global DelayEdit, MethodDDL, BtnStatus, HK_Global, LV_Buffs, LV_Gear

    MainGui := Gui("+LastFound -Caption +Border", "Macro Tool Pro v2.0")
    MainGui.BackColor := CLR_BG
    MainGui.SetFont("s10 c" CLR_TEXT, "Segoe UI")
    SetDarkWindowFrame(MainGui.Hwnd, true)
    
    ; Suporte a Alt+F4 e fechamento padrão
    MainGui.OnEvent("Close", (*) => ExitApp())
    
    ; --- SIDEBAR ---
    MainGui.Add("Progress", "x0 y0 w170 h650 Background" CLR_SIDEBAR " +Disabled")
    
    ; --- HEADER CONTROLS ---
    MainGui.SetFont("s10 Bold")
    btn_min := MainGui.Add("Button", "x730 y5 w30 h30", "-")
    btn_min.OnEvent("Click", (*) => WinMinimize(MainGui.Hwnd))
    
    btn_close := MainGui.Add("Button", "x765 y5 w30 h30", "X")
    btn_close.OnEvent("Click", (*) => ExitApp())

    ; LOGO
    MainGui.SetFont("s16 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "x15 y25 w140 BackgroundTrans", "⚡ MACRO")
    MainGui.SetFont("s9 Bold c" CLR_DIM)
    MainGui.Add("Text", "x15 y55 w140 BackgroundTrans", "TOOL PRO v2.0")

    ; BOTÕES SIDEBAR
    MainGui.SetFont("s11 w600 c" CLR_TEXT)
    btn_1 := MainGui.Add("Button", "x10 y120 w150 h45 +Left", "  🏡  Spammer")
    btn_1.OnEvent("Click", (*) => SwitchTab(1))
    
    btn_2 := MainGui.Add("Button", "x10 y+10 w150 h45 +Left", "  🧪  Buffs")
    btn_2.OnEvent("Click", (*) => SwitchTab(2))
    
    btn_3 := MainGui.Add("Button", "x10 y+10 w150 h45 +Left", "  ⚔️  Gear Switch")
    btn_3.OnEvent("Click", (*) => SwitchTab(3))
    
    btn_4 := MainGui.Add("Button", "x10 y+10 w150 h45 +Left", "  🎬  Sequências")
    btn_4.OnEvent("Click", (*) => SwitchTab(4))

    btn_5 := MainGui.Add("Button", "x10 y+10 w150 h45 +Left", "  🖥️  Janelas")
    btn_5.OnEvent("Click", (*) => SwitchTab(5))
    
    btn_6 := MainGui.Add("Button", "x10 y+10 w150 h45 +Left", "  ⚙️  Config")
    btn_6.OnEvent("Click", (*) => SwitchTab(6))
    
    SidebarButtons := [btn_1, btn_2, btn_3, btn_4, btn_5, btn_6]

    ; Botão Master na Sidebar (Cores Dinâmicas)
    MainGui.SetFont("s11 Bold")
    global BtnMaster := MainGui.Add("Text", "x10 y540 w150 h45 +Center +0x200 Background701a1a cRed", "● MACRO OFF")
    BtnMaster.OnEvent("Click", ToggleMotor)

    ; Botão Sair na base da Sidebar
    MainGui.SetFont("s10 Bold")
    btn_exit := MainGui.Add("Button", "x10 y595 w150 h40", "❌ Sair")
    btn_exit.OnEvent("Click", (*) => ExitApp())
    
    ; Ícone Inicial (App Padrão/Inativo) - Bandeja e Barra de Tarefas
    TraySetIcon("shell32.dll", 45)
    SetWindowIcon(MainGui.Hwnd, "shell32.dll", 45)

    ; --- CONTEÚDO ---
    TabCtrl := MainGui.Add("Tab3", "x170 y-35 w630 h680 -Wrap +Theme", ["S", "B", "G", "Q", "W", "C"])
    
    ; ABA 1: SPAMMER
    TabCtrl.UseTab(1)
    MainGui.SetFont("s16 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "x200 y40", "🚀 SPAMMER ULTRA-RÁPIDO")
    
    MainGui.SetFont("s10 w400")
    btn_add_k := MainGui.Add("Button", "x650 y40 w120 h35", "➕ Nova Tecla")
    btn_add_k.OnEvent("Click", PromptAddKey)

    MainGui.SetFont("s9 c" CLR_DIM)
    MainGui.Add("Text", "x200 y+5", "Configure as teclas para repetição instantânea ao segurar.")
    MainGui.Add("Progress", "x200 y+15 w570 h1 Background" CLR_DIM)

    MainGui.SetFont("s11 Bold c" CLR_TEXT)
    MainGui.Add("Text", "x200 y+20", "⏱ Delay (ms):")
    DelayEdit := MainGui.Add("Edit", "x+10 yp-3 w70 h25 Center Number Background" CLR_CARD " c" CLR_TEXT, 50)
    MainGui.Add("UpDown", "Range1-5000", 50)
    MainGui.Add("Text", "x+30 yp+3", "📡 Método:")
    MethodDDL := MainGui.Add("DropDownList", "x+10 yp-3 w180 Background" CLR_CARD " c" CLR_TEXT, ["AHI (Driver)", "ScanCode", "Standard", "SendPlay", "PostMsg (BG)"])
    MethodDDL.Value := 1

    ChkBoxes := Map()
    For Index, KeyName in KeysArray
    {
        col := Mod(Index - 1, 3)
        posX := 200 + (col * 190)
        posY := 180 + (Floor((Index - 1) / 3) * 35)
        
        ; Carrega o estado salvo (Default 0 = Off)
        savedVal := 0
        try 
        {
            savedVal := IniRead("config.ini", "States", KeyName, 0)
        }
        catch
        {
            savedVal := 0
        }

        cb := MainGui.Add("Checkbox", "x" posX " y" posY " w160 h30 Check3", " " KeyName)
        cb.Value := savedVal
        cb.OnEvent("Click", HandleCheckClick)
        ChkBoxes[KeyName] := cb
    }

    ; ABA 2: BUFFS
    TabCtrl.UseTab(2)
    MainGui.SetFont("s16 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "x200 y40", "🧪 BUFFS & TIMERS")
    LV_Buffs := MainGui.Add("ListView", "x200 y+20 w570 h300 Background" CLR_CARD " c" CLR_TEXT " Checked", ["Nome", "Tecla", "Intervalo (s)", "Status"])
    LV_Buffs.ModifyCol(1, 150), LV_Buffs.ModifyCol(2, 80), LV_Buffs.ModifyCol(3, 100), LV_Buffs.ModifyCol(4, 100)
    MainGui.Add("Button", "x200 y+10 w120 h35", "➕ Add Buff").OnEvent("Click", AddBuffDialog)
    MainGui.Add("Button", "x+10 yp w120 h35", "❌ Remover").OnEvent("Click", (*) => LV_Buffs.Delete(LV_Buffs.GetNext()))

    ; ABA 3: GEAR
    TabCtrl.UseTab(3)
    MainGui.SetFont("s16 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "x200 y40", "⚔️ GEAR SWITCH")
    LV_Gear := MainGui.Add("ListView", "x200 y+20 w570 h300 Background" CLR_CARD " c" CLR_TEXT, ["Nome", "Gatilho", "Ao Pressionar", "Ao Soltar"])
    LV_Gear.ModifyCol(1, 120), LV_Gear.ModifyCol(2, 80), LV_Gear.ModifyCol(3, 150), LV_Gear.ModifyCol(4, 150)
    MainGui.Add("Button", "x200 y+10 w120 h35", "➕ Add Gear").OnEvent("Click", AddGearDialog)

    ; ABA 4: SEQUÊNCIAS (NOVA)
    TabCtrl.UseTab(4)
    MainGui.SetFont("s16 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "x200 y40", "🎬 SEQUÊNCIAS COORDENADAS")
    global LV_Sequences := MainGui.Add("ListView", "x200 y+20 w570 h300 Background" CLR_CARD " c" CLR_TEXT " Checked", ["Nome", "Intervalo (s)", "Script (W:Janela, K:Tecla, S:Seg)"])
    LV_Sequences.ModifyCol(1, 120), LV_Sequences.ModifyCol(2, 80), LV_Sequences.ModifyCol(3, 350)
    LV_Sequences.OnEvent("ItemCheck", HandleSequenceCheck)

    MainGui.Add("Button", "x200 y+10 w140 h35", "➕ Add Sequência").OnEvent("Click", AddSequenceDialog)
    MainGui.Add("Button", "x+10 yp w110 h35", "⚡ Teste").OnEvent("Click", ManualTestSequence)
    MainGui.Add("Button", "x+10 yp w110 h35", "🖊️ Editar").OnEvent("Click", EditSequenceDialog)
    MainGui.Add("Button", "x+10 yp w110 h35", "❌ Remover").OnEvent("Click", RemoveSequence)

    ; ABA 5: JANELAS
    TabCtrl.UseTab(5)
    MainGui.SetFont("s16 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "x200 y40", "🖥️ GERENCIADOR DE JANELAS")
    LB_Available := MainGui.Add("ListBox", "x200 y80 w220 h350 +Multi Background" CLR_CARD " c" CLR_TEXT)
    LB_Available.OnEvent("Change", UpdateWinButtons)

    BtnFocus := MainGui.Add("Button", "x+15 y150 w40 h40", "👁")
    BtnAdd := MainGui.Add("Button", "xp y+10 w40 h40", "➡")
    BtnRefresh := MainGui.Add("Button", "xp y+10 w40 h40", "🔄")
    BtnRemove := MainGui.Add("Button", "xp y+10 w40 h40", "⬅")
    
    LB_Selected := MainGui.Add("ListBox", "x+15 y80 w220 h350 +Multi Background" CLR_CARD " c" CLR_TEXT)
    LB_Selected.OnEvent("Change", UpdateWinButtons)

    BtnFocus.OnEvent("Click", FocusSelected)
    BtnAdd.OnEvent("Click", AddSelected)
    BtnRefresh.OnEvent("Click", RefreshWindowList)
    BtnRemove.OnEvent("Click", RemoveSelected)

    ; Inicializa botões desabilitados
    UpdateWinButtons()

    ; ABA 6: SETTINGS
    TabCtrl.UseTab(6)
    MainGui.SetFont("s16 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "x200 y40", "⚙️ CONFIGURAÇÕES")
    MainGui.SetFont("s11 Bold c" CLR_TEXT)
    MainGui.Add("Text", "x200 y100", "Atalho Master:")
    HK_Global := MainGui.Add("Hotkey", "x+15 yp-5 w120 h30", SavedGlobalHK)
    HK_Global.OnEvent("Change", UpdateHotkeysGui)

    MainGui.Show("w800 h650")
    SwitchTab(1)
    
    LoadSequences()
    SpammerMotor.Init(ChkBoxes)
    ApplyHotkeys()
    RefreshWindowList()
}

SwitchTab(Idx)
{
    global TabCtrl
    TabCtrl.Choose(Idx)
}

PromptAddKey(*)
{
    global KeysArray
    ib := InputBox("Tecla (Ex: Q, F6, XButton1):", "Nova Tecla").Value
    if (ib == "")
    {
        return
    }
    nk := StrUpper(Trim(ib))
    for k in KeysArray
    {
        if (k == nk)
        {
            return
        }
    }
    KeysArray.Push(nk)
    try 
    {
        IniWrite(StrJoin(KeysArray, ","), "config.ini", "Settings", "Keys")
    }
    catch
    {
        ; Ignora
    }
    BuildMainGui()
}

StrJoin(arr, sep)
{
    str := ""
    for v in arr
    {
        str .= v sep
    }
    return RTrim(str, sep)
}

; --- UTILS ---

WM_LBUTTONDOWN(wParam, lParam, msg, hwnd)
{
    global MainGui
    if (hwnd == MainGui.Hwnd)
    {
        PostMessage(0xA1, 2,,, "ahk_id " hwnd)
    }
}

SetDarkWindowFrame(hwnd, boolEnable)
{
    if VerCompare(A_OSVersion, "10.0.17763") >= 0
    {
        attr := VerCompare(A_OSVersion, "10.0.18985") >= 0 ? 20 : 19
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", hwnd, "int", attr, "int*", boolEnable, "int", 4)
    }
}

SetWindowIcon(hwnd, iconPath, iconIndex)
{
    try
    {
        hIcon := LoadPicture(iconPath, "Icon" iconIndex, &type)
        SendMessage(0x80, 0, hIcon, hwnd) ; WM_SETICON (Small)
        SendMessage(0x80, 1, hIcon, hwnd) ; WM_SETICON (Big)
    }
    catch
    {
        ; Falha silenciosa se o ícone não puder ser carregado
    }
}

; --- HANDLERS ---

HandleCheckClick(Ctrl, *)
{
    val := Ctrl.Value
    if (val == 1)
    {
        Ctrl.Value := -1
    }
    else if (val == -1)
    {
        Ctrl.Value := 0
    }
    else if (val == 0)
    {
        Ctrl.Value := 1
    }
    
    ; Salva o novo estado
    keyName := Trim(Ctrl.Text)
    try
    {
        IniWrite(Ctrl.Value, "config.ini", "States", keyName)
    }
    catch
    {
        ; Ignora
    }

    SpammerMotor.ReloadKey(Ctrl)
}

ToggleMotor(*)
{
    global ArrSelectedHwnds, BtnMaster, MethodDDL, DelayEdit
    if (!SpammerMotor.IsActive)
    {
        SoundPlay "sfx/online.mp3"
        methods := Map(1, "AHI", 2, "ScanCode", 3, "Standard", 4, "SendPlay", 5, "PostMessage")
        if (methods.Has(MethodDDL.Value))
        {
            SpammerMotor.SetSendMethod(methods[MethodDDL.Value])
        }
        SpammerMotor.SetTargetWindows(ArrSelectedHwnds)
        SpammerMotor.StartEngine(DelayEdit.Value)
        
        ; Feedback Visual
        BtnMaster.Opt("Background1a701a cWhite")
        BtnMaster.Text := "● MACRO ON"
        TraySetIcon("imageres.dll", 233)
        SetWindowIcon(MainGui.Hwnd, "imageres.dll", 233)
    }
    else
    {
        SoundPlay "sfx/offline.mp3"
        SpammerMotor.StopEngine()
        
        ; Feedback Visual
        BtnMaster.Opt("Background701a1a cRed")
        BtnMaster.Text := "● MACRO OFF"
        TraySetIcon("shell32.dll", 45)
        SetWindowIcon(MainGui.Hwnd, "shell32.dll", 45)
    }
}

UpdateHotkeysGui(*)
{
    global HK_Global, SavedGlobalHK
    SavedGlobalHK := HK_Global.Value
    try
    {
        IniWrite(SavedGlobalHK, "config.ini", "Settings", "GlobalHK")
    }
    catch
    {
        ; Ignora
    }
    ApplyHotkeys()
}

ApplyHotkeys()
{
    global SavedGlobalHK, CurrentBoundGlobal
    if (CurrentBoundGlobal != "" && CurrentBoundGlobal != SavedGlobalHK)
    {
        try
        {
            Hotkey(CurrentBoundGlobal, "Off")
        }
        catch
        {
            ; Silencioso
        }
    }
    if (SavedGlobalHK != "")
    {
        try
        {
            Hotkey("~" SavedGlobalHK, (*) => ToggleMotor(), "On")
            CurrentBoundGlobal := SavedGlobalHK
        }
        catch
        {
            ; Silencioso
        }
    }
}

RefreshWindowList(*)
{
    global MapAvailable, MapSelected
    MapAvailable.Clear()
    For hwnd in WinGetList()
    {
        title := WinGetTitle(hwnd)
        try
        {
            pName := WinGetProcessName(hwnd)
        }
        catch
        {
            pName := ""
        }
        if (title == "" || InStr(title, "Macro Tool Pro") || title == "Program Manager")
        {
             continue
        }
        if (InStr(title, "Ragnarok") || InStr(pName, "rag", false))
        {
            if (!MapSelected.Has(hwnd))
            {
                MapAvailable[hwnd] := {title: title, pName: pName, display: "[" pName "] " title " (" hwnd ")"}
            }
        }
    }
    UpdateListsUI()
}

UpdateListsUI()
{
    global LB_Available, LB_Selected, MapAvailable, MapSelected, ArrAvailableHwnds, ArrSelectedHwnds
    ArrAvailableHwnds := []
    itemsA := []
    For hwnd, data in MapAvailable
    {
        ArrAvailableHwnds.Push(hwnd)
        itemsA.Push(data.display)
    }
    ArrSelectedHwnds := []
    itemsS := []
    For hwnd, data in MapSelected
    {
        ArrSelectedHwnds.Push(hwnd)
        itemsS.Push(data.display)
    }
    try
    {
        LB_Available.Delete()
        if (itemsA.Length > 0)
        {
            LB_Available.Add(itemsA)
        }
        LB_Selected.Delete()
        if (itemsS.Length > 0)
        {
            LB_Selected.Add(itemsS)
        }
    }
    catch
    {
        ; Silencioso
    }
}

AddSelected(*)
{
    global LB_Available, MapAvailable, MapSelected, ArrAvailableHwnds, MainGui
    val := LB_Available.Value
    hwndsToAdd := []
    
    if (IsObject(val))
    {
        for idx in val
        {
            hwndsToAdd.Push(ArrAvailableHwnds[idx])
        }
    }
    else if (IsNumber(val) && val > 0)
    {
        hwndsToAdd.Push(ArrAvailableHwnds[val])
    }

    if (hwndsToAdd.Length == 0)
    {
        return
    }

    for hwnd in hwndsToAdd
    {
        data := MapAvailable[hwnd]
        res := InputBox("Dê um apelido para esta janela (ex: AB, Musa, Tank):", "Apelidar Janela", "w300 h130", data.pName).Value
        if (res == "")
        {
            res := data.pName
        }
        
        nickname := StrUpper(Trim(res))
        data.nickname := nickname
        data.display := "[" nickname "] " data.title " (" hwnd ")"
        MapSelected[hwnd] := data
        
        ; Notifica o motor sobre o apelido
        SpammerMotor.UpdateNickname(nickname, hwnd)
    }
    RefreshWindowList()
}

RemoveSelected(*) {
    global LB_Selected, MapSelected, ArrSelectedHwnds
    val := LB_Selected.Value
    if (IsObject(val))
    {
        for idx in val
        {
            hwnd := ArrSelectedHwnds[idx]
            MapSelected.Delete(hwnd)
        }
        RefreshWindowList()
    }
    else if (IsNumber(val) && val > 0)
    {
        hwnd := ArrSelectedHwnds[val]
        MapSelected.Delete(hwnd)
        RefreshWindowList()
    }
}

FocusSelected(*)
{
    global LB_Available, LB_Selected, ArrAvailableHwnds, ArrSelectedHwnds
    valA := LB_Available.Value
    valS := LB_Selected.Value
    
    hwnd := 0
    if (IsObject(valA) && valA.Length > 0)
    {
        hwnd := ArrAvailableHwnds[valA[1]]
    }
    else if (IsNumber(valA) && valA > 0)
    {
        hwnd := ArrAvailableHwnds[valA]
    }
    else if (IsObject(valS) && valS.Length > 0)
    {
        hwnd := ArrSelectedHwnds[valS[1]]
    }
    else if (IsNumber(valS) && valS > 0)
    {
        hwnd := ArrSelectedHwnds[valS]
    }

    if (hwnd && WinExist(hwnd))
    {
        WinActivate(hwnd)
    }
}

AddBuffDialog(*)
{
    ibName := InputBox("Nome do Buff:", "Novo Buff").Value
    if (ibName == "")
    {
        return
    }
    ibKey := InputBox("Tecla (Ex: F5):", "Tecla").Value
    ibTime := InputBox("Intervalo (segundos):", "Timer").Value
    if (IsNumber(ibTime))
    {
        LV_Buffs.Add("Check", ibName, ibKey, ibTime, "Ativo")
        SpammerMotor.RegisterBuff(ibName, ibKey, Integer(ibTime) * 1000, true)
    }
}

AddGearDialog(*)
{
    ibName := InputBox("Nome (Ex: Set Burst):", "Gear Switch").Value
    if (ibName == "")
    {
        return
    }
    ibTrig := InputBox("Gatilho (Segurar qual tecla?):", "Trigger").Value
    ibP := InputBox("Teclas ao apertar (Separe por vírgula):", "Press").Value
    ibR := InputBox("Teclas ao soltar (Separe por vírgula):", "Release").Value
    LV_Gear.Add("", ibName, ibTrig, ibP, ibR)
    SpammerMotor.RegisterGearMacro(ibName, ibTrig, StrSplit(ibP, ","), StrSplit(ibR, ","))
}

AddSequenceDialog(*)
{
    ibName := InputBox("Nome da Sequência (ex: Combo Buff):", "Nova Sequência").Value
    if (ibName == "")
        return
        
    ibTime := InputBox("Intervalo de repetição (segundos):", "Timer").Value
    if (!IsNumber(ibTime))
        return
        
    prompt := "Comandos separados por vírgula:`n"
            . "W:NOME -> Muda para janela`n"
            . "K:TECLA -> Pressiona tecla`n"
            . "S:SEG -> Aguarda X seg`n`n"
            . "Ex: W:AB, K:F1, S:3, K:F2, W:Musa, K:F5"
            
    ibScript := InputBox(prompt, "Script da Sequência", "w400 h250").Value
    if (ibScript == "")
        return
        
    LV_Sequences.Add("Check", ibName, ibTime, ibScript)
    SpammerMotor.RegisterSequence(ibName, ibScript, Integer(ibTime) * 1000, true)
    
    ; Salva no INI: Formato Nome = Intervalo|Script|Active
    try {
        IniWrite(ibTime "|" ibScript "|1", "config.ini", "Sequences", ibName)
    }
}

EditSequenceDialog(*)
{
    global LV_Sequences
    row := LV_Sequences.GetNext()
    if (row == 0) {
        MsgBox("Selecione uma sequência na lista para editar.")
        return
    }

    oldName := LV_Sequences.GetText(row, 1)
    oldTime := LV_Sequences.GetText(row, 2)
    oldScript := LV_Sequences.GetText(row, 3)

    ibName := InputBox("Nome da Sequência:", "Editar Sequência", , oldName).Value
    if (ibName == "")
        return
        
    ibTime := InputBox("Intervalo de repetição (segundos):", "Editar Timer", , oldTime).Value
    if (!IsNumber(ibTime))
        return
            
    ibScript := InputBox("Script da Sequência:", "Editar Script", "w400 h250", oldScript).Value
    if (ibScript == "")
        return

    ; Se o nome mudou, remove o antigo
    if (ibName != oldName) {
        try {
            IniDelete("config.ini", "Sequences", oldName)
        }
        SpammerMotor.UnregisterSequence(oldName)
    }

    ; Atualiza na Lista
    LV_Sequences.Modify(row, , ibName, ibTime, ibScript)
    
    ; Mantém o estado ativo atual
    isChecked := LV_Sequences.GetNext(row-1, "Checked") ? 1 : 0
    
    ; Registra nova/editada
    SpammerMotor.RegisterSequence(ibName, ibScript, Integer(ibTime) * 1000, isChecked)
    
    ; Salva no INI
    try {
        IniWrite(ibTime "|" ibScript "|" isChecked, "config.ini", "Sequences", ibName)
    }
}

ManualTestSequence(*) {
    global LV_Sequences
    row := LV_Sequences.GetNext()
    if (row == 0) {
        MsgBox("Selecione uma sequência na lista para testar.")
        return
    }
    script := LV_Sequences.GetText(row, 3)
    SpammerMotor.ExecuteRawScript(script)
}

HandleSequenceCheck(LV, Item, Checked) {
    name := LV.GetText(Item, 1)
    script := LV.GetText(Item, 3)
    interval := LV.GetText(Item, 2)
    
    SpammerMotor.ToggleSequence(name, Checked)
    
    ; Atualiza no INI
    try {
        IniWrite(interval "|" script "|" Checked, "config.ini", "Sequences", name)
    }
}

RemoveSequence(*) {
    global LV_Sequences
    row := LV_Sequences.GetNext()
    if (row == 0)
        return
        
    name := LV_Sequences.GetText(row, 1)
    LV_Sequences.Delete(row)
    
    try {
        IniDelete("config.ini", "Sequences", name)
    }
}

LoadSequences() {
    global LV_Sequences
    try {
        data := IniRead("config.ini", "Sequences")
        if (data == "")
            return
            
        for line in StrSplit(data, "`n") {
            parts := StrSplit(line, "=", , 2)
            if (parts.Length < 2)
                continue
                
            name := parts[1]
            val := parts[2]
            
            subParts := StrSplit(val, "|", , 3)
            if (subParts.Length < 2)
                continue
                
            interval := subParts[1]
            script := subParts[2]
            active := (subParts.Length >= 3) ? Integer(subParts[3]) : 1
            
            row := LV_Sequences.Add(active ? "Check" : "-Check", name, interval, script)
            SpammerMotor.RegisterSequence(name, script, Integer(interval) * 1000, active)
        }
    }
    catch {
        ; Silencioso
    }
}

UpdateWinButtons(*)
{
    global LB_Available, LB_Selected, BtnAdd, BtnRemove, BtnFocus
    
    valA := LB_Available.Value
    valS := LB_Selected.Value

    ; Verifica se há itens selecionados de forma ultra-robusta (Array vs Número vs String)
    hasA := IsObject(valA) ? (valA.Length > 0) : (IsNumber(valA) ? (valA > 0) : false)
    hasS := IsObject(valS) ? (valS.Length > 0) : (IsNumber(valS) ? (valS > 0) : false)
    
    BtnAdd.Enabled := hasA
    BtnRemove.Enabled := hasS
    BtnFocus.Enabled := (hasA || hasS)
}
