## Changelog

### Version 1.0 (2026-06-24)

- Initial release.
- Real-time keyboard input display.
- Support for shortcuts and modifier keys.
- Customizable appearance and behavior.
- Settings window with live preview.

---

### Version 1.1 (2026-06-26)

- Icons are now embedded directly into the compiled executable.
- Improved portability - the `.exe` file now works standalone without requiring external icon files.

**Fixes:**

- Fixed tray icon not displaying correctly in compiled executable.
- Fixed pause icon switching when script is paused.

---

### Version 1.2 (2026-06-28)

- OSD windows now fade out smoothly when dismissed instead of disappearing instantly.

---

### Version 1.3 (2026-07-02)

- Active line and history lines now disappear independently, each on its own timer, for more natural timing.
- Row fade-outs are smoother and no longer interrupt typing while they play.
- Typed text is now automatically finalized after a short pause, instead of waiting indefinitely.
- Row height is now calculated automatically from your chosen font, so text always fits cleanly.
- Added a pause/resume keyboard shortcut: <kbd>Ctrl+Shift+F8</kbd>.
- Settings window redesigned with a cleaner tabbed layout.
- Added fine-grained padding controls for each row (left/right, top, bottom).

**Fixes:**

- Fade animations no longer cause typing to lag or stutter.

---

### Version 1.4 (2026-07-11)

- Shortcut and modifier key presses now appear as styled badges with a rounded border, fill color, and their own transparency, making them instantly stand out from regular typed text.
- Added a new **Special** tab in the settings window to customize badge colors, border, padding, and text position, with a live preview.
- Smoother performance when pressing shortcuts frequently.

---

### Version 1.5 (2026-07-15)

- The Windows (<kbd>Win</kbd>) key can now be shown on its own as a badge, just like <kbd>Ctrl</kbd>, <kbd>Shift</kbd>, and <kbd>Alt</kbd>.
- Improved AltGr and <kbd>Shift</kbd> handling: when a key combination produces a character, that character now appears in the typed text as expected. When it doesn't produce a character, the badge shows the key combination itself (e.g. AltGr + K).
- Holding down multiple modifier keys in sequence now updates the badge smoothly to show the full combination, instead of showing a separate badge for each stage.

**Fixes:**

- A lone modifier badge (e.g. just <kbd>Shift</kbd>) no longer lingers on screen after you start typing.

---

### Version 1.6 (2026-08-26)

- Added a **Filters** settings page for excluding key categories, individual characters, modifiers, and custom key combinations.
- Added a **Hotkeys** settings page for configuring the pause/resume and hide-OSD shortcuts.
- Added a **Hide OSD** tray command and hotkey to instantly hide all visible rows.
- Added an option to keep shortcut and modifier badge styling when lines move into history.
- Settings window navigation redesigned: a category list on the left replaces the old tabs.

**Fixes:**

- Fixed occasional flickering while typing.

---

### Version 1.7 (2026-09-04)

- Hotkeys and custom key combinations are now captured with a dedicated control instead of the built-in Windows hotkey box, with a clearer display and a button to clear the current value.
- Only keyboard keys can be assigned as hotkeys or exclusion combinations - mouse buttons are no longer accepted, to keep behavior focused on keyboard input.

---

### Version 1.8 (2026-09-13)

- Rows are now drawn as images instead of native text controls, removing the small flicker that could happen while typing quickly.
- Multiple shortcuts pressed one after another can combine into a single badge row (e.g. <kbd>Ctrl</kbd> then <kbd>PgDn</kbd> shown together), with an option to turn this off and a gap size you can adjust.
- Pressing <kbd>Enter</kbd> while typing now sends the line to history immediately, instead of waiting for the display timer to run out.
- Added **Save Profile** and **Load Profile** to the settings window, so you can keep more than one setup and switch between them.
- Added **Reset to Defaults**, which resets the settings form without touching your saved file until you click OK.
- Saving settings now asks whether to restart immediately or later; if you pick later, Keyboard OSD reminds you the next time Settings is opened.
- History lines now always follow the Appearance font family and weight, only the size is set separately. This removes a font mismatch that could happen when only one of the two was changed.
- Removed the rounded-corners on/off setting - every row now always has rounded corners.
- Removed the Text Y Nudge option from Appearance and History; padding alone now positions the text correctly. It's still available under Special for fine-tuning shortcut badges.
- Default pause and hide hotkeys changed to <kbd>Ctrl+Shift+F12</kbd> and <kbd>Ctrl+Shift+F9</kbd>.
- Settings window warns you up front if a chosen font can't be drawn, instead of showing blank text later.

**Fixes:**

- Fixed a saved setting occasionally resetting the OSD position back to its default after reopening the app.
- Fixed a modifier key badge (e.g. <kbd>Ctrl</kbd>) sometimes staying on screen longer than it should when typing started right after it.

---

### Version 1.9 (2026-09-29)

- Added **Key Names**, letting you assign custom display labels to special keys and modifiers. A renamed key keeps its label in shortcuts, and the settings are saved in profiles.
- Added a font size box next to the font picker on the Appearance and Special pages, so you no longer need to open the Windows font dialog just to change the size. The History page now uses the same box.
- Double-clicking the tray icon now opens Settings directly.
- Clearing a hotkey and saving now actually disables it, instead of quietly bringing back the old value.
- Shortcut and modifier badges now keep their own size and padding instead of stretching to match the active text line, so small badge settings no longer get inflated to the plain-text row height.

**Fixes:**

- Fixed <kbd>AltGr</kbd> combinations dropping <kbd>Shift</kbd> or <kbd>Win</kbd> from the badge - AltGr+Shift+key and AltGr+Win+key now show the full combination.
- Fixed history badges sometimes appearing larger than the active badge when History and Special used very different font sizes.
- Fixed the active row occasionally jumping upward after pressing <kbd>Enter</kbd> and then holding a modifier key.
- Fixed a small gap on the right side of typed text that didn't match the gap on the left.
- Fixed the OSD appearing in the wrong spot on setups where a second monitor sits to the left of or above the main one.

---

### Version 2.0 (2026-12-12)

- Keyboard OSD now reads key presses in a new way, so quick key presses are no longer missed.
- Shortcuts blocked by other AutoHotkey scripts now appear on screen.
- Keys sent by AutoHotkey scripts, including remaps and macros, are no longer shown.
- Typed characters now follow the keyboard layout of the active window.
- Key names for punctuation keys now follow the keyboard layout of the active window.
- Accent keys (dead keys) now work. Nothing is shown for the accent key itself, then the next key shows the combined character, such as `â`.
- Pressing <kbd>Space</kbd> while holding <kbd>Shift</kbd> in the middle of typing now adds a space instead of showing a `Shift + Space` badge.
- Holding left <kbd>Ctrl</kbd> and then pressing <kbd>AltGr</kbd> now shows `Ctrl + Alt`.
- With NumLock off, number pad keys now have their own names, such as `NumpadUp`, and follow the Numpad filter.

**Fixes:**

- Fixed <kbd>Ctrl+NumLock</kbd> showing as `Ctrl + Pause`.
- Fixed <kbd>Ctrl+Pause</kbd> and <kbd>Ctrl+ScrollLock</kbd> not showing at all.
- Fixed letters like `Ğ` and `Ü` showing in capitals in shortcuts without <kbd>Shift</kbd>.
