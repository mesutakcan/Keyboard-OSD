# Keyboard OSD

[![AutoHotkey](https://img.shields.io/badge/Language-AutoHotkey_v2-green.svg)](https://www.autohotkey.com/) [![Platform](https://img.shields.io/badge/Platform-Windows-blue.svg)](https://www.microsoft.com/windows) [![License](https://img.shields.io/badge/License-GPL-blue.svg)](https://github.com/mesutakcan/Keyboard-OSD/blob/main/LICENSE) [![Version](https://img.shields.io/badge/Version-2.0-brightgreen.svg)](https://github.com/mesutakcan/Keyboard-OSD/releases)

[![GitHub stars](https://img.shields.io/github/stars/mesutakcan/Keyboard-OSD?style=social)](https://github.com/mesutakcan/Keyboard-OSD) [![GitHub forks](https://img.shields.io/github/forks/mesutakcan/Keyboard-OSD?style=social)](https://github.com/mesutakcan/Keyboard-OSD) [![GitHub issues](https://img.shields.io/github/issues/mesutakcan/Keyboard-OSD)](https://github.com/mesutakcan/Keyboard-OSD) [![Downloads](https://img.shields.io/github/downloads/mesutakcan/Keyboard-OSD/total)](https://github.com/mesutakcan/Keyboard-OSD/releases)

Keyboard OSD is a lightweight Windows utility that shows keyboard input and shortcut combinations on screen in real time. It's made for presentations, tutorials, screen recordings, and live demos where visible keystrokes help the viewer follow along.

[![Keyboard OSD demo](docs/ss_keyboard_osd.gif)](docs/ss_keyboard_osd.gif)

Keyboard OSD demo video: https://youtu.be/UvLldgMmC-Q

## Features

- Shows your typed text and shortcut combinations on screen in real time.
- Shows the keys you actually press, even when another AutoHotkey script blocks them.
- Accent keys (dead keys) work with your keyboard layout. For example, <kbd>^</kbd> then <kbd>a</kbd> shows `â`.
- Shortcuts and modifier keys (like <kbd>Ctrl+C</kbd> or <kbd>Shift</kbd>) show up as badges, clearly separated from regular typed text.
- Repeated key presses are grouped with a counter instead of piling up on screen.
- Multiple shortcuts pressed back to back can combine into a single row (e.g. <kbd>Ctrl</kbd> then <kbd>PgDn</kbd>), instead of each one taking its own line.
- Keeps a short history of recent keys, with each line fading out on its own timer.
- Optional word wrap for longer typed text, and natural backspace handling while typing.
- Pressing <kbd>Enter</kbd> while typing sends the line to history right away, instead of waiting for it to time out.
- Works with common modifiers: <kbd>Ctrl</kbd>, <kbd>Shift</kbd>, <kbd>Alt</kbd>, <kbd>Win</kbd>, and <kbd>AltGr</kbd>.
- Click-through overlay - it never gets in the way of the window you're working in.
- Automatically follows the active window to the correct monitor.
- Fully customizable from a settings window: colors, fonts, size, transparency, position, margins, padding, and timing, all with a live preview.
- Smooth fade-out animations and rounded corners on every row.
- History lines use the same font as the active line, at their own size, with their own colors and transparency.
- Pause and resume anytime with a hotkey you set yourself, or from the tray menu.
- Filter unwanted key categories or individual key combinations from the OSD.
- Configure the pause and hide-OSD hotkeys from the settings window, with quick capture and a clear button.
- Rename special keys and modifiers with custom labels, including when a renamed key is pressed with modifiers.
- Save your settings as a named profile and load a different one later, or reset everything back to defaults.
- Can be hidden by another script or application, without simulating a keypress, handy for screen recording setups.
- Compiled version is a single portable `.exe`, no separate icon files or installation needed.

## Requirements

- Windows
- For the compiled release: no AutoHotkey installation is required.
- For running from source: [AutoHotkey v2](https://www.autohotkey.com/) is required.

## Files

| File                 | Description                                                                |
| -------------------- | -------------------------------------------------------------------------- |
| `keyboard-osd.ahk`   | Main script - handles the tray menu and displays your keystrokes on screen |
| `render.ahk`         | Drawing code: turns each row into an image and puts it on screen           |
| `keyhook.ahk`        | Reads your key presses                                                     |
| `keyfilter.ahk`      | Decides which key presses count as typing and which ones get filtered out  |
| `gdip.ahk`           | Small drawing helper library used by `render.ahk`                          |
| `settings-gui.ahk`   | The settings window, with live preview                                     |
| `commonDialog.ahk`   | Windows font and color picker windows                                      |
| `GroupBox.ahk`       | Group box control used by the settings window                              |
| `hotkeyplus.ahk`     | Hotkey capture control used on the Hotkeys and Filters settings pages      |
| `settings.ini`       | Your saved settings (created automatically the first time you save)        |
| `app_icon.ico`       | Tray icon shown while the OSD is active (source version only)              |
| `app_icon_pause.ico` | Tray icon shown while the OSD is paused (source version only)              |

## Usage

### Download the compiled version

1. Open the [Releases](https://github.com/mesutakcan/Keyboard-OSD/releases) page.
2. Download the latest `.exe` file.
3. Run the executable.
4. Press keys or shortcuts to see them on screen.

> **Note:** The compiled executable has all required icons built in. You can move it anywhere without worrying about missing icon files.

### Run from source

1. Install AutoHotkey v2.
2. Download or clone this repository.
3. Run `keyboard-osd.ahk`.
4. Press keys or shortcuts to see them on screen.

The application runs in the system tray. Right-click the tray icon to open:

- `About` - show application and author information
- `GitHub Repository` - open the project page
- `Settings` - edit the OSD appearance and behavior
- `Reload` - reload the script
- `Pause OSD` - pause or resume the OSD
- `Hide OSD` - hide all visible OSD rows
- `Exit` - close the application

Double-clicking the tray icon opens Settings directly.

You can also toggle pause or hide the OSD with the hotkeys you set on the **Hotkeys** settings page.

## Settings

All options can be changed from the settings window, organized into categories in the sidebar. Changes are saved to `settings.ini` and applied after you restart the script.

### Layout

- Auto width or fixed maximum width
- Word wrap for typed text
- Maximum visible lines
- Line gap between rows
- OSD position: TopLeft, TopCenter, TopRight, BottomLeft, BottomCenter, BottomRight, Center
- Margin X / Margin Y from the screen edge

![](docs/settings_1.png)

### Appearance

- Text and background colors (Windows color picker)
- Background transparency (alpha)
- Font family, bold, italic (Windows font picker), with a separate font size box
- Horizontal and vertical padding

![](docs/settings_2.png)

### History

- History line font size (uses the same font family and weight as Appearance), with the same size box as the other pages
- History text and background colors
- History background transparency

![](docs/settings_3.png)

### Special

Controls the appearance of shortcut and modifier key badges (e.g. <kbd>Ctrl+C</kbd>, <kbd>Shift</kbd>, <kbd>Escape</kbd>, <kbd>Tab</kbd>):

- Font family, bold, italic (Windows font picker), with a separate font size box
- Border color, fill color, text color
- Badge transparency (alpha)
- Border width
- Text padding inside the badge
- Text Y nudge (fine-tune vertical text position)
- Combine multiple shortcuts pressed in a row into one badge group, with adjustable gap between them

![](docs/settings_4.png)

### Key Names

- Give a special key or modifier a custom display label (for example, show `Escape` as `Esc` or `Ctrl` as `Control`).
- A key's custom label also appears when that key is pressed with modifiers, such as `Ctrl+Esc`.
- Enable or disable custom labels, and add, remove, or clear labels from the list.
- Labels can be assigned to one special key or one modifier at a time. Typing keys and key combinations cannot be renamed.
- Key Names settings are saved with the rest of your settings and included in profiles.

![](docs/settings_5.png)

### Timing

- Display duration (ms) - how long the active line stays on screen
- Dismiss delay (ms) - how long each history line stays before fading out
- Modifier delay (ms) - how long to wait before showing a lone modifier key press

![](docs/settings_6.png)

### Filters

- Function keys (F1-F24), Numpad, English letters, digits, arrow keys, and navigation keys
- Other letters, by entering the characters to exclude
- Modifiers alone or as part of a combination
- Custom key combinations, managed with an add/remove list

![](docs/settings_7.png)

### Hotkeys

- Set the hotkey for pausing or resuming the OSD
- Set the hotkey for hiding all visible OSD rows
- Click into the box and press a key combination to capture it directly - only keyboard keys are accepted, mouse buttons are not
- Clear a hotkey to disable it - it stays disabled after saving, instead of falling back to its old value

![](docs/settings_8.png)

### Profiles

- Save your current settings as a named profile file
- Load a previously saved profile back into the form
- Reset the form to the built-in defaults

None of these apply until you click OK, so you can try a profile or reset the form and back out without losing your current setup.

## Hiding the OSD from another application

If you record your screen with a separate tool, you may want that tool to hide the OSD on its own, for example right before it starts or stops recording, without sending a fake keypress to your system.

Keyboard OSD listens for a Windows message for this. Any other script or application can send message `0x5555` to the Keyboard OSD window to hide all visible rows instantly:

```ahk
PostMessage(0x5555, 0, 0, , "Keyboard OSD")
```

This hides the OSD directly at the window level, so it works even while the OSD window is click-through and out of focus.

## Notes

- Running from source requires AutoHotkey v2; it will not work with the older AutoHotkey v1.
- The OSD automatically appears on whichever monitor your active window is on, and stays clear of the taskbar.
- Row height adjusts automatically to your chosen font, so text is never cropped or oddly spaced.
- Saving settings asks if you want to restart right away. If you choose not to, Keyboard OSD reminds you the next time you open Settings, so your saved changes are never silently left unapplied.
- Some very old or bitmap-style fonts (for example Fixedsys) cannot be drawn by this app. Settings will warn you if the font you picked can't be used.
- Typed characters follow the keyboard layout of the active window.
- Keys sent by AutoHotkey scripts, such as remaps and macros, are not shown. If <kbd>CapsLock</kbd> is remapped to <kbd>Esc</kbd>, you will see `CapsLock`.
- The compiled `.exe` has all icons built in, so it works standalone. When running from source, keep `app_icon.ico` and `app_icon_pause.ico` in the same folder as the script.

## Known issues

- **Keys typed into apps running as administrator are not shown.** Run Keyboard OSD as administrator if you need them.
- **The OSD can be partly erased after Show Desktop.** After minimizing all windows with <kbd>Win+D</kbd> and restoring them, part of the OSD may disappear.
- **Blocked keys may not show right away.** After another script starts or reloads, it can take a couple of seconds.
- **Other remapping tools may show extra keys.** Keys sent by tools other than AutoHotkey can also appear on screen.
- **AltGr may be shown unexpectedly.** Left <kbd>Ctrl</kbd> and right <kbd>Alt</kbd> pressed at the same instant are read as <kbd>AltGr</kbd>. <kbd>AltGr+Win</kbd> combinations may appear as typed text instead of a shortcut badge.
- **Some custom label characters may appear as empty boxes.** The selected font may not contain a glyph for every Unicode character. Choose a font that supports the character; common arrows such as `→` and `←` work with Segoe UI.
- **Row spacing can vary with font and padding settings.** A small active badge may leave extra space before the history rows, and text and badge history rows can have different heights.
- **When running from source, some windows may show the default AutoHotkey icon.** The compiled executable is not affected.

## Changelog

See [CHANGELOG.md](CHANGELOG.md) for what changed in each version.

## License

This project is licensed under the GPL 3.0 License. For more information, see the `LICENSE` file.

## Contributing

Contributions are welcome! If you'd like to add features, fix bugs, or improve the code, feel free to open a pull request.

## Credits

Keyboard OSD builds on a few other open-source projects:

- [CommonDialog](https://github.com/mesutakcan/CommonDialog-ahk) by Mesut Akcan - wraps the Windows font and color picker dialogs used in the settings window.
- [GroupBox](https://github.com/mesutakcan/GroupBox) by Mesut Akcan - the container control used to group settings on each page.
- [HotkeyPlus](https://github.com/mesutakcan/hotkeyplus-ahk) by Mesut Akcan - the hotkey capture control used on the Hotkeys and Filters pages.
- [AHKv2-Gdip](https://github.com/buliasz/AHKv2-Gdip) by buliasz - `gdip.ahk` is a trimmed-down copy of this library, keeping only the drawing functions Keyboard OSD needs.

## Contact

**Author**: Mesut Akcan\
**Email**: <makcan@gmail.com>\
**Blog**: [mesutakcan.blogspot.com](http://mesutakcan.blogspot.com)\
**YouTube**: [youtube.com/mesutakcan](http://youtube.com/mesutakcan)\
**GitHub**: [mesutakcan](http://github.com/mesutakcan)
