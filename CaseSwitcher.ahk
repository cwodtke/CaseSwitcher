#Requires AutoHotkey v2.0

; ============================================
; Case Switcher — Ctrl+Shift+C
; Select text, press hotkey, cycles through:
;   lowercase → UPPERCASE → Title Case → Sentence Case → lowercase
; ============================================

^+c:: {
    ; Preserve clipboard
    clipSaved := ClipboardAll()
    A_Clipboard := ""

    ; Copy selection
    Send("^c")
    if !ClipWait(1) {
        A_Clipboard := clipSaved
        return
    }

    text := A_Clipboard

    ; Determine current case and cycle to next
    upper := StrUpper(text)
    lower := StrLower(text)
    title := TitleCase(text)
    sentence := SentenceCase(text)

    if (text == upper && text != lower)
        result := lower                         ; UPPER → lower
    else if (text == lower)
        result := title                          ; lower → Title
    else if (text == title)
        result := sentence                       ; Title → Sentence
    else if (text == sentence)
        result := upper                          ; Sentence → UPPER
    else
        result := lower                          ; mixed/unknown → lower

    ; Paste result
    A_Clipboard := result
    Send("^v")
    Sleep(50)

    ; Re-select the pasted text so user can press hotkey again to cycle
    Send("+{Left " . StrLen(result) . "}")
    Sleep(50)

    ; Brief tooltip showing which case was applied
    if (result == upper && result != lower)
        label := "UPPERCASE"
    else if (result == lower)
        label := "lowercase"
    else if (result == TitleCase(result))
        label := "Title Case"
    else
        label := "Sentence case"

    ToolTip(label)
    SetTimer(() => ToolTip(), -1500)

    ; Restore clipboard
    Sleep(100)
    A_Clipboard := clipSaved
}

TitleCase(text) {
    words := StrSplit(StrLower(text), " ")
    result := ""
    for i, word in words {
        if (i > 1)
            result .= " "
        if (StrLen(word) > 0)
            result .= StrUpper(SubStr(word, 1, 1)) . SubStr(word, 2)
    }
    return result
}

SentenceCase(text) {
    result := StrLower(text)
    ; Capitalize first character
    result := StrUpper(SubStr(result, 1, 1)) . SubStr(result, 2)
    ; Capitalize after sentence-ending punctuation
    pos := 1
    while (pos := RegExMatch(result, "[.!?]\s+\K[a-z]", &match, pos + 1)) {
        result := SubStr(result, 1, pos - 1) . StrUpper(match[]) . SubStr(result, pos + 1)
    }
    return result
}
