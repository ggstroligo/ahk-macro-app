#Requires AutoHotkey v2.0

/**
 * AddGearDialog — Dialog simples para registrar um gear macro.
 */
AddGearDialog(*) {
    global LV_Gear
    ibName := InputBox("Nome (Ex: Set Burst):", "Gear Switch").Value
    if (ibName == "") {
         return
    }
    ibTrig := InputBox("Gatilho (Segurar qual tecla?):", "Trigger").Value
    ibP    := InputBox("Teclas ao apertar (Separe por vírgula):", "Press").Value
    ibR    := InputBox("Teclas ao soltar (Separe por vírgula):", "Release").Value
    LV_Gear.Add("", ibName, ibTrig, ibP, ibR)
    SpammerMotor.RegisterGearMacro(ibName, ibTrig, StrSplit(ibP, ","), StrSplit(ibR, ","))
}
