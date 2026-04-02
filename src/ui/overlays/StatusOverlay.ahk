#Requires AutoHotkey v2.0

/**
 * StatusOverlay — HUD retangular simples que indica se o Macro esta ON/OFF.
 */
class StatusOverlay {
    static _gui := ""
    static _text := ""
    static _visible := false
    
    static Init() {
        ; Sem +Owner para nao vincular visibilidade a MainGui
        this._gui := Gui("-Caption +AlwaysOnTop +ToolWindow")
        this._gui.BackColor := "701a1a" ; Vermelho (OFF)
        this._gui.SetFont("s9 Bold", "Segoe UI")
        this._text := this._gui.Add("Text", "x0 y0 w60 h20 +Center +0x200 cWhite BackgroundTrans", "● OFF")
        
        ; Handler para arrastar a janela quando nao estiver travada
        this._gui.OnEvent("Close", (*) => this.Hide())
        OnMessage(0x0201, ObjBindMethod(this, "_OnLButtonDown"))
        
        o := AppState.Overlay
        this.UpdateSettings(o)
        this.UpdateState(AppState.IsActive)
    }

    /**
     * Permite arrastar o overlay clicando em qualquer parte dele.
     * Salva a nova posição ao soltar.
     */
    static _OnLButtonDown(wParam, lParam, msg, hwnd) {
        if (!this._gui || hwnd != this._gui.Hwnd)
            return
        if (AppState.Overlay.Locked)
            return
        
        ; Simula arrastar pela barra de titulo
        PostMessage(0xA1, 2,,, "ahk_id " hwnd)
        
        ; Salvar posicao apos o drag (aguarda soltar o mouse)
        SetTimer(ObjBindMethod(this, "_SavePosition"), -500)
    }

    static _SavePosition() {
        if !this._gui
            return
        try {
            WinGetPos(&x, &y,,, this._gui.Hwnd)
            AppState.Overlay.PosX := x
            AppState.Overlay.PosY := y
            ConfigManager.Save()
        }
    }

    static UpdateState(isActive) {
        if !this._gui
            return
            
        if (isActive) {
            this._gui.BackColor := "1a701a" ; Verde (ON)
            this._text.Text := "● ON"
        } else {
            this._gui.BackColor := "701a1a" ; Vermelho (OFF)
            this._text.Text := "● OFF"
        }
    }

    static UpdateSettings(o) {
        if !this._gui
            return
            
        ; Opacidade (0-255)
        alpha := Integer(o.Opacity * 255 / 100)
        
        ; Lock (Click-through)
        if (o.Locked)
            this._gui.Opt("+E0x20") ; WS_EX_TRANSPARENT
        else
            this._gui.Opt("-E0x20")
            
        if (o.Enabled) {
            if (this._visible) {
                ; Ja visivel: salva posicao real atual e aplica opacidade sem mover
                this._SavePosition()
                WinSetTransparent(alpha, this._gui.Hwnd)
            } else {
                ; Primeira exibicao: usa posicao salva
                this._gui.Show("x" o.PosX " y" o.PosY " w60 h20 NoActivate")
                WinSetTransparent(alpha, this._gui.Hwnd)
                this._visible := true
            }
        } else {
            this._gui.Hide()
            this._visible := false
        }
    }

    static Show() {
        if (!AppState.Overlay.Enabled || !this._gui)
            return
        if (!this._visible) {
            this._gui.Show("NoActivate")
            this._visible := true
        }
    }

    static Hide() {
        if !this._gui
            return
        if (this._visible) {
            this._gui.Hide()
            this._visible := false
        }
    }
}
