#Requires AutoHotkey v2.0
#SingleInstance Force

; =============================================================================
; MACRO TOOL PRO v2.0 — Entry Point
; =============================================================================
; Este arquivo eh o ponto de entrada da aplicacao.
; Toda a logica esta nos modulos em src/ e nos arquivos legados.
; =============================================================================

; --- Modulos novos (v1 infra) ---
#Include src\state\AppState.ahk
#Include src\state\EventBus.ahk
#Include src\config\ConfigSchema.ahk
#Include src\config\ConfigManager.ahk
#Include src\bootstrap\AppBootstrap.ahk

; --- Input (Sprint 2) ---
#Include src\input\AHIAdapter.ahk
#Include src\input\InputRouter.ahk

; --- Motors (Sprint 2-3) ---
#Include src\motors\BuffMotor.ahk
#Include src\motors\GearMotor.ahk
#Include src\motors\SequenceMotor.ahk
#Include src\motors\VisionMotor.ahk

; --- Legado (constantes + facade) ---
#Include constants.ahk
#Include motor_spammer.ahk
#Include utils.ahk

; --- UI: Tabs (Sprint 4-7) ---
#Include src\ui\tabs\SpammerTab.ahk
#Include src\ui\tabs\BuffsTab.ahk
#Include src\ui\tabs\GearTab.ahk
#Include src\ui\tabs\SequencesTab.ahk
#Include src\ui\tabs\WindowsTab.ahk
#Include src\ui\tabs\OverlaysTab.ahk
#Include src\ui\tabs\ConfigTab.ahk

; --- UI: Overlays ---
#Include src\ui\overlays\OverlayManager.ahk
#Include src\ui\overlays\StatusOverlay.ahk

; --- UI: Dialogs (Sprint 4-6) ---
#Include src\ui\dialogs\RebindDialog.ahk
#Include src\ui\dialogs\AddBuffDialog.ahk
#Include src\ui\dialogs\AddGearDialog.ahk
#Include src\ui\dialogs\SequenceEditorDialog.ahk

; --- UI: Components (Sprint 8) ---
#Include src\ui\components\VisionPanel.ahk

; --- UI: MainWindow (Sprint 4) ---
#Include src\ui\MainWindow.ahk

; --- Globals legadas (compatibilidade ate refatoracao completa) ---
; Estas serao eliminadas sprint a sprint conforme migramos para AppState.
global SkillsDB := []
global KeysArray := []
global PresetRows := []
global SavedGlobalHK := "F12"
global SavedVisaoHK := ""
global CurrentBoundGlobal := ""
global CurrentBoundVisao := ""
global MainGui := ""
global TabCtrl := ""
global ChkBoxes := Map()
global SidebarButtons := []
global LV_Buffs := ""
global LV_Gear := ""
global LV_Sequences := ""
global LB_Available := ""
global LB_Selected := ""
global BtnMaster := ""
global DelayEdit := ""
global MapAvailable := Map()
global MapSelected := Map()
global ArrAvailableHwnds := []
global ArrSelectedHwnds := []
global LastCapturedHwnd := 0

; --- Icone e tooltip ---
A_IconTip := "Macro Tool Pro - Rodando"

; --- Boot: drag de janela ---
OnMessage(0x0201, WM_LBUTTONDOWN)

; --- Boot: Carregar config -> SkillsDB -> GUI -> Motores ---
; Usa o fluxo legado por enquanto (AppBootstrap sera ativado no Sprint 4)
; Elevacao para admin
if !A_IsAdmin {
    try Run('*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"')
    catch
        MsgBox("O script precisa de privilegios de administrador para funcionar.")
    ExitApp()
}

; Carregar config via ConfigManager (novo) -> popula AppState
ConfigManager.Load()

; Carregar SkillsDB (legado)
SkillsDB := LoadSkillsDB()

; Sincronizar AppState -> globals legadas
KeysArray := AppState.CustomKeys
SavedGlobalHK := AppState.GlobalHK
SavedVisaoHK := AppState.VisionHK

; Construir GUI (legado)
BuildMainGui()

; Inicializa Overlays
OverlayManager.Init()

; Registrar cleanup no exit
OnExit((*) => _AppCleanup())

_AppCleanup() {
    try SpammerMotor.StopEngine()
    try VisionMotor.Cleanup()
    try ConfigManager.Save()
}
