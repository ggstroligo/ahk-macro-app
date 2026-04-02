#Requires AutoHotkey v2.0

/**
 * ConfigManager — Leitura/escrita de config.ini com schema versionado.
 * Popula AppState no Load() e serializa a partir do AppState no Save().
 */
class ConfigManager {
    static _path := ""

    /**
     * Determina o caminho do config.ini e carrega tudo para AppState.
     */
    static Load() {
        ; Se compilado, usar %AppData%; caso contrario, pasta do script
        if A_IsCompiled
            this._path := A_AppData "\MacroToolPro\config.ini"
        else
            this._path := A_ScriptDir "\config.ini"

        ; Garante que o diretorio existe (relevante para %AppData%)
        SplitPath(this._path, , &dir)
        if !DirExist(dir)
            DirCreate(dir)

        ; Migrar schema se necessario
        savedVer := 1
        try savedVer := Integer(IniRead(this._path, "Meta", "Version", "1"))
        if (savedVer < ConfigSchema.CurrentVersion)
            ConfigSchema.Migrate(this._path, savedVer)

        ; Carregar cada secao
        this._LoadSettings()
        this._LoadStates()
        this._LoadRebinds()
        this._LoadBuffs()
        this._LoadSequences()
        this._LoadVision()
        this._LoadOverlay()
    }

    /**
     * Salva todo o estado de AppState no config.ini.
     */
    static Save() {
        IniWrite(ConfigSchema.CurrentVersion, this._path, "Meta", "Version")
        this._SaveSettings()
        this._SaveStates()
        this._SaveRebinds()
        this._SaveBuffs()
        this._SaveSequences()
        this._SaveVision()
        this._SaveOverlay()
    }

    /**
     * Retorna o caminho do config.ini (para uso externo).
     */
    static GetPath() {
        return this._path
    }

    ; =================================================================
    ; LOAD helpers
    ; =================================================================

    static _LoadSettings() {
        p := this._path
        try {
            saved := IniRead(p, "Settings", "Keys", "1,2,3,4,5,F1,F2,F3,F4,F5")
            for _, k in StrSplit(saved, ",")
                if (Trim(k) != "")
                    AppState.CustomKeys.Push(Trim(k))
        } catch {
            AppState.CustomKeys := ["1", "2", "3", "4", "5", "F1", "F2", "F3", "F4", "F5"]
        }

        try AppState.GlobalHK  := IniRead(p, "Settings", "GlobalHK", "F12")
        try AppState.VisionHK  := IniRead(p, "Settings", "VisionHK", "")
        try AppState.OverlayHK := IniRead(p, "Settings", "OverlayHK", "F11")
        try AppState.GlobalDelay := Integer(IniRead(p, "Settings", "Delay", "50"))
        try AppState.SendMethod := IniRead(p, "Settings", "SendMethod", "AHI")
    }

    static _LoadStates() {
        p := this._path
        try {
            section := IniRead(p, "States")
            if (section = "")
                return
            for line in StrSplit(section, "`n", "`r") {
                parts := StrSplit(line, "=", , 2)
                if (parts.Length < 2)
                    continue
                keyName := Trim(parts[1])
                state := Integer(Trim(parts[2]))
                if AppState.PresetKeys.Has(keyName)
                    AppState.PresetKeys[keyName].state := state
                else
                    AppState.PresetKeys[keyName] := {state: state, rebind: ""}
            }
        }
    }

    static _LoadRebinds() {
        p := this._path
        try {
            section := IniRead(p, "Rebinds")
            if (section = "")
                return
            for line in StrSplit(section, "`n", "`r") {
                parts := StrSplit(line, "=", , 2)
                if (parts.Length < 2)
                    continue
                keyName := Trim(parts[1])
                newKey := Trim(parts[2])
                if AppState.PresetKeys.Has(keyName)
                    AppState.PresetKeys[keyName].rebind := newKey
                else
                    AppState.PresetKeys[keyName] := {state: 0, rebind: newKey}
            }
        }
    }

    static _LoadBuffs() {
        p := this._path
        try {
            section := IniRead(p, "Buffs")
            if (section = "")
                return
            for line in StrSplit(section, "`n", "`r") {
                parts := StrSplit(line, "=", , 2)
                if (parts.Length < 2)
                    continue
                name := Trim(parts[1])
                val := Trim(parts[2])
                sub := StrSplit(val, "|", , 6)
                if (sub.Length < 5)
                    continue
                AppState.Buffs[name] := {
                    key: sub[1],
                    interval: Integer(sub[2]),
                    active: Integer(sub[3]),
                    sfx: sub[4],
                    iconIdx: Integer(sub[5]),
                    actions: sub.Length >= 6 ? sub[6] : ""
                }
            }
        }
    }

    static _LoadSequences() {
        p := this._path
        try {
            section := IniRead(p, "Sequences")
            if (section = "")
                return
            for line in StrSplit(section, "`n", "`r") {
                parts := StrSplit(line, "=", , 2)
                if (parts.Length < 2)
                    continue
                name := Trim(parts[1])
                val := Trim(parts[2])
                sub := StrSplit(val, "|", , 3)
                if (sub.Length < 2)
                    continue
                AppState.Sequences[name] := {
                    interval: Integer(sub[1]),
                    script: sub[2],
                    active: sub.Length >= 3 ? Integer(sub[3]) : 1
                }
            }
        }
    }

