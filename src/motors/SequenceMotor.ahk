#Requires AutoHotkey v2.0

/**
 * SequenceMotor — Executa sequencias coordenadas (troca de janela + teclas + delays).
 * Sintaxe de script: "W:NICK,K:F8,S:3,V:1" (Window, Key, Sleep, Voltar).
 */
class SequenceMotor {
    static _sequences   := Map()   ; name -> {script, interval, active, timerFn?}
    static Nicknames    := Map()   ; nickname -> hwnd (sincronizado pelo SpammerMotor)
    static PreviousHwnd := 0

    /**
     * Registra uma sequencia. Se motor ativo, inicia imediatamente.
     */
    static Register(name, script, interval, active := true) {
        this._sequences[name] := {script: script, interval: interval, active: active}
        if (SpammerMotor.IsActive && active)
            this._Start(name)
    }

    static Unregister(name) {
        this._Stop(name)
        if this._sequences.Has(name)
            this._sequences.Delete(name)
    }

    static Toggle(name, state) {
        if !this._sequences.Has(name)
            return
        this._sequences[name].active := state
        if SpammerMotor.IsActive {
            if state
                this._Start(name)
            else
                this._Stop(name)
        }
    }

    static StartAll() {
        for name, data in this._sequences {
            if InStr(name, "temp_")
                continue
            if data.active
                this._Start(name)
        }
    }

    static StopAll() {
        for name, data in this._sequences {
            if InStr(name, "temp_")
                continue
            this._Stop(name)
        }
    }

    /**
     * Executa um script uma unica vez (sem timer). Usado para testes manuais.
     */
    static ExecuteRaw(script) {
        fakeName := "temp_" A_TickCount
        this._sequences[fakeName] := {script: script, active: true}
        this._Execute(fakeName)
        this._sequences.Delete(fakeName)
    }

    /**
     * Atualiza o mapa de nicknames (chamado pelo SpammerMotor.UpdateNickname).
     */
    static UpdateNickname(name, hwnd) {
        this.Nicknames[name] := hwnd
    }

    ; =================================================================
    ; INTERNOS
    ; =================================================================

    static _Start(name) {
        if !this._sequences.Has(name) || !this._sequences[name].HasProp("interval")
            return
        data := this._sequences[name]
        timerFn := ObjBindMethod(this, "_Execute", name)
        data.timerFn := timerFn
        SetTimer(timerFn, data.interval)
    }

    static _Stop(name) {
        if this._sequences.Has(name) && this._sequences[name].HasProp("timerFn")
            SetTimer(this._sequences[name].timerFn, 0)
    }

    static _Execute(name, *) {
        isTemp := InStr(name, "temp_")
        if (!SpammerMotor.IsActive && !isTemp)
            return
        if !this._sequences.Has(name)
            return
        data := this._sequences[name]
        if (!data.active && !isTemp)
            return

        commands := StrSplit(data.script, ",")

        if !isTemp
            this.PreviousHwnd := WinActive("A")

        for cmd in commands {
            cmd := Trim(cmd)
            parts := StrSplit(cmd, ":")
            if (parts.Length < 2)
                continue
            type := StrUpper(parts[1])
            val  := parts[2]

            if (type == "W") {
                if (val == "CURRENT") {
                    if (this.PreviousHwnd && WinExist(this.PreviousHwnd)) {
                        ToolTip("Retornando Foco Original (" this.PreviousHwnd ")")
                        WinActivate(this.PreviousHwnd)
                        Sleep(500)
                        ToolTip()
                    }
                    continue
                }
                if this.Nicknames.Has(val) {
                    targetHwnd := this.Nicknames[val]
                    if WinExist(targetHwnd) {
                        ToolTip("Ativando Janela: " val " (" targetHwnd ")")
                        WinActivate(targetHwnd)
                        Sleep(500)
                        ToolTip()
                    }
                }
            }
            else if (type == "K") {
                ToolTip("Enviando Tecla: " val)
                InputRouter.Send(val, false)
                Sleep(200)
                ToolTip()
            }
            else if (type == "S") {
                if IsNumber(val) {
                    ToolTip("Aguardando: " val " seg")
                    Sleep(Integer(val) * 1000)
                    ToolTip()
                }
            }
            else if (type == "V") {
                if (val == "1" && this.PreviousHwnd && WinExist(this.PreviousHwnd)) {
                    ToolTip("Voltando Foco...")
                    WinActivate(this.PreviousHwnd)
                    Sleep(500)
                    ToolTip()
                }
            }
        }
    }
}
