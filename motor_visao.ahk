#Requires AutoHotkey v2.0

class MotorVisao
{
    static IsActive := false
    static TimerRunning := false
    
    ; Coordenadas absolutas da caixa de texto do HP% e SP% na tela
    static OcrHP := { X: 0, Y: 0, Mapped: false }
    static OcrSP := { X: 0, Y: 0, Mapped: false }
    static OcrBoxW := 35  ; Largura da caixa de OCR
    static OcrBoxH := 16  ; Altura da caixa de OCR

    static OverlayHP := 0
    static OverlaySP := 0
    static CalibPhase := 0 ; 0=idle, 1=aguardando clique HP, 2=aguardando clique SP

    static Init()
    {
        if !DirExist("mappings")
            DirCreate("mappings")
        this.LoadCalibration()
    }

    ; =====================================================================
    ; PERSISTÊNCIA: Carrega/Salva coordenadas de calibração no config.ini
    ; =====================================================================
    static LoadCalibration()
    {
        global LblVisaoStatus, BtnMap
        try
        {
            hpX := IniRead("config.ini", "Vision", "HpX", "")
            hpY := IniRead("config.ini", "Vision", "HpY", "")
            spX := IniRead("config.ini", "Vision", "SpX", "")
            spY := IniRead("config.ini", "Vision", "SpY", "")
            
            if (hpX != "" && hpY != "" && spX != "" && spY != "")
            {
                this.OcrHP := { X: Integer(hpX), Y: Integer(hpY), Mapped: true }
                this.OcrSP := { X: Integer(spX), Y: Integer(spY), Mapped: true }
                
                try {
                    LblVisaoStatus.Text := "Status: 🟢 Calibrado (HP:" hpX "," hpY " SP:" spX "," spY ")"
                    LblVisaoStatus.Opt("cGreen")
                    BtnMap.Text := "🔄 Recalibrar"
                }
            }
        }
        catch
        {
            ; Sem calibração salva, usuário precisa calibrar
        }
    }

    static SaveCalibration()
    {
        try
        {
            IniWrite(this.OcrHP.X, "config.ini", "Vision", "HpX")
            IniWrite(this.OcrHP.Y, "config.ini", "Vision", "HpY")
            IniWrite(this.OcrSP.X, "config.ini", "Vision", "SpX")
            IniWrite(this.OcrSP.Y, "config.ini", "Vision", "SpY")
        }
        catch
        {
        }
    }

    ; =====================================================================
    ; CALIBRAÇÃO POR CLIQUE: O usuário clica no texto "100%" do jogo
    ; =====================================================================
    static AutoMap()
    {
        global LblVisaoStatus, BtnMap
        
        ; Inicia fase 1: Captura do clique HP
        this.CalibPhase := 1
        
        BtnMap.Text := "⏳ Clique no HP%..."
        BtnMap.Opt("+Disabled")
        LblVisaoStatus.Text := "Status: 🟡 Clique no texto HP% do jogo!"
        LblVisaoStatus.Opt("cYellow")

        ; Mostra instrução
        ToolTip("🎯 CALIBRAÇÃO: Clique com o BOTÃO DIREITO em cima`ndo texto de porcentagem do HP no jogo.`n`n(Ex: onde aparece '100%' na barra de vida)", 500, 400)
        
        ; Registra o hook do mouse para capturar o clique direito
        Hotkey("~RButton", ObjBindMethod(this, "OnCalibClick"), "On")
    }

    static OnCalibClick(*)
    {
        global LblVisaoStatus, BtnMap
        
        CoordMode("Mouse", "Screen")
        MouseGetPos(&mX, &mY)
        
        if (this.CalibPhase == 1)
        {
            ; Capturou a posição do HP%
            ; Ajusta para o canto superior-esquerdo da caixa de OCR (o clique é ~no meio do texto)
            this.OcrHP := { X: mX - 15, Y: mY - 6, Mapped: true }
            
            this.CalibPhase := 2
            ToolTip("✅ HP marcado em X:" mX " Y:" mY "`n`n🎯 Agora clique com BOTÃO DIREITO`nno texto de porcentagem do SP.`n`n(Ex: onde aparece '100%' na barra de mana)", 500, 400)
            LblVisaoStatus.Text := "Status: 🟡 HP OK! Agora clique no SP%..."
        }
        else if (this.CalibPhase == 2)
        {
            ; Capturou a posição do SP%
            this.OcrSP := { X: mX - 15, Y: mY - 6, Mapped: true }
            
            ; Finaliza calibração
            this.CalibPhase := 0
            Hotkey("~RButton", "Off")
            ToolTip()
            
            this.SaveCalibration()
            
            LblVisaoStatus.Text := "Status: 🟢 Calibrado! HP:" this.OcrHP.X "," this.OcrHP.Y " SP:" this.OcrSP.X "," this.OcrSP.Y
            LblVisaoStatus.Opt("cGreen")
            BtnMap.Text := "✅ CALIBRADO!"
            BtnMap.Opt("-Disabled")
            
            ; Teste imediato para verificar se o OCR funciona
            this.TestOCR()
            
            SetTimer(() => BtnMap.Text := "🔄 Recalibrar", -3000)
            
            this.DrawDebugOverlays()
        }
    }

