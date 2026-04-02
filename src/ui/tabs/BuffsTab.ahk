#Requires AutoHotkey v2.0

/**
 * BuffsTab — Aba 2: Gerenciador de buffs com timers.
 */
BuildBuffsTab(gui, tabCtrl) {
    global LV_Buffs, IL_Buffs, BtnRemoveBuff

    tabCtrl.UseTab(2)
    gui.SetFont(FONT_TITLE)
    gui.Add("Text", "x200 y40 c" CLR_ACCENT, "🧪 BUFFS & TIMERS")
    gui.SetFont(FONT_CAPTION)
    gui.Add("Text", "x200 y+2 c" CLR_DIM, "Gerencie o tempo de duração das suas habilidades e consumíveis.")
    gui.Add("Progress", "x200 y+10 w575 h1 Background" CLR_DIM)

    IL_Buffs := IL_Create(10)
    LV_Buffs := gui.Add("ListView", "x200 y120 w575 h420 Background" CLR_CARD " c" CLR_TEXT " Checked +IconSmall",
        ["#", "Skill", "Tecla", "Intervalo (s)", "Stat"])
    LV_Buffs.SetImageList(IL_Buffs, 1)
    LV_Buffs.ModifyCol(1, 40), LV_Buffs.ModifyCol(2, 220), LV_Buffs.ModifyCol(3, 80)
    LV_Buffs.ModifyCol(4, 110), LV_Buffs.ModifyCol(5, 100)
    LV_Buffs.OnEvent("ItemSelect", UpdateBuffButtons)

    gui.SetFont(FONT_HEADING)
    gui.Add("Button", "x200 y560 w130 h35", "➕ Add Buff").OnEvent("Click", AddBuffDialog)
    BtnRemoveBuff := gui.Add("Button", "x+10 yp w130 h35", "❌ Remover")
    BtnRemoveBuff.Enabled := false
    BtnRemoveBuff.OnEvent("Click", RemoveBuff)
}

; =================================================================
; HANDLERS DE BUFFS
; =================================================================

UpdateBuffButtons(*) {
    global LV_Buffs, BtnRemoveBuff
    BtnRemoveBuff.Enabled := (LV_Buffs.GetNext() > 0)
}

RemoveBuff(*) {
    global LV_Buffs
    row := LV_Buffs.GetNext()
    if (row == 0)
        return
    name := LV_Buffs.GetText(row, 2)
    LV_Buffs.Delete(row)
    UpdateBuffButtons()
    try IniDelete("config.ini", "Buffs", name)
    catch {}
    BuffMotor.Unregister(name)
}

LoadBuffs() {
    global LV_Buffs, IL_Buffs, SkillsDB
    try {
        data := IniRead("config.ini", "Buffs")
        if (data == "") return
        for line in StrSplit(data, "`n") {
            parts := StrSplit(line, "=", , 2)
            if (parts.Length < 2) continue
            name := parts[1], val := parts[2]
            subParts := StrSplit(val, "|", , 6)
            key := subParts[1], timer := subParts[2], active := subParts[3]
            sfx := subParts[4], iconIdx := subParts[5]
            actions := subParts.Length >= 6 ? subParts[6] : ""
            IL_Add(IL_Buffs, "shell32.dll", iconIdx)
            LV_Buffs.Add(active ? "Check Icon" A_Index : "-Check Icon" A_Index,
                A_Index, name, key, timer, active ? "Ativo" : "Off")
            SpammerMotor.RegisterBuff(name, key, Integer(timer) * 1000, active, sfx, actions)
        }
    } catch {}
}
