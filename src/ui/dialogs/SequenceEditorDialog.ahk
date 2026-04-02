#Requires AutoHotkey v2.0

/**
 * SequenceEditorDialog — Editor visual de sequências W/K/S.
 */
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
    val := ""
    try val := IniRead("config.ini", "Sequences", name)
    if (val != "") {
        OpenSequenceEditor(name, time, StrSplit(val, "|")[2])
    }
}

OpenSequenceEditor(oldName, oldTime, oldScript) {
    global MainGui

    SeqGui := Gui("+Owner" MainGui.Hwnd " +ToolWindow", "Editor de Sequência")
    SeqGui.BackColor := CLR_BG
    SeqGui.SetFont("s10 c" CLR_TEXT)

    SeqGui.Add("Text", "w100", "Nome:")
    editName := SeqGui.Add("Edit", "x+5 w150", oldName)
    SeqGui.Add("Text", "x+15 yp", "Intervalo (s):")
    editTime := SeqGui.Add("Edit", "x+5 w60 Center Number", (oldTime == "" ? "10" : oldTime))

    SeqGui.Add("GroupBox", "x20 y+20 w460 h300", "Passos da Sequência")
    lvSteps := SeqGui.Add("ListView", "xp+10 yp+25 w440 h180 Background" CLR_CARD " c" CLR_TEXT,
        ["#", "Tipo", "Valor"])
    lvSteps.ModifyCol(1, 40), lvSteps.ModifyCol(2, 100), lvSteps.ModifyCol(3, 270)

    if (oldScript != "") {
        for cmd in StrSplit(oldScript, ",") {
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
    editVal     := SeqGui.Add("Edit", "x+5 w40")
    chkCurrent  := SeqGui.Add("Checkbox", "x+10 yp+2 h25", "Janela Atual")

    ddlType.OnEvent("Change", (ctrl, *) => (
        isWin := InStr(ctrl.Text, "Janela"),
        chkCurrent.Visible := isWin,
        (isWin && chkCurrent.Value) ? editVal.Enabled := false : editVal.Enabled := true
    ))
    chkCurrent.OnEvent("Click", (ctrl, *) => (
        ctrl.Value ? (editVal.Enabled := false, editVal.Value := "") : editVal.Enabled := true
    ))

    btnAdd := SeqGui.Add("Button", "x+5 yp-2 w60 h28", "➕ Add")
    btnAdd.OnEvent("Click", (*) => (
        finalVal := chkCurrent.Value ? "CURRENT" : editVal.Text,
        (finalVal == "") ? MsgBox("Defina um valor ou marque Janela Atual.") : (
            lvSteps.Add("", lvSteps.GetCount() + 1, ddlType.Text, finalVal),
            editVal.Text := "",
            chkCurrent.Value := 0,
            editVal.Enabled := true
        )
    ))

    SeqGui.SetFont("s9")
    btnUp   := SeqGui.Add("Button", "x30 y+10 w60 h30", "🔼 Sobe")
    btnDown := SeqGui.Add("Button", "x+5 yp w60 h30", "🔽 Desce")
    btnDel  := SeqGui.Add("Button", "x+5 yp w80 h30", "❌ Remover")
    btnUp.OnEvent("Click",   (*) => MoveLVItem(lvSteps, -1))
    btnDown.OnEvent("Click", (*) => MoveLVItem(lvSteps, 1))
    btnDel.OnEvent("Click",  (*) => (row := lvSteps.GetNext(), row ? lvSteps.Delete(row) : 0))

    SeqGui.SetFont("s10 Bold")
    SeqGui.Add("Button", "x320 y+15 w160 h40", "💾 SALVAR")
        .OnEvent("Click", (*) => FinalizeSequence(editName.Value, editTime.Value, lvSteps, SeqGui, oldName))
    SeqGui.Show()
}

MoveLVItem(LV, direction) {
    row := LV.GetNext()
    if (row == 0) {
        return
    }
    newRow := row + direction
    if (newRow < 1 || newRow > LV.GetCount()) {
        return
    }
    t1 := LV.GetText(row, 2),    v1 := LV.GetText(row, 3)
    t2 := LV.GetText(newRow, 2), v2 := LV.GetText(newRow, 3)
    LV.Modify(row,    , row,    t2, v2)
    LV.Modify(newRow, , newRow, t1, v1)
    LV.Modify(newRow, "Select Focus")
}

FinalizeSequence(name, time, lv, guiObj, originalName) {
    global LV_Sequences
    if (name == "" || lv.GetCount() == 0) {
        return
    }
    script := ""
    loop lv.GetCount() {
        t    := lv.GetText(A_Index, 2)
        v    := lv.GetText(A_Index, 3)
        code := InStr(t, "Janela") ? "W" : (InStr(t, "Tecla") ? "K" : "S")
        script .= code ":" v ","
    }
    script := RTrim(script, ",")
    if (originalName != "" && name != originalName) {
        try IniDelete("config.ini", "Sequences", originalName)
        SpammerMotor.UnregisterSequence(originalName)
        loop LV_Sequences.GetCount() {
            if (LV_Sequences.GetText(A_Index, 1) == originalName) {
                LV_Sequences.Delete(A_Index)
                break
            }
        }
    }
    preview := FormatScriptPreview(script)
    found   := false
    loop LV_Sequences.GetCount() {
        if (LV_Sequences.GetText(A_Index, 1) == name) {
            LV_Sequences.Modify(A_Index, , name, time, preview)
            found := true
            break
        }
    }
    if !found
        LV_Sequences.Add("Check", name, time, preview)
    try IniWrite(time "|" script "|1", "config.ini", "Sequences", name)
    SpammerMotor.RegisterSequence(name, script, Integer(time) * 1000, true)
    guiObj.Destroy()
}