    static TestOCR()
    {
        global LblDebugHP, LblDebugSP
        
        if (!this.OcrHP.Mapped)
            return
        
        try
        {
            helperPath := '"' A_ScriptDir '\Lib\vision_helper.exe"'
            cmd := A_ComSpec ' /c "' helperPath ' --read-at ' this.OcrHP.X ' ' this.OcrHP.Y ' ' this.OcrSP.X ' ' this.OcrSP.Y ' ' this.OcrBoxW ' ' this.OcrBoxH '"'
            
            result := ""
            RunWait(cmd, A_ScriptDir, "Hide", &pid := 0)
            
            ; Lê via arquivo temporário
            tempJson := A_ScriptDir "\mappings\test_ocr.json"
            cmd2 := A_ComSpec ' /c "' helperPath ' --read-at ' this.OcrHP.X ' ' this.OcrHP.Y ' ' this.OcrSP.X ' ' this.OcrSP.Y ' ' this.OcrBoxW ' ' this.OcrBoxH ' > "' tempJson '""'
            RunWait(cmd2, A_ScriptDir, "Hide")
            
            jsonStr := FileRead(tempJson)
            hp := -1
            sp := -1
            if (RegExMatch(jsonStr, '`"hp_ocr`": (-?\d+)', &m))
                hp := Integer(m[1])
            if (RegExMatch(jsonStr, '`"sp_ocr`": (-?\d+)', &m))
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
        }
        catch
        {
        }
    }

    static DrawDebugOverlays()
    {
        try 
        {
            val := IniRead("config.ini", "Settings", "DebugVisao", 0)
            if (!val)
                return
        } 
        catch 
        { 
            return 
        }

        if (this.OverlayHP)
            this.OverlayHP.Destroy()
        if (this.OverlaySP)
            this.OverlaySP.Destroy()

        ; Mostra caixa vermelha sobre a área de OCR do HP
        this.OverlayHP := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x20", "DebugHP")
        this.OverlayHP.BackColor := "FF0000"
        WinSetTransparent(100, this.OverlayHP.Hwnd)
        this.OverlayHP.Show("x" this.OcrHP.X " y" this.OcrHP.Y " w" this.OcrBoxW " h" this.OcrBoxH " NoActivate")

        ; Mostra caixa azul sobre a área de OCR do SP
        this.OverlaySP := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x20", "DebugSP")
        this.OverlaySP.BackColor := "0000FF"
        WinSetTransparent(100, this.OverlaySP.Hwnd)
        this.OverlaySP.Show("x" this.OcrSP.X " y" this.OcrSP.Y " w" this.OcrBoxW " h" this.OcrBoxH " NoActivate")
        
        SetTimer(() => (this.OverlayHP ? this.OverlayHP.Destroy() : 0, this.OverlaySP ? this.OverlaySP.Destroy() : 0, this.OverlayHP := 0, this.OverlaySP := 0), -7000)
    }

    static ToggleUI()
    {
        global BtnMasterVisao
        this.IsActive := BtnMasterVisao.Value == 1 ? true : false
        this.CheckCascata()
    }

    static ToggleHotkey()
    {
        global BtnMasterVisao
        if (this.IsActive)
        {
            this.IsActive := false
            BtnMasterVisao.Value := 0
        }
        else
        {
            this.IsActive := true
            BtnMasterVisao.Value := 1
        }
        this.CheckCascata()
    }

    static CheckCascata()
    {
        if (this.IsActive && SpammerMotor.IsActive)
        {
            if (!this.TimerRunning)
            {
                SetTimer(ObjBindMethod(this, "WatcherLoop"), 150)
                this.TimerRunning := true
            }
        }
        else
        {
            if (this.TimerRunning)
            {
                SetTimer(ObjBindMethod(this, "WatcherLoop"), 0)
                this.TimerRunning := false
            }
        }
    }

