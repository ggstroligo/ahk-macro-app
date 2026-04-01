#Requires AutoHotkey v2.0

/**
 * AppBootstrap — Sequencia de inicializacao da aplicacao.
 * Orquestra: Admin -> Config -> SkillsDB -> UI -> Motors -> Hotkeys
 *
 * PONTO DE EXTENSAO v2: Inserir LicenseManager.Validate() antes de InitMotors().
 */
class AppBootstrap {
    /**
     * Entry point principal. Chamado por main.ahk.
     */
    static Run() {
        this._EnsureAdmin()
        this._LoadConfig()
        this._LoadSkillsDB()
        this._BuildUI()
        this._InitMotors()
        this._ApplyHotkeys()
        this._RegisterEvents()
        this._RegisterShutdown()
    }

    ; =================================================================
    ; ETAPAS PRIVADAS
    ; =================================================================

    /**
     * Eleva para administrador se necessario.
     */
    static _EnsureAdmin() {
        if !A_IsAdmin {
            try {
                Run('*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"')
            } catch {
                MsgBox("O script precisa de privilegios de administrador para funcionar.")
            }
            ExitApp()
        }
    }

    /**
     * Carrega config.ini (com migracao de schema) para AppState.
     */
    static _LoadConfig() {
        ConfigManager.Load()
    }

    /**
     * Carrega skills_db.json para AppState.SkillsDB (se existir).
     */
    static _LoadSkillsDB() {
        try {
            if (!FileExist(A_ScriptDir "\data\skills_db.json"))
                return
            content := FileRead(A_ScriptDir "\data\skills_db.json")
            skills := []
            for chunk in StrSplit(content, "{") {
                if (!InStr(chunk, "name"))
                    continue
                name := RegExMatch(chunk, '"name":\s*"([^"]*)"', &m) ? m[1] : ""
                cls := RegExMatch(chunk, '"class":\s*"([^"]*)"', &m) ? m[1] : ""
                cd := RegExMatch(chunk, '"cooldown":\s*(\d+)', &m) ? Integer(m[1]) : 0
                icon := RegExMatch(chunk, '"icon":\s*(\d+)', &m) ? Integer(m[1]) : 1
                if (name != "")
                    skills.Push({name: name, class: cls, cooldown: cd, icon: icon})
            }
            ; Armazena no namespace global acessivel (SkillsDB eh usado nos dialogs)
            global SkillsDB := skills
        } catch {
            global SkillsDB := []
        }
    }

    /**
     * Constroi a GUI principal.
     * TODO Sprint 4: Substituir por MainWindow.Build()
     */
    static _BuildUI() {
        BuildMainGui()
    }

    /**
     * Inicializa todos os motores, passando o ChkBoxes e janelas-alvo.
     */
    static _InitMotors() {
        SpammerMotor.Init(AppState.ChkBoxes)
        VisionMotor.Init()
    }

    /**
     * Aplica hotkeys globais configurados no AppState.
     */
    static _ApplyHotkeys() {
        ApplyHotkeys()
    }

    /**
     * Registra listeners no EventBus para coordenacao motor<->UI.
     */
    static _RegisterEvents() {
        ; Futuramente: EventBus.On("motor:start", ...) etc.
        ; Por ora, os handlers existentes (ToggleMotor, HandleCheckClick)
        ; ainda comunicam diretamente com os motores — sera refatorado nos sprints 2+.
    }

    /**
     * Registra cleanup no fechamento do app.
     */
    static _RegisterShutdown() {
        OnExit((*) => this._Cleanup())
    }

    /**
     * Cleanup executado ao fechar o app.
     */
    static _Cleanup() {
        try SpammerMotor.StopEngine()
        try VisionMotor.Cleanup()
        try ConfigManager.Save()
    }
}
