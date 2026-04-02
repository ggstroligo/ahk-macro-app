#Requires AutoHotkey v2.0

/**
 * GearTab — Aba 3: Gear switch macros (hold-to-trigger).
 */
BuildGearTab(gui, tabCtrl) {
    global LV_Gear

    tabCtrl.UseTab(3)
    gui.SetFont("s16 Bold c" CLR_ACCENT)
    gui.Add("Text", "x200 y40", "⚔️ GEAR SWITCH")
    LV_Gear := gui.Add("ListView", "x200 y+20 w570 h300 Background" CLR_CARD " c" CLR_TEXT,
        ["Nome", "Gatilho", "Ao Pressionar", "Ao Soltar"])
    LV_Gear.ModifyCol(1, 120), LV_Gear.ModifyCol(2, 80)
    LV_Gear.ModifyCol(3, 150), LV_Gear.ModifyCol(4, 150)
    gui.Add("Button", "x200 y+10 w120 h35", "➕ Add Gear").OnEvent("Click", AddGearDialog)
}