    static WatcherLoop()
    {
        if (!this.IsActive || !SpammerMotor.IsActive)
        {
            this.CheckCascata()
            return
        }

        if (!this.OcrHP.Mapped)
            return

        ; ====================================================
        ; 1. LÊ A CONFIGURAÇÃO DA UI
        ; ====================================================
        global InputHpAlto, DdlHpAlto, InputHpBaixo, DdlHpBaixo
        global InputSpAlto, DdlSpAlto, InputSpBaixo, DdlSpBaixo
        
        valHpAlto := IsNumber(InputHpAlto.Text) ? Integer(InputHpAlto.Text) : 0
        valHpBaixo := IsNumber(InputHpBaixo.Text) ? Integer(InputHpBaixo.Text) : 0
        valSpAlto := IsNumber(InputSpAlto.Text) ? Integer(InputSpAlto.Text) : 0
        valSpBaixo := IsNumber(InputSpBaixo.Text) ? Integer(InputSpBaixo.Text) : 0

        keyHpAlto := Trim(DdlHpAlto.Text)
        keyHpBaixo := Trim(DdlHpBaixo.Text)
        keySpAlto := Trim(DdlSpAlto.Text)
        keySpBaixo := Trim(DdlSpBaixo.Text)

        ; ====================================================
        ; 2. OCR DIRETO VIA --read-at (coordenadas absolutas)
        ; ====================================================
        static lastKnownHP := 100
        static lastKnownSP := 100
        
        realTimeHP := lastKnownHP
        realTimeSP := lastKnownSP
        
        helperPath := '"' A_ScriptDir '\Lib\vision_helper.exe"'
        jsonPath := '"' A_ScriptDir '\mappings\stats_now.json"'
        
        cmd := A_ComSpec ' /c "' helperPath ' --read-at ' this.OcrHP.X ' ' this.OcrHP.Y ' ' this.OcrSP.X ' ' this.OcrSP.Y ' ' this.OcrBoxW ' ' this.OcrBoxH ' > ' jsonPath '"'
        RunWait(cmd, A_ScriptDir, "Hide")
        
        hpOCRVal := -1
        spOCRVal := -1
        
        try
        {
            jsonStr := FileRead(A_ScriptDir "\mappings\stats_now.json")
            
            if (InStr(jsonStr, '`"error`"'))
                return
            
            if (RegExMatch(jsonStr, '`"hp_ocr`": (-?\d+)', &mHPOCR))
                hpOCRVal := Integer(mHPOCR[1])
            if (RegExMatch(jsonStr, '`"sp_ocr`": (-?\d+)', &mSPOCR))
                spOCRVal := Integer(mSPOCR[1])

            realTimeHP := (hpOCRVal >= 0) ? hpOCRVal : lastKnownHP
            realTimeSP := (spOCRVal >= 0) ? spOCRVal : lastKnownSP
                
            lastKnownHP := realTimeHP
            lastKnownSP := realTimeSP
        }
        catch
        {
        }
        
        ; ATUALIZA A UI EM TEMPO REAL
        global LblDebugHP, LblDebugSP
        
        if (hpOCRVal >= 0) {
            LblDebugHP.Opt("+c00FF00")
            statusHP := "[OCR]"
        } else {
            LblDebugHP.Opt("+cFF0000")
            statusHP := "[FALHA]"
        }
        
        if (spOCRVal >= 0) {
            LblDebugSP.Opt("+c00FF00")
            statusSP := "[OCR]"
        } else {
            LblDebugSP.Opt("+cFF0000")
            statusSP := "[FALHA]"
        }
        
        LblDebugHP.Text := "HP: " realTimeHP "% " statusHP
        LblDebugSP.Text := "SP: " realTimeSP "% " statusSP
        LblDebugHP.Redraw()
        LblDebugSP.Redraw()
        
        ; ====================================================
        ; 3. JULGAMENTO DA AÇÃO
        ; ====================================================
        if (valHpBaixo > 0 && realTimeHP <= valHpBaixo)
        {
            SpammerMotor._ExecuteAction(keyHpBaixo, false)
        }
        else if (valHpAlto > 0 && realTimeHP <= valHpAlto)
        {
            SpammerMotor._ExecuteAction(keyHpAlto, false)
        }

        if (valSpBaixo > 0 && realTimeSP <= valSpBaixo)
        {
            SpammerMotor._ExecuteAction(keySpBaixo, false)
        }
        else if (valSpAlto > 0 && realTimeSP <= valSpAlto)
        {
            SpammerMotor._ExecuteAction(keySpAlto, false)
        }
    }
}