    static _LoadVision() {
        p := this._path
        try {
            v := AppState.Vision
            hpX := IniRead(p, "Vision", "HpX", "")
            hpY := IniRead(p, "Vision", "HpY", "")
            spX := IniRead(p, "Vision", "SpX", "")
            spY := IniRead(p, "Vision", "SpY", "")
            if (hpX != "" && hpY != "" && spX != "" && spY != "") {
                v.HpX := Integer(hpX)
                v.HpY := Integer(hpY)
                v.SpX := Integer(spX)
                v.SpY := Integer(spY)
            }
            try v.HpHighThresh := Integer(IniRead(p, "Vision", "HpHighThresh", "70"))
            try v.HpLowThresh  := Integer(IniRead(p, "Vision", "HpLowThresh", "40"))
            try v.SpHighThresh := Integer(IniRead(p, "Vision", "SpHighThresh", "50"))
            try v.SpLowThresh  := Integer(IniRead(p, "Vision", "SpLowThresh", "20"))
            try v.HpKeyHigh := IniRead(p, "Vision", "HpHighKey", "")
            try v.HpKeyLow  := IniRead(p, "Vision", "HpLowKey", "")
            try v.SpKeyHigh := IniRead(p, "Vision", "SpHighKey", "")
            try v.SpKeyLow  := IniRead(p, "Vision", "SpLowKey", "")
        }
    }

    static _LoadOverlay() {
        p := this._path
        try {
            o := AppState.Overlay
            try o.Enabled := Integer(IniRead(p, "Overlay", "Enabled", "0"))
            try o.Opacity := Integer(IniRead(p, "Overlay", "Opacity", "80"))
            try o.Locked  := Integer(IniRead(p, "Overlay", "Locked", "0"))
            try o.PosX    := Integer(IniRead(p, "Overlay", "PosX", "10"))
            try o.PosY    := Integer(IniRead(p, "Overlay", "PosY", "10"))
        }
    }

    ; =================================================================
    ; SAVE helpers
    ; =================================================================

    static _SaveSettings() {
        p := this._path
        IniWrite(StrJoin(AppState.CustomKeys, ","), p, "Settings", "Keys")
        IniWrite(AppState.GlobalHK, p, "Settings", "GlobalHK")
        IniWrite(AppState.VisionHK, p, "Settings", "VisionHK")
        IniWrite(AppState.OverlayHK, p, "Settings", "OverlayHK")
        IniWrite(AppState.GlobalDelay, p, "Settings", "Delay")
        IniWrite(AppState.SendMethod, p, "Settings", "SendMethod")
    }

    static _SaveStates() {
        p := this._path
        for keyName, data in AppState.PresetKeys
            IniWrite(data.state, p, "States", keyName)
    }

    static _SaveRebinds() {
        p := this._path
        for keyName, data in AppState.PresetKeys {
            if (data.rebind != "")
                IniWrite(data.rebind, p, "Rebinds", keyName)
        }
    }

    static _SaveBuffs() {
        p := this._path
        for name, b in AppState.Buffs {
            val := b.key "|" b.interval "|" b.active "|" b.sfx "|" b.iconIdx
            if (b.actions != "")
                val .= "|" b.actions
            IniWrite(val, p, "Buffs", name)
        }
    }

    static _SaveSequences() {
        p := this._path
        for name, s in AppState.Sequences
            IniWrite(s.interval "|" s.script "|" s.active, p, "Sequences", name)
    }

    static _SaveVision() {
        p := this._path
        v := AppState.Vision
        IniWrite(v.HpX, p, "Vision", "HpX")
        IniWrite(v.HpY, p, "Vision", "HpY")
        IniWrite(v.SpX, p, "Vision", "SpX")
        IniWrite(v.SpY, p, "Vision", "SpY")
        IniWrite(v.HpHighThresh, p, "Vision", "HpHighThresh")
        IniWrite(v.HpLowThresh, p, "Vision", "HpLowThresh")
        IniWrite(v.SpHighThresh, p, "Vision", "SpHighThresh")
        IniWrite(v.SpLowThresh, p, "Vision", "SpLowThresh")
        IniWrite(v.HpKeyHigh, p, "Vision", "HpHighKey")
        IniWrite(v.HpKeyLow, p, "Vision", "HpLowKey")
        IniWrite(v.SpKeyHigh, p, "Vision", "SpHighKey")
        IniWrite(v.SpKeyLow, p, "Vision", "SpLowKey")
    }

    static _SaveOverlay() {
        p := this._path
        o := AppState.Overlay
        IniWrite(o.Enabled, p, "Overlay", "Enabled")
        IniWrite(o.Opacity, p, "Overlay", "Opacity")
        IniWrite(o.Locked, p, "Overlay", "Locked")
        IniWrite(o.PosX, p, "Overlay", "PosX")
        IniWrite(o.PosY, p, "Overlay", "PosY")
    }
}

