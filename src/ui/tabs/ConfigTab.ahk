#Requires AutoHotkey v2.0

/**
 * ConfigTab — Aba 6: Hotkeys globais e opções de debug.
 */
BuildConfigTab(gui, tabCtrl) {
    global HK_Global, HK_Visao, HK_Overlay, SavedGlobalHK, SavedVisaoHK, ChkDebugVisao

    tabCtrl.UseTab(7)
    gui.SetFont("s16 Bold c" CLR_ACCENT)
    gui.Add("Text", "x200 y40", "⚙️ CONFIGURAÇÕES")
    gui.SetFont("s11 Bold c" CLR_TEXT)

    gui.Add("Text", "x200 y100", "Ativador Global:")
    HK_Global := gui.Add("Hotkey", "x+15 yp-5 w120 h30", SavedGlobalHK)
    HK_Global.OnEvent("Change", UpdateHotkeysGui)

    gui.Add("Text", "x200 y140", "Ativador Auto-Pot:")
    HK_Visao := gui.Add("Hotkey", "x+15 yp-5 w120 h30", SavedVisaoHK)
    HK_Visao.OnEvent("Change", UpdateHotkeysGui)

    gui.Add("Text", "x200 y180", "Ativador/Travar Overlay:")
    HK_Overlay := gui.Add("Hotkey", "x+15 yp-5 w120 h30", AppState.OverlayHK)
    HK_Overlay.OnEvent("Change", UpdateHotkeysGui)

    ChkDebugVisao := gui.Add("Checkbox", "x200 y225 w350 h30", "Debug mode (overlays de OCR)")
    try ChkDebugVisao.Value := IniRead("config.ini", "Settings", "DebugVisao", 0)
    ChkDebugVisao.OnEvent("Click", (ctrl, *) => IniWrite(ctrl.Value, "config.ini", "Settings", "DebugVisao"))
}

; =================================================================
; HANDLERS DE CONFIG
; =================================================================

UpdateHotkeysGui(*) {
    global HK_Global, HK_Visao, HK_Overlay, SavedGlobalHK, SavedVisaoHK
    SavedGlobalHK := HK_Global.Value
    SavedVisaoHK  := HK_Visao.Value
    AppState.OverlayHK := HK_Overlay.Value
    try IniWrite(SavedGlobalHK, "config.ini", "Settings", "GlobalHK")
    try IniWrite(SavedVisaoHK,  "config.ini", "Settings", "VisaoHK")
    try IniWrite(AppState.OverlayHK, "config.ini", "Settings", "OverlayHK")
    ApplyHotkeys()
}

ApplyHotkeys() {
    global SavedGlobalHK, SavedVisaoHK, CurrentBoundGlobal, CurrentBoundVisao, CurrentBoundOverlay

    if (CurrentBoundGlobal != "") {
        try Hotkey(CurrentBoundGlobal, "Off")
    }
    if (SavedGlobalHK != "") {
        try Hotkey("~" SavedGlobalHK, (*) => ToggleMotor(), "On")
        CurrentBoundGlobal := SavedGlobalHK
    }

    if (CurrentBoundVisao != "") {
        try Hotkey(CurrentBoundVisao, "Off")
    }
    if (SavedVisaoHK != "") {
        try Hotkey("~" SavedVisaoHK, (*) => VisionMotor.ToggleHotkey(), "On")
        CurrentBoundVisao := SavedVisaoHK
    }

    if (IsSet(CurrentBoundOverlay) && CurrentBoundOverlay != "") {
        try Hotkey(CurrentBoundOverlay, "Off")
    }
    if (AppState.OverlayHK != "") {
        try Hotkey("~" AppState.OverlayHK, (*) => OverlayManager.ToggleOverlayHotkey(), "On")
        CurrentBoundOverlay := AppState.OverlayHK
    }
}
