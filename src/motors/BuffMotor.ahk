#Requires AutoHotkey v2.0

/**
 * BuffMotor — Gerencia timers de buffs/consumiveis.
 * Cada buff dispara uma tecla (ou acao composta) em intervalo fixo.
 */
class BuffMotor {
    static _buffs := Map()   ; name -> {key, interval, active, sfx, actions, timerFn?}

    /**
     * Registra um buff. Se o motor estiver ativo, inicia imediatamente.
     */
    static Register(name, key, interval, active := true, sfx := "", actions := "") {
        this._buffs[name] := {key: key, interval: interval, active: active, sfx: sfx, actions: actions}
        if (SpammerMotor.IsActive && active)
            this._Start(name)
    }

    /**
     * Remove um buff e para seu timer.
     */
    static Unregister(name) {
        this._Stop(name)
        if this._buffs.Has(name)
            this._buffs.Delete(name)
    }

    static StartAll() {
        for name, data in this._buffs
            if data.active
                this._Start(name)
    }

    static StopAll() {
        for name, data in this._buffs
            if data.HasProp("timerFn")
                SetTimer(data.timerFn, 0)
    }

    ; =================================================================
    ; INTERNOS
    ; =================================================================

    static _Start(name) {
        data := this._buffs[name]
        timerFn := ObjBindMethod(this, "_Exec", name)
        data.timerFn := timerFn
        SetTimer(timerFn, data.interval)
    }

    static _Stop(name) {
        if this._buffs.Has(name) && this._buffs[name].HasProp("timerFn")
            SetTimer(this._buffs[name].timerFn, 0)
    }

    static _Exec(name, *) {
        if !SpammerMotor.IsActive
            return
        if !this._buffs.Has(name)
            return
        data := this._buffs[name]
        if !data.active
            return

        ; Som de alerta
        if (data.sfx != "" && FileExist(data.sfx))
            SoundPlay(data.sfx)

        ; Acoes compostas (E:key, B:key, V:key, D:ms)
        if (data.actions != "") {
            for cmd in StrSplit(data.actions, ",") {
                parts := StrSplit(Trim(cmd), ":")
                if (parts.Length < 2)
                    continue
                type := StrUpper(parts[1]), val := parts[2]
                if (type == "E" || type == "B" || type == "V") {
                    InputRouter.Send(val, false)
                    Sleep(100)
                } else if (type == "D") {
                    Sleep(Integer(val))
                }
            }
        } else {
            InputRouter.Send(data.key, false)
        }
    }
}
