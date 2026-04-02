#Requires AutoHotkey v2.0

/**
 * AppState — Fonte de verdade centralizada para todo o estado da aplicacao.
 * Nenhuma variavel global deve existir fora desta classe.
 * Motores e UI leem/escrevem APENAS via AppState.
 */
class AppState {
    ; --- Motor ---
    static IsActive    := false
    static SendMethod  := "AHI"
    static GlobalDelay := 50

    ; --- Teclas do Grid (pre-set + custom) ---
    static PresetKeys  := Map()        ; keyName -> {state: -1|0|1, rebind: ""}
    static CustomKeys  := []           ; teclas adicionadas pelo usuario

    ; --- Buffs ---
    static Buffs       := Map()        ; name -> {key, interval, active, sfx, iconIdx, actions}

    ; --- Gear Switch ---
    static GearMacros  := Map()        ; name -> {trigger, onPress, onRelease}

    ; --- Sequencias ---
    static Sequences   := Map()        ; name -> {interval, script, active}

    ; --- Janelas ---
    static TargetWindows := []         ; [hwnd, ...]
    static Nicknames   := Map()        ; nickname -> hwnd

    ; --- Visao / Auto-Potion ---
    static Vision := {
        IsActive: false,
        HpX: 0, HpY: 0,
        SpX: 0, SpY: 0,
        HpHighThresh: 70, HpLowThresh: 40,
        SpHighThresh: 50, SpLowThresh: 20,
        HpKeyHigh: "", HpKeyLow: "",
        SpKeyHigh: "", SpKeyLow: ""
    }

    ; --- Hotkeys Globais ---
    static GlobalHK  := "F12"
    static VisionHK  := ""
    static OverlayHK := "F11"

    ; --- Overlay ---
    static Overlay := {
        Enabled: 0,
        Opacity: 80,
        Locked: 0,
        PosX: 10,
        PosY: 10
    }

    ; --- Referencia da GUI principal (para WM_COPYDATA etc.) ---
    static MainGui   := ""
    static MainHwnd  := 0

    ; --- UI Refs (preenchidas pelo MainWindow) ---
    static ChkBoxes       := Map()
    static SidebarButtons := []
    static LV_Buffs       := ""
    static LV_Gear        := ""
    static LV_Sequences   := ""
    static LB_Available   := ""
    static LB_Selected    := ""
    static BtnMaster      := ""
    static DelayEdit      := ""

    ; Mapeamentos de janela (disponiveis vs selecionadas)
    static MapAvailable     := Map()
    static MapSelected      := Map()
    static ArrAvailableHwnds := []
    static ArrSelectedHwnds := []

    ; Hotkeys atualmente vinculados (para unbind ao trocar)
    static CurrentBoundGlobal := ""
    static CurrentBoundVisao  := ""
}
