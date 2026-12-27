# User guide for the Windows 11 multirow taskbar

Drag the top edge of the taskbar to add or remove rows. Start, Search and Task View
stay centered in their own columns. Apps wrap from left to right, with the
notification area and clock at the end. Windows still owns the pins, window
list, thumbnails, jump lists, keyboard navigation and Search results.

**Version 2 was tested on x64 Windows 11.** ARM64 is untested. Use the single
[andkon-multirow-taskbar.wh.cpp file](../mods/andkon-multirow-taskbar.wh.cpp).
The [previous implementation](legacy-v1.md) is retained for reference.
Keep it disabled when running version 2.

## Install or update

1. Install [Windhawk](https://windhawk.net/). Turn off other taskbar layout
   mods, including the retired 0.1.0 mod, Taskbar Resize and Rows Without
   Symbols and Windows 11 Taskbar Styler. Other users of the taskbar XAML
   diagnostics connection can conflict with this mod.
2. Open Windhawk's editor for a new local mod. If you already have a local
   copy of **Draggable, All-in-One Multirow Taskbar & Systray for Windows 11 (v2)**, edit that copy instead.
3. Replace the entire editor contents with the [version 2 source](../mods/andkon-multirow-taskbar.wh.cpp),
   compile, exit the editor and enable the mod. There is no companion service,
   startup script or second mod to install.
4. In **Settings > Personalization > Taskbar**, choose **Search box** to
   use the full Search column. Choose left alignment and set taskbar buttons
   to **Never** combine if you want a labeled button for each window. These
   are Windows preferences. Installing the mod does not change them.
5. Move the pointer to the very top of the visible taskbar. When the resize
   cursor appears, drag up to add rows or down to remove them. This works
   above the clock too. With auto-hide, reveal the bar completely first.

## What to expect

- **Rows.** A fresh install starts with one row. By default you can drag to
  four. The last height you drag to persists across sign-ins. Changing the
  Rows setting replaces the drag selection. Change the minimum and maximum
  to restrict the range. All connected taskbars share that row count.
  At sign-in you may briefly see a black strip or a single solid row.
  On a tall taskbar, Search and the clock can appear at the top before
  they center.
- **Wrapping.** Pins and windows fill the first row before using the second.
  A tall bar with a single row of pins can be correct. Open more windows to
  see wrapping. Windows can shorten labels or switch to overflow when the
  bar fills. The **…** menu can include the window shown beside it.
  If a window seems to be missing, close the menu and open it again.
  I saw this on one row with the mod enabled and with it disabled.
- **Search.** Choose **Search box** and left alignment in Windows. Leave
  **Full-height rectangular Search box** and **Fit the Windows Search
  panel above the taskbar** enabled in Windhawk. Version 2.1.1 reserves
  the same width for the box on one to four rows, even when Windows would
  shrink it to a magnifier. The compact, icon-only and hidden preferences
  still work. Very narrow screens and unfamiliar layouts can keep native
  Search.
- **While typing.** Click the column below the resize strip and type.
  You can drag the edge with the query open, press Enter, click a result
  or press Escape. When Windows uses its icon layout underneath the box,
  widening the app list can dismiss Search. In that case the mod keeps
  the existing overflow menu until you close Search, then fills the new
  rows. During a quick drag the results edge can lag behind the bar
  and the text can briefly flicker. The query should still be there
  when you finish the drag.
- **Running apps.** Active or hovered windows have a line across the button.
  Inactive windows have a shorter line. Closing the last window removes the
  line and keeps the pin. Active color follows the system accent. The
  replacement animation applies when a pinned app changes into a labeled
  running window or back.
- **Notification area.** **Include system icons in the notification
  rows** gives network, volume and battery their own spaces next to app
  icons. Choose **Fill the rows** and use two or more rows. The controls
  remain adjacent and keep their Windows order. Each retains its own
  tooltip and right-click menu. One row uses the original Windows spacing.
  Windows keeps any existing show or hide choices. When you switch off
  **Show all notification icons** or disable the mod, Windows can record
  icons with no saved choice as hidden. They were hidden by default.
  To refresh Explorer's cached icon list, the mod briefly creates and
  deletes a uniquely named empty registry value under each affected icon
  key in `HKCU\Control Panel\NotifyIconSettings`. If cleanup fails, the
  empty value can remain. The mod does not overwrite saved choices.
  For a lasting change, turn off **Show all** and drag app icons to or
  from the overflow arrow, or use **Other system tray icons** in Settings.
  As on the native bar, pressing Escape during an icon drag can still
  move the icon on release. Dropping outside kept the order and click
  targets intact, though accessibility tools could report a wider target
  until the next drag.
- **Optional shortcuts.** Enable **Open Wi-Fi and sound panels directly**
  for mouse shortcuts to available networks and sound output in the
  shared rows. Click the battery or press **Win+A** for Quick Settings.
  A recognized Wi-Fi signal or volume icon is required. If a Windows
  update changes the result, turn off the shortcuts. See
  [tray controls and limits](system-tray.md).
- **Appearance.** Solid background, running lines, smooth launch, classic
  Search, Search panel placement and tray visibility can be switched
  independently. Disable solid background to keep the native translucent
  appearance. The settings for Separate System Tray Icons only apply if
  that optional mod is already in use.

### Changing settings with Search open

Dismiss Search before enabling the mod or changing the Search mode.
A change from icon to full box can close the panel and clear the query.
Search may keep keyboard focus while hidden. If that happens, click the
box or press **Win+S** before continuing. Text typed while the panel was
hidden may appear when it reopens.

Version 2.1 releases old notification panels when switching between one
and several rows. It also keeps a second running mark from appearing above
the line after a resize and fixes Search placement after changing row
height at fractional scaling. If the editor still floats above the box
immediately after upgrading from an affected build, save your work and
sign out and back in once to clear the old Search layout.

### If an icon briefly disappears while resizing

Windows can change icon size as the bar fills up. Most pinned images can
disappear together for a moment during the switch. On the test laptop
this also occurred with the mod disabled. To keep one size, open **Taskbar
behaviors** in Windows and look for **Show smaller app icons** or **Show
smaller taskbar buttons**. Choose **Never** for larger icons or **Always**
for smaller ones. Larger buttons reach overflow sooner. The mod leaves
this preference alone.

## Compatibility and recovery

The mod uses XAML diagnostics and Windows APIs without downloading private
debug symbols. Windows updates can still change the controls. A taskbar
whose frame and app list cannot be identified stays native. An unfamiliar
Search layout keeps its Windows positioning, which may overlap a tall bar.
SearchHost.exe positions the full Search editor. When the panel is open
from an icon, Explorer can also resize that panel as you drag. The mod
uses layout and window bounds. It does not read or record search queries.

Tested on Windows 11 build 26300.10251 with Windhawk 1.7.3 on a single
laptop panel. Multi-monitor support is experimental. See the
[2.0 validation notes](v2-validation.md) for the original checks and
[2.1 tray validation](system-tray.md#validation) for the system icons.
The [2.1.1 verification notes](v2.1.1-validation.md) cover Search,
Start, resizing and sign-in. The [2.1.2 verification notes](v2.1.2-validation.md)
cover disabling, re-enabling and recovery from delayed callbacks.
The [2.1.3 checks](v2.1.3-validation.md) cover delayed removal of the
resize grip and taskbar background when disabling the mod.

To return to the native taskbar, disable **Draggable, All-in-One Multirow Taskbar & Systray for Windows 11 (v2)** in
Windhawk. If the shell is unstable, start Windhawk in safe mode, disable
the mod, save your work and sign out and back in.

If a callback cannot be detached during an update, the affected process
can keep an inactive copy of the mod loaded until it exits. If re-enabling
has no effect, save your work and sign out and back in before retrying
the update. Avoid starting a second Explorer shell while the old one exits.

## Source and license

Version 2 adapts Shaerif's Taskbar Resize and Rows Without Symbols 0.1.35
and work by m417z and the TranslucentTB contributors. See
[third-party notices](../THIRD_PARTY_NOTICES.md) and the [GPL v3 license](../LICENSE).
Provided without warranty. This repository contains a local build and
does not imply Windhawk catalog approval.
