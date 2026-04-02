#Requires AutoHotkey v2.0

/**
 * SpammerTab — Aba 1: Grid QWERTY tri-state + custom keys + rebind.
 */
BuildSpammerTab(gui, tabCtrl) {
    global DelayEdit, PresetRows, ChkBoxes, CustomKeysContainer

    tabCtrl.UseTab(1)
    gui.SetFont(FONT_TITLE)
    gui.Add("Text", "x200 y40 c" CLR_ACCENT, "🚀 SPAMMER ULTRA-RÁPIDO")
    gui.SetFont(FONT_CAPTION)
    gui.Add("Text", "x200 y+2 c" CLR_DIM, "Auto-repetição de alta performance via Driver Interception (AHI).")
    gui.Add("Progress", "x200 y+10 w575 h1 Background" CLR_DIM)

    ; Legenda tri-state
    gui.SetFont("s9 Bold")
    gui.Add("Text", "x200 y+15 c" CLR_DIM, "☐ Desativado")
    gui.Add("Text", "x+15 yp cYellow", "▣ Apenas Spam")
    gui.Add("Text", "x+15 yp cGreen", "☑ Spam + Auto-Click")

    ; Delay
    gui.SetFont(FONT_HEADING)
    gui.Add("Text", "x600 y110 c" CLR_TEXT, "⏱ Delay (ms):")
    DelayEdit := gui.Add("Edit", "x+8 yp-3 w65 h25 Center Number Background" CLR_CARD " c" CLR_TEXT, 50)
    gui.Add("UpDown", "Range1-5000", 50)

    ; Grid QWERTY
    PresetRows := [
        ["F1","F2","F3","F4","F5","F6","F7","F8","F9"],
        ["Q","W","E","R","T","Y","U","I","O"],
        ["A","S","D","F","G","H","J","K","L"],
        ["Z","X","C","V","B","N","M",",","."]
    ]

    baseX := 200, baseY := 165
    ChkBoxes := Map()
    for rIndex, RowArray in PresetRows {
        for cIndex, KeyName in RowArray {
            posX := baseX + ((cIndex - 1) * 64)
            posY := baseY + ((rIndex - 1) * 45)
            savedVal := 0
            try savedVal := IniRead("config.ini", "States", KeyName, 0)
            cb := gui.Add("Checkbox", "x" posX " y" posY " w60 h38 Check3", " " KeyName)
            cb.Value := savedVal
            cb.OnEvent("Click", HandleCheckClick)
            ChkBoxes[KeyName] := cb
        }
    }

    ; Área custom keys
    gui.Add("Progress", "x200 y360 w575 h1 Background" CLR_DIM)
    gui.SetFont(FONT_HEADING)
    gui.Add("Text", "x200 y375 c" CLR_ACCENT, "TECLAS ADICIONAIS & REBIND")
    gui.Add("Button", "x200 y405 w130 h35", "🔄 Rebind Grid").OnEvent("Click", OpenRebindDialog)
    gui.Add("Button", "x+10 yp w130 h35", "➕ Nova Tecla").OnEvent("Click", PromptAddKey)
    CustomKeysContainer := gui.Add("Text", "x200 y450 w575 h20 BackgroundTrans", "(Teclas customizadas carregadas do config.ini)")
    UpdateCustomKeysList()
}

; =================================================================
; HANDLERS DO SPAMMER
; =================================================================

HandleCheckClick(Ctrl, *) {
    val := Ctrl.Value
    if (val == 1)
        Ctrl.Value := -1
    else if (val == -1)
        Ctrl.Value := 0
    else if (val == 0)
        Ctrl.Value := 1
    keyName := Trim(Ctrl.Text)
    try IniWrite(Ctrl.Value, "config.ini", "States", keyName)
    SpammerMotor.ReloadKey(Ctrl)
}

PromptAddKey(*) {
    global KeysArray, PresetRows
    ib := InputBox("Tecla (Ex: Q, F6, XButton1):", "Nova Tecla").Value
    if (ib == "")
        return
    nk := StrUpper(Trim(ib))
    for rowIdx, rowArray in PresetRows
        for k in rowArray
            if (k == nk) {
                return
            }
    for k in KeysArray
        if (k == nk) {
            return
        }
    KeysArray.Push(nk)
    try IniWrite(StrJoin(KeysArray, ","), "config.ini", "Settings", "Keys")
    UpdateCustomKeysList()
}

UpdateCustomKeysList() {
    ; Placeholder — recreação visual de teclas customizadas (futuro Sprint)
}
