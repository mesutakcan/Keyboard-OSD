/*
Keyboard OSD
=========================
Keyboard OSD is a lightweight Windows utility that displays keyboard input and
 shortcut combinations on screen in real time.
It is designed for presentations, tutorials, screen recordings,
 and live demonstrations where visible keystrokes make the workflow easier to follow.
=========================
12/12/2026
Mesut Akcan
=========================
mesutakcan.blogspot.com
youtube.com/mesutakcan
=========================
Detailed information, source code, compiled binaries, and more are available on GitHub:
https://github.com/mesutakcan/Keyboard-OSD
*/

#Requires AutoHotkey v2
#SingleInstance Force
;@Ahk2Exe-SetDescription Keyboard OSD
;@Ahk2Exe-SetFileVersion 2.0
;@Ahk2Exe-SetCopyright ©2026 Mesut Akcan
;@Ahk2Exe-SetMainIcon app_icon.ico
;@Ahk2Exe-AddResource app_icon_pause.ico, 207

A_ScriptName := "Keyboard OSD"

#Include "gdip.ahk"
#Include "keyhook.ahk"
#Include "render.ahk"
#Include "keyfilter.ahk"
#Include "commonDialog.ahk"
#Include "GroupBox.ahk"
#Include "hotkeyplus.ahk"
#Include "settings-gui.ahk"

AppVer := "2.0"

SetProcessIcon(iconPath) {
	static WM_SETICON := 0x0080
	static IMAGE_ICON := 1
	static LR_LOADFROMFILE := 0x0010
	static LR_DEFAULTSIZE := 0x0040

	hBig := DllCall("LoadImageW", "Ptr", 0, "Str", iconPath, "UInt", IMAGE_ICON,
		"Int", 0, "Int", 0, "UInt", LR_LOADFROMFILE | LR_DEFAULTSIZE, "Ptr")
	hSmall := DllCall("LoadImageW", "Ptr", 0, "Str", iconPath, "UInt", IMAGE_ICON,
		"Int", 16, "Int", 16, "UInt", LR_LOADFROMFILE, "Ptr")

	if hBig
		DllCall("SendMessage", "Ptr", A_ScriptHwnd, "UInt", WM_SETICON, "Ptr", 1, "Ptr", hBig)
	if hSmall
		DllCall("SendMessage", "Ptr", A_ScriptHwnd, "UInt", WM_SETICON, "Ptr", 0, "Ptr", hSmall)
}

if !A_IsCompiled {
	MAINICON := A_ScriptDir "\app_icon.ico"
	PAUSEICON := A_ScriptDir "\app_icon_pause.ico"
	Try TraySetIcon(MAINICON, , true)
	Try SetProcessIcon(MAINICON)
}

global WM_OSD_HIDE := 0x5555
OnMessage(WM_OSD_HIDE, OnExternalHide)

OnExternalHide(wParam, lParam, msg, hwnd) {
	HideOSDInstant()
}

IniFile := A_ScriptDir "\settings.ini"

global ExcludedKeyList := LoadExcludedKeys()
global KeyLabelList := LoadKeyLabels()
global HotkeyToggleStr := ReadIni("TogglePause", "^+F12", , "Hotkeys")
global HotkeyHideStr := ReadIni("HideOSD", "^+F9", , "Hotkeys")
global PauseMenuItemName := "Pause OSD	" FormatComboDisplay(HotkeyToggleStr)
global HideMenuItemName := "Hide OSD	" FormatComboDisplay(HotkeyHideStr)

global PendingReload := false

global SystemExcludedKeyList := []
for str in [HotkeyToggleStr, HotkeyHideStr] {
	parsed := ""
	try parsed := ParseKeyCombo(str)
	if (parsed != "")
		SystemExcludedKeyList.Push(parsed)
}

SetupTrayMenu()

OnExit(ClearMeasureTextWidthCache)
OnExit(ClearGdipFontCache)
OnExit(ClearBadgeCache)
OnExit(ShutdownGdiplus)
InitGdiplus()

