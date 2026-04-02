#Requires AutoHotkey v2.0

/**
 * VisionMotor — Auto-potion via OCR daemon (WM_COPYDATA IPC).
 * Substitui motor_visao.ahk eliminando o RunWait bloqueante.
 *
 * Fluxo: vision_helper.exe --daemon-ipc envia "hp=NN;sp=NN" a cada 150ms.
 * VisionMotor recebe via OnMessage(0x004A), parseia e dispara potion keys.
 */
class VisionMotor {
    static IsActive     := false
    static _pid         := 0
    static _daemonRunning := false

    ; Coordenadas de calibracao
    static OcrHP := {X: 0, Y: 0, Mapped: false}
    static OcrSP := {X: 0, Y: 0, Mapped: false}
    static OcrBoxW := 35
    static OcrBoxH := 16

    ; Ultimo valor lido (para UI)
    static LastHP := -1
    static LastSP := -1

    ; Overlays de debug
    static OverlayHP := 0
    static OverlaySP := 0
    static CalibPhase := 0

    ; =================================================================
    ; API PUBLICA
    ; =================================================================

    static Init() {
        if !DirExist("mappings")
            DirCreate("mappings")
        this.LoadCalibration()
        ; Registra receptor de WM_COPYDATA
        OnMessage(0x004A, ObjBindMethod(this, "_OnCopyData"))
    }

    /**
     * Inicia o daemon se calibrado e ativo.
     */
    static StartDaemon() {
        if this._daemonRunning
            return
        if !this.OcrHP.Mapped
            return

        mainHwnd := 0
        try mainHwnd := AppState.MainHwnd
        if !mainHwnd {
            global MainGui
            try mainHwnd := MainGui.Hwnd
        }
        if !mainHwnd
            return

        helperPath := A_ScriptDir '\Lib\vision_helper.exe'
        cmd := '"' helperPath '" --daemon-ipc ' mainHwnd
             . ' ' this.OcrHP.X ' ' this.OcrHP.Y
             . ' ' this.OcrSP.X ' ' this.OcrSP.Y
             . ' ' this.OcrBoxW ' ' this.OcrBoxH
             . ' 150'

        try {
            Run(cmd, A_ScriptDir, "Hide", &pid)
            this._pid := pid
            this._daemonRunning := true
        } catch as _ {
            _ := 0
        }
    }

    /**
     * Para o daemon.
     */
    static StopDaemon() {
        if !this._daemonRunning
            return
        if (this._pid > 0) {
            try ProcessClose(this._pid)
            this._pid := 0
        }
        this._daemonRunning := false
    }

    /**
     * Toggle via UI checkbox (cascata: requer SpammerMotor ativo).
     */
    static ToggleUI() {
        global BtnMasterVisao
        this.IsActive := BtnMasterVisao.Value == 1 ? true : false
        this.CheckCascata()
    }

    /**
     * Toggle via hotkey.
     */
    static ToggleHotkey() {
        global BtnMasterVisao
        this.IsActive := !this.IsActive
        BtnMasterVisao.Value := this.IsActive ? 1 : 0
        this.CheckCascata()
    }

    /**
     * Verifica se deve iniciar/parar o daemon baseado nos estados.
     */
    static CheckCascata() {
        if (this.IsActive && SpammerMotor.IsActive)
            this.StartDaemon()
        else
            this.StopDaemon()
    }

    /**
     * Cleanup ao fechar o app.
     */
    static Cleanup() {
        this.StopDaemon()
    }

    ; =================================================================
    ; RECEPTOR WM_COPYDATA
    ; =================================================================

    /**
     * Recebe mensagem do daemon: "hp=NN;sp=NN"
     */
    static _OnCopyData(wParam, lParam, msg, hwnd) {
        ; Verifica magic number 0x4D54 ("MT")
        dwData := NumGet(lParam, 0, "UPtr")
        if (dwData != 0x4D54)
            return

        ; Extrai a string
        cbData  := NumGet(lParam, A_PtrSize, "Int")
        lpData  := NumGet(lParam, A_PtrSize * 2, "UPtr")
        dataStr := StrGet(lpData, cbData, "UTF-8")

        ; Parse "hp=87;sp=62"
        hp := -1
        sp := -1
        if RegExMatch(dataStr, "hp=(-?\d+)", &mHP)
            hp := Integer(mHP[1])
        if RegExMatch(dataStr, "sp=(-?\d+)", &mSP)
            sp := Integer(mSP[1])

        this.LastHP := hp
        this.LastSP := sp

        ; Atualiza UI
        this._UpdateDebugUI(hp, sp)

        ; Dispara potion se necessario
        if this.IsActive
            this._EvaluateThresholds(hp, sp)
    }

    ; =================================================================
    ; LOGICA DE POTION
    ; =================================================================

