# Draggable, All-in-One Multirow<br>Taskbar & Systray for Windows&nbsp;11&nbsp;(v2)

The Windows 10 taskbar experience, brought back to Windows 11.

**[Download v2.1.3 (ZIP)](https://github.com/andkondev/draggable-multirow-taskbar-systray-windows-11/releases/download/v2.1.3/draggable-multirow-taskbar-systray-windows-11-v2.1.3.zip)** · [Mod source](mods/andkon-multirow-taskbar.wh.cpp) · [How to install](#installation)

## Before & After

**Windows 11 (original)** · 17 of 21 buttons visible

[![One row with a Search icon and an overflow menu after the last visible app.](site/assets/screenshots/windows-11.png)](site/assets/screenshots/windows-11.png)

**Windows 11 (with mod)** · 21 of 21 buttons visible

[![Two rows with a full Search box, underlined running apps and tray icons beside the clock.](site/assets/screenshots/windows-11-with-mod.png)](site/assets/screenshots/windows-11-with-mod.png)

Same laptop, same nine windows. With two rows, PowerPoint, Paint and Device Manager move out of the **…** menu and onto the taskbar.

**[Explore the interactive comparison →](https://andkon.dev/draggable-multirow-taskbar-systray-windows-11/)**

Version 2.1.3 retries cleanup if Windows is busy when you disable the mod. The screenshots show the same layout in 2.1.1.

## What changes

- **Multiple rows** — Drag the top edge up or down. Your chosen height is saved.
- **Search** — The full Search box spans the rows, with Start and Task View centered beside it.
- **Running apps** — Underlines mark open windows. The active one uses your accent color.
- **System tray** — Wi-Fi, sound and battery share the rows with your other tray icons.

## Installation

Requires **Windows 11** and [Windhawk](https://windhawk.net/). Tested on x64. ARM64 is untested.

> [!IMPORTANT]
> **Upgrading from 0.1.0?** Disable the retired version before enabling v2. Installing v2 leaves the old copy in place.

1. Turn off other taskbar layout mods, including Taskbar Resize and Rows Without Symbols and Windows 11 Taskbar Styler.
2. Copy the entire [mod source](mods/andkon-multirow-taskbar.wh.cpp). In the ZIP, it’s the `.wh.cpp` file inside `mods`.
3. In Windhawk, create a local mod or edit your existing v2 copy. Replace everything in the editor, compile, exit the editor and enable **Draggable, All-in-One Multirow Taskbar & Systray for Windows 11 (v2)**.
4. Drag the top edge of the taskbar up to add rows. The default range is one to four rows. You can raise the limit to ten in the mod settings.

To match the screenshots, open **Settings → Personalization → Taskbar**. Choose **Search box**, **Left** alignment and **Never** combine taskbar buttons.

## Compatibility & recovery

Tested on Windows 11 build 26300.10251 with Windhawk 1.7.3 on one laptop display. Multi-monitor support is experimental and untested in this release. Windows updates can affect compatibility.

<details>
<summary>Known limitations and how to restore the original taskbar</summary>

At sign-in, the taskbar may briefly show a single row before reaching its saved height. Search and the clock can take a moment to center. If you resize while typing, some buttons may stay in overflow until you close Search.

Disable **Draggable, All-in-One Multirow Taskbar & Systray for Windows 11 (v2)** in Windhawk to restore the native taskbar. If re-enabling has no effect, save your work and sign out and back in. If Explorer is unstable, start Windhawk in safe mode, disable the mod, save your work and sign out and back in.

[Full user guide](docs/user-guide.md) · [Testing notes](docs/v2.1.3-validation.md) · [System tray details](docs/system-tray.md)

</details>

## Credits

By **andkon** · [GPLv3](LICENSE)

Shaerif used the [original mod](docs/legacy-v1.md) as a reference for an independent rewrite. Version 2 builds on [Shaerif’s work](https://github.com/Shaerif/windhawk-mods/blob/706be5fcc4fd17afda78769af883a168a9d5c703/mods/taskbar-resize-rows-nosymbols.wh.cpp), with code and techniques from m417z and the TranslucentTB contributors. [Full credits](THIRD_PARTY_NOTICES.md)

Check out my [GitHub](https://github.com/andkondev), [dev site](https://andkon.dev/), [weekly new games every Friday](https://andkon.net/), and [old Flash games archive](https://andkon.com/).
