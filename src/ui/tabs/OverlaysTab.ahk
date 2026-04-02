#Requires AutoHotkey v2.0

/**
 * OverlaysTab — Aba 6: Configuração visual do Overlay.
 */
BuildOverlaysTab(gui, tabCtrl) {
    global ChkOverlayEnabled, SldOverlayOpacity, ChkOverlayLocked
    
    tabCtrl.UseTab(6)
    gui.SetFont("s16 Bold c" CLR_ACCENT)
    gui.Add("Text", "x200 y40", "👻 OVERLAYS DA INTERFACE")
    gui.SetFont("s11 Bold c" CLR_TEXT)

    gui.Add("Text", "x200 y100 w500", "Adiciona HUDs (painéis) invisíveis acima da tela do jogo com o resumo em tempo real do Macro e dos Buffs/Sequências.")

    ; --- Controls ---
    stateE := AppState.Overlay.Enabled
    ChkOverlayEnabled := gui.Add("Checkbox", "x200 y150 w350 h30 Checked" stateE, "Ativar Sistema de Overlays")
    ChkOverlayEnabled.OnEvent("Click", OnOverlayChange)

    gui.Add("Text", "x200 y200 w150", "Opacidade (Transparência):")
    SldOverlayOpacity := gui.Add("Slider", "x350 y195 w200 Range10-100 ToolTip Checked", AppState.Overlay.Opacity)
    SldOverlayOpacity.OnEvent("Change", OnOverlayChange)

    stateL := AppState.Overlay.Locked
    ChkOverlayLocked := gui.Add("Checkbox", "x200 y240 w450 h30 Checked" stateL, "Travar Overlays (Ignorar cliques - Click Through)")
    ChkOverlayLocked.OnEvent("Click", OnOverlayChange)
}

OnOverlayChange(*) {
    global ChkOverlayEnabled, SldOverlayOpacity, ChkOverlayLocked
    AppState.Overlay.Enabled := ChkOverlayEnabled.Value
    AppState.Overlay.Opacity := SldOverlayOpacity.Value
    AppState.Overlay.Locked  := ChkOverlayLocked.Value

    ; Persiste no arquivo
    ConfigManager.Save()

    ; Aciona o Manager global
    if IsSet(OverlayManager) {
        OverlayManager.UpdateSettings(AppState.Overlay)
    }
}
