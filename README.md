# Andkon Multirow Taskbar for Windows 11

Drag the top edge of the taskbar to add or remove rows. Start, Search and Task View
stay centered in their own columns. Apps wrap from left to right, with the
notification area and clock at the end. Windows still owns the pins, window
list, thumbnails, jump lists, keyboard navigation and Search results.

**Version 2 is a local Windhawk mod for x64 Windows 11.** Use the single
[andkon-multirow-taskbar.wh.cpp file](mods/andkon-multirow-taskbar.wh.cpp).
The [previous implementation](docs/legacy-v1.md) is retained for reference.
Keep it disabled when running version 2.

## Install or update

1. Install [Windhawk](https://windhawk.net/). Turn off other taskbar layout
   mods, including the original Andkon mod, Taskbar Resize and Rows Without
   Symbols and Windows 11 Taskbar Styler. Other users of the taskbar XAML
   diagnostics connection can conflict with this mod.
2. Open Windhawk's editor for a new local mod. If you already have a local
   copy of **Andkon Multirow Taskbar**, edit that copy instead.
3. Replace the entire editor contents with the [version 2 source](mods/andkon-multirow-taskbar.wh.cpp),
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
  At sign-in Windows can paint one solid row first. On a tall taskbar,
  Search and the clock can briefly appear at the top before they center.
- **Wrapping.** Pins and windows fill the first row before using the second.
  A tall bar with a single row of pins can be correct. Open more windows to
  see wrapping. Windows can shorten labels or switch to overflow when the
  bar fills.
- **Search.** With the full box visible, click anywhere inside the column
  below the resize strip, type a query, then press Enter, click a result or
  press Escape. The English prompt reads "Type here to search" where space
  permits. Compact, icon-only and hidden modes remain available. Windows can
  automatically switch to a smaller control when space runs out.
  If Windows has reduced the box to an icon on one row, you can type
  and drag up. With **Fit the Windows Search panel** on, the icon stays
  until you dismiss Search. The full column can then return. A busy bar
  can still keep the smaller control.
- **Running apps.** Active or hovered windows have a line across the button.
  Inactive windows have a shorter line. Closing the last window removes the
  line and keeps the pin. Active color follows the system accent. The
  replacement animation applies when a pinned app changes into a labeled
  running window or back.
- **Notification area.** Ordinary icons can fill the rows. Windows keeps
  control of its system buttons, overflow control and app-specific behavior.
  Showing all icons leaves the saved per-app promotion choices intact.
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

### If an icon briefly disappears while resizing

Windows can change the size of the icons when the bar fills up. Some
pinned icons can disappear briefly during the switch. On the test laptop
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
[validation notes](docs/v2-validation.md) for hardware limits and tests.

To return to the native taskbar, disable **Andkon Multirow Taskbar** in
Windhawk. If the shell is unstable, exit Windhawk or use its safe mode,
disable the mod and sign out and back in. Save your work first. If a
callback cannot be detached during a live update, the mod can retain an
inactive copy in that process until the process exits. Restart Windows
before trying that update again. Avoid starting a second Explorer shell
while the old one is exiting.

## Source and license

Version 2 adapts Shaerif's Taskbar Resize and Rows Without Symbols 0.1.35
and work by m417z and the TranslucentTB contributors. See
[third-party notices](THIRD_PARTY_NOTICES.md) and the [GPL v3 license](LICENSE).
Provided without warranty. This repository contains a local build and
does not imply Windhawk catalog approval.