    static _EvaluateThresholds(hp, sp) {
        global InputHpAlto, DdlHpAlto, InputHpBaixo, DdlHpBaixo
        global InputSpAlto, DdlSpAlto, InputSpBaixo, DdlSpBaixo

        valHpAlto  := IsNumber(InputHpAlto.Text) ? Integer(InputHpAlto.Text) : 0
        valHpBaixo := IsNumber(InputHpBaixo.Text) ? Integer(InputHpBaixo.Text) : 0
        valSpAlto  := IsNumber(InputSpAlto.Text) ? Integer(InputSpAlto.Text) : 0
        valSpBaixo := IsNumber(InputSpBaixo.Text) ? Integer(InputSpBaixo.Text) : 0

        keyHpAlto  := Trim(DdlHpAlto.Text)
        keyHpBaixo := Trim(DdlHpBaixo.Text)
        keySpAlto  := Trim(DdlSpAlto.Text)
        keySpBaixo := Trim(DdlSpBaixo.Text)

        ; HP: prioridade baixo > alto
        if (hp >= 0) {
            if (valHpBaixo > 0 && hp <= valHpBaixo)
                InputRouter.Send(keyHpBaixo, false)
            else if (valHpAlto > 0 && hp <= valHpAlto)
                InputRouter.Send(keyHpAlto, false)
        }

        ; SP: prioridade baixo > alto
        if (sp >= 0) {
            if (valSpBaixo > 0 && sp <= valSpBaixo)
                InputRouter.Send(keySpBaixo, false)
            else if (valSpAlto > 0 && sp <= valSpAlto)
                InputRouter.Send(keySpAlto, false)
        }
    }

    ; =================================================================
    ; UI DEBUG
    ; =================================================================

    static _UpdateDebugUI(hp, sp) {
        global LblDebugHP, LblDebugSP
        try {
            if (hp >= 0) {
                LblDebugHP.Opt("+c00FF00")
                LblDebugHP.Text := "HP: " hp "% [DAEMON]"
            } else {
                LblDebugHP.Opt("+cFF0000")
                LblDebugHP.Text := "HP: ? [FALHA]"
            }
            if (sp >= 0) {
                LblDebugSP.Opt("+c00FF00")
                LblDebugSP.Text := "SP: " sp "% [DAEMON]"
            } else {
                LblDebugSP.Opt("+cFF0000")
                LblDebugSP.Text := "SP: ? [FALHA]"
            }
            LblDebugHP.Redraw()
            LblDebugSP.Redraw()
        } catch as _ {
            _ := 0
        }
    }

    ; =================================================================
    ; CALIBRACAO (mantida do motor_visao.ahk)
    ; =================================================================

    static LoadCalibration() {
        global LblVisaoStatus, BtnMap
        try {
            hpX := IniRead("config.ini", "Vision", "HpX", "")
            hpY := IniRead("config.ini", "Vision", "HpY", "")
            spX := IniRead("config.ini", "Vision", "SpX", "")
            spY := IniRead("config.ini", "Vision", "SpY", "")
            if (hpX != "" && hpY != "" && spX != "" && spY != "") {
                this.OcrHP := {X: Integer(hpX), Y: Integer(hpY), Mapped: true}
                this.OcrSP := {X: Integer(spX), Y: Integer(spY), Mapped: true}
                try {
                    LblVisaoStatus.Text := "Status: 🟢 Calibrado (HP:" hpX "," hpY " SP:" spX "," spY ")"
                    LblVisaoStatus.Opt("cGreen")
                    BtnMap.Text := "🔄 Recalibrar"
                } catch as _ {
                    _ := 0
                }
            }
        } catch as _ {
            _ := 0
        }
    }

    static SaveCalibration() {
        try {
            IniWrite(this.OcrHP.X, "config.ini", "Vision", "HpX")
            IniWrite(this.OcrHP.Y, "config.ini", "Vision", "HpY")
            IniWrite(this.OcrSP.X, "config.ini", "Vision", "SpX")
            IniWrite(this.OcrSP.Y, "config.ini", "Vision", "SpY")
        } catch as _ {
            _ := 0
        }
    }

    static AutoMap() {
        global LblVisaoStatus, BtnMap
        this.CalibPhase := 1
        BtnMap.Text := "⏳ Clique no HP%..."
        BtnMap.Opt("+Disabled")
        LblVisaoStatus.Text := "Status: 🟡 Clique no texto HP% do jogo!"
        LblVisaoStatus.Opt("cYellow")
        ToolTip("🎯 CALIBRAÇÃO: Clique com o BOTÃO DIREITO em cima`ndo texto de porcentagem do HP no jogo.`n`n(Ex: onde aparece '100%' na barra de vida)", 500, 400)
        Hotkey("~RButton", ObjBindMethod(this, "OnCalibClick"), "On")
    }

