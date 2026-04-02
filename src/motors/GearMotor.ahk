#Requires AutoHotkey v2.0

/**
 * GearMotor — Gerencia macros de gear switch (hold-to-trigger).
 * Ao segurar a tecla-gatilho, executa onPress; ao soltar, onRelease.
 */
class GearMotor {
    static _macros := Map()   ; name -> {trigger, onPress[], onRelease[]}

    /**
     * Registra um gear macro. Se motor ativo, ativa hotkeys imediatamente.
     */
    static Register(name, trigger, onPressArr, onReleaseArr := []) {
        this._macros[name] := {trigger: trigger, onPress: onPressArr, onRelease: onReleaseArr}
        if SpammerMotor.IsActive
            this._BindHotkeys(true)
    }

    /**
     * Ativa hotkeys de todos os gear macros registrados.
     */
    static StartAll() {
        this._BindHotkeys(true)
    }

    /**
     * Desativa todos os hotkeys de gear.
     */
    static StopAll() {
        this._BindHotkeys(false)
    }

    ; =================================================================
    ; INTERNOS
    ; =================================================================

    static _BindHotkeys(state) {
        for name, data in this._macros {
            try {
                actionPress   := ObjBindMethod(this, "_ExecPress", name)
                actionRelease := ObjBindMethod(this, "_ExecRelease", name)
                Hotkey(data.trigger, state ? actionPress : "Off")
                Hotkey(data.trigger " Up", state ? actionRelease : "Off")
            } catch as _ {
                _ := 0
            }
        }
    }

    static _ExecPress(name, *) {
        if !SpammerMotor.IsActive
            return
        data := this._macros[name]
        for key in data.onPress {
            InputRouter.Send(key, false)
            Sleep(20)
        }
    }

    static _ExecRelease(name, *) {
        if !SpammerMotor.IsActive
            return
        data := this._macros[name]
        for key in data.onRelease {
            InputRouter.Send(key, false)
            Sleep(20)
        }
    }
}
