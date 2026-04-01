#Requires AutoHotkey v2.0

BuildMainGui()
{
    global MainGui, TabCtrl, ChkBoxes, KeysArray, SavedGlobalHK, SidebarButtons
    global LB_Available, LB_Selected, BtnFocus, BtnAdd, BtnRefresh, BtnRemove
    global ChkLockWin, EditNick, BtnManualAdd, LastCapturedHwnd
    global DelayEdit, BtnStatus, HK_Global, LV_Buffs, LV_Gear

    MainGui := Gui("+LastFound -Caption +Border", "Macro Tool Pro v2.0")
    MainGui.BackColor := CLR_BG
    MainGui.SetFont(FONT_BODY, "Segoe UI")
    SetDarkWindowFrame(MainGui.Hwnd, true)
    
    ; Suporte a Alt+F4 e fechamento padrão
    MainGui.OnEvent("Close", (*) => ExitApp())
    
    ; --- SIDEBAR ---
    MainGui.Add("Progress", "x0 y0 w170 h700 Background" CLR_SIDEBAR " +Disabled")
    
    ; --- HEADER CONTROLS ---
    btn_min := MainGui.Add("Button", "x980 y5 w30 h30", "-")
    btn_min.OnEvent("Click", (*) => WinMinimize(MainGui.Hwnd))
    
    btn_close := MainGui.Add("Button", "x1015 y5 w30 h30", "X")
    btn_close.OnEvent("Click", (*) => ExitApp())

    ; LOGO
    MainGui.SetFont("s16 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "x15 y25 w140 BackgroundTrans", "⚡ MACRO")
    MainGui.SetFont("s9 Bold c" CLR_DIM)
    MainGui.Add("Text", "x15 y55 w140 BackgroundTrans", "TOOL PRO v2.0")

    ; BOTÕES SIDEBAR
    MainGui.SetFont(FONT_SIDEBAR)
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
    global BtnMaster := MainGui.Add("Text", "x10 y590 w150 h45 +Center +0x200 Background701a1a cRed", "● MACRO OFF")
    BtnMaster.OnEvent("Click", ToggleMotor)

    ; Botão Sair na base da Sidebar
    MainGui.SetFont("s10 Bold")
    btn_exit := MainGui.Add("Button", "x10 y645 w150 h45", "❌ Sair")
    btn_exit.OnEvent("Click", (*) => ExitApp())
    
    ; --- CONTEÚDO ---
    TabCtrl := MainGui.Add("Tab3", "x170 y-35 w880 h735 -Wrap +Theme", ["S", "B", "G", "Q", "W", "C"])
    
    ; ABA 1: SPAMMER
    TabCtrl.UseTab(1)
    MainGui.SetFont(FONT_TITLE)
    MainGui.Add("Text", "x200 y40 c" CLR_ACCENT, "🚀 SPAMMER ULTRA-RÁPIDO")
    
    MainGui.SetFont(FONT_CAPTION)
    MainGui.Add("Text", "x200 y+2 c" CLR_DIM, "Auto-repetição de alta performance via Driver Interception (AHI).")
    MainGui.Add("Progress", "x200 y+10 w575 h1 Background" CLR_DIM)

    ; LEGENDA TRI-STATE (Fase 1.3)
    MainGui.SetFont("s9 Bold")
    MainGui.Add("Text", "x200 y+15 c" CLR_DIM, "☐ Desativado")
    MainGui.Add("Text", "x+15 yp cYellow", "▣ Apenas Spam")
    MainGui.Add("Text", "x+15 yp cGreen", "☑ Spam + Auto-Click")

    ; DELAY CONTROL
    MainGui.SetFont(FONT_HEADING)
    MainGui.Add("Text", "x600 y110 c" CLR_TEXT, "⏱ Delay (ms):")
    global DelayEdit := MainGui.Add("Edit", "x+8 yp-3 w65 h25 Center Number Background" CLR_CARD " c" CLR_TEXT, 50)
    MainGui.Add("UpDown", "Range1-5000", 50)

    ; GRID QWERTY (Fase 1.4)
    global PresetRows := [
        ["F1","F2","F3","F4","F5","F6","F7","F8","F9"],
        ["Q","W","E","R","T","Y","U","I","O"],
        ["A","S","D","F","G","H","J","K","L"],
        ["Z","X","C","V","B","N","M",",","."]
    ]

    baseX := 200, baseY := 165
    ChkBoxes := Map()
    
    For rIndex, RowArray in PresetRows
    {
        For cIndex, KeyName in RowArray
        {
            posX := baseX + ((cIndex - 1) * 64)
            posY := baseY + ((rIndex - 1) * 45)
            
            ; Carrega o estado salvo
            savedVal := 0
            try {
                savedVal := IniRead("config.ini", "States", KeyName, 0) 
            } catch {
                
            }

            cb := MainGui.Add("Checkbox", "x" posX " y" posY " w60 h38 Check3", " " KeyName)
            cb.Value := savedVal
            cb.OnEvent("Click", HandleCheckClick)
            ChkBoxes[KeyName] := cb
        }
    }

    ; ÁREA DE REBIND E CUSTOM KEYS (Fase 1.5)
    MainGui.Add("Progress", "x200 y360 w575 h1 Background" CLR_DIM)
    
    MainGui.SetFont(FONT_HEADING)
    MainGui.Add("Text", "x200 y375 c" CLR_ACCENT, "TECLAS ADICIONAIS & REBIND")
    
    btn_rebind := MainGui.Add("Button", "x200 y405 w130 h35", "🔄 Rebind Grid")
    btn_rebind.OnEvent("Click", OpenRebindDialog)

    btn_add_k := MainGui.Add("Button", "x+10 yp w130 h35", "➕ Nova Tecla")
    btn_add_k.OnEvent("Click", PromptAddKey)

    ; Placeholder para teclas customizadas
    global CustomKeysContainer := MainGui.Add("Text", "x200 y450 w575 h20 BackgroundTrans", "(Teclas customizadas carregadas do config.ini)")
    UpdateCustomKeysList()


    ; ABA 2: BUFFS
    TabCtrl.UseTab(2)
    MainGui.SetFont(FONT_TITLE)
    MainGui.Add("Text", "x200 y40 c" CLR_ACCENT, "🧪 BUFFS & TIMERS")
    
    MainGui.SetFont(FONT_CAPTION)
    MainGui.Add("Text", "x200 y+2 c" CLR_DIM, "Gerencie o tempo de duração das suas habilidades e consumíveis.")
    MainGui.Add("Progress", "x200 y+10 w575 h1 Background" CLR_DIM)

    global IL_Buffs := IL_Create(10)
    LV_Buffs := MainGui.Add("ListView", "x200 y120 w575 h420 Background" CLR_CARD " c" CLR_TEXT " Checked +IconSmall", ["#", "Skill", "Tecla", "Intervalo (s)", "Stat"])
    LV_Buffs.SetImageList(IL_Buffs, 1) ; 1 = small icons
    LV_Buffs.ModifyCol(1, 40), LV_Buffs.ModifyCol(2, 220), LV_Buffs.ModifyCol(3, 80), LV_Buffs.ModifyCol(4, 110), LV_Buffs.ModifyCol(5, 100)
    
    LV_Buffs.OnEvent("ItemSelect", UpdateBuffButtons)

    MainGui.SetFont(FONT_HEADING)
    btn_add_b := MainGui.Add("Button", "x200 y560 w130 h35", "➕ Add Buff")
    btn_add_b.OnEvent("Click", AddBuffDialog)
    
    global BtnRemoveBuff := MainGui.Add("Button", "x+10 yp w130 h35", "❌ Remover")
    BtnRemoveBuff.Enabled := false
    BtnRemoveBuff.OnEvent("Click", RemoveBuff)

    ; ABA 3: GEAR
    TabCtrl.UseTab(3)
    MainGui.SetFont("s16 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "x200 y40", "⚔️ GEAR SWITCH")
    LV_Gear := MainGui.Add("ListView", "x200 y+20 w570 h300 Background" CLR_CARD " c" CLR_TEXT, ["Nome", "Gatilho", "Ao Pressionar", "Ao Soltar"])
    LV_Gear.ModifyCol(1, 120), LV_Gear.ModifyCol(2, 80), LV_Gear.ModifyCol(3, 150), LV_Gear.ModifyCol(4, 150)
    MainGui.Add("Button", "x200 y+10 w120 h35", "➕ Add Gear").OnEvent("Click", AddGearDialog)

    ; ABA 4: SEQUÊNCIAS (Fase 3)
    TabCtrl.UseTab(4)
    MainGui.SetFont(FONT_TITLE)
    MainGui.Add("Text", "x200 y40 c" CLR_ACCENT, "🎬 SEQUÊNCIAS COORDENADAS")
    
    MainGui.SetFont(FONT_CAPTION)
    MainGui.Add("Text", "x200 y+2 c" CLR_DIM, "Automatize trocas de janela e combos complexos entre múltiplos clientes.")
    MainGui.Add("Progress", "x200 y+10 w575 h1 Background" CLR_DIM)

    global LV_Sequences := MainGui.Add("ListView", "x200 y120 w575 h420 Background" CLR_CARD " c" CLR_TEXT " Checked", ["Nome", "Int (s)", "Preview do Script"])
    LV_Sequences.ModifyCol(1, 140), LV_Sequences.ModifyCol(2, 60), LV_Sequences.ModifyCol(3, 370)
    LV_Sequences.OnEvent("ItemCheck", HandleSequenceCheck)

    MainGui.SetFont(FONT_HEADING)
    MainGui.Add("Button", "x200 y560 w120 h35", "➕ Adicionar").OnEvent("Click", AddSequenceDialog)
    MainGui.Add("Button", "x+8 yp w90 h35", "⚡ Testar").OnEvent("Click", ManualTestSequence)
    MainGui.Add("Button", "x+8 yp w90 h35", "✏️ Editar").OnEvent("Click", EditSequenceDialog)
    MainGui.Add("Button", "x+8 yp w90 h35", "🗑 Remover").OnEvent("Click", RemoveSequence)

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
    
    ; --- NOVA ÁREA: CAPTURA MANUAL (Fase 3.2) ---
    MainGui.Add("Progress", "x200 y450 w575 h1 Background" CLR_DIM)
    MainGui.SetFont(FONT_HEADING)
    MainGui.Add("Text", "x200 y465 c" CLR_ACCENT, "📍 ADICIONAR VIA JANELA ATIVA (SHORTCUT)")
    
    MainGui.SetFont(FONT_BODY)
    global ChkLockWin := MainGui.Add("Checkbox", "x200 y495 h30", " Travar Janela Atual")
    ChkLockWin.OnEvent("Click", HandleLockWin)
    
    MainGui.Add("Text", "x400 y502", "Apelido:")
    global EditNick := MainGui.Add("Edit", "x455 y495 w150 h30 +Uppercase c" CLR_TEXT " Background" CLR_CARD)
    
    global BtnManualAdd := MainGui.Add("Button", "x620 y495 w155 h30", "➕ Adicionar Capturada")
    BtnManualAdd.OnEvent("Click", AddManualTarget)
    BtnManualAdd.Enabled := false

    ; Inicializa botões desabilitados
    UpdateWinButtons()

    ; ABA 6: SETTINGS
    TabCtrl.UseTab(6)
    MainGui.SetFont("s16 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "x200 y40", "⚙️ CONFIGURAÇÕES")
    MainGui.SetFont("s11 Bold c" CLR_TEXT)
    MainGui.Add("Text", "x200 y100", "Ativador Global:")
    HK_Global := MainGui.Add("Hotkey", "x+15 yp-5 w120 h30", SavedGlobalHK)
    HK_Global.OnEvent("Change", UpdateHotkeysGui)

    MainGui.Add("Text", "x200 y140", "Ativador Auto-Pot:")
    global HK_Visao := MainGui.Add("Hotkey", "x+15 yp-5 w120 h30", SavedVisaoHK)
    HK_Visao.OnEvent("Change", UpdateHotkeysGui)

    ; Opção Oculta/Discreta: Modo Desenvolvedor do Motor de Visão (Mostra Overlays)
    global ChkDebugVisao := MainGui.Add("Checkbox", "x200 y185 w350 h30", "Debug mode")
    try 
    { 
        ChkDebugVisao.Value := IniRead("config.ini", "Settings", "DebugVisao", 0) 
    } 
    catch 
    { 
    }
    ChkDebugVisao.OnEvent("Click", (ctrl, *) => IniWrite(ctrl.Value, "config.ini", "Settings", "DebugVisao"))

    ; --- RIGHT SIDEBAR: MOTOR VISÃO ---
    TabCtrl.UseTab() ; Sai das abas
    MainGui.SetFont("s12 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "x815 y40", "❤️ STATUS DE VIDA")
    
    MainGui.SetFont("s9 Bold c" CLR_DIM)
    global LblVisaoStatus := MainGui.Add("Text", "x815 y65 w220 cRed", "Status: 🔴 Não Mapeado")
    
    MainGui.SetFont("s10 w600 c" CLR_TEXT)
    global BtnMap := MainGui.Add("Button", "x815 y90 w220 h35", "🔍 Auto-Mapear (Buscar Barras)")
    BtnMap.OnEvent("Click", (*) => VisionMotor.AutoMap()) 
    
    MainGui.Add("Progress", "x815 y135 w220 h1 Background" CLR_DIM)
    
    ; --- BLOCO HP ---
    MainGui.SetFont("s11 Bold c" CLR_TEXT)
    MainGui.Add("Text", "x815 y145", "🩸 HP (Múltiplas Poções)")
    
    MainGui.SetFont("s10 w400")
    MainGui.Add("Text", "x815 y170", "Pot Alto:")
    global InputHpAlto := MainGui.Add("Edit", "x+5 yp-3 w40 h25 Center Number Background" CLR_CARD " c" CLR_TEXT, "80")
    MainGui.Add("Text", "x+2 yp+3", "%")
    global DdlHpAlto := MainGui.Add("DropDownList", "x+5 yp-3 w60 Background" CLR_CARD " c" CLR_TEXT, KeysArray)
    DdlHpAlto.Choose(1)
    
    MainGui.Add("Text", "x815 y205", "Pot Baixo:")
    global InputHpBaixo := MainGui.Add("Edit", "x+5 yp-3 w40 h25 Center Number Background" CLR_CARD " c" CLR_TEXT, "30")
    MainGui.Add("Text", "x+2 yp+3", "%")
    global DdlHpBaixo := MainGui.Add("DropDownList", "x+5 yp-3 w60 Background" CLR_CARD " c" CLR_TEXT, KeysArray)
    DdlHpBaixo.Choose(2)

    ; --- BLOCO SP ---
    MainGui.SetFont("s11 Bold c" CLR_TEXT)
    MainGui.Add("Text", "x815 y250", "💧 SP (Múltiplas Poções)")
    
    MainGui.SetFont("s10 w400")
    MainGui.Add("Text", "x815 y275", "Pot Alto:")
    global InputSpAlto := MainGui.Add("Edit", "x+5 yp-3 w40 h25 Center Number Background" CLR_CARD " c" CLR_TEXT, "60")
    MainGui.Add("Text", "x+2 yp+3", "%")
    global DdlSpAlto := MainGui.Add("DropDownList", "x+5 yp-3 w60 Background" CLR_CARD " c" CLR_TEXT, KeysArray)
    DdlSpAlto.Choose(3)
    
    MainGui.Add("Text", "x815 y310", "Pot Baixo:")
    global InputSpBaixo := MainGui.Add("Edit", "x+5 yp-3 w40 h25 Center Number Background" CLR_CARD " c" CLR_TEXT, "10")
    MainGui.Add("Text", "x+2 yp+3", "%")
    global DdlSpBaixo := MainGui.Add("DropDownList", "x+5 yp-3 w60 Background" CLR_CARD " c" CLR_TEXT, KeysArray)
    DdlSpBaixo.Choose(4)

    MainGui.Add("Progress", "x815 y355 w220 h1 Background" CLR_DIM)
    
    MainGui.SetFont("s11 Bold")
    global BtnMasterVisao := MainGui.Add("Checkbox", "x815 y370 w220 h35 Check3", "  Ligar/Desligar Auto-Pot")
    BtnMasterVisao.OnEvent("Click", (*) => VisionMotor.ToggleUI())
    
    ; --- DEBUG INFO TEMPO REAL (AREA EXPANDIDA PARA OCR) ---
    MainGui.SetFont("s8 w600 c" CLR_DIM)
    global LblDebugHP := MainGui.Add("Text", "x815 y415 w225 h15", "HP: Carregando...")
    global LblDebugSP := MainGui.Add("Text", "x815 y435 w225 h15", "SP: Carregando...")    
    MainGui.Show("w1050 h700")
    SwitchTab(1)
    
    LoadBuffs()
    LoadSequences()
    SpammerMotor.Init(ChkBoxes)
    VisionMotor.Init()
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
    global KeysArray, MainGui, PresetRows
    ib := InputBox("Tecla (Ex: Q, F6, XButton1):", "Nova Tecla").Value
    if (ib == "")
        return
        
    nk := StrUpper(Trim(ib))
    
    ; Verifica se já existe no grid padrão
    for rowIdx, rowArray in PresetRows
        for k in rowArray
            if (k == nk)
                return

    ; Verifica se já existe na KeysArray (custom)
    for k in KeysArray
        if (k == nk)
            return

    KeysArray.Push(nk)
    try {
        IniWrite(StrJoin(KeysArray, ","), "config.ini", "Settings", "Keys")
    } catch {
        
    }
    
    UpdateCustomKeysList()
}

UpdateCustomKeysList()
{
    global KeysArray, ChkBoxes, MainGui, CustomKeysContainer, CLR_CARD, CLR_TEXT
    
    ; Por simplicidade na v2.0, vamos apenas recriar a GUI principal para garantir alinhamento perfeito
    ; BuildMainGui() 
}

OpenRebindDialog(*)
{
    global PresetRows, MainGui, CLR_BG, CLR_TEXT, CLR_ACCENT
    
    RebindGui := Gui("+Owner" MainGui.Hwnd " +ToolWindow", "Rebind de Grid")
    RebindGui.BackColor := CLR_BG
    RebindGui.SetFont("s10 c" CLR_TEXT)
    
    RebindGui.Add("Text", "w300", "Selecione a tecla do Grid:")
    
    flatList := []
    for row in PresetRows
        for k in row
            flatList.Push(k)
            
    ddl := RebindGui.Add("DropDownList", "w300", flatList)
    
    RebindGui.Add("Text", "y+15", "Clique no botão e pressione a nova tecla:")
    btnCapt := RebindGui.Add("Button", "w300 h40", "Aguardando seleção...")
    
    btnCapt.OnEvent("Click", (*) => StartCapture(ddl.Text, btnCapt, RebindGui))
    
    RebindGui.Add("Button", "y+20 w300 h35", "Concluído").OnEvent("Click", (*) => RebindGui.Destroy())
    RebindGui.Show()
}

StartCapture(originalKey, btnCtrl, parentGui)
{
    if (originalKey == "") {
        MsgBox("Selecione uma tecla no Dropdown primeiro.")
        return
    }
    
    btnCtrl.Text := "PRESSIONE A TECLA..."
    
    ; Helper to capture input reliably in AHK v2
    ih := InputHook("L1 M")
    ih.Start()
    ih.Wait()
    captured := ih.EndKey
    if (captured == "") captured := ih.Input
    
    if (captured != "") {
        btnCtrl.Text := "Mapeado: " captured
        try {
            IniWrite(captured, "config.ini", "Rebinds", originalKey)
            MsgBox("Tecla " originalKey " agora emula " captured ". (Reinicie o app para aplicar visualmente)")
        } catch {
            
        }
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
    global ArrSelectedHwnds, BtnMaster, DelayEdit
    if (!SpammerMotor.IsActive)
    {
        SoundPlay "sfx/online.mp3"
        ; Hardcoded AHI (Fase 1.2)
        SpammerMotor.SetSendMethod("AHI")
        SpammerMotor.SetTargetWindows(ArrSelectedHwnds)
        SpammerMotor.StartEngine(DelayEdit.Value)
        VisionMotor.CheckCascata()
        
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
        VisionMotor.CheckCascata()
        
        ; Feedback Visual
        BtnMaster.Opt("Background701a1a cRed")
        BtnMaster.Text := "● MACRO OFF"
        TraySetIcon("shell32.dll", 45)
        SetWindowIcon(MainGui.Hwnd, "shell32.dll", 45)
    }
}

UpdateHotkeysGui(*)
{
    global HK_Global, HK_Visao, SavedGlobalHK, SavedVisaoHK
    SavedGlobalHK := HK_Global.Value
    SavedVisaoHK := HK_Visao.Value
    try
    {
        IniWrite(SavedGlobalHK, "config.ini", "Settings", "GlobalHK")
        IniWrite(SavedVisaoHK, "config.ini", "Settings", "VisaoHK")
    }
    catch
    {
        ; Ignora
    }
    ApplyHotkeys()
}

ApplyHotkeys()
{
    global SavedGlobalHK, SavedVisaoHK, CurrentBoundGlobal, CurrentBoundVisao
    if (CurrentBoundGlobal != "" && CurrentBoundGlobal != SavedGlobalHK)
    {
        try
        {
            Hotkey(CurrentBoundGlobal, "Off")
        }
        catch
        {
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
        }
    }

    if (CurrentBoundVisao != "" && CurrentBoundVisao != SavedVisaoHK)
    {
        try
        {
            Hotkey(CurrentBoundVisao, "Off")
        }
        catch
        {
        }
    }
    
    if (SavedVisaoHK != "")
    {
        try
        { 
            Hotkey("~" SavedVisaoHK, (*) => VisionMotor.ToggleHotkey(), "On")
            CurrentBoundVisao := SavedVisaoHK
        }
        catch
        {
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

HandleLockWin(*)
{
    global ChkLockWin, EditNick, BtnManualAdd, LastCapturedHwnd, MainGui
    if (ChkLockWin.Value)
    {
        ; Procura a janela imediatamente atrás desta (Z-Order)
        winList := WinGetList()
        found := false
        for hwnd in winList
        {
            title := WinGetTitle(hwnd)
            ; Ignora o Macro Tool, Program Manager e janelas vazias
            if (title == "" || InStr(title, "Macro Tool") || title == "Program Manager" || hwnd == MainGui.Hwnd) {
                continue
            }
            
            ; Encontrou o alvo provável
            try {
                pName := WinGetProcessName(hwnd)
                EditNick.Value := StrUpper(StrReplace(pName, ".exe", ""))
                EditNick.Opt("+ReadOnly")
                LastCapturedHwnd := hwnd
                BtnManualAdd.Enabled := true
                found := true
                break
            } catch {
                continue
            }
        }
        if (!found)
        {
            MsgBox("Não foi possível identificar uma janela ativa válida atrás do Macro Tool.")
            ChkLockWin.Value := 0
        }
    }
    else
    {
        EditNick.Value := ""
        EditNick.Opt("-ReadOnly")
        BtnManualAdd.Enabled := false
        LastCapturedHwnd := 0
    }
}

AddManualTarget(*)
{
    global EditNick, LastCapturedHwnd, MapSelected, ChkLockWin, BtnManualAdd
    if (!LastCapturedHwnd || !WinExist(LastCapturedHwnd))
    {
        MsgBox("Janela capturada não existe mais.")
        return
    }
    
    nickname := Trim(EditNick.Value)
    if (nickname == "")
    {
        MsgBox("Defina um apelido para a janela.")
        return
    }
    
    title := WinGetTitle(LastCapturedHwnd)
    pName := ""
    try { 
        pName := WinGetProcessName(LastCapturedHwnd) 
    } catch { 
        pName := "" 
    }
    
    data := {title: title, pName: pName, display: "[" nickname "] " title " (" LastCapturedHwnd ")", nickname: nickname}
    MapSelected[LastCapturedHwnd] := data
    SpammerMotor.UpdateNickname(nickname, LastCapturedHwnd)
    
    ; Reseta UI de captura e libera controles
    ChkLockWin.Value := 0
    EditNick.Value := ""
    EditNick.Opt("-ReadOnly")
    BtnManualAdd.Enabled := false
    LastCapturedHwnd := 0
    
    RefreshWindowList()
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

UpdateBuffButtons(*)
{
    global LV_Buffs, BtnRemoveBuff
    BtnRemoveBuff.Enabled := (LV_Buffs.GetNext() > 0)
}

RemoveBuff(*)
{
    global LV_Buffs, BtnRemoveBuff
    row := LV_Buffs.GetNext()
    if (row == 0) {
        return
    }
    
    name := LV_Buffs.GetText(row, 2)
    LV_Buffs.Delete(row)
    UpdateBuffButtons()
    
    try {
        IniDelete("config.ini", "Buffs", name)
    } catch {
    }
}

AddBuffDialog(*)
{
    global MainGui, SkillsDB, CLR_BG, CLR_TEXT, CLR_ACCENT, CLR_CARD
    
    AddBGui := Gui("+Owner" MainGui.Hwnd " +ToolWindow", "Adicionar Novo Buff")
    AddBGui.BackColor := CLR_BG
    AddBGui.SetFont("s10 c" CLR_TEXT)
    
    AddBGui.Add("Text", "w300", "Skill (Busca ou Nome):")
    
    ; ComboBox para Autocomplete (Fase 2.4)
    skillNames := []
    for s in SkillsDB
        skillNames.Push(s.name " (" s.class ")")
        
    cbSkill := AddBGui.Add("ComboBox", "w300", skillNames)
    
    AddBGui.Add("Text", "y+10", "Timer (Segundos):")
    editTime := AddBGui.Add("Edit", "w300 Number", "120")
    
    AddBGui.Add("Text", "y+10", "Tecla de Atalho:")
    btnKey := AddBGui.Add("Button", "w300 h35", "Clique para capturar...")
    global capturedBuffKey := ""
    btnKey.OnEvent("Click", (*) => CaptureBuffKey(btnKey))
    
    cbSkill.OnEvent("Change", (*) => AutoFillBuff(cbSkill, editTime))

    AddBGui.Add("Button", "y+20 w145 h35", "Salvar").OnEvent("Click", (*) => SaveNewBuff(cbSkill.Text, editTime.Value, capturedBuffKey, AddBGui))
    AddBGui.Add("Button", "x+10 yp w145 h35", "Cancelar").OnEvent("Click", (*) => AddBGui.Destroy())
    
    AddBGui.Show()
}

CaptureBuffKey(btnCtrl)
{
    global capturedBuffKey
    btnCtrl.Text := "Pressione a tecla..."
    ih := InputHook("L1 M")
    ih.Start()
    ih.Wait()
    capturedBuffKey := ih.EndKey
    if (capturedBuffKey == "") {
        capturedBuffKey := ih.Input
    }
    btnCtrl.Text := "Tecla: " capturedBuffKey
}

AutoFillBuff(cbCtrl, editTime)
{
    global SkillsDB
    static lastMatch := ""
    text := cbCtrl.Text
    
    ; Se o usuário selecionou da lista, extrai o nome real
    if (InStr(text, " ("))
        text := StrSplit(text, " (")[1]
        
    for s in SkillsDB {
        if (s.name == text) {
            editTime.Value := s.cooldown
            return
        }
    }
}

SaveNewBuff(skillName, timer, key, guiObj)
{
    global LV_Buffs, IL_Buffs, SkillsDB
    
    if (skillName == "" || key == "") {
        MsgBox("Preencha o nome e capture a tecla.")
        return
    }
    
    ; Extrai nome se estiver no formato "Nome (Classe)"
    if (InStr(skillName, " ("))
        skillName := StrSplit(skillName, " (")[1]

    iconIdx := 1
    for s in SkillsDB {
        if (s.name == skillName) {
            iconIdx := s.icon
            break
        }
    }
    
    ; Adiciona ícone ao ImageList (placeholder shell32)
    IL_Add(IL_Buffs, "shell32.dll", iconIdx)
    count := LV_Buffs.GetCount() + 1
    
    LV_Buffs.Add("Check Icon" count, count, skillName, key, timer, "Ativo")
    
    ; Salva no INI
    try {
        IniWrite(key "|" timer "|1||" iconIdx, "config.ini", "Buffs", skillName)
    } catch {
        ; Silencioso
    }
    
    SpammerMotor.RegisterBuff(skillName, key, Integer(timer) * 1000, true)
    guiObj.Destroy()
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





; --- SEQUENCES (Fase 3) ---

AddSequenceDialog(*) {
    OpenSequenceEditor("", "", "")
}

EditSequenceDialog(*) {
    global LV_Sequences
    row := LV_Sequences.GetNext()
    if (row == 0) {
        return
    }
    
    name := LV_Sequences.GetText(row, 1)
    time := LV_Sequences.GetText(row, 2)
    try {
        val := IniRead("config.ini", "Sequences", name)
        script := StrSplit(val, "|")[2]
        OpenSequenceEditor(name, time, script)
    } catch {
    }
}

OpenSequenceEditor(oldName, oldTime, oldScript)
{
    global MainGui, CLR_BG, CLR_TEXT, CLR_ACCENT, CLR_CARD
    
    SeqGui := Gui("+Owner" MainGui.Hwnd " +ToolWindow", "Editor de Sequência")
    SeqGui.BackColor := CLR_BG
    SeqGui.SetFont("s10 c" CLR_TEXT)
    
    SeqGui.Add("Text", "w100", "Nome:")
    editName := SeqGui.Add("Edit", "x+5 w150", oldName)
    
    SeqGui.Add("Text", "x+15 yp", "Intervalo (s):")
    editTime := SeqGui.Add("Edit", "x+5 w60 Center Number", (oldTime == "" ? "10" : oldTime))
    
    SeqGui.Add("GroupBox", "x20 y+20 w460 h300", "Passos da Sequência")
    
    lvSteps := SeqGui.Add("ListView", "xp+10 yp+25 w440 h180 Background" CLR_CARD " c" CLR_TEXT, ["#", "Tipo", "Valor"])
    lvSteps.ModifyCol(1, 40), lvSteps.ModifyCol(2, 100), lvSteps.ModifyCol(3, 270)
    
    if (oldScript != "") {
        For cmd in StrSplit(oldScript, ",") {
            parts := StrSplit(Trim(cmd), ":")
            if (parts.Length < 2) {
                continue
            }
            type := parts[1] == "W" ? "🖥 Janela" : (parts[1] == "K" ? "⌨ Tecla" : "⏱ Esperar")
            lvSteps.Add("", lvSteps.GetCount() + 1, type, parts[2])
        }
    }

    SeqGui.Add("Text", "x30 y+10", "Tipo:")
    ddlType := SeqGui.Add("DropDownList", "x+5 w100", ["🖥 Janela", "⌨ Tecla", "⏱ Esperar"])
    ddlType.Choose(1)
    
    SeqGui.Add("Text", "x+10 yp", "Valor:")
    editVal := SeqGui.Add("Edit", "x+5 w140")
    
    chkCurrentWin := SeqGui.Add("Checkbox", "x+10 yp+2 h25", "Janela Atual")
    
    ; Lógica de interatividade
    ddlType.OnEvent("Change", (ctrl, *) => (
        isWin := InStr(ctrl.Text, "Janela"),
        chkCurrentWin.Visible := isWin,
        (isWin && chkCurrentWin.Value) ? editVal.Enabled := false : editVal.Enabled := true
    ))
    
    chkCurrentWin.OnEvent("Click", (ctrl, *) => (
        ctrl.Value ? (editVal.Enabled := false, editVal.Value := "") : editVal.Enabled := true
    ))
    
    btnAddStep := SeqGui.Add("Button", "x+5 yp-2 w60 h28", "➕ Add")
    btnAddStep.OnEvent("Click", (*) => (
        finalVal := chkCurrentWin.Value ? "CURRENT" : editVal.Text,
        (finalVal == "") ? MsgBox("Defina um valor ou marque Janela Atual.") : (
            lvSteps.Add("", lvSteps.GetCount() + 1, ddlType.Text, finalVal),
            editVal.Text := "",
            chkCurrentWin.Value := 0,
            editVal.Enabled := true
        )
    ))

    SeqGui.SetFont("s9")
    btnUp := SeqGui.Add("Button", "x30 y+10 w60 h30", "🔼 Sobe")
    btnDown := SeqGui.Add("Button", "x+5 yp w60 h30", "🔽 Desce")
    btnDel := SeqGui.Add("Button", "x+5 yp w80 h30", "❌ Remover")
    
    btnUp.OnEvent("Click", (*) => MoveLVItem(lvSteps, -1))
    btnDown.OnEvent("Click", (*) => MoveLVItem(lvSteps, 1))
    btnDel.OnEvent("Click", (*) => (row := lvSteps.GetNext(), row ? lvSteps.Delete(row) : 0))

    SeqGui.SetFont("s10 Bold")
    btnSave := SeqGui.Add("Button", "x320 y+15 w160 h40", "💾 SALVAR")
    btnSave.OnEvent("Click", (*) => FinalizeSequence(editName.Value, editTime.Value, lvSteps, SeqGui, oldName))
    
    SeqGui.Show()
}

MoveLVItem(LV, direction)
{
    row := LV.GetNext()
    if (row == 0) {
        return
    }
    newRow := row + direction
    if (newRow < 1 || newRow > LV.GetCount()) {
        return
    }
    
    t1 := LV.GetText(row, 2), v1 := LV.GetText(row, 3)
    t2 := LV.GetText(newRow, 2), v2 := LV.GetText(newRow, 3)
    
    LV.Modify(row, , row, t2, v2)
    LV.Modify(newRow, , newRow, t1, v1)
    LV.Modify(newRow, "Select Focus")
}

FinalizeSequence(name, time, lv, guiObj, originalName)
{
    global LV_Sequences
    if (name == "" || lv.GetCount() == 0) {
        return
    }
    
    script := ""
    Loop lv.GetCount() {
        t := lv.GetText(A_Index, 2)
        v := lv.GetText(A_Index, 3)
        code := InStr(t, "Janela") ? "W" : (InStr(t, "Tecla") ? "K" : "S")
        script .= code ":" v ","
    }
    script := RTrim(script, ",")
    
    if (originalName != "" && name != originalName) {
        try { 
            IniDelete("config.ini", "Sequences", originalName) 
        } catch {
            ; Silencioso
        }
        SpammerMotor.UnregisterSequence(originalName)
        Loop LV_Sequences.GetCount() {
            if (LV_Sequences.GetText(A_Index, 1) == originalName) {
                LV_Sequences.Delete(A_Index)
                break
            }
        }
    }
    
    preview := FormatScriptPreview(script)
    found := false
    Loop LV_Sequences.GetCount() {
        if (LV_Sequences.GetText(A_Index, 1) == name) {
            LV_Sequences.Modify(A_Index, , name, time, preview)
            found := true
            break
        }
    }
    
    if (!found)
        LV_Sequences.Add("Check", name, time, preview)
        
    try { 
        IniWrite(time "|" script "|1", "config.ini", "Sequences", name) 
    } catch {
        ; Silencioso
    }
    SpammerMotor.RegisterSequence(name, script, Integer(time) * 1000, true)
    guiObj.Destroy()
}

ManualTestSequence(*) {
    global LV_Sequences
    row := LV_Sequences.GetNext()
    if (row == 0) {
        return
    }
    name := LV_Sequences.GetText(row, 1)
    try {
        val := IniRead("config.ini", "Sequences", name)
        script := StrSplit(val, "|")[2]
        SpammerMotor.ExecuteRawScript(script)
    } catch {
        ; Silencioso
    }
}

HandleSequenceCheck(LV, Item, Checked) {
    name := LV.GetText(Item, 1)
    try {
        val := IniRead("config.ini", "Sequences", name)
        parts := StrSplit(val, "|")
        interval := parts[1], script := parts[2]
        SpammerMotor.ToggleSequence(name, Checked)
        IniWrite(interval "|" script "|" Checked, "config.ini", "Sequences", name)
    } catch {
        ; Silencioso
    }
}

RemoveSequence(*) {
    global LV_Sequences
    row := LV_Sequences.GetNext()
    if (row == 0) {
        return
    }
    name := LV_Sequences.GetText(row, 1)
    LV_Sequences.Delete(row)
    try { 
        IniDelete("config.ini", "Sequences", name) 
    } catch {
        ; Silencioso
    }
}

LoadSequences() {
    global LV_Sequences
    try {
        data := IniRead("config.ini", "Sequences")
        if (data == "") {
            return
        }
        for line in StrSplit(data, "`n") {
            parts := StrSplit(line, "=", , 2)
            if (parts.Length < 2) {
                continue
            }
            name := parts[1], val := parts[2]
            subParts := StrSplit(val, "|", , 3)
            interval := subParts[1], script := subParts[2]
            active := (subParts.Length >= 3) ? Integer(subParts[3]) : 1
            preview := FormatScriptPreview(script)
            LV_Sequences.Add(active ? "Check" : "-Check", name, interval, preview)
            SpammerMotor.RegisterSequence(name, script, Integer(interval) * 1000, active)
        }
    } catch {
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

; --- SKILLS DB (Fase 2.1 & 2.2) ---

LoadSkillsDB() {
    try {
        if (!FileExist("data/skills_db.json"))
            return []
            
        content := FileRead("data/skills_db.json")
        ; Manual parse simpler for JSON in script
        ; or use a library but since it's a fixed format we can regex/split
        ; Let's just assume a simple structure or use a helper
        
        ; Using a temporary helper for parsing JSON without a massive library
        skills := []
        ; AHK v2 doesn't have native JSON. Let's use a simple string extraction since we know the structure.
        For line in StrSplit(content, "{") {
            if (!InStr(line, "name")) {
                continue
            }
            
            name := RegExMatch(line, '"name":\s*"([^"]*)"', &m) ? m[1] : ""
            class := RegExMatch(line, '"class":\s*"([^"]*)"', &m) ? m[1] : ""
            cooldown := RegExMatch(line, '"cooldown":\s*(\d+)', &m) ? m[1] : 0
            icon := RegExMatch(line, '"icon":\s*(\d+)', &m) ? m[1] : 1
            
            skills.Push({name: name, class: class, cooldown: cooldown, icon: icon})
        }
        return skills
    } catch {
        return []
    }
}

LoadBuffs() {
    global LV_Buffs, IL_Buffs, SkillsDB
    try {
        data := IniRead("config.ini", "Buffs")
        if (data == "") {
            return
        }
        for line in StrSplit(data, "`n") {
            parts := StrSplit(line, "=", , 2)
            if (parts.Length < 2) {
                continue
            }
            name := parts[1], val := parts[2]
            subParts := StrSplit(val, "|", , 6)
            key := subParts[1], timer := subParts[2], active := subParts[3]
            sfx := subParts[4], iconIdx := subParts[5]
            actions := subParts.Length >= 6 ? subParts[6] : ""
            
            IL_Add(IL_Buffs, "shell32.dll", iconIdx)
            row := LV_Buffs.Add(active ? "Check Icon" A_Index : "-Check Icon" A_Index, A_Index, name, key, timer, active ? "Ativo" : "Off")
            SpammerMotor.RegisterBuff(name, key, Integer(timer) * 1000, active, sfx, actions)
        }
    } catch {
        ; Silencioso
    }
}

