#Requires AutoHotkey v2.0

global overlay := 0
global isLocked := true
global overlayX := 200, overlayY := 200  ; posição padrão
global iniFile := A_ScriptDir "/overlay_pos.ini"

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

; --- Criar ini se não existir ---
try {
    IniWrite(overlayX "", iniFile, "Overlay", "X")
    IniWrite(overlayY "", iniFile, "Overlay", "Y")
} catch {
    ; ignorar erros
}

overlay.Show("x" overlayX " y" overlayY " NoActivate")

; --- Eventos do mouse ---
OnMessage(0x201, WM_LBUTTONDOWN)  ; mouse down
OnMessage(0x202, WM_LBUTTONUP)    ; mouse up

; --- Timer para controlar visibilidade do overlay ---
SetTimer(CheckActiveWindow, 200)

F1::ToggleLock()  ; atalho para travar/destravar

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

        ; salvar posição no ini apenas ao travar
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

    ; atualizar posição atual na memória, mas não salva no ini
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

CheckActiveWindow() {
    global overlay

    hwnd := 0
    try {
        hwnd := WinActive("A")
    } catch {
        overlay.Hide()
        return
    }

    title := ""
    pName := ""
    try {
        title := WinGetTitle(hwnd)
    } catch {
        title := ""
    }

    try {
        pName := WinGetProcessName(hwnd)
    } catch {
        pName := ""
    }

    ; Mostrar overlay apenas se a janela ativa for Ragnarok ou o próprio overlay
    if (hwnd = overlay.Hwnd || InStr(title, "Ragnarok") || InStr(pName, "rag", false)) {
        overlay.Show("NoActivate")
    } else {
        overlay.Hide()
    }
}