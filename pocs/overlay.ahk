#Requires AutoHotkey v2.0

global overlay := 0
global isLocked := true
global overlayX := 200, overlayY := 200  ; posição padrão
global hwndRag := 0
iniFile := A_ScriptDir "/overlay_pos.ini"  ; arquivo para salvar posição

; --- Carregar posição do overlay se existir ---
try {
    savedX := IniRead(iniFile, "Overlay", "X", "")
    savedY := IniRead(iniFile, "Overlay", "Y", "")
    if (savedX != "" && savedY != "") {
        overlayX := savedX + 0
        overlayY := savedY + 0
    }
} catch {
    overlayX := 200
    overlayY := 200
}

; --- Criar overlay ---
overlay := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x20")
overlay.BackColor := "Black"
overlay.SetFont("s20 cWhite")

text := overlay.AddText("x10 y10", "Overlay Ragnarok")
btn := overlay.AddButton("x10 y50 w120", "Desbloquear")
btn.OnEvent("Click", ToggleLock)

WinSetTransparent(180, overlay)

; --- Criar ini se não existir, apenas para inicializar ---
try {
    IniWrite(overlayX "", iniFile, "Overlay", "X")
    IniWrite(overlayY "", iniFile, "Overlay", "Y")
} catch {
}

overlay.Show("x" overlayX " y" overlayY " NoActivate")

; --- Eventos do mouse ---
OnMessage(0x201, WM_LBUTTONDOWN)  ; mouse down
OnMessage(0x202, WM_LBUTTONUP)    ; mouse up

SetTimer(CheckWindowActive, 200)  ; apenas para mostrar/ocultar overlay
F1::ToggleLock()                   ; atalho para travar/destravar

; --- Funções ---
ToggleLock(*) {
    global overlay, isLocked, btn, overlayX, overlayY, iniFile

    isLocked := !isLocked

    if (isLocked) {
        ; travar na posição atual da tela
        overX := 0
        overY := 0
        try {
            WinGetPos(&overX, &overY,,, overlay)
        } catch {
            overX := overlayX
            overY := overlayY
        }

        overlayX := overX
        overlayY := overY
        overlay.Opt("+E0x20") ; click-through
        btn.Text := "Desbloquear"

        ; --- Salvar posição no ini apenas ao travar ---
        try {
            IniWrite(overlayX "", iniFile, "Overlay", "X")
            IniWrite(overlayY "", iniFile, "Overlay", "Y")
        } catch {
            ; ignorar erros
        }

    } else {
        overlay.Opt("-E0x20") ; clicável
        btn.Text := "Travar"
    }
}

WM_LBUTTONDOWN(wParam, lParam, msg, hwnd) {
    global overlay, isLocked
    if (hwnd != overlay.Hwnd)
        return
    if (!isLocked) {
        PostMessage(0xA1, 2,,, hwnd) ; permite arrastar
    }
}

WM_LBUTTONUP(wParam, lParam, msg, hwnd) {
    global overlay, overlayX, overlayY

    if (hwnd != overlay.Hwnd)
        return

    ; atualiza posição atual na memória, mas NÃO salva no ini
    overX := 0
    overY := 0
    try {
        WinGetPos(&overX, &overY,,, overlay)
    } catch {
        overX := overlayX
        overY := overlayY
    }

    overlayX := overX
    overlayY := overY
}

CheckWindowActive() {
    global overlay, hwndRag

    hwndRag := 0
    try {
        idList := WinGetList()
    } catch {
        overlay.Hide()
        return
    }

    for thisHwnd in idList {
        title := ""
        pName := ""
        try {
            title := WinGetTitle(thisHwnd)
        } catch {
            title := ""
        }

        try {
            pName := WinGetProcessName(thisHwnd)
        } catch {
            pName := ""
        }

        if (InStr(title, "Ragnarok") || InStr(pName, "rag", false)) {
            hwndRag := thisHwnd
            break
        }
    }

    if hwndRag {
        overlay.Show("NoActivate")
    } else {
        overlay.Hide()
    }
}