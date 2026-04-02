#Requires AutoHotkey v2.0
#Include ..\..\Lib\AutoHotInterception.ahk

/**
 * AHIAdapter — Encapsula AutoHotInterception (driver ring-0).
 * Unico ponto de contato com o driver Interception.
 */
class AHIAdapter {
    static _ctx     := ""
    static _keybId  := 1
    static _mouseId := 11

    /**
     * Inicializa o contexto AHI e detecta IDs de teclado/mouse.
     */
    static Init() {
        try {
            this._ctx := AutoHotInterception()
            devices := this._ctx.GetDeviceList()
            for id, dev in devices {
                if (dev.IsMouse == 0) {
                    this._keybId := id
                    break
                }
            }
            for id, dev in devices {
                if (dev.IsMouse == 1) {
                    this._mouseId := id
                    break
                }
            }
        } catch as _ {
            _ := 0
        }
    }

    static IsAvailable() {
        return IsObject(this._ctx)
    }

    /**
     * Envia key down + key up via driver Interception.
     * @param scanCode  Scan code do GetKeySC()
     */
    static SendKey(scanCode) {
        if !IsObject(this._ctx)
            return
        try {
            this._ctx.SendKeyEvent(this._keybId, scanCode, 1)
            Sleep(10)
            this._ctx.SendKeyEvent(this._keybId, scanCode, 0)
        } catch as _ {
            _ := 0
        }
    }

    /**
     * Envia mouse click via driver Interception.
     * @param btn  0 = left, 1 = right
     */
    static SendMouseClick(btn := 0) {
        if !IsObject(this._ctx)
            return
        try {
            this._ctx.SendMouseButtonEvent(this._mouseId, btn, 1)
            Sleep(10)
            this._ctx.SendMouseButtonEvent(this._mouseId, btn, 0)
        } catch as _ {
            _ := 0
        }
    }
}
