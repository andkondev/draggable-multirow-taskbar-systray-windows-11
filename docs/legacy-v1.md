# Version 0.1.0 (retired)

> **Do not install this version.** Disable it before installing [v2](../README.md#installation). The original has known Search and compatibility issues.

Drag the top edge of the Windows 11 taskbar to resize it into multiple rows.
Taskbar buttons and ordinary notification-area icons stay in sync with the
chosen row count, giving Windows 11 a more Windows 10-style multirow taskbar
without running several separate taskbar mods at once.

![Three-row taskbar with multirow tray](../assets/screenshots/taskbar-3-row.png)

## Features

- Drag the top edge of the taskbar to switch between one or more rows.
- Span taskbar buttons across multiple rows.
- Wrap ordinary notification-area icons across matching rows.
- Keep Wi-Fi, sound, battery, clock, overflow, and the native one-row fallback
  behavior separate from the ordinary tray-icon grid.
- Start at the native one-row height and retain the original notification
  area until the taskbar is resized.
- Include Windows 10-style running indicators and compact Start/Search/Task View
  hover behavior as part of the integrated setup.
- Use fixed defaults and resize by dragging the taskbar edge.
- Leave the auto-hide reveal strip accessible while the taskbar is hidden.
  Windows remains responsible for the auto-hide preference.

## Status

This is the historical version. Keep it disabled while using the
[version 2 implementation](../README.md). The original source is
[available for reference](../legacy/draggable-multirow-taskbar-systray-windows-11.wh.cpp).

## Notes and limitations

- The full Windows Search box can make the Search flyout overlap the taskbar on
  multirow layouts. The Search icon and Search icon-and-label modes behave
  better.
- Hidden tray icons are still controlled by Windows in Settings >
  Personalization > Taskbar > Other system tray icons.
- Disabling and re-enabling the mod can briefly flash while Explorer and
  Windhawk reload taskbar components.

![Full Search box overlap limitation](../assets/screenshots/search-box-overlap.png)

## No warranty

This mod is provided as-is, without warranty of any kind. It modifies Windows
Explorer and taskbar behavior through Windhawk hooks, so use it at your own
risk. Windows updates, Windhawk updates, Explorer changes, or taskbar-related
system changes may break behavior.

## Credits and license

This project is licensed under GPL-3.0.

This mod builds on four of m417z's Windhawk taskbar projects.

- Taskbar height and icon size
- Multirow taskbar for Windows 11
- Taskbar tray icon spacing and grid
- Windows 11 Taskbar Styler

Thank you to m417z and the Windhawk project for the original mods and the
platform that makes this kind of taskbar customization possible.

See [THIRD_PARTY_NOTICES.md](../THIRD_PARTY_NOTICES.md) for attribution details.
