/*
Keyboard capture for Keyboard OSD.
Reports physical key presses, including keys blocked by other scripts.
*/
#Requires AutoHotkey v2

IsReservedVK(vk) {
	return (vk >= 1 && vk <= 7 && vk != 3)
	|| (vk >= 0x0A && vk <= 0x0B)
	|| (vk >= 0x0E && vk <= 0x0F)
	|| (vk >= 0x3A && vk <= 0x40)
	|| (vk >= 0x88 && vk <= 0x8F)
	|| (vk >= 0x97 && vk <= 0x9F)
	|| (vk >= 0xD8 && vk <= 0xDA)
	|| (vk >= 0xF6 && vk <= 0xFE)
	|| vk = 0x5E || vk = 0xE0 || vk = 0xE7 || vk = 0xE8
}

IsModifierVK(vk) {
	return (vk = 0x10 || vk = 0x11 || vk = 0x12 || vk = 0x5B || vk = 0x5C
		|| (vk >= 0xA0 && vk <= 0xA5))
}

class KeyCapture {
	static Down := Map()
	static nonTextVK := 0

	static Init(onDown, onUp, onChar) {
		this.onDown := onDown
		this.onUp := onUp
		this.onChar := onChar

		this.ih := InputHook("V L0")
		this.ih.KeyOpt("{All}", "+N")
		this.ih.MinSendLevel := 1    ; ignore keys sent by AutoHotkey scripts
		this.ih.OnKeyDown := (_, vk, sc) => this.KeyDown(vk, sc)
		this.ih.OnKeyUp := (_, vk, sc) => this.KeyUp(vk)
		this.ih.OnChar := (_, text) => this.Char(text)

		; Reports keys that produce no text, just before their KeyDown
		this.nonText := InputHook("V L0")
		this.nonText.NotifyNonText := true
		this.nonText.MinSendLevel := 1
		this.nonText.OnKeyDown := (_, vk, sc) => this.nonTextVK := vk

		this.idleTimer := () => this.OnIdle()
		maintainTimer := () => this.Maintain()

		; EVENT_SYSTEM_FOREGROUND
		callback := CallbackCreate((*) => SetTimer(maintainTimer, -1), , 7)
		DllCall("SetWinEventHook", "UInt", 3, "UInt", 3, "Ptr", 0, "Ptr", callback,
			"UInt", 0, "UInt", 0, "UInt", 0, "Ptr")

		this.Start()
	}

	static Start() {
		if A_IsPaused
			return

		; Remember keys that are already held
		this.Down.Clear()
		Loop 254 {
			vk := A_Index
			if (vk >= 0x10 && vk <= 0x12) || IsReservedVK(vk) || !this.IsHeld(vk)
				continue
			this.Down[vk] := { first: A_TickCount, last: A_TickCount, altGr: vk = 0xA5 && this.Down.Has(0xA2) }
		}

		this.ih.Start()
		this.nonText.Start()
		SetTimer(this.idleTimer, 2000)
		this.Maintain()
	}

	static Stop() {
		this.ih.Stop()
		this.nonText.Stop()
		SetTimer(this.idleTimer, 0)
	}

	static Mods() {
		d := this.Down
		return {
			shift: d.Has(0xA0) || d.Has(0xA1),
			ctrl: d.Has(0xA2) || d.Has(0xA3),
			alt: d.Has(0xA4) || d.Has(0xA5),
			win: d.Has(0x5B) || d.Has(0x5C),
			altGr: d.Has(0xA5) && d[0xA5].altGr
		}
	}

	static HasNonModifier() {
		for vk in this.Down
			if !IsModifierVK(vk)
				return true
		return false
	}

	static IsHeld(vk) => DllCall("GetAsyncKeyState", "Int", vk, "Short") & 0x8000

	static KeyDown(vk, sc) {
		Critical
		isNonText := this.nonTextVK = vk
		this.nonTextVK := 0
		if IsReservedVK(vk)
			return

		now := A_TickCount
		if this.Down.Has(vk) {    ; auto-repeat
			this.Down[vk].last := now
			return
		}

		name := this.KeyName(vk, sc)
		if (name = "")
			return

		prevMods := this.Mods()
		; AltGr sends LControl and RAlt at the same moment
		altGr := vk = 0xA5 && this.Down.Has(0xA2) && now - this.Down[0xA2].first <= 16
		this.Down[vk] := { first: now, last: now, altGr: altGr }
		this.onDown.Call(vk, name = "NumpadEnter" ? "Enter" : name, prevMods, isNonText)
	}

	; Ctrl changes what NumLock, ScrollLock and Pause send
	static KeyName(vk, sc) {
		if (vk = 0x13 && sc = 0x145)
			return "NumLock"
		if (vk = 0x03)
			return sc = 0x46 ? "ScrollLock" : "Pause"
		; Names of text keys come from the active layout, not the script's
		if (vk >= 0xBA && vk <= 0xE2) {
			char := DllCall("MapVirtualKeyEx", "UInt", vk, "UInt", 2, "Ptr", ActiveKeyboardLayout(), "UInt") & 0x7FFFFFFF
			if char
				return StrLower(Chr(char))
		}
		if (vk >= 0x30 && vk <= 0x5A)
			return GetKeyName(Format("vk{:x}", vk))
		return GetKeyName(Format("vk{:x}sc{:x}", vk, sc))
	}

	static KeyUp(vk) {
		Critical
		if !this.Down.Has(vk)
			return
		this.Down.Delete(vk)
		this.onUp.Call(vk)
	}

	static Char(text) {
		Critical
		this.onChar.Call(text)
	}

	; Picks up scripts started or reloaded without a window change
	static OnIdle() {
		if A_TimeIdleKeyboard > 500
			this.Maintain()
	}

	static Maintain() {
		Critical
		if !this.ih.InProgress
			return

		; Stay ahead of other keyboard hooks
		InstallKeybdHook(true, true)

		; Release keys whose KeyUp was missed (lock screen, UAC, admin windows)
		for vk, key in this.Down.Clone()
			if A_TickCount - key.last > 1000 && !this.IsHeld(vk)
				this.Down.Delete(vk)
	}
}
