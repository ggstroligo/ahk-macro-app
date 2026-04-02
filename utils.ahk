#Requires AutoHotkey v2.0

; --- HELPERS ---

WM_LBUTTONDOWN(wParam, lParam, msg, hwnd)
{
    global MainGui
    if (hwnd == MainGui.Hwnd)
    {
        PostMessage(0xA1, 2,,, "ahk_id " hwnd)
    }
}

SetDarkWindowFrame(hwnd, boolEnable)
{
    if (VerCompare(A_OSVersion, "10.0.17763") >= 0)
    {
        attr := VerCompare(A_OSVersion, "10.0.18985") >= 0 ? 20 : 19
        DllCall("dwmapi\DwmSetWindowAttribute", "ptr", hwnd, "int", attr, "int*", boolEnable, "int", 4)
    }
}

SetWindowIcon(hwnd, iconPath, iconIndex)
{
    try
    {
        hIcon := LoadPicture(iconPath, "Icon" iconIndex, &type)
        SendMessage(0x80, 0, hIcon, hwnd) ; WM_SETICON (Small)
        SendMessage(0x80, 1, hIcon, hwnd) ; WM_SETICON (Big)
    }
    catch
    {
    }
}

FormatScriptPreview(script)
{
    if (script == "") {
        return ""
    }
    out := ""
    For cmd in StrSplit(script, ",") {
        cmd := Trim(cmd)
        parts := StrSplit(cmd, ":")
        if (parts.Length < 2) {
            continue
        }

        type := StrUpper(parts[1])
        val := parts[2]

        if (type == "W") {
            if (val == "CURRENT")
                out .= "🖥 [FOCO ANTERIOR] → "
            else
                out .= "🖥 " val " → "
        } else if (type == "K") {
            out .= "⌨ " val " → "
        } else if (type == "S") {
            out .= "⏱ " val "s → "
        }
    }
    return RTrim(out, " → ")
}

StrJoin(arr, sep)
{
    str := ""
    for v in arr
        str .= v sep
    return RTrim(str, sep)
}

LoadSkillsDB() {
    try {
        if !FileExist("data/skills_db.json")
            return []
        content := FileRead("data/skills_db.json")
        skills := []
        for line in StrSplit(content, "{") {
            if(!InStr(line, "name")) {
                continue
            }
            name     := RegExMatch(line, '"name":\s*"([^"]*)"', &m)     ? m[1] : ""
            class    := RegExMatch(line, '"class":\s*"([^"]*)"', &m)    ? m[1] : ""
            cooldown := RegExMatch(line, '"cooldown":\s*(\d+)', &m)     ? m[1] : 0
            icon     := RegExMatch(line, '"icon":\s*(\d+)', &m)         ? m[1] : 1
            skills.Push({name: name, class: class, cooldown: cooldown, icon: icon})
        }
        return skills
    } catch {
        return []
    }
}
