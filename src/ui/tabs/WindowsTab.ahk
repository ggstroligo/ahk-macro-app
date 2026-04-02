#Requires AutoHotkey v2.0

/**
 * WindowsTab — Aba 5: Gerenciador de janelas-alvo do macro.
 */
BuildWindowsTab(gui, tabCtrl) {
    global LB_Available, LB_Selected, BtnFocus, BtnAdd, BtnRefresh, BtnRemove
    global ChkLockWin, EditNick, BtnManualAdd

    tabCtrl.UseTab(5)
    gui.SetFont("s16 Bold c" CLR_ACCENT)
    gui.Add("Text", "x200 y40", "🖥️ GERENCIADOR DE JANELAS")

    LB_Available := gui.Add("ListBox", "x200 y80 w220 h350 +Multi Background" CLR_CARD " c" CLR_TEXT)
    LB_Available.OnEvent("Change", UpdateWinButtons)

    BtnFocus   := gui.Add("Button", "x+15 y150 w40 h40", "👁")
    BtnAdd     := gui.Add("Button", "xp y+10 w40 h40", "➡")
    BtnRefresh := gui.Add("Button", "xp y+10 w40 h40", "🔄")
    BtnRemove  := gui.Add("Button", "xp y+10 w40 h40", "⬅")

    LB_Selected := gui.Add("ListBox", "x+15 y80 w220 h350 +Multi Background" CLR_CARD " c" CLR_TEXT)
    LB_Selected.OnEvent("Change", UpdateWinButtons)

    BtnFocus.OnEvent("Click", FocusSelected)
    BtnAdd.OnEvent("Click", AddSelected)
    BtnRefresh.OnEvent("Click", RefreshWindowList)
    BtnRemove.OnEvent("Click", RemoveSelected)

    gui.Add("Progress", "x200 y450 w575 h1 Background" CLR_DIM)
    gui.SetFont(FONT_HEADING)
    gui.Add("Text", "x200 y465 c" CLR_ACCENT, "📍 ADICIONAR VIA JANELA ATIVA (SHORTCUT)")
    gui.SetFont(FONT_BODY)

    ChkLockWin := gui.Add("Checkbox", "x200 y495 h30", " Travar Janela Atual")
    ChkLockWin.OnEvent("Click", HandleLockWin)

    gui.Add("Text", "x400 y502", "Apelido:")
    EditNick := gui.Add("Edit", "x455 y495 w150 h30 +Uppercase c" CLR_TEXT " Background" CLR_CARD)

    BtnManualAdd := gui.Add("Button", "x620 y495 w155 h30", "➕ Adicionar Capturada")
    BtnManualAdd.OnEvent("Click", AddManualTarget)
    BtnManualAdd.Enabled := false

    UpdateWinButtons()
}

; =================================================================
; HANDLERS DE JANELAS
; =================================================================

UpdateWinButtons(*) {
    global LB_Available, LB_Selected, BtnAdd, BtnRemove, BtnFocus
    valA := LB_Available.Value
    valS := LB_Selected.Value
    hasA := IsObject(valA) ? (valA.Length > 0) : (IsNumber(valA) ? (valA > 0) : false)
    hasS := IsObject(valS) ? (valS.Length > 0) : (IsNumber(valS) ? (valS > 0) : false)
    BtnAdd.Enabled    := hasA
    BtnRemove.Enabled := hasS
    BtnFocus.Enabled  := (hasA || hasS)
}

RefreshWindowList(*) {
    global MapAvailable, MapSelected, LB_Available, LB_Selected
    MapAvailable.Clear()
    for hwnd in WinGetList() {
        title := WinGetTitle(hwnd)
        try {
            pName := WinGetProcessName(hwnd)
        } catch {
            pName := ""
        }
        if (title == "" || InStr(title, "Macro Tool Pro") || title == "Program Manager") {
            continue
        }
        if (InStr(title, "Ragnarok") || InStr(pName, "rag", false)) {
            if !MapSelected.Has(hwnd)
                MapAvailable[hwnd] := {title: title, pName: pName,
                    display: "[" pName "] " title " (" hwnd ")"}
        }
    }
    UpdateListsUI()
}

UpdateListsUI() {
    global LB_Available, LB_Selected, MapAvailable, MapSelected, ArrAvailableHwnds, ArrSelectedHwnds
    ArrAvailableHwnds := []
    itemsA := []
    for hwnd, data in MapAvailable {
        ArrAvailableHwnds.Push(hwnd)
        itemsA.Push(data.display)
    }
    ArrSelectedHwnds := []
    itemsS := []
    for hwnd, data in MapSelected {
        ArrSelectedHwnds.Push(hwnd)
        itemsS.Push(data.display)
    }
    try LB_Available.Delete()
    if (itemsA.Length > 0) {
        try LB_Available.Add(itemsA)
    }
    try LB_Selected.Delete()
    if (itemsS.Length > 0) {
        try LB_Selected.Add(itemsS)
    }
}

