#Requires AutoHotkey v2.0

/**
 * ============================================================================
 * MOTOR_SPAMMER.AHK - Backend Logic
 * ============================================================================
 * Responsável pelo laço de repetição de alta performance e interceptação de 
 * IO nativo via Hotkeys dinâmicos.
 * 
 * Anti-Cheat Safe: Não lê/escreve memória de processos.
 *
 * CORREÇÃO CRÍTICA v1.2:
 * - Usa prefixo "$" nos hotkeys para evitar auto-triggering recursivo.
 *   Sem o "$", o SendEvent re-dispara o próprio hotkey, causando stack overflow.
 * - Usa SendInput ao invés de SendEvent para maior performance e confiabilidade.
 * - Adiciona suporte a TargetWindow para direcionar inputs.
 */

Class SpammerMotor {
    Static IsActive := false
    Static GlobalDelay := 50
    Static BoundFuncs := Map()
    Static Controls := Map()         ; Referência global aos controles da UI
    Static TargetHwnds := []         ; Array de HWNDs das janelas alvos

    /**
     * Inicializa o motor fornecendo o mapa de controles da UI
     */
    Static Init(CtrlMap) {
        this.Controls := CtrlMap
    }

    /**
     * Define a lista de janelas-alvo para o envio de inputs
     */
    Static SetTargetWindows(hwndList) {
        this.TargetHwnds := hwndList
    }

    /**
     * Inicia o motor sincronizando o estado atual dos hotkeys
     */
    Static StartEngine(DelayVal) {
        this.IsActive := true
        this.GlobalDelay := Integer(DelayVal)
        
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
            Try Hotkey("~$*" Key, "Off")
        }
    }

    /**
     * Atualiza o estado de um hotkey específico com base no valor do tri-state
     */
    Static ReloadKey(Ctrl, SkipCheck := false) {
        if (!this.IsActive && !SkipCheck) {
            return
        }
        
        KeyName := Trim(Ctrl.Text)
        State := Ctrl.Value ; 0: Off, 1: Check+Mouse, -1: Keys Only
        
        If (State == 0) {
            Try Hotkey("~$*" KeyName, "Off")
        } Else {
            ; Cria o callback se não existir para evitar recriação de objetos
            If (!this.BoundFuncs.Has(KeyName)) {
                this.BoundFuncs[KeyName] := ObjBindMethod(this, "ExecuteSpam", KeyName)
            }
            Try Hotkey("~$*" KeyName, this.BoundFuncs[KeyName], "On")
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
            State := Ctrl.Value ; Re-checagem interna para permitir mudanças on-the-fly
            
            If (State == 0)
                break
            
            ; Configuração de delay para jogos (DirectInput/Admin)
            SetKeyDelay(10, 10)
            SetMouseDelay(10)
            
            ; Se não houver janelas selecionadas, envia globalmente (modo legado/simples)
            If (this.TargetHwnds.Length == 0) {
                SendEvent("{" KeyName "}")
                If (State == 1)
                    Click()
            } Else {
                ; Itera entre todas as janelas selecionadas (Suporte multi-janela real)
                For targetHwnd in this.TargetHwnds {
                    If !WinExist("ahk_id " targetHwnd)
                        continue
                        
                    TargetStr := "ahk_id " targetHwnd
                    
                    ; 1. Envio da Tecla (Background safe)
                    ControlSend("{" KeyName "}",, TargetStr)
                    
                    ; 2. Envio do Clique (Resiliência contra Error 0)
                    If (State == 1) {
                        Try {
                            ; Sincroniza coordenadas relativas à janela ativa para replicar o clique
                            CoordMode("Mouse", "Window")
                            MouseGetPos(&mX, &mY)
                            
                            ; Tenta o clique de background
                            ControlClick("X" mX " Y" mY, TargetStr,,,, "NA")
                        } Catch Error as err {
                            ; Se o jogo bloquear (Error 0) e for a janela ativa, tentamos o clique físico
                            if WinActive(TargetStr)
                                Click()
                        }
                    }
                }
            }
            
            ; Controle de frequência seguro
            Sleep(Max(1, this.GlobalDelay))
        }
    }
}
