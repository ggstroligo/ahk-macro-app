#Requires AutoHotkey v2.0
#Include %A_ScriptDir%\Lib\AutoHotInterception.ahk

logPath := A_ScriptDir "\ahi_devices.txt"
try {
    FileAppend("--- STARTING ---`n", logPath, "UTF-8")
    FileAppend("Step 1: Instantiating AHI...`n", logPath, "UTF-8")
    AHI := AutoHotInterception()
    FileAppend("Step 2: AHI instantiated. Getting devices...`n", logPath, "UTF-8")
    devices := AHI.GetDeviceList()
    FileAppend("Step 3: Devices retrieved.`n", logPath, "UTF-8")

    FileAppend("===== TECLADOS =====`n", logPath, "UTF-8")
    for id, dev in devices {
        if (dev.IsMouse == 0) {
            FileAppend("ID: " dev.Id " | VID: " Format("0x{:04X}", dev.VID) " | PID: " Format("0x{:04X}", dev.PID) " | Handle: " dev.Handle "`n", logPath, "UTF-8")
        }
    }

    FileAppend("`n===== MOUSES =====`n", logPath, "UTF-8")
    for id, dev in devices {
        if (dev.IsMouse == 1) {
            FileAppend("ID: " dev.Id " | VID: " Format("0x{:04X}", dev.VID) " | PID: " Format("0x{:04X}", dev.PID) " | Handle: " dev.Handle "`n", logPath, "UTF-8")
        }
    }
} catch Error as e {
    FileAppend("ERRO FATAL: " e.Message "`nNa Linha: " e.Line "`nArquivo: " e.File "`nStack: " e.Stack, logPath, "UTF-8")
}

ExitApp()