HandleLockWin(*) {
    global ChkLockWin, EditNick, BtnManualAdd, LastCapturedHwnd, MainGui
    if (ChkLockWin.Value) {
        found := false
        for hwnd in WinGetList() {
            title := WinGetTitle(hwnd)
            if (title == "" || InStr(title, "Macro Tool") || title == "Program Manager" || hwnd == MainGui.Hwnd)
                continue
            try {
                pName := WinGetProcessName(hwnd)
                EditNick.Value := StrUpper(StrReplace(pName, ".exe", ""))
                EditNick.Opt("+ReadOnly")
                LastCapturedHwnd := hwnd
                BtnManualAdd.Enabled := true
                found := true
                break
            } catch {
                continue
            }
        }
        if !found {
            MsgBox("Não foi possível identificar uma janela ativa válida atrás do Macro Tool.")
            ChkLockWin.Value := 0
        }
    } else {
        EditNick.Value := ""
        EditNick.Opt("-ReadOnly")
        BtnManualAdd.Enabled := false
        LastCapturedHwnd := 0
    }
}

AddManualTarget(*) {
    global EditNick, LastCapturedHwnd, MapSelected, ChkLockWin, BtnManualAdd
    if (!LastCapturedHwnd || !WinExist(LastCapturedHwnd)) {
        MsgBox("Janela capturada não existe mais.")
        return
    }
    nickname := Trim(EditNick.Value)
    if (nickname == "") {
        MsgBox("Defina um apelido para a janela.")
        return
    }
    title := WinGetTitle(LastCapturedHwnd)
    try {
        pName := WinGetProcessName(LastCapturedHwnd)
    } catch {
        pName := ""
    }
    data := {title: title, pName: pName,
        display: "[" nickname "] " title " (" LastCapturedHwnd ")", nickname: nickname}
    MapSelected[LastCapturedHwnd] := data
    SpammerMotor.UpdateNickname(nickname, LastCapturedHwnd)
    ChkLockWin.Value := 0
    EditNick.Value := ""
    EditNick.Opt("-ReadOnly")
    BtnManualAdd.Enabled := false
    LastCapturedHwnd := 0
    RefreshWindowList()
}

AddSelected(*) {
    global LB_Available, MapAvailable, MapSelected, ArrAvailableHwnds
    val := LB_Available.Value
    hwndsToAdd := []
    if (IsObject(val))
        for idx in val
            hwndsToAdd.Push(ArrAvailableHwnds[idx])
    else if (IsNumber(val) && val > 0)
        hwndsToAdd.Push(ArrAvailableHwnds[val])
    if (hwndsToAdd.Length == 0) {
        return
    }
    for hwnd in hwndsToAdd {
        data := MapAvailable[hwnd]
        ib := InputBox("Dê um apelido para esta janela (ex: AB, Musa, Tank):", "Apelidar Janela", "w300 h130", data.pName)
        if (ib.Result == "Cancel") {
            continue
        }
        nickname := Trim(ib.Value)
        if (nickname == "") {
            nickname := data.pName
        }
        nickname := StrUpper(nickname)
        data.nickname := nickname
        data.display := "[" nickname "] " data.title " (" hwnd ")"
        MapSelected[hwnd] := data
        SpammerMotor.UpdateNickname(nickname, hwnd)
    }
    RefreshWindowList()
}

RemoveSelected(*) {
    global LB_Selected, MapSelected, ArrSelectedHwnds
    val := LB_Selected.Value
    if (IsObject(val)) {
        for idx in val {
            hwnd := ArrSelectedHwnds[idx]
            MapSelected.Delete(hwnd)
        }
        RefreshWindowList()
    } else if (IsNumber(val) && val > 0) {
        MapSelected.Delete(ArrSelectedHwnds[val])
        RefreshWindowList()
    }
}

FocusSelected(*) {
    global LB_Available, LB_Selected, ArrAvailableHwnds, ArrSelectedHwnds
    valA := LB_Available.Value
    valS := LB_Selected.Value
    hwnd := 0
    if (IsObject(valA) && valA.Length > 0)
        hwnd := ArrAvailableHwnds[valA[1]]
    else if (IsNumber(valA) && valA > 0)
        hwnd := ArrAvailableHwnds[valA]
    else if (IsObject(valS) && valS.Length > 0)
        hwnd := ArrSelectedHwnds[valS[1]]
    else if (IsNumber(valS) && valS > 0)
        hwnd := ArrSelectedHwnds[valS]
    if (hwnd && WinExist(hwnd))
        WinActivate(hwnd)
}
