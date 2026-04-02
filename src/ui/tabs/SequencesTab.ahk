#Requires AutoHotkey v2.0

/**
 * SequencesTab — Aba 4: Sequências coordenadas (W/K/S/V).
 */
BuildSequencesTab(gui, tabCtrl) {
    global LV_Sequences

    tabCtrl.UseTab(4)
    gui.SetFont(FONT_TITLE)
    gui.Add("Text", "x200 y40 c" CLR_ACCENT, "🎬 SEQUÊNCIAS COORDENADAS")
    gui.SetFont(FONT_CAPTION)
    gui.Add("Text", "x200 y+2 c" CLR_DIM, "Automatize trocas de janela e combos complexos entre múltiplos clientes.")
    gui.Add("Progress", "x200 y+10 w575 h1 Background" CLR_DIM)

    LV_Sequences := gui.Add("ListView", "x200 y120 w575 h420 Background" CLR_CARD " c" CLR_TEXT " Checked",
        ["Nome", "Int (s)", "Preview do Script"])
    LV_Sequences.ModifyCol(1, 140), LV_Sequences.ModifyCol(2, 60), LV_Sequences.ModifyCol(3, 370)
    LV_Sequences.OnEvent("ItemCheck", HandleSequenceCheck)

    gui.SetFont(FONT_HEADING)
    gui.Add("Button", "x200 y560 w120 h35", "➕ Adicionar").OnEvent("Click", AddSequenceDialog)
    gui.Add("Button", "x+8 yp w90 h35", "⚡ Testar").OnEvent("Click", ManualTestSequence)
    gui.Add("Button", "x+8 yp w90 h35", "✏️ Editar").OnEvent("Click", EditSequenceDialog)
    gui.Add("Button", "x+8 yp w90 h35", "🗑 Remover").OnEvent("Click", RemoveSequence)
}

; =================================================================
; HANDLERS DE SEQUÊNCIAS
; =================================================================

HandleSequenceCheck(LV, Item, Checked) {
    name := LV.GetText(Item, 1)
    val := ""
    try val := IniRead("config.ini", "Sequences", name)
    if (val == "") {
        return
    }
    parts := StrSplit(val, "|")
    interval := parts[1], script := parts[2]
    SpammerMotor.ToggleSequence(name, Checked)
    try IniWrite(interval "|" script "|" Checked, "config.ini", "Sequences", name)
}

ManualTestSequence(*) {
    global LV_Sequences
    row := LV_Sequences.GetNext()
    if (row == 0) {
        return
    }
    name := LV_Sequences.GetText(row, 1)
    val := ""
    try val := IniRead("config.ini", "Sequences", name)
    if (val != "")
        SpammerMotor.ExecuteRawScript(StrSplit(val, "|")[2])
}

RemoveSequence(*) {
    global LV_Sequences
    row := LV_Sequences.GetNext()
    if (row == 0) {
        return
    }
    name := LV_Sequences.GetText(row, 1)
    LV_Sequences.Delete(row)
    try IniDelete("config.ini", "Sequences", name)
    SpammerMotor.UnregisterSequence(name)
}

LoadSequences() {
    global LV_Sequences
    data := ""
    try data := IniRead("config.ini", "Sequences")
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
}