global TextMeasureFontCache := Map()
global GdipFontCache := Map()
global CachedMaxWidth := 0
global TextMeasureFontHDC := 0

global SPECIAL_OUTER_RADIUS := 8
global RowBitmaps := Map()
class OSDState {
	LastKey := ""
	Lines := []
	PendingMod := ""
	PendingModSerial := 0
	PendingModTimer := 0
	PendingComposeTap := ""
	PendingKey := ""
	TypingBuf := ""
	TypingSerial := 0
	TypingTimer := 0
}

class OSDSettings {
	State := OSDState()
	TextColor := ReadIni("TextColor", "FFFFFF", , "Appearance")
	BgColor := ReadIni("BgColor", "EC3700", , "Appearance")
	BgAlpha := ReadIni("BgAlpha", 200, true, "Appearance")
	FontSize := ReadIni("FontSize", 20, true, "Appearance")
	FontName := ReadIni("FontName", "Segoe UI", , "Appearance")
	FontBold := ReadIni("FontBold", 1, true, "Appearance")
	FontItalic := ReadIni("FontItalic", 0, true, "Appearance")
	TextPadX := ReadIni("TextPadX", 8, true, "Appearance")
	TextPadY := ReadIni("TextPadY", 5, true, "Appearance")

	Width := ReadIni("Width", 350, true, "Layout")
	AutoWidth := ReadIni("AutoWidth", 1, true, "Layout")
	WordWrap := ReadIni("WordWrap", 1, true, "Layout")
	MaxLines := ReadIni("MaxLines", 5, true, "Layout")
	Position := ReadIni("Position", "BottomLeft", , "Layout")
	MarginX := ReadIni("MarginX", 20, true, "Layout")
	MarginY := ReadIni("MarginY", 30, true, "Layout")
	LineGap := ReadIni("LineGap", 2, true, "Layout")

	HistFontSize := ReadIni("HistFontSize", 15, true, "History")
	HistAlpha := ReadIni("HistAlpha", 150, true, "History")
	HistTextColor := ReadIni("HistTextColor", "FFFFFF", , "History")
	HistBgColor := ReadIni("HistBgColor", "AAAAAA", , "History")

	SpecialFontName := ReadIni("SpecialFontName", "Segoe UI", , "Special")
	SpecialFontSize := ReadIni("SpecialFontSize", 20, true, "Special")
	SpecialFontBold := ReadIni("SpecialFontBold", 1, true, "Special")
	SpecialFontItalic := ReadIni("SpecialFontItalic", 0, true, "Special")
	SpecialBgColor := ReadIni("SpecialBgColor", "FFFFFF", , "Special")
	SpecialTextColor := ReadIni("SpecialTextColor", "000000", , "Special")
	SpecialBorderColor := ReadIni("SpecialBorderColor", "383838", , "Special")
	SpecialAlpha := ReadIni("SpecialAlpha", 175, true, "Special")
	SpecialBorderWidth := ReadIni("SpecialBorderWidth", 3, true, "Special")
	SpecialTextPadX := ReadIni("SpecialTextPadX", 1, true, "Special")
	SpecialTextPadY := ReadIni("SpecialTextPadY", 1, true, "Special")
	SpecialTextYNudge := ReadIni("SpecialTextYNudge", 0, true, "Special")
	CombineSpecialKeys := ReadIni("CombineSpecialKeys", 1, true, "Special")
	SpecialGap := ReadIni("SpecialGap", 3, true, "Special")

	CustomLabelsEnabled := ReadIni("CustomLabelsEnabled", 1, true, "KeyLabels")

	DisplayTime := ReadIni("DisplayTime", 4000, true, "Timing")
	DismissDelay := ReadIni("DismissDelay", 3000, true, "Timing")
	ModifierDelay := ReadIni("ModifierDelay", 150, true, "Timing")

