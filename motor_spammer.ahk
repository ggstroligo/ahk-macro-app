#Requires AutoHotkey v2.0
#Include Lib\AutoHotInterception.ahk

/**
 * ============================================================================
 * MOTOR_SPAMMER.AHK v6.0 - GameGuard Bypass via AutoHotInterception
 * ============================================================================
 *
 * Adicionado Método 5: Interception Driver (AHI).
 * Envia scancodes em nível de hardware, bypassando a flag LLKHF_INJECTED.
 */

; ── Mapas de Scan Codes e Virtual Keys ──
; ── Mapas desativados em prol da tradução nativa dinâmica (GetKeySC/GetKeyVK) ──

Class SpammerMotor {
    Static IsActive := false
    Static GlobalDelay := 50
    Static Controls := Map()
    Static TargetHwnds := []
    Static Timers := Map()
    Static SendMethod := "AHI" ; Padrão novo
    
    ; Setup global AHI
    Static AHI_Context := ""
    Static _KeybId := 1
    Static _MouseId := 11

    ; -----------------------------------------------------------------
    ; API PÚBLICA
    ; -----------------------------------------------------------------

    Static Init(CtrlMap) {
        this.Controls := CtrlMap
        
        Try {
            this.AHI_Context := AutoHotInterception()
            devices := this.AHI_Context.GetDeviceList()
            ; Encontra o 1º teclado e 1º mouse válidos
            for id, dev in devices {
                if (dev.IsMouse == 0) {
                    this._KeybId := id
                    break
                }
            }
            for id, dev in devices {
                if (dev.IsMouse == 1) {
                    this._MouseId := id
                    break
                }
            }
        } Catch Error as e {
            ; Se driver não carregou, ignora erro silenciosamente
            ; UI não vai quebrar se usuário escolher outro método
        }
    }

    Static SetTargetWindows(hwndList) {
        this.TargetHwnds := hwndList
    }

    Static SetSendMethod(method) {
        this.SendMethod := method
    }

    Static StartEngine(delayMs) {
        this.IsActive := true
        this.GlobalDelay := Max(1, Integer(delayMs))

        For keyName, ctrl in this.Controls {
            if (ctrl.Value != 0)
                this._StartKey(keyName)
        }
    }

    Static StopEngine() {
        this.IsActive := false
        For keyName, timerFn in this.Timers {
            SetTimer(timerFn, 0)
        }
        this.Timers.Clear()
    }

    Static ReloadKey(ctrl) {
        if (!this.IsActive)
            return
        keyName := Trim(ctrl.Text)
        if (ctrl.Value == 0) {
            this._StopKey(keyName)
        } else {
            this._StartKey(keyName)
        }
    }

    ; -----------------------------------------------------------------
    ; TIMER MANAGEMENT
    ; -----------------------------------------------------------------

    Static _StartKey(keyName) {
        if (this.Timers.Has(keyName))
            return
        timerFn := ObjBindMethod(this, "_Tick", keyName)
        this.Timers[keyName] := timerFn
        SetTimer(timerFn, this.GlobalDelay)
    }

    Static _StopKey(keyName) {
        if (this.Timers.Has(keyName)) {
            SetTimer(this.Timers[keyName], 0)
            this.Timers.Delete(keyName)
        }
    }

    ; -----------------------------------------------------------------
    ; TICK
    ; -----------------------------------------------------------------

    Static _Tick(keyName, *) {
        if (!this.IsActive) {
            this._StopKey(keyName)
            return
        }
        if (!this.Controls.Has(keyName)) {
            this._StopKey(keyName)
            return
        }

        ctrl := this.Controls[keyName]
        state := ctrl.Value
        if (state == 0) {
            this._StopKey(keyName)
            return
        }

        ; Não enviar se tecla física não pressionada
        if (!GetKeyState(keyName, "P"))
            return

        doClick := (state == 1)

        switch this.SendMethod {
            case "AHI":        this._DoAHI(keyName, doClick)
            case "ScanCode":   this._DoScanCode(keyName, doClick)
            case "Standard":   this._DoStandard(keyName, doClick)
            case "SendPlay":   this._DoSendPlay(keyName, doClick)
            case "PostMessage": this._DoPostMessage(keyName, doClick)
            default:           this._DoAHI(keyName, doClick)
        }
    }

    ; =================================================================
    ; MÉTODO 5: AUTOHOTINTERCEPTION (Driver Ring 0) -- THE ULTIMATE BYPASS
    ; =================================================================
    Static _DoAHI(keyName, doClick) {
        if (!IsObject(this.AHI_Context))
            return
            
        sc := GetKeySC(keyName)
        if (!sc)
            return
        
        ; Enviar Key Down e Up via driver Kernel
        Try this.AHI_Context.SendKeyEvent(this._KeybId, sc, 1)
        Sleep(10)
        Try this.AHI_Context.SendKeyEvent(this._KeybId, sc, 0)
        
        if (doClick) {
            ; Botão Esquerdo Down (btn=0)
            Try this.AHI_Context.SendMouseButtonEvent(this._MouseId, 0, 1)
            Sleep(10)
            ; Botão Esquerdo Up
            Try this.AHI_Context.SendMouseButtonEvent(this._MouseId, 0, 0)
        }
    }

    Static _DoAHIMouseClick(btn) {
        if (!IsObject(this.AHI_Context))
            return
        Try this.AHI_Context.SendMouseButtonEvent(this._MouseId, btn, 1)
        Sleep(10)
        Try this.AHI_Context.SendMouseButtonEvent(this._MouseId, btn, 0)
    }

    ; =================================================================
    ; OUTROS MÉTODOS MANTIDOS COMO BACKUP
    ; =================================================================

    Static _DoScanCode(keyName, doClick) {
        sc := GetKeySC(keyName)
        if (!sc)
            return
        this._RawKeyboard(sc, 0x0008)
        Sleep(10)
        this._RawKeyboard(sc, 0x000A)
        if (doClick)
            this._RawMouseClick(0)
    }

    Static _DoStandard(keyName, doClick) {
        Send("{" keyName "}")
        if (doClick)
            Click("Left")
    }

    Static _DoSendPlay(keyName, doClick) {
        SendPlay("{" keyName "}")
        if (doClick)
            SendPlay("{Click}")
    }

    Static _DoPostMessage(keyName, doClick) {
        vk := GetKeyVK(keyName)
        if (!vk)
            return
        sc := GetKeySC(keyName)
        target := "A"
        if (this.TargetHwnds.Length > 0) {
            for hwnd in this.TargetHwnds {
                if WinExist("ahk_id " hwnd) {
                    target := "ahk_id " hwnd
                    break
                }
            }
        }
        lParamDown := 1 | (sc << 16)
        lParamUp := 1 | (sc << 16) | (0xC0000000)
        Try PostMessage(0x100, vk, lParamDown,, target)
        Sleep(10)
        Try PostMessage(0x101, vk, lParamUp,, target)
        if (doClick) {
            this._DoPostMessageClick(0)
        }
    }

    Static _DoPostMessageClick(btn) {
        msgDown := btn == 0 ? 0x201 : 0x204
        msgUp   := btn == 0 ? 0x202 : 0x205
        
        target := "A"
        if (this.TargetHwnds.Length > 0) {
            for hwnd in this.TargetHwnds {
                if WinExist("ahk_id " hwnd) {
                    target := "ahk_id " hwnd
                    break
                }
            }
        }
        Try PostMessage(msgDown, 0, 0,, target)
        Sleep(10)
        Try PostMessage(msgUp, 0, 0,, target)
    }

    Static _RawKeyboard(scanCode, flags) {
        off := (A_PtrSize == 8) ? 8 : 4
        sz := (A_PtrSize == 8) ? 40 : 28
        input := Buffer(sz, 0)
        NumPut("UInt", 1, input, 0)
        NumPut("UShort", 0, input, off)
        NumPut("UShort", scanCode, input, off + 2)
        NumPut("UInt", flags, input, off + 4)
        DllCall("user32\SendInput", "UInt", 1, "Ptr", input, "Int", sz)
    }

    Static _RawMouseClick(btn := 0) {
        downFlag := btn == 0 ? 0x0002 : 0x0008
        upFlag   := btn == 0 ? 0x0004 : 0x0010
        
        off := (A_PtrSize == 8) ? 8 : 4
        sz := (A_PtrSize == 8) ? 40 : 28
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
