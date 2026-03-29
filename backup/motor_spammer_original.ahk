#Requires AutoHotkey v2.0

/**
 * ============================================================================
 * MOTOR_SPAMMER.AHK - Backend Logic
 * ============================================================================
 * Responsável pelo laço de repetição de alta performance e interceptação de 
 * IO nativo via Hotkeys dinâmicos.
 * 
 * SEXTO SENTIDO: Não lê memória de processos (Anti-Cheat Safe).
 */

Class SpammerMotor {
    Static IsActive := false
    Static GlobalDelay := 50
    Static BoundFuncs := Map()
    Static Controls := Map() ; Referência global aos controles da UI

    /**
     * Inicializa o motor fornecendo o mapa de controles da UI
     */
    Static Init(CtrlMap) {
        this.Controls := CtrlMap
    }

    /**
     * Inicia o motor sincronizando o estado atual dos hotkeys
     */
    Static StartEngine(DelayVal) {
        this.IsActive := true
        this.GlobalDelay := DelayVal
        
        For Key, Ctrl in this.Controls {
            this.ReloadKey(Ctrl, true)
        }
    }

    /**
     * Para o motor e desliga todos os hotkeys ativos para liberar o sistema
     */
    Static StopEngine() {
        this.IsActive := false
        For Key, Ctrl in this.Controls {
            Try Hotkey("*" Key, "Off")
        }
    }

    /**
     * Atualiza o estado de um hotkey específico com base no valor do tri-state
     */
    Static ReloadKey(Ctrl, SkipCheck := false) {
        if (!this.IsActive && !SkipCheck) {
            return
        }
        
        KeyName := Ctrl.Text
        State := Ctrl.Value ; 0: Off, 1: Check+Mouse, -1: Keys Only
        
        If (State == 0) {
            Try Hotkey("*" KeyName, "Off")
        } Else {
            ; Cria o callback se não existir para evitar recriação de objetos
            If (!this.BoundFuncs.Has(KeyName)) {
                this.BoundFuncs[KeyName] := ObjBindMethod(this, "ExecuteSpam", KeyName)
            }
            Try Hotkey("*" KeyName, this.BoundFuncs[KeyName], "On")
        }
    }

    /**
     * Core do Spammer: Loop assíncrono disparado pelo Hotkey
     */
    Static ExecuteSpam(KeyName, *) {
        ; Verificação de segurança para o controle
        If (!this.Controls.Has(KeyName))
            return

        Ctrl := this.Controls[KeyName]
        
        ; Loop enquanto a tecla física está pressionada E o motor está ligado
        While (this.IsActive && GetKeyState(KeyName, "P")) {
            State := Ctrl.Value ; Re-checagem interna para permitir mudanças "on-the-fly"
            
            If (State == 0)
                break
            
            ; 1. Envio da tecla principal
            SendEvent("{" KeyName "}") 
            
            ; 2. Envio do clique do mouse se o estado for 1 (Checked)
            ; Nota: Modo 2 (Grayed) envia apenas a tecla
            If (State == 1) { 
                Click()
            }
            
            ; Controle de frequência
            Sleep(Max(1, this.GlobalDelay))
        }
    }
}
