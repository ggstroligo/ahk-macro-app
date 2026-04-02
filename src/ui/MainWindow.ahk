#Requires AutoHotkey v2.0

/**
 * MainWindow — Janela principal, sidebar e orquestração das tabs.
 * BuildMainGui() é o único entry point de construção da GUI.
 */
BuildMainGui() {
    global MainGui, TabCtrl, SidebarButtons, BtnMaster
    global SavedGlobalHK, SavedVisaoHK, KeysArray

    ; --- Janela ---
    MainGui := Gui("+LastFound -Caption +Border", "Macro Tool Pro v2.0")
    MainGui.BackColor := CLR_BG
    MainGui.SetFont(FONT_BODY, "Segoe UI")
    SetDarkWindowFrame(MainGui.Hwnd, true)
    MainGui.OnEvent("Close", (*) => ExitApp())

    ; --- Sidebar (fundo) ---
    MainGui.Add("Progress", "x0 y0 w170 h700 Background" CLR_SIDEBAR " +Disabled")

    ; --- Header: min / close ---
    MainGui.Add("Button", "x980 y5 w30 h30", "-").OnEvent("Click", (*) => WinMinimize(MainGui.Hwnd))
    MainGui.Add("Button", "x1015 y5 w30 h30", "X").OnEvent("Click", (*) => ExitApp())

    ; --- Logo ---
    MainGui.SetFont("s16 Bold c" CLR_ACCENT)
    MainGui.Add("Text", "x15 y25 w140 BackgroundTrans", "⚡ MACRO")
    MainGui.SetFont("s9 Bold c" CLR_DIM)
    MainGui.Add("Text", "x15 y55 w140 BackgroundTrans", "TOOL PRO v2.0")

    ; --- Botões de navegação ---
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
    btn_6 := MainGui.Add("Button", "x10 y+10 w150 h45 +Left", "  👻  Overlays")
    btn_6.OnEvent("Click", (*) => SwitchTab(6))
    btn_7 := MainGui.Add("Button", "x10 y+10 w150 h45 +Left", "  ⚙️  Config")
    btn_7.OnEvent("Click", (*) => SwitchTab(7))
    SidebarButtons := [btn_1, btn_2, btn_3, btn_4, btn_5, btn_6, btn_7]

    ; --- Botão master ON/OFF ---
    MainGui.SetFont("s11 Bold")
    BtnMaster := MainGui.Add("Text", "x10 y590 w150 h45 +Center +0x200 Background701a1a cRed", "● MACRO OFF")
    BtnMaster.OnEvent("Click", ToggleMotor)

    MainGui.SetFont("s10 Bold")
    MainGui.Add("Button", "x10 y645 w150 h45", "❌ Sair").OnEvent("Click", (*) => ExitApp())

    ; --- Tab container ---
    TabCtrl := MainGui.Add("Tab3", "x170 y-35 w880 h735 -Wrap +Theme", ["S", "B", "G", "Q", "W", "O", "C"])

    ; --- Construir cada aba ---
    BuildSpammerTab(MainGui, TabCtrl)
    BuildBuffsTab(MainGui, TabCtrl)
    BuildGearTab(MainGui, TabCtrl)
    BuildSequencesTab(MainGui, TabCtrl)
    BuildWindowsTab(MainGui, TabCtrl)
    BuildOverlaysTab(MainGui, TabCtrl)
    BuildConfigTab(MainGui, TabCtrl)
    BuildVisionPanel(MainGui, TabCtrl)

    ; --- Exibir e inicializar ---
    MainGui.Show("w1050 h700")
    SwitchTab(1)

    LoadBuffs()
    LoadSequences()
    SpammerMotor.Init(ChkBoxes)
    VisionMotor.Init()
    ApplyHotkeys()
    RefreshWindowList()

    ; Armazena hwnd no AppState para o daemon VisionMotor
    AppState.MainHwnd := MainGui.Hwnd
    AppState.MainGui  := MainGui
}

SwitchTab(Idx) {
    global TabCtrl, SidebarButtons
    TabCtrl.Choose(Idx)
    for i, btn in SidebarButtons
        btn.Opt(i == Idx ? "c" CLR_ACCENT : "c" CLR_DIM)
}

; =================================================================
; TOGGLE MOTOR — handler do BtnMaster
; =================================================================

ToggleMotor(*) {
    global ArrSelectedHwnds, BtnMaster, DelayEdit, MainGui
    if (!SpammerMotor.IsActive) {
        SoundPlay "sfx/online.mp3"
        SpammerMotor.SetSendMethod("AHI")
        SpammerMotor.SetTargetWindows(ArrSelectedHwnds)
        SpammerMotor.StartEngine(DelayEdit.Value)
        VisionMotor.CheckCascata()
        BtnMaster.Opt("Background1a701a cWhite")
        BtnMaster.Text := "● MACRO ON"
        TraySetIcon("imageres.dll", 233)
        SetWindowIcon(MainGui.Hwnd, "imageres.dll", 233)
    } else {
        SoundPlay "sfx/offline.mp3"
        SpammerMotor.StopEngine()
        VisionMotor.CheckCascata()
        BtnMaster.Opt("Background701a1a cRed")
        BtnMaster.Text := "● MACRO OFF"
        TraySetIcon("shell32.dll", 45)
        SetWindowIcon(MainGui.Hwnd, "shell32.dll", 45)
    }
}