	FilterFunctionKeys := ReadIni("FilterFunctionKeys", 0, true, "Filters")
	FilterNumpad := ReadIni("FilterNumpad", 0, true, "Filters")
	FilterLetters := ReadIni("FilterLetters", 0, true, "Filters")
	FilterDigits := ReadIni("FilterDigits", 0, true, "Filters")
	FilterArrows := ReadIni("FilterArrows", 0, true, "Filters")
	FilterNavKeys := ReadIni("FilterNavKeys", 0, true, "Filters")
	FilterModifiers := ReadIni("FilterModifiers", 0, true, "Filters")
	FilterModifierMode := ReadIni("FilterModifierMode", "Alone", , "Filters")
	FilterCustomList := ReadIni("FilterCustomList", 0, true, "Filters")
	FilterOtherLetters := ReadIni("FilterOtherLetters", 0, true, "Filters")
	FilterOtherLettersChars := ReadIni("FilterOtherLettersChars", "", , "Filters")
}

global osd := OSDSettings()

class OSDLine {
	Segments := []
	CreatedAt := 0
	ActiveSince := 0
	IsSpecial := false

	__New(text, isSpecial := false) {
		this.Segments := [{ Text: text, Count: 1 }]
		this.CreatedAt := A_TickCount
		this.ActiveSince := A_TickCount
		this.IsSpecial := isSpecial
	}

	Age() {
		return A_TickCount - this.CreatedAt
	}

	ActiveAge() {
		return A_TickCount - this.ActiveSince
	}

	IsExpired(timeout) {
		return this.Age() >= timeout
	}

	IsActiveExpired(timeout) {
		return this.ActiveAge() >= timeout
	}

	Last() {
		return this.Segments[this.Segments.Length]
	}

	Touch() {
		this.CreatedAt := A_TickCount
		this.ActiveSince := A_TickCount
	}

	Increment() {
		seg := this.Last()
		seg.Count++
		seg.Text := RegExReplace(seg.Text, " ×\d+$", "") " ×" seg.Count
		this.Touch()
	}

	ReplaceText(text) {
		seg := this.Last()
		seg.Text := text
		seg.Count := 1
		this.Touch()
	}

	AddSegment(text) {
		this.Segments.Push({ Text: text, Count: 1 })
		this.Touch()
	}

	DisplayText() {
		if (this.Segments.Length = 1)
			return this.Segments[1].Text
		joined := ""
		for seg in this.Segments
			joined .= (joined = "" ? "" : " ") seg.Text
		return joined
	}
}

global CHAR_WIDTH_RATIO := 0.55
osd.LineHeight := MeasureTextHeight(osd.FontName, osd.FontSize, osd.FontBold, osd.FontItalic) + osd.TextPadY * 2
osd.HistLineHeight := MeasureTextHeight(osd.FontName, osd.HistFontSize, osd.FontBold, osd.FontItalic) + Round(osd.TextPadY * HistTextScale()) * 2
osd.MaxTyping := Max(10, Floor((osd.Width - osd.TextPadX * 2) / (osd.FontSize * CHAR_WIDTH_RATIO)))
global RowWins := []
global RowReady := []
global FadingStates := []
global FadeTimers := []
global FadeAlphas := []

loop osd.MaxLines {
	w := Gui("+AlwaysOnTop -Caption +ToolWindow +E0x80000")
	RowWins.Push(w)
	RowReady.Push(false)
	FadingStates.Push(false)
	FadeTimers.Push(0)
	FadeAlphas.Push(255)
}

TogglePause(ItemName, *) {
	global osd
	Pause(-1)
	if (A_IsPaused) {
		A_TrayMenu.Check(ItemName)
		KeyCapture.Stop()
		HideOSDInstant()
	} else {
		A_TrayMenu.Uncheck(ItemName)
		ResetOSDState()
		; Settings window restarts capture when it closes
		if !WinExist("Keyboard OSD Settings ahk_pid " ProcessExist())
			KeyCapture.Start()
	}
	if (!A_IsCompiled)
		Try TraySetIcon(A_IsPaused ? PAUSEICON : MAINICON, , true)
}

