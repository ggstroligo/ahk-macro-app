#Requires AutoHotkey v2.0

/**
 * VisionPanel — Painel lateral direito: HP/SP auto-potion com OCR.
 * Posicionado fora das tabs (TabCtrl.UseTab() sem argumento).
 */
BuildVisionPanel(gui, tabCtrl) {
    global LblVisaoStatus, BtnMap, InputHpAlto, DdlHpAlto, InputHpBaixo, DdlHpBaixo
    global InputSpAlto, DdlSpAlto, InputSpBaixo, DdlSpBaixo, BtnMasterVisao
    global LblDebugHP, LblDebugSP, KeysArray

    tabCtrl.UseTab()  ; sai das abas — controles ficam sempre visíveis

    gui.SetFont("s12 Bold c" CLR_ACCENT)
    gui.Add("Text", "x815 y40", "❤️ STATUS DE VIDA")

    gui.SetFont("s9 Bold c" CLR_DIM)
    LblVisaoStatus := gui.Add("Text", "x815 y65 w220 cRed", "Status: 🔴 Não Mapeado")

    gui.SetFont("s10 w600 c" CLR_TEXT)
    BtnMap := gui.Add("Button", "x815 y90 w220 h35", "🔍 Auto-Mapear (Buscar Barras)")
    BtnMap.OnEvent("Click", (*) => VisionMotor.AutoMap())

    gui.Add("Progress", "x815 y135 w220 h1 Background" CLR_DIM)

    ; Bloco HP
    gui.SetFont("s11 Bold c" CLR_TEXT)
    gui.Add("Text", "x815 y145", "🩸 HP (Múltiplas Poções)")
    gui.SetFont("s10 w400")
    gui.Add("Text", "x815 y170", "Pot Alto:")
    InputHpAlto := gui.Add("Edit", "x+5 yp-3 w40 h25 Center Number Background" CLR_CARD " c" CLR_TEXT, "80")
    gui.Add("Text", "x+2 yp+3", "%")
    DdlHpAlto := gui.Add("DropDownList", "x+5 yp-3 w60 Background" CLR_CARD " c" CLR_TEXT, KeysArray)
    DdlHpAlto.Choose(1)

    gui.Add("Text", "x815 y205", "Pot Baixo:")
    InputHpBaixo := gui.Add("Edit", "x+5 yp-3 w40 h25 Center Number Background" CLR_CARD " c" CLR_TEXT, "30")
    gui.Add("Text", "x+2 yp+3", "%")
    DdlHpBaixo := gui.Add("DropDownList", "x+5 yp-3 w60 Background" CLR_CARD " c" CLR_TEXT, KeysArray)
    DdlHpBaixo.Choose(2)

    ; Bloco SP
    gui.SetFont("s11 Bold c" CLR_TEXT)
    gui.Add("Text", "x815 y250", "💧 SP (Múltiplas Poções)")
    gui.SetFont("s10 w400")
    gui.Add("Text", "x815 y275", "Pot Alto:")
    InputSpAlto := gui.Add("Edit", "x+5 yp-3 w40 h25 Center Number Background" CLR_CARD " c" CLR_TEXT, "60")
    gui.Add("Text", "x+2 yp+3", "%")
    DdlSpAlto := gui.Add("DropDownList", "x+5 yp-3 w60 Background" CLR_CARD " c" CLR_TEXT, KeysArray)
    DdlSpAlto.Choose(3)

    gui.Add("Text", "x815 y310", "Pot Baixo:")
    InputSpBaixo := gui.Add("Edit", "x+5 yp-3 w40 h25 Center Number Background" CLR_CARD " c" CLR_TEXT, "10")
    gui.Add("Text", "x+2 yp+3", "%")
    DdlSpBaixo := gui.Add("DropDownList", "x+5 yp-3 w60 Background" CLR_CARD " c" CLR_TEXT, KeysArray)
    DdlSpBaixo.Choose(4)

    gui.Add("Progress", "x815 y355 w220 h1 Background" CLR_DIM)

    gui.SetFont("s11 Bold")
    BtnMasterVisao := gui.Add("Checkbox", "x815 y370 w220 h35 Check3", "  Ligar/Desligar Auto-Pot")
    BtnMasterVisao.OnEvent("Click", (*) => VisionMotor.ToggleUI())

    gui.SetFont("s8 w600 c" CLR_DIM)
    LblDebugHP := gui.Add("Text", "x815 y415 w225 h15", "HP: Aguardando daemon...")
    LblDebugSP := gui.Add("Text", "x815 y435 w225 h15", "SP: Aguardando daemon...")
}
