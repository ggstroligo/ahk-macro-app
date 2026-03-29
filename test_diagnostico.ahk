#Requires AutoHotkey v2.0
#SingleInstance Force

; ── Elevação para Admin ──
if !A_IsAdmin {
    try Run('*RunAs "' A_AhkPath '" /restart "' A_ScriptFullPath '"')
    ExitApp()
}

MsgBox("TESTE DE COMPATIBILIDADE COM O JOGO`n`n"
    . "Este script testa 4 métodos de envio de tecla.`n"
    . "Abra o Ragnarok, foque na janela do jogo, e pressione:`n`n"
    . "F9  = Método 1: Send padrão`n"
    . "F10 = Método 2: Scan Code (DllCall)`n"
    . "F11 = Método 3: SendPlay`n"
    . "F12 = Método 4: PostMessage`n`n"
    . "Cada tecla vai enviar '1' para a janela ativa.`n"
    . "Verifique se o '1' aparece no chat do jogo.`n`n"
    . "Pressione ESC para sair do teste.",
    "Macro Tool - Diagnóstico")

; ── Método 1: Send padrão (SendInput) ──
F9:: {
    Send("{1}")
    ToolTip("Enviado: Send padrão")
    SetTimer(() => ToolTip(), -1000)
}

; ── Método 2: DllCall SendInput com Scan Code ──
F10:: {
    off := (A_PtrSize == 8) ? 8 : 4
    sz := (A_PtrSize == 8) ? 40 : 28

    ; Key Down (scan code 0x02 = tecla "1", flag 0x0008 = KEYEVENTF_SCANCODE)
    inputDown := Buffer(sz, 0)
    NumPut("UInt", 1, inputDown, 0)
    NumPut("UShort", 0, inputDown, off)
    NumPut("UShort", 0x02, inputDown, off + 2)
    NumPut("UInt", 0x0008, inputDown, off + 4)
    DllCall("user32\SendInput", "UInt", 1, "Ptr", inputDown, "Int", sz)

    Sleep(15)

    ; Key Up
    inputUp := Buffer(sz, 0)
    NumPut("UInt", 1, inputUp, 0)
    NumPut("UShort", 0, inputUp, off)
    NumPut("UShort", 0x02, inputUp, off + 2)
    NumPut("UInt", 0x000A, inputUp, off + 4)
    DllCall("user32\SendInput", "UInt", 1, "Ptr", inputUp, "Int", sz)

    ToolTip("Enviado: Scan Code DllCall")
    SetTimer(() => ToolTip(), -1000)
}

; ── Método 3: SendPlay ──
F11:: {
    SendPlay("{1}")
    ToolTip("Enviado: SendPlay")
    SetTimer(() => ToolTip(), -1000)
}

; ── Método 4: PostMessage ──
F12:: {
    ; WM_KEYDOWN=0x100, WM_KEYUP=0x101, VK_1=0x31, SC=0x02
    lParamDown := 1 | (0x02 << 16)
    lParamUp := 1 | (0x02 << 16) | (0xC0000000)

    Try PostMessage(0x100, 0x31, lParamDown,, "A")
    Sleep(15)
    Try PostMessage(0x101, 0x31, lParamUp,, "A")

    ToolTip("Enviado: PostMessage")
    SetTimer(() => ToolTip(), -1000)
}

Esc:: ExitApp()
