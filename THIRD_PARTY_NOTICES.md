# Third-party notices

## Draggable, All-in-One Multirow Taskbar & Systray for Windows 11 (v2)

[Draggable, All-in-One Multirow Taskbar & Systray for Windows 11 (v2)](mods/andkon-multirow-taskbar.wh.cpp) is a
GPL-3.0 derivative. The source includes the December 2026 changes by andkon.
The [license](LICENSE) applies to the combined mod.

- **Shaerif** wrote [Taskbar Resize and Rows Without Symbols 0.1.35](https://github.com/Shaerif/windhawk-mods/blob/706be5fcc4fd17afda78769af883a168a9d5c703/mods/taskbar-resize-rows-nosymbols.wh.cpp),
  Windhawk ID `taskbar-resize-rows-nosymbols`, GPL-3.0. Its XAML diagnostics,
  taskbar layout and tray handling form the starting point for this version.
- **m417z** wrote [Always show all taskbar tray icons 1.1](https://github.com/ramensoftware/windhawk-mods/blob/main/mods/taskbar-notification-icons-show-all.wh.cpp),
  Windhawk ID `taskbar-notification-icons-show-all`, GPL-3.0. Version 2
  adapts its approach to showing ordinary notification icons.
- The XAML diagnostics code builds on m417z's [Windows 11 Taskbar Styler](https://github.com/ramensoftware/windhawk-mods/blob/main/mods/windows-11-taskbar-styler.wh.cpp)
  and [ExplorerTAP by the TranslucentTB contributors](https://github.com/TranslucentTB/TranslucentTB/tree/b8716c1207037013515a289c365918cb4aea109e/ExplorerTAP).
  The [visual tree watcher](https://github.com/TranslucentTB/TranslucentTB/blob/b8716c1207037013515a289c365918cb4aea109e/ExplorerTAP/visualtreewatcher.cpp#L32-L72)
  also informed the matching of a XAML root to its own display.
- The base credits [Taskbar height and icon size](https://github.com/ramensoftware/windhawk-mods/blob/main/mods/taskbar-icon-size.wh.cpp)
  for techniques used to request a taskbar resize.
- The timer observed during auto-hide drags also appears as the hide timer
  in m417z's [Taskbar auto-hide when maximized](https://github.com/ramensoftware/windhawk-mods/blob/main/mods/taskbar-auto-hide-when-maximized.wh.cpp#L130).
  This mod defers that check only during mouse capture on the resize strip.

Changes include recognizing each shell surface, managing its lifetime,
placing and repainting the resize edge, preserving pinned app transitions,
drawing full-width running indicators, positioning the Search launcher and
native editor, and integrating tray visibility. Version 2.1 places Windows'
own status controls in the notification rows and adds optional mouse
shortcuts for Wi-Fi and sound. Version 2.1.1 adds a full Search column
for the small launcher template and refines Search editing, Start
spacing and app layout during resizing and sign-in. Version 2.1.2 improves callback cleanup and
unloading in Explorer and SearchHost. The original
implementation is retained separately for reference.

## Earlier Andkon implementation

The [previous source](https://github.com/andkondev/draggable-multirow-taskbar-systray-windows-11/blob/main/legacy/draggable-multirow-taskbar-systray-windows-11.wh.cpp)
combines four GPL-3.0 mods by m417z. Their original references follow.

### Taskbar height and icon size

- Windhawk id: `taskbar-icon-size`
- Author: m417z
- Homepage: https://windhawk.net/mods/taskbar-icon-size
- Source: https://github.com/ramensoftware/windhawk-mods/blob/main/mods/taskbar-icon-size.wh.cpp
- License: GPL-3.0

### Multirow taskbar for Windows 11

- Windhawk id: `taskbar-multirow`
- Author: m417z
- Homepage: https://windhawk.net/mods/taskbar-multirow
- Source: https://github.com/ramensoftware/windhawk-mods/blob/main/mods/taskbar-multirow.wh.cpp
- License: GPL-3.0

### Taskbar tray icon spacing and grid

- Windhawk id: `taskbar-notification-icon-spacing`
- Author: m417z
- Homepage: https://windhawk.net/mods/taskbar-notification-icon-spacing
- Source: https://github.com/ramensoftware/windhawk-mods/blob/main/mods/taskbar-notification-icon-spacing.wh.cpp
- License: GPL-3.0

### Windows 11 Taskbar Styler

- Windhawk id: `windows-11-taskbar-styler`
- Author: m417z
- Homepage: https://windhawk.net/mods/windows-11-taskbar-styler
- Source: https://github.com/ramensoftware/windhawk-mods/blob/main/mods/windows-11-taskbar-styler.wh.cpp
- License: GPL-3.0

## Windhawk

Both versions run in Windhawk.

- Project: https://windhawk.net/
- Source: https://github.com/ramensoftware/windhawk

Thank you to m417z and the Windhawk project. The purpose of this repository is
to package a coordinated multirow taskbar and systray experience while keeping
the original Windhawk taskbar work clearly credited.