ShowAbout(*) {
	MsgBox(
		"Keyboard OSD v" AppVer "`n`n"
		"Keyboard OSD displays keyboard input and shortcut combinations on screen in real time.`n`n"
		. "©2026 Mesut Akcan`n"
		. "mesutakcan.blogspot.com`n"
		. "youtube.com/mesutakcan`n"
		. "github.com/mesutakcan/Keyboard-OSD",
		"About Keyboard OSD",
		"IconI"
	)
}

RemapModLabel(rawLabel) {
	if (rawLabel = "")
		return rawLabel
	out := ""
	for tok in StrSplit(rawLabel, " + ")
		out .= (out = "" ? "" : " + ") LabelText(tok)
	return out
}

OnKeyDown(vk, key, prevMods, isNonText) {
	global osd
	mods := KeyCapture.Mods()

	if IsModifierVK(vk) {
		label := LabelFromMods(mods)
		if (label != "" && label != LabelFromMods(prevMods) && !KeyCapture.HasNonModifier())
			QueueModifier(label)
		return
	}

	CancelPendingMod()
	osd.State.PendingComposeTap := ""
	osd.State.PendingKey := ""

	canType := mods.altGr || !(mods.ctrl || mods.alt || mods.win)
	if (isNonText || !canType || IsNonTextVK(vk)) {
		HandleKeyPress(vk, key, mods.shift, mods.ctrl, mods.alt, mods.altGr, mods.win)
		return
	}

	; Text keys are shown when their character arrives (dead keys give none)
	osd.State.PendingKey := { vk: vk, key: key, mods: mods }
}

OnChar(text) {
	global osd
	pending := osd.State.PendingKey
	if !IsObject(pending)
		return

	osd.State.PendingKey := ""
	m := pending.mods
	HandleKeyPress(pending.vk, pending.key, m.shift, m.ctrl, m.alt, m.altGr, m.win, text)
}

OnKeyUp(vk) {
	global osd
	pending := osd.State.PendingKey
	if (IsObject(pending) && pending.vk = vk)
		osd.State.PendingKey := ""

	tapLabel := osd.State.PendingComposeTap
	if (tapLabel = "" || LabelFromMods(KeyCapture.Mods()) != "")
		return

	osd.State.PendingComposeTap := ""
	if !IsModifierTapExcluded(tapLabel) {
		FlushTyping()
		CommitSpecialKey(tapLabel)
		RenderOSD()
	}
}

; Shift or AltGr tapped while typing is shown on release, others after a delay
QueueModifier(label) {
	global osd
	CancelPendingMod()

	isComposeOnly := true
	for tok in StrSplit(label, " + ") {
		if !(tok = "Shift" || tok = "AltGr") {
			isComposeOnly := false
			break
		}
	}

	if (isComposeOnly && osd.State.TypingBuf != "") {
		osd.State.PendingComposeTap := label
		return
	}

	osd.State.PendingMod := label
	osd.State.PendingModTimer := CommitPendingMod.Bind(osd.State.PendingModSerial)
	SetTimer(osd.State.PendingModTimer, -osd.ModifierDelay)
}

LabelFromMods(mods) => BuildModLabel(mods.ctrl, mods.shift, mods.alt, mods.win, mods.altGr)

BuildModLabel(hasCtrl, hasShift, hasAlt, hasWin, isAltGr) {
	label := isAltGr ? "AltGr" : ""
	if (hasCtrl && !isAltGr)
		label .= (label = "" ? "" : " + ") "Ctrl"
	if hasShift
		label .= (label = "" ? "" : " + ") "Shift"
	if (hasAlt && !isAltGr)
		label .= (label = "" ? "" : " + ") "Alt"
	if hasWin
		label .= (label = "" ? "" : " + ") "Win"
	return label
}

CancelPendingModTimer() {
	global osd
	if (osd.State.PendingModTimer) {
		SetTimer(osd.State.PendingModTimer, 0)
		osd.State.PendingModTimer := 0
	}
}