    static OnCalibClick(*) {
        global LblVisaoStatus, BtnMap
        CoordMode("Mouse", "Screen")
        MouseGetPos(&mX, &mY)

        if (this.CalibPhase == 1) {
            this.OcrHP := {X: mX - 15, Y: mY - 6, Mapped: true}
            this.CalibPhase := 2
            ToolTip("✅ HP marcado em X:" mX " Y:" mY "`n`n🎯 Agora clique com BOTÃO DIREITO`nno texto de porcentagem do SP.", 500, 400)
            LblVisaoStatus.Text := "Status: 🟡 HP OK! Agora clique no SP%..."
        }
        else if (this.CalibPhase == 2) {
            this.OcrSP := {X: mX - 15, Y: mY - 6, Mapped: true}
            this.CalibPhase := 0
            Hotkey("~RButton", "Off")
            ToolTip()
            this.SaveCalibration()
            LblVisaoStatus.Text := "Status: 🟢 Calibrado! HP:" this.OcrHP.X "," this.OcrHP.Y " SP:" this.OcrSP.X "," this.OcrSP.Y
            LblVisaoStatus.Opt("cGreen")
            BtnMap.Text := "✅ CALIBRADO!"
            BtnMap.Opt("-Disabled")

            ; Teste rapido via single-shot (nao daemon)
            this.TestOCR()
            SetTimer(() => BtnMap.Text := "🔄 Recalibrar", -3000)
            this.DrawDebugOverlays()

            ; Reinicia daemon se estava rodando com coordenadas antigas
            if this._daemonRunning {
                this.StopDaemon()
                this.StartDaemon()
            }
        }
    }

    static TestOCR() {
        global LblDebugHP, LblDebugSP
        if !this.OcrHP.Mapped
            return
        try {
            helperPath := '"' A_ScriptDir '\Lib\vision_helper.exe"'
            tempJson := A_ScriptDir "\mappings\test_ocr.json"
            cmd := A_ComSpec ' /c "' helperPath ' --read-at ' this.OcrHP.X ' ' this.OcrHP.Y ' ' this.OcrSP.X ' ' this.OcrSP.Y ' ' this.OcrBoxW ' ' this.OcrBoxH ' > "' tempJson '""'
            RunWait(cmd, A_ScriptDir, "Hide")
            jsonStr := FileRead(tempJson)
            hp := -1
            sp := -1
            if RegExMatch(jsonStr, '`"hp_ocr`": (-?\d+)', &m)
                hp := Integer(m[1])
            if RegExMatch(jsonStr, '`"sp_ocr`": (-?\d+)', &m)
                sp := Integer(m[1])
            if (hp >= 0) {
                LblDebugHP.Opt("+c00FF00")
                LblDebugHP.Text := "HP: " hp "% [OCR OK] ✅"
            } else {
                LblDebugHP.Opt("+cFF8800")
                LblDebugHP.Text := "HP: ? [Calibrar com mais precisão]"
            }
            if (sp >= 0) {
                LblDebugSP.Opt("+c00FF00")
                LblDebugSP.Text := "SP: " sp "% [OCR OK] ✅"
            } else {
                LblDebugSP.Opt("+cFF8800")
                LblDebugSP.Text := "SP: ? [Calibrar com mais precisão]"
            }
            LblDebugHP.Redraw()
            LblDebugSP.Redraw()
        } catch as _ {
            _ := 0
        }
    }

    static DrawDebugOverlays() {
        try {
            val := IniRead("config.ini", "Settings", "DebugVisao", 0)
            if !val
                return
        } catch {
            return
        }
        if this.OverlayHP
            this.OverlayHP.Destroy()
        if this.OverlaySP
            this.OverlaySP.Destroy()
        this.OverlayHP := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x20", "DebugHP")
        this.OverlayHP.BackColor := "FF0000"
        WinSetTransparent(100, this.OverlayHP.Hwnd)
        this.OverlayHP.Show("x" this.OcrHP.X " y" this.OcrHP.Y " w" this.OcrBoxW " h" this.OcrBoxH " NoActivate")
        this.OverlaySP := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x20", "DebugSP")
        this.OverlaySP.BackColor := "0000FF"
        WinSetTransparent(100, this.OverlaySP.Hwnd)
        this.OverlaySP.Show("x" this.OcrSP.X " y" this.OcrSP.Y " w" this.OcrBoxW " h" this.OcrBoxH " NoActivate")
        SetTimer(() => (this.OverlayHP ? this.OverlayHP.Destroy() : 0, this.OverlaySP ? this.OverlaySP.Destroy() : 0, this.OverlayHP := 0, this.OverlaySP := 0), -7000)
    }
}
