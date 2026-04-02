#Requires AutoHotkey v2.0

/**
 * AddBuffDialog — Dialog para adicionar novo buff/consumível.
 */
AddBuffDialog(*) {
    global MainGui, SkillsDB

    AddBGui := Gui("+Owner" MainGui.Hwnd " +ToolWindow", "Adicionar Novo Buff")
    AddBGui.BackColor := CLR_BG
    AddBGui.SetFont("s10 c" CLR_TEXT)
    AddBGui.Add("Text", "w300", "Skill (Busca ou Nome):")

    skillNames := []
    for s in SkillsDB
        skillNames.Push(s.name " (" s.class ")")
    cbSkill := AddBGui.Add("ComboBox", "w300", skillNames)

    AddBGui.Add("Text", "y+10", "Timer (Segundos):")
    editTime := AddBGui.Add("Edit", "w300 Number", "120")

    AddBGui.Add("Text", "y+10", "Tecla de Atalho:")
    btnKey := AddBGui.Add("Button", "w300 h35", "Clique para capturar...")
    capturedKey := ""
    btnKey.OnEvent("Click", (*) => CaptureBuffKey(btnKey, &capturedKey))
    cbSkill.OnEvent("Change", (*) => AutoFillBuff(cbSkill, editTime))

    AddBGui.Add("Button", "y+20 w145 h35", "Salvar").OnEvent("Click",
        (*) => SaveNewBuff(cbSkill.Text, editTime.Value, capturedKey, AddBGui))
    AddBGui.Add("Button", "x+10 yp w145 h35", "Cancelar").OnEvent("Click", (*) => AddBGui.Destroy())
    AddBGui.Show()
}

CaptureBuffKey(btnCtrl, &outKey) {
    btnCtrl.Text := "Pressione a tecla..."
    ih := InputHook("L1 M")
    ih.Start()
    ih.Wait()
    outKey := ih.EndKey
    if (outKey == "") outKey := ih.Input
    btnCtrl.Text := "Tecla: " outKey
}

AutoFillBuff(cbCtrl, editTime) {
    global SkillsDB
    text := cbCtrl.Text
    if InStr(text, " (")
        text := StrSplit(text, " (")[1]
    for s in SkillsDB {
        if (s.name == text) {
            editTime.Value := s.cooldown
            return
        }
    }
}

SaveNewBuff(skillName, timer, key, guiObj) {
    global LV_Buffs, IL_Buffs, SkillsDB
    if (skillName == "" || key == "") {
        MsgBox("Preencha o nome e capture a tecla.")
        return
    }
    if InStr(skillName, " (")
        skillName := StrSplit(skillName, " (")[1]
    iconIdx := 1
    for s in SkillsDB {
        if (s.name == skillName) {
            iconIdx := s.icon
            break
        }
    }
    IL_Add(IL_Buffs, "shell32.dll", iconIdx)
    count := LV_Buffs.GetCount() + 1
    LV_Buffs.Add("Check Icon" count, count, skillName, key, timer, "Ativo")
    try IniWrite(key "|" timer "|1||" iconIdx, "config.ini", "Buffs", skillName)
    catch {}
    SpammerMotor.RegisterBuff(skillName, key, Integer(timer) * 1000, true)
    guiObj.Destroy()
}
