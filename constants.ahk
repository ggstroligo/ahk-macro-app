#Requires AutoHotkey v2.0

; =============================================================================
; CONSTANTS.AHK — Paleta de cores e fontes globais (fonte canonica)
; =============================================================================

; CORES (Premium Dark Mode)
global CLR_BG       := "0f0f1b"
global CLR_SIDEBAR  := "161625"
global CLR_CARD     := "1c1c30"
global CLR_TEXT     := "DCDCDC"
global CLR_DIM      := "999999"
global CLR_ACCENT   := "7B61FF"
global CLR_SUCCESS  := "00C853"
global CLR_WARN     := "FFD600"
global CLR_DANGER   := "D50000"

; FONTES (com cor embutida para evitar heranca errada)
global FONT_TITLE   := "s14 Bold c" CLR_TEXT
global FONT_HEADING := "s10 Bold c" CLR_TEXT
global FONT_BODY    := "s10 w400 c" CLR_TEXT
global FONT_CAPTION := "s9 w400 c" CLR_TEXT
global FONT_SIDEBAR := "s10 w600 c" CLR_TEXT