CancelPendingMod() {
	global osd
	CancelPendingModTimer()
	osd.State.PendingMod := ""
	osd.State.PendingModSerial++
}

CommitPendingMod(serial := 0) {
	global osd
	Critical
	if (osd.State.PendingMod = "")
		return
	if (serial != 0 && serial != osd.State.PendingModSerial)
		return

	name := osd.State.PendingMod
	osd.State.PendingMod := ""
	osd.State.PendingModTimer := 0
	osd.State.PendingModSerial++


	if (Trim(name) = "")
		return

	if IsModifierTapExcluded(name)
		return

	if (!IsOSDVisible() && osd.State.Lines.Length = 0 && osd.State.TypingBuf = "")
		ResetOSDState()

	PruneTrailingPlaceholder()
	FlushTyping()
	CommitSpecialKey(name, name)
	RenderOSD()
}

CommitSpecialKey(label, subsetCheckLabel := "") {
	global osd
	lines := osd.State.Lines
	shown := RemapModLabel(label)

	if (label = osd.State.LastKey && lines.Length > 0) {
		lines[lines.Length].Increment()
		EnforceRowWidth()
		return
	}

	if (subsetCheckLabel != "" && lines.Length > 0 && lines[lines.Length].IsSpecial
		&& osd.State.LastKey != "" && TokensSubsetOf(osd.State.LastKey, subsetCheckLabel)) {
		lines[lines.Length].ReplaceText(shown)
		osd.State.LastKey := label
		EnforceRowWidth()
		return
	}

	osd.State.LastKey := label
	AddSpecialLine(shown)
}

EnforceRowWidth() {
	global osd
	lines := osd.State.Lines
	if (lines.Length = 0)
		return

	active := lines[lines.Length]
	if (!active.IsSpecial || active.Segments.Length <= 1)
		return
	if (SpecialRowWidth(active.Segments) <= CurrentMaxWidth())
		return

	overflow := active.Segments.Pop()
	newLine := OSDLine(overflow.Text, true)
	newLine.Segments[1].Count := overflow.Count
	lines.Push(newLine)
	while (lines.Length > osd.MaxLines)
		lines.RemoveAt(1)
}

CurrentMaxWidth() {
	global osd, CachedMaxWidth
	return CachedMaxWidth > 0 ? CachedMaxWidth : Min(osd.Width, Round(GetActiveMonitorBounds()["w"] * 0.75))
}

AddSpecialLine(label) {
	global osd
	lines := osd.State.Lines

	if (osd.CombineSpecialKeys && lines.Length > 0 && lines[lines.Length].IsSpecial) {
		active := lines[lines.Length]
		if (SpecialRowWidth(active.Segments) + osd.SpecialGap + MeasureSpecialBadgeWidth(label) <= CurrentMaxWidth()) {
			active.AddSegment(label)
			return
		}
	}

	PushLine(label, true)
}

