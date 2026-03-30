#Requires AutoHotkey v2.0
#Include Lib\AutoHotInterception.ahk

/**
 * ============================================================================
 * MOTOR_SPAMMER.AHK v7.3 - Maximum Stability Syntax
 * ============================================================================
 */

Class SpammerMotor
{
    Static IsActive := false
    Static GlobalDelay := 50
    Static Controls := Map()
    Static TargetHwnds := []
    Static Timers := Map()
    Static BuffTimers := Map()
    Static GearMacros := Map()
    Static SendMethod := "AHI"
    
    Static AHI_Context := ""
    Static _KeybId := 1
    Static _MouseId := 11

    ; -----------------------------------------------------------------
    ; API PÚBLICA
    ; -----------------------------------------------------------------

    Static Init(CtrlMap)
    {
        this.Controls := CtrlMap
        try
        {
            this.AHI_Context := AutoHotInterception()
            devices := this.AHI_Context.GetDeviceList()
            for id, dev in devices
            {
                if (dev.IsMouse == 0)
                {
                    this._KeybId := id
                    break
                }
            }
            for id, dev in devices
            {
                if (dev.IsMouse == 1)
                {
                    this._MouseId := id
                    break
                }
            }
        }
        catch
        {
            ; Silencioso
        }
    }

    Static SetTargetWindows(hwndList)
    {
        this.TargetHwnds := hwndList
    }

    Static SetSendMethod(method)
    {
        this.SendMethod := method
    }

    ; --- CONTROLE DO MOTOR ---
    Static StartEngine(delayMs)
    {
        this.IsActive := true
        this.GlobalDelay := Max(1, Integer(delayMs))

        For keyName, ctrl in this.Controls
        {
            if (ctrl.Value != 0)
            {
                this._StartKey(keyName)
            }
        }
        
        this._StartAllBuffs()
        this._ToggleGearHotkeys(true)
    }

    Static StopEngine()
    {
        this.IsActive := false
        For keyName, timerFn in this.Timers
        {
            SetTimer(timerFn, 0)
        }
        this.Timers.Clear()
        
        this._StopAllBuffs()
        this._ToggleGearHotkeys(false)
    }

    ; --- GESTÃO DE BUFFS ---
    Static RegisterBuff(name, key, interval, active := true)
    {
        this.BuffTimers[name] := {key: key, interval: interval, active: active}
        if (this.IsActive && active)
        {
            this._StartBuff(name)
        }
    }

    Static _StartBuff(name)
    {
        data := this.BuffTimers[name]
        timerFn := ObjBindMethod(this, "_ExecBuff", name)
        data.timerFn := timerFn
        SetTimer(timerFn, data.interval)
    }

    Static _ExecBuff(name, *)
    {
        if (!this.IsActive)
        {
            return
        }
        data := this.BuffTimers[name]
        if (!data.active)
        {
            return
        }
        this._ExecuteAction(data.key, false)
    }

    Static _StartAllBuffs()
    {
        For name, data in this.BuffTimers
        {
            if (data.active)
            {
                this._StartBuff(name)
            }
        }
    }

    Static _StopAllBuffs()
    {
        For name, data in this.BuffTimers
        {
            if (data.HasProp("timerFn"))
            {
                SetTimer(data.timerFn, 0)
            }
        }
    }

    ; --- GESTÃO DE GEAR SWITCH ---
    Static RegisterGearMacro(name, trigger, onPressArr, onReleaseArr := [])
    {
        this.GearMacros[name] := {trigger: trigger, onPress: onPressArr, onRelease: onReleaseArr}
        if (this.IsActive)
        {
            this._ToggleGearHotkeys(true)
        }
    }

    Static _ToggleGearHotkeys(state)
    {
        For name, data in this.GearMacros
        {
            try
            {
                actionPress := ObjBindMethod(this, "_ExecGearPress", name)
                actionRelease := ObjBindMethod(this, "_ExecGearRelease", name)
                Hotkey(data.trigger, state ? actionPress : "Off")
                Hotkey(data.trigger " Up", state ? actionRelease : "Off")
            }
            catch
            {
                ; Silencioso
            }
        }
    }

    Static _ExecGearPress(name, *)
    {
        if (!this.IsActive)
        {
            return
        }
        data := this.GearMacros[name]
        For key in data.onPress
        {
            this._ExecuteAction(key, false)
            Sleep(20)
        }
    }

    Static _ExecGearRelease(name, *)
    {
        if (!this.IsActive)
        {
            return
        }
        data := this.GearMacros[name]
        For key in data.onRelease
        {
            this._ExecuteAction(key, false)
            Sleep(20)
        }
    }

    ; -----------------------------------------------------------------
    ; MOTOR DE EXECUÇÃO CORE
    ; -----------------------------------------------------------------

    Static _ExecuteAction(keyName, doClick)
    {
        if (this.TargetHwnds.Length > 0)
        {
            found := false
            activeHwnd := WinActive("A")
            for target in this.TargetHwnds
            {
                if (activeHwnd == target)
                {
                    found := true
                    break
                }
            }
            if (!found)
            {
                return
            }
        }

        switch this.SendMethod
        {
            case "AHI":         this._DoAHI(keyName, doClick)
            case "ScanCode":    this._DoScanCode(keyName, doClick)
            case "Standard":    this._DoStandard(keyName, doClick)
            case "SendPlay":    this._DoSendPlay(keyName, doClick)
            case "PostMessage": this._DoPostMessage(keyName, doClick)
            default:            this._DoAHI(keyName, doClick)
        }
    }

    Static ReloadKey(ctrl)
    {
        if (!this.IsActive)
        {
            return
        }
        keyName := Trim(ctrl.Text)
        if (ctrl.Value == 0)
        {
            this._StopKey(keyName)
        }
        else
        {
            this._StartKey(keyName)
        }
    }

    Static _StartKey(keyName)
    {
        if (this.Timers.Has(keyName))
        {
            return
        }
        timerFn := ObjBindMethod(this, "_Tick", keyName)
        this.Timers[keyName] := timerFn
        SetTimer(timerFn, this.GlobalDelay)
    }

    Static _StopKey(keyName) {
        if (this.Timers.Has(keyName))
        {
            SetTimer(this.Timers[keyName], 0)
            this.Timers.Delete(keyName)
        }
    }

    Static _Tick(keyName, *)
    {
        if (!this.IsActive || !this.Controls.Has(keyName))
        {
            return
        }
        ctrl := this.Controls[keyName]
        if (ctrl.Value == 0 || !GetKeyState(keyName, "P"))
        {
            return
        }
        this._ExecuteAction(keyName, ctrl.Value == 1)
    }

    ; =================================================================
    ; MÉTODOS DE ENVIO
    ; =================================================================

    Static _DoAHI(keyName, doClick)
    {
        if (!IsObject(this.AHI_Context))
        {
            return
        }
        sc := GetKeySC(keyName)
        if (!sc)
        {
            return
        }
        try
        {
            this.AHI_Context.SendKeyEvent(this._KeybId, sc, 1)
            Sleep(10)
            this.AHI_Context.SendKeyEvent(this._KeybId, sc, 0)
        }
        catch
        {
            ; Ignora
        }
        if (doClick)
        {
            try
            {
                this.AHI_Context.SendMouseButtonEvent(this._MouseId, 0, 1)
                Sleep(10)
                this.AHI_Context.SendMouseButtonEvent(this._MouseId, 0, 0)
            }
            catch
            {
                ; Ignora
            }
        }
    }

    Static _DoScanCode(keyName, doClick)
    {
        sc := GetKeySC(keyName)
        if (!sc)
        {
            return
        }
        this._RawKeyboard(sc, 0x0008)
        Sleep(10)
        this._RawKeyboard(sc, 0x000A)
        if (doClick)
        {
            this._RawMouseClick(0)
        }
    }

    Static _DoStandard(keyName, doClick)
    {
        Send("{" keyName "}")
        if (doClick)
        {
            Click("Left")
        }
    }

    Static _DoSendPlay(keyName, doClick)
    {
        SendPlay("{" keyName "}")
        if (doClick)
        {
            SendPlay("{Click}")
        }
    }

    Static _DoPostMessage(keyName, doClick)
    {
        vk := GetKeyVK(keyName)
        sc := GetKeySC(keyName)
        if (!vk)
        {
            return
        }
        target := "ahk_id " WinActive("A")
        lParamDown := 1 | (sc << 16)
        lParamUp := 1 | (sc << 16) | (0xC0000000)
        try
        {
            PostMessage(0x100, vk, lParamDown,, target)
            Sleep(10)
            PostMessage(0x101, vk, lParamUp,, target)
        }
        catch
        {
            ; Ignora
        }
        if (doClick)
        {
            this._DoPostMessageClick(0)
        }
    }

    Static _DoPostMessageClick(btn)
    {
        msgDown := btn == 0 ? 0x201 : 0x204
        msgUp := btn == 0 ? 0x202 : 0x205
        target := "ahk_id " WinActive("A")
        try
        {
            PostMessage(msgDown, 0, 0,, target)
            Sleep(10)
            PostMessage(msgUp, 0, 0,, target)
        }
        catch
        {
            ; Ignora
        }
    }

    Static _RawKeyboard(scanCode, flags)
    {
        off := (A_PtrSize == 8) ? 8 : 4
        sz := (A_PtrSize == 8) ? 40 : 28
        input := Buffer(sz, 0)
        NumPut("UInt", 1, input, 0)
        NumPut("UShort", 0, input, off)
        NumPut("UShort", scanCode, input, off + 2)
        NumPut("UInt", flags, input, off + 4)
        DllCall("user32\SendInput", "UInt", 1, "Ptr", input, "Int", sz)
    }

    Static _RawMouseClick(btn := 0)
    {
        downFlag := btn == 0 ? 0x0002 : 0x0008
        upFlag := btn == 0 ? 0x0004 : 0x0010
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
