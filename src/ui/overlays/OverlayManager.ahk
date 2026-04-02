#Requires AutoHotkey v2.0

class OverlayManager {
    static _isInitialized := false
    static _currentActiveHwnd := 0
    
    static Init() {
        if (this._isInitialized)
            return

        ; Inicializa HUDs individuais
        StatusOverlay.Init()
        
        ; Assina eventos (Pub/Sub)
        EventBus.On("SpammerStateChanged", ObjBindMethod(this, "OnSpammerStateChanged"))
        EventBus.On("OverlaySettingsChanged", ObjBindMethod(this, "UpdateSettings"))
        
        ; Inicia monitoramento de janela ativa (Topmost)
        SetTimer(ObjBindMethod(this, "_CheckActiveWindow"), 500)
        
        this._isInitialized := true
        this.UpdateSettings(AppState.Overlay)
    }

    static OnSpammerStateChanged(isActive) {
        StatusOverlay.UpdateState(isActive)
    }

    static ToggleOverlayHotkey() {
        AppState.Overlay.Locked := !AppState.Overlay.Locked
        ConfigManager.Save()
        this.UpdateSettings(AppState.Overlay)
        
        ; Toca um bip simples
        SoundBeep(AppState.Overlay.Locked ? 1000 : 500, 200)
        
        ; Atualiza a GUI do checkbox se a aba estiver aberta
        global ChkOverlayLocked
        if IsSet(ChkOverlayLocked)
            try ChkOverlayLocked.Value := AppState.Overlay.Locked
    }

    static UpdateSettings(o) {
        StatusOverlay.UpdateSettings(o)
    }
    
    /**
     * Retorna array com todos os HWNDs de overlays gerenciados.
     */
    static _GetOverlayHwnds() {
        hwnds := []
        try {
            if StatusOverlay._gui
                hwnds.Push(StatusOverlay._gui.Hwnd)
        }
        return hwnds
    }

    /**
     * Monitora se a janela ativa eh um dos nossos alvos.
     * Overlays ficam visiveis quando o foco esta em:
     *   1. O proprio app AHK (MainGui)
     *   2. Qualquer janela de overlay (para arrastar etc.)
     *   3. As janelas selecionadas na aba Janelas
     *   4. Se nenhuma janela selecionada: qualquer processo Ragexe.exe
     */
    static _CheckActiveWindow() {
        global ArrSelectedHwnds
        
        if (!AppState.Overlay.Enabled)
            return
            
        activeHwnd := WinActive("A")
        if (!activeHwnd || activeHwnd == this._currentActiveHwnd)
            return
            
        this._currentActiveHwnd := activeHwnd
        
        ; 1. Verifica se eh o proprio app AHK
        if (AppState.MainHwnd && activeHwnd == AppState.MainHwnd) {
            StatusOverlay.Show()
            return
        }
        
        ; 2. Verifica se eh um dos overlays (arrastar, por exemplo)
        for ovHwnd in this._GetOverlayHwnds() {
            if (activeHwnd == ovHwnd) {
                StatusOverlay.Show()
                return
            }
        }
        
        ; 3. Verifica se a janela ativa esta na lista de janelas selecionadas
        if (ArrSelectedHwnds.Length > 0) {
            for targetHwnd in ArrSelectedHwnds {
                if (activeHwnd == targetHwnd) {
                    StatusOverlay.Show()
                    return
                }
            }
            ; Tem janelas selecionadas mas esta nao eh uma delas — tenta Ragexe tambem
        }
        
        ; 4. Fallback para qualquer processo Ragnarok (mesma logica do RefreshWindowList)
        try {
            exeName := WinGetProcessName("ahk_id " activeHwnd)
            if (InStr(exeName, "rag", false)) {
                StatusOverlay.Show()
                return
            }
        }
        
        StatusOverlay.Hide()
    }
}

