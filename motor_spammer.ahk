#Requires AutoHotkey v2.0

/**
 * ============================================================================
 * SpammerMotor — Facade/Coordenador dos motores extraidos.
 * ============================================================================
 * Responsabilidades UNICAS: key timers (tri-state dispatch) + coordenacao.
 * Buff/Gear/Sequence/Input sao delegados para seus respectivos motores.
 * API publica mantida identica para compatibilidade com _legacy_gui.ahk.
 */
class SpammerMotor {
    static IsActive    := false
    static GlobalDelay := 50
    static Controls    := Map()
    static Timers      := Map()
    static Nicknames   := Map()

    ; =================================================================
    ; API PUBLICA — Inicializacao
    ; =================================================================

    static Init(CtrlMap) {
        this.Controls := CtrlMap
        InputRouter.Init()
    }

    static SetTargetWindows(hwndList) {
        InputRouter.SetTargetWindows(hwndList)
    }

    static SetSendMethod(method) {
        InputRouter.SetMethod(method)
    }

    static UpdateNickname(name, hwnd) {
        this.Nicknames[name] := hwnd
        SequenceMotor.UpdateNickname(name, hwnd)
    }

    ; =================================================================
    ; API PUBLICA — Controle do Motor
    ; =================================================================

    static StartEngine(delayMs) {
        this.IsActive := true
        AppState.IsActive := true
        this.GlobalDelay := Max(1, Integer(delayMs))
        EventBus.Emit("SpammerStateChanged", true)

        ; Inicia key timers para teclas ativas
        for keyName, ctrl in this.Controls {
            if (ctrl.Value != 0)
                this._StartKey(keyName)
        }

        ; Delega para sub-motores
        BuffMotor.StartAll()
        SequenceMotor.StartAll()
        GearMotor.StartAll()
    }

    static StopEngine() {
        this.IsActive := false
        AppState.IsActive := false
        EventBus.Emit("SpammerStateChanged", false)

        ; Para todos os key timers
        for keyName, timerFn in this.Timers
            SetTimer(timerFn, 0)
        this.Timers.Clear()

        ; Delega para sub-motores
        BuffMotor.StopAll()
        SequenceMotor.StopAll()
        GearMotor.StopAll()
    }

    ; =================================================================
    ; API PUBLICA — Facades de delegacao (compatibilidade legada)
    ; =================================================================

    static RegisterBuff(name, key, interval, active := true, sfx := "", actions := "") {
        BuffMotor.Register(name, key, interval, active, sfx, actions)
    }

    static RegisterGearMacro(name, trigger, onPressArr, onReleaseArr := []) {
        GearMotor.Register(name, trigger, onPressArr, onReleaseArr)
    }

    static RegisterSequence(name, script, interval, active := true) {
        SequenceMotor.Register(name, script, interval, active)
    }

    static UnregisterSequence(name) {
        SequenceMotor.Unregister(name)
    }

    static ToggleSequence(name, state) {
        SequenceMotor.Toggle(name, state)
    }

    static ExecuteRawScript(script) {
        SequenceMotor.ExecuteRaw(script)
    }

    /**
     * Bridge para MotorVisao e codigo legado que chama _ExecuteAction.
     */
    static _ExecuteAction(keyName, doClick) {
        InputRouter.Send(keyName, doClick)
    }

    ; =================================================================
    ; CORE: Key Timers (tri-state dispatch)
    ; =================================================================

    static ReloadKey(ctrl) {
        if !this.IsActive
            return
        keyName := Trim(ctrl.Text)
        if (ctrl.Value == 0)
            this._StopKey(keyName)
        else
            this._StartKey(keyName)
    }

    static _StartKey(keyName) {
        if this.Timers.Has(keyName)
            return
        timerFn := ObjBindMethod(this, "_Tick", keyName)
        this.Timers[keyName] := timerFn
        SetTimer(timerFn, this.GlobalDelay)
    }

    static _StopKey(keyName) {
        if this.Timers.Has(keyName) {
            SetTimer(this.Timers[keyName], 0)
            this.Timers.Delete(keyName)
        }
    }

    static _Tick(keyName, *) {
        if !this.IsActive || !this.Controls.Has(keyName)
            return
        ctrl := this.Controls[keyName]
        if (ctrl.Value == 0 || !GetKeyState(keyName, "P"))
            return
        InputRouter.Send(keyName, ctrl.Value == 1)
    }
}
