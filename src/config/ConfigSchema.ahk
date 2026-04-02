#Requires AutoHotkey v2.0

/**
 * ConfigSchema — Define a versao do schema e funcoes de migracao.
 * Chamado pelo ConfigManager antes de carregar o estado.
 */
class ConfigSchema {
    static CurrentVersion := 3

    /**
     * Executa migracoes incrementais de fromVer ate CurrentVersion.
     * @param path     Caminho absoluto do config.ini
     * @param fromVer  Versao detectada no INI (inteiro)
     */
    static Migrate(path, fromVer) {
        if (fromVer < 2)
            this._MigrateV1toV2(path)
        if (fromVer < 3)
            this._MigrateV2toV3(path)
    }

    /**
     * v1 -> v2:
     *  - Renomeia AutoclickHK para VisionHK em [Settings]
     *  - Adiciona secao [Meta] com Version=2
     *  - Adiciona campo VisaoHK se ausente
     */
    static _MigrateV1toV2(path) {
        ; Tenta ler o campo antigo
        oldVal := ""
        try oldVal := IniRead(path, "Settings", "AutoclickHK", "")

        ; Escreve no novo campo
        IniWrite(oldVal, path, "Settings", "VisionHK")

        ; Remove campo antigo (pode nao existir — try)
        try IniDelete(path, "Settings", "AutoclickHK")

        ; Marca versao
        IniWrite(2, path, "Meta", "Version")
    }

    /**
     * v2 -> v3:
     *  - Adiciona campos de Overlay defaults se nao existirem
     *  - Marca versao como 3
     */
    static _MigrateV2toV3(path) {
        IniWrite("F11", path, "Settings", "OverlayHK")
        IniWrite(0, path, "Overlay", "Enabled")
        IniWrite(80, path, "Overlay", "Opacity")
        IniWrite(0, path, "Overlay", "Locked")
        IniWrite(10, path, "Overlay", "PosX")
        IniWrite(10, path, "Overlay", "PosY")
        IniWrite(3, path, "Meta", "Version")
    }
}
