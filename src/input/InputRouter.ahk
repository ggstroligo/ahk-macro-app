#Requires AutoHotkey v2.0

/**
 * InputRouter — Roteamento centralizado de envio de teclas.
 * Todos os motores usam InputRouter.Send() em vez de enviar diretamente.
 * Suporta: AHI, ScanCode, Standard, SendPlay, PostMessage.
 */
class InputRouter {
    static Method      := "AHI"
    static TargetHwnds := []
    static RebindMap   := Map()

    /**
     * Inicializa AHI e carrega rebinds do config.ini.
     */
    static Init() {
        AHIAdapter.Init()
        try {
            rebinds := IniRead("config.ini", "Rebinds")
            if (rebinds != "") {
                for line in StrSplit(rebinds, "`n") {
                    parts := StrSplit(line, "=")
                    if (parts.Length == 2)
                        this.RebindMap[parts[1]] := parts[2]
                }
            }
        } catch as _ {
            _ := 0
        }
    }

    static SetMethod(method) {
        this.Method := method
    }

    static SetTargetWindows(hwndList) {
        this.TargetHwnds := hwndList
    }

    /**
     * Envia uma tecla usando o metodo configurado.
     * Valida janela-alvo e aplica rebind antes do envio.
     */
    static Send(keyName, doClick := false) {
        ; Validacao de janela-alvo
        if (this.TargetHwnds.Length > 0) {
            found := false
            activeHwnd := WinActive("A")
            for target in this.TargetHwnds {
                if (activeHwnd == target) {
                    found := true
                    break
                }
            }
            if !found
                return
        }

        ; Aplica rebind se existir
        if this.RebindMap.Has(keyName)
            keyName := this.RebindMap[keyName]

        switch this.Method {
            case "AHI":         this._DoAHI(keyName, doClick)
            case "ScanCode":    this._DoScanCode(keyName, doClick)
            case "Standard":    this._DoStandard(keyName, doClick)
            case "SendPlay":    this._DoSendPlay(keyName, doClick)
            case "PostMessage": this._DoPostMessage(keyName, doClick)
            default:            this._DoAHI(keyName, doClick)
        }
    }

    ; =================================================================
    ; METODOS DE ENVIO
    ; =================================================================

    static _DoAHI(keyName, doClick) {
        sc := GetKeySC(keyName)
        if !sc
            return
        AHIAdapter.SendKey(sc)
        if doClick
            AHIAdapter.SendMouseClick(0)
    }

    static _DoScanCode(keyName, doClick) {
        sc := GetKeySC(keyName)
        if !sc
            return
        this._RawKeyboard(sc, 0x0008)
        Sleep(10)
        this._RawKeyboard(sc, 0x000A)
        if doClick
            this._RawMouseClick(0)
    }

    static _DoStandard(keyName, doClick) {
        Send("{" keyName "}")
        if doClick
            Click("Left")
    }

    static _DoSendPlay(keyName, doClick) {
        SendPlay("{" keyName "}")
        if doClick
            SendPlay("{Click}")
    }

    static _DoPostMessage(keyName, doClick) {
        vk := GetKeyVK(keyName)
        sc := GetKeySC(keyName)
        if !vk
            return
        target := "ahk_id " WinActive("A")
        lParamDown := 1 | (sc << 16)
        lParamUp   := 1 | (sc << 16) | (0xC0000000)
        try {
            PostMessage(0x100, vk, lParamDown,, target)
            Sleep(10)
            PostMessage(0x101, vk, lParamUp,, target)
        } catch as _ {
            _ := 0
        }
        if doClick
            this._PostMessageClick(0)
    }

    static _PostMessageClick(btn) {
        msgDown := btn == 0 ? 0x201 : 0x204
        msgUp   := btn == 0 ? 0x202 : 0x205
        target  := "ahk_id " WinActive("A")
        try {
            PostMessage(msgDown, 0, 0,, target)
            Sleep(10)
            PostMessage(msgUp, 0, 0,, target)
        } catch as _ {
            _ := 0
        }
    }

    ; =================================================================
    ; RAW INPUT HELPERS
    ; =================================================================

    static _RawKeyboard(scanCode, flags) {
        off := (A_PtrSize == 8) ? 8 : 4
        sz  := (A_PtrSize == 8) ? 40 : 28
        input := Buffer(sz, 0)
        NumPut("UInt", 1, input, 0)
        NumPut("UShort", 0, input, off)
        NumPut("UShort", scanCode, input, off + 2)
        NumPut("UInt", flags, input, off + 4)
        DllCall("user32\SendInput", "UInt", 1, "Ptr", input, "Int", sz)
    }

    static _RawMouseClick(btn := 0) {
        downFlag := btn == 0 ? 0x0002 : 0x0008
        upFlag   := btn == 0 ? 0x0004 : 0x0010
        off := (A_PtrSize == 8) ? 8 : 4
        sz  := (A_PtrSize == 8) ? 40 : 28
        inputDown := Buffer(sz, 0)
        NumPut("UInt", 0, inputDown, 0)
        NumPut("UInt", downFlag, inputDown, off + 12)
        DllCall("user32\SendInput", "UInt", 1, "Ptr", inputDown, "Int", sz)
        Sleep(10)
        inputUp := Buffer(sz, 0)
        NumPut("UInt", 0, inputUp, 0)
        NumPut("UInt", upFlag, inputUp, off + 12)
        DllCall("user32\SendInput", "UInt", 1, "Ptr", inputUp, "Int", sz)
    }
}
