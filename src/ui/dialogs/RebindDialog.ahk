#Requires AutoHotkey v2.0

/**
 * RebindDialog — Dialog para remapear teclas do grid QWERTY.
 */
OpenRebindDialog(*) {
    global PresetRows, MainGui

    RebindGui := Gui("+Owner" MainGui.Hwnd " +ToolWindow", "Rebind de Grid")
    RebindGui.BackColor := CLR_BG
    RebindGui.SetFont("s10 c" CLR_TEXT)
    RebindGui.Add("Text", "w300", "Selecione a tecla do Grid:")

    flatList := []
    for row in PresetRows
        for k in row
            flatList.Push(k)

    ddl     := RebindGui.Add("DropDownList", "w300", flatList)
    RebindGui.Add("Text", "y+15", "Clique no botão e pressione a nova tecla:")
    btnCapt := RebindGui.Add("Button", "w300 h40", "Aguardando seleção...")
    btnCapt.OnEvent("Click", (*) => StartCapture(ddl.Text, btnCapt, RebindGui))
    RebindGui.Add("Button", "y+20 w300 h35", "Concluído").OnEvent("Click", (*) => RebindGui.Destroy())
    RebindGui.Show()
}

StartCapture(originalKey, btnCtrl, parentGui) {
    if (originalKey == "") {
        MsgBox("Selecione uma tecla no Dropdown primeiro.")
        return
    }
    btnCtrl.Text := "PRESSIONE A TECLA..."
    ih := InputHook("L1 M")
    ih.Start()
    ih.Wait()
    captured := ih.EndKey
    if (captured == "") captured := ih.Input
    if (captured != "") {
        btnCtrl.Text := "Mapeado: " captured
        try {
            IniWrite(captured, "config.ini", "Rebinds", originalKey)
            ; Atualiza rebind no InputRouter em tempo real
            InputRouter.RebindMap[originalKey] := captured
            MsgBox("Tecla " originalKey " agora emula " captured ".")
        } catch {}
    }
}
