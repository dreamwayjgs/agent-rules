; herdr prefix IME helper for Windows Terminal (WSL herdr).
; Ctrl+B while the Korean IME is in Hangul mode: switch to English, let the next key
; through, then switch back to Hangul. English mode: do nothing.
; Same approach as herdr PR #1823 (IMC_GETCONVERSIONMODE + VK_HANGUL).
#Requires AutoHotkey v2.0
#SingleInstance Force
DetectHiddenWindows true

TIMEOUT_S := 0.4         ; restore Hangul if no next key within this many seconds
WT := "ahk_exe WindowsTerminal.exe"

global gHook := ""      ; active InputHook while waiting for the next key
global gSwitched := false

IsHangul() {
    ime := DllCall("imm32\ImmGetDefaultIMEWnd", "Ptr", WinExist("A"), "Ptr")
    if !ime
        return false
    try {
        ; WM_IME_CONTROL, IMC_GETCONVERSIONMODE; bit 0 = IME_CMODE_NATIVE (Hangul)
        return SendMessage(0x283, 0x001, 0, , "ahk_id " ime) & 1
    }
    return false
}

#HotIf WinActive(WT)
~^b:: OnPrefix()
#HotIf

OnPrefix() {
    global gSwitched
    if !gSwitched {
        if !IsHangul()
            return
        Send "{vk15}"           ; VK_HANGUL: Hangul -> English
        gSwitched := true
    }
    WaitNextKey()               ; Ctrl+B again while waiting: stay English, wait again
}

WaitNextKey() {
    global gHook
    if gHook {
        old := gHook, gHook := ""
        old.Stop()
    }
    ih := InputHook("V T" TIMEOUT_S)   ; V: keys still reach the terminal
    ih.KeyOpt("{All}", "N")
    ih.KeyOpt("{LShift}{RShift}{LCtrl}{RCtrl}{LAlt}{RAlt}{LWin}{RWin}", "-N")
    ih.OnKeyDown := OnNextKey
    ih.OnEnd := OnHookEnd
    gHook := ih
    ih.Start()
}

OnNextKey(ih, vk, sc) {
    if vk = 0x42 && GetKeyState("Ctrl")   ; another prefix: handled by OnPrefix
        return
    ih.Stop()
}

OnHookEnd(ih) {
    global gHook, gSwitched
    if gHook != ih              ; replaced by a newer wait: keep English
        return
    gHook := ""
    gSwitched := false
    Sleep 30                    ; let the next key reach the terminal in English first
    if WinActive(WT) && !IsHangul()
        Send "{vk15}"           ; English -> Hangul
}
