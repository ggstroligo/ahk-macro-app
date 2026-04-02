#Requires AutoHotkey v2.0

/**
 * ConfigTab — Aba 6: Hotkeys globais e opções de debug.
 */
BuildConfigTab(gui, tabCtrl) {
    global HK_Global, HK_Visao, SavedGlobalHK, SavedVisaoHK, ChkDebugVisao

    tabCtrl.UseTab(6)
    gui.SetFont("s16 Bold c" CLR_ACCENT)
    gui.Add("Text", "x200 y40", "⚙️ CONFIGURAÇÕES")
    gui.SetFont("s11 Bold c" CLR_TEXT)

    gui.Add("Text", "x200 y100", "Ativador Global:")
    HK_Global := gui.Add("Hotkey", "x+15 yp-5 w120 h30", SavedGlobalHK)
    HK_Global.OnEvent("Change", UpdateHotkeysGui)

    gui.Add("Text", "x200 y140", "Ativador Auto-Pot:")
    HK_Visao := gui.Add("Hotkey", "x+15 yp-5 w120 h30", SavedVisaoHK)
    HK_Visao.OnEvent("Change", UpdateHotkeysGui)

    ChkDebugVisao := gui.Add("Checkbox", "x200 y185 w350 h30", "Debug mode (overlays de OCR)")
    try ChkDebugVisao.Value := IniRead("config.ini", "Settings", "DebugVisao", 0)
    catch {}
    ChkDebugVisao.OnEvent("Click", (ctrl, *) => IniWrite(ctrl.Value, "config.ini", "Settings", "DebugVisao"))
}

; =================================================================
; HANDLERS DE CONFIG
; =================================================================

UpdateHotkeysGui(*) {
    global HK_Global, HK_Visao, SavedGlobalHK, SavedVisaoHK
    SavedGlobalHK := HK_Global.Value
    SavedVisaoHK  := HK_Visao.Value
    try {
        IniWrite(SavedGlobalHK, "config.ini", "Settings", "GlobalHK")
        IniWrite(SavedVisaoHK,  "config.ini", "Settings", "VisaoHK")
    } catch {}
    ApplyHotkeys()
}

ApplyHotkeys() {
    global SavedGlobalHK, SavedVisaoHK, CurrentBoundGlobal, CurrentBoundVisao

    try { if (CurrentBoundGlobal != "") Hotkey(CurrentBoundGlobal, "Off") } catch {}
    try {
        if (SavedGlobalHK != "") {
            Hotkey("~" SavedGlobalHK, (*) => ToggleMotor(), "On")
            CurrentBoundGlobal := SavedGlobalHK
        }
    } catch {}

    try { if (CurrentBoundVisao != "") Hotkey(CurrentBoundVisao, "Off") } catch {}
    try {
        if (SavedVisaoHK != "") {
            Hotkey("~" SavedVisaoHK, (*) => VisionMotor.ToggleHotkey(), "On")
            CurrentBoundVisao := SavedVisaoHK
        }
    } catch {}
}