HandleKeyPress(foundVK, foundKey, hasShift, hasCtrl, hasAlt, isAltGr, hasWin, typedChar := "") {
	global osd
	PruneTrailingPlaceholder()

	if IsKeyExcluded(hasCtrl, hasShift, hasAlt, hasWin, isAltGr, foundKey, foundVK) {
		modLabel := BuildModLabel(hasCtrl, hasShift, hasAlt, hasWin, isAltGr)
		if (modLabel != "" && osd.State.LastKey = modLabel && osd.State.Lines.Length > 0
			&& osd.State.Lines[osd.State.Lines.Length].IsSpecial) {
			activeLine := osd.State.Lines[osd.State.Lines.Length]
			activeLine.Segments.Pop()
			if (activeLine.Segments.Length = 0)
				osd.State.Lines.Pop()
			osd.State.LastKey := ""
			RenderOSD()
		}
		return
	}

	if (!IsOSDVisible() && osd.State.Lines.Length = 0 && osd.State.TypingBuf = "")
		ResetOSDState()

	modList := []
	if (hasCtrl && !isAltGr)
		modList.Push("Ctrl")
	if hasShift
		modList.Push("Shift")
	if (hasAlt && !isAltGr)
		modList.Push("Alt")
	if hasWin
		modList.Push("Win")

	hasMods := (modList.Length > 0)
	isSpace := (foundKey = "Space")

	if (foundVK = 0x08 && !hasMods && osd.State.TypingBuf != "") {
		osd.State.TypingBuf := SubStr(osd.State.TypingBuf, 1, StrLen(osd.State.TypingBuf) - 1)
		RenderOSD(osd.State.TypingBuf)
		ScheduleTypingTimeout()
		osd.State.LastKey := ""
		return
	}

	isTyping := (typedChar != "")

	if isSpace && (!hasMods || (modList.Length = 1 && hasShift)) && osd.State.TypingBuf != "" {
		isTyping := true
		typedChar := " "
	}

	if isTyping {
		if (osd.State.TypingBuf == "" && osd.State.Lines.Length > 0) {
			lastLine := osd.State.Lines[osd.State.Lines.Length]
			if (lastLine.IsSpecial && IsPureModifierLabel(lastLine.Last().Text)) {
				lastLine.Segments.Pop()
				if (lastLine.Segments.Length = 0)
					osd.State.Lines.RemoveAt(osd.State.Lines.Length)
			}
		}

		maxW := CurrentMaxWidth()
		candidate := osd.State.TypingBuf . typedChar
		tw := MeasureTextWidthGdip(candidate, osd.FontName, osd.FontSize, osd.FontBold, osd.FontItalic) + osd.TextPadX * 2

		if (tw > maxW || StrLen(candidate) > osd.MaxTyping) {
			if osd.WordWrap {
				WrapTypingBuffer(typedChar)
			} else {
				FlushTyping()
				osd.State.TypingBuf := typedChar
			}
		} else {
			osd.State.TypingBuf := candidate
		}
		RenderOSD(osd.State.TypingBuf)
		ScheduleTypingTimeout()
		osd.State.LastKey := ""
		return
	}

	if (foundKey = "Enter" && !hasMods && osd.State.TypingBuf != "") {
		FlushTyping()
		PushEmptyActivePlaceholder()
		RenderOSD()
		return
	}

	FlushTyping()

	if isAltGr
		modList.InsertAt(1, "AltGr")

	modOnlyLabel := ""
	for item in modList
		modOnlyLabel .= (modOnlyLabel = "" ? "" : " + ") item

	displayKey := HotkeyPlus.BeautifyKeyName(foundKey)
	if (!hasShift && RegExMatch(displayKey, "^\p{Lu}$"))
		displayKey := StrLower(displayKey)
	modList.Push(displayKey)
	label := ""
	for item in modList
		label .= (label = "" ? "" : " + ") item

	CommitSpecialKey(label, modOnlyLabel)
	RenderOSD()
}

SetupTrayMenu() {
	A_TrayMenu.Delete()
	A_TrayMenu.Add("About", ShowAbout)
	A_TrayMenu.Add("GitHub Repository", (*) => Run("https://github.com/mesutakcan/Keyboard-OSD"))
	A_TrayMenu.Add()
	A_TrayMenu.Add("Settings", (*) => ShowSettingsGui())
	A_TrayMenu.Add("Reload", (*) => Reload())
	A_TrayMenu.Add(PauseMenuItemName, TogglePause)
	A_TrayMenu.Add(HideMenuItemName, (*) => HideOSDInstant())
	A_TrayMenu.Add()
	A_TrayMenu.Add("Exit", (*) => ExitApp())
	A_TrayMenu.Default := "Settings"
}

try Hotkey(HotkeyToggleStr, (*) => TogglePause(PauseMenuItemName))
try Hotkey(HotkeyHideStr, (*) => HideOSDInstant())

KeyCapture.Init(OnKeyDown, OnKeyUp, OnChar)