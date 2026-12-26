# Windows 10-style notification rows

In 2.1 the network, volume and power controls occupy the same rows and columns
as ordinary icons when the taskbar is two or more rows high. Their original
controls remain live. With nine ordinary icons, the three-row layout looks
like this on the test laptop.

| Row | First column | Second | Third | Fourth |
| --- | --- | --- | --- | --- |
| Top | App 1 | App 2 | App 3 | App 4 |
| Middle | App 5 | App 6 | App 7 | App 8 |
| Bottom | App 9 | Network | Sound | Power |

This is an example with no battery text and no other status indicators. The
width and breaks depend on the available icons. The clock, notifications and
Show desktop stay to the right. A wider power readout can take an extra
column. A row can end early to keep the three controls together.

[Mouse and keyboard](system-tray.md#using-system-controls) ·
[Microphone and other icons](system-tray.md#what-else-can-appear) ·
[Validation](system-tray.md#validation) ·
[Limits](system-tray.md#remaining-limits)

## Using the tray

Choose **Fill the rows** and **Include system icons in the notification
rows**. **Show all notification icons** is independent. The one-row layout
retains Windows spacing. On taller bars, switch off **Include system icons**
to restore a separate, centered Quick Settings button. **Show all** overrides
the visible selection while it is on. Turn it off to use the individual
choices in Windows Settings. Windows controls the battery percentage.
If an icon has no saved choice, Windows can record it as hidden when you
switch off **Show all** or disable the mod. The icon was already hidden
by default.

### Moving app icons

Drag an app icon to the left or right edge of another icon. The insertion
mark shows where it will land. If you want to keep the original position,
move off the taskbar before releasing the mouse. In tests, pressing
**Esc** and releasing over a new position still moved the icon. These
instructions apply to app icons. The three system controls stay together.

For a lasting change, turn off **Show all** and drag the icon to the arrow
or use **Other system tray icons** in Windows Settings. Drag it from the
overflow menu onto the bar to bring it back. With **Show all** on, hiding
an icon this way can last only until the app restarts or the tray refreshes.

### Using system controls

The Windows icons still update, expose their own tooltips and have their own
right-click menus. The shortcut code uses visible icon glyphs. It doesn't need
account names, Wi-Fi network names or audio endpoint names. The three system
icons stay adjacent in Windows order. They cannot individually be dragged
between applications, moved to the overflow menu or hidden by this
setting. Ordinary notification icons still belong to the apps and Windows.

| Action | Default | With **Open Wi-Fi and sound panels directly** |
| --- | --- | --- |
| Click a recognized Wi-Fi signal | Quick Settings | Available networks |
| Click a recognized volume or mute icon | Quick Settings | Sound output |
| Click the battery or an unfamiliar network icon | Quick Settings | Quick Settings |
| Right-click any of the three | Its own Windows menu | Same |
| **Win+B**, arrows, Enter or Space | Native keyboard behavior | Same |
| **Win+A** | Quick Settings | Same |

These shortcuts apply to the shared layout on two or more rows. A single
row keeps Windows click handling. Only an unmodified left mouse click
that starts and ends on the same recognized icon can take a shortcut. When the panel is already active,
Windows handles the click. To switch between two panels, dismiss the first
and click the next icon. There is no separate Windows 10 battery popup in
this mod. Right-click power to reach the battery settings.

The optional shortcuts start disabled for new installations. They depend on
the current [Windows icon glyphs](https://learn.microsoft.com/en-us/windows/apps/design/style/segoe-fluent-icons-font)
and two Windows URI handlers, `ms-availablenetworks:` and
`ms-controlcenter:volume`. The mod recognizes the four Wi-Fi signal levels.
Ethernet and disconnected states keep the Windows action. No simulated input is used by the mod.
An absent registration or an immediate shell launch failure leaves the
click with Windows. A handler that accepts a request and fails later is
undetectable here. If an update changes what opens, switch off the shortcuts.
See [ShellExecuteEx](https://learn.microsoft.com/en-us/windows/win32/api/shellapi/nf-shellapi-shellexecuteexw)
and [launch flags](https://learn.microsoft.com/en-us/windows/win32/api/shellapi/ns-shellapi-shellexecuteinfow).
Microsoft documents [Settings links](https://learn.microsoft.com/en-us/windows/apps/develop/launch/launch-settings)
for power and sound. These take the user to the Settings app.

## What else can appear

The Windows 10 reference shows an active microphone among ordinary icons
and a bottom row containing removable hardware, a VPN app, wireless signal
and sound. Their similar appearance hides different types of controls in
Windows 11.

- **Applications and utilities.** VPN clients, security tools, sync apps and
  utilities can own notification icons. [Safely Remove Hardware](https://support.microsoft.com/en-gb/windows/hardware/safely-remove-hardware-in-windows)
  can appear when an ejectable device is connected. Keep its menu intact.
  A separate app icon is different from the [Windows VPN shield on the network icon](https://blogs.windows.com/windows-insider/2023/03/08/announcing-windows-11-insider-preview-build-23403/).
- **Network, volume and power.** Windows groups these into
  [Quick Settings](https://support.microsoft.com/en-us/windows/experience/personalization/customize-the-taskbar-in-windows).
  Network type, power state, audio endpoint, charge status and percentage
  can affect their appearance. A machine with no battery can have only two
  controls.
- **Privacy indicators.** Windows can show [microphone and camera use](https://support.microsoft.com/en-us/windows/privacy/windows-camera-microphone-and-privacy)
  and [location use](https://support.microsoft.com/en-us/windows/privacy/windows-location-service-and-privacy).
  An indicator can appear, combine with another or disappear. Windows
  retains responsibility for warning users, naming apps and presenting
  privacy controls. This mod never synthesizes or hides a privacy signal.
- **Other system controls.** The input language or IME, touch keyboard,
  virtual touchpad, pen tools and emoji controls depend on hardware and
  settings. Capabilities such as [Studio Effects](https://support.microsoft.com/en-us/windows/ai/ai-features/windows-studio-effects),
  casting and [Recall](https://support.microsoft.com/en-gb/windows/privacy/privacy-and-control-over-your-recall-experience)
  can produce other indicators on supported systems. The exact set and
  internal grouping vary.

## Why keep native controls

The [notification area API](https://learn.microsoft.com/en-us/windows/win32/shell/notification-area)
lets an application [manage its own icons](https://learn.microsoft.com/en-us/windows/win32/api/shellapi/nf-shellapi-shell_notifyiconw).
It does not turn Windows' Quick Settings children into draggable application
icons. Mirroring them would introduce a second status model that could
disagree with Windows on networks, audio, battery or privacy.

[OmniButton Customizer](https://windhawk.net/mods/omnibutton-customizer)
rearranges the elements within their Windows button.
[Separate System Tray Icons](https://windhawk.net/mods/separate-system-tray-icons)
takes a larger approach with replacement controls and its own actions.
[Taskbar tray system icon tweaks](https://windhawk.net/mods/taskbar-tray-system-icon-tweaks)
illustrates the variety of optional system controls. These were references.
No additional mod is required. Avoid stacking mods that change the same
controls. The pre-existing layout options for Separate System Tray Icons
apply only when its separate buttons are present.

On the test build the native group contains individual focusable IconView
controls. Version 2.1 uses the existing XAML connection in Explorer. It
positions the containing group as an unbroken part of the same grid as the
apps, with a separate hover area for each member. It keeps system stacks in
their native order and measures the current contents. This preserves
Windows event routing, [keyboard access](https://support.microsoft.com/en-us/accessibility/windows/navigate-and-explore-the-windows-taskbar),
localized tooltips and right-click menus. It does not inject into ShellHost
or require private symbol downloads.

The group must have two or three visible, interactive icons. High contrast,
right-to-left layout, an unfamiliar structure or a conflict on a slot can
disable the shared layout. The existing notification layout handles those
cases. Turn off the integration if a later update changes the controls.

## Validation

The reference machine is a Windows 11 x64 laptop on 26300.10251 with
Windhawk 1.7.3. It has 17 pins and nine ordinary notification icons after
sign-in. The normal screen setting is 1920 by 1080 at 125%. Its three
48-unit rows occupy 180 pixels. The tests use a bottom, left-aligned
taskbar and the Windows Search box preference.

| To check | See |
| --- | --- |
| Sign-in, CPU and memory | [Restarts](system-tray.md#restarts-and-first-paint) and [resource use](system-tray.md#resource-use) |
| Tray layout and clicks | [Input](system-tray.md#layout-and-input), [moving icons](system-tray.md#dragging-and-switching) and [live updates](system-tray.md#live-changes-to-a-notification-icon) |
| Search | [Fix](system-tray.md#search-fix) and [measurements](system-tray.md#search-and-upgrades) |
| Wrapping and overflow | [Resizing](system-tray.md#resizing-and-wrapping), [missing windows](system-tray.md#a-missing-entry-on-first-opening) and [focus](system-tray.md#resizing-with-a-window-in-the-foreground) |
| Appearance | [Blink during resizing](system-tray.md#how-much-of-the-taskbar-blinks), [underlines](system-tray.md#underlines-after-shrinking-the-taskbar), [double marks](system-tray.md#native-dots-returning-above-running-lines) and [alerts](system-tray.md#reloading-during-an-alert) |

### Repeat the checks

1. Run the [geometry suite](../tests/layout.cpp) with the
   [build commands](v2-validation.md#layout-arithmetic). It compares 45,000
   tray layouts against an independent calculation of the minimum width
   that preserves keyboard order. It also checks all row heights from
   24 to 200 at 100%, 125%, 150%, 175% and 200% scaling, including a
   one-pixel-short surface and a pending shrink.
2. In Developer PowerShell for Visual Studio, run the [live grid simulation](../tests/Test-TrayGrid.ps1).
   The script compiles the mod’s own column update method against stand-ins
   for the XAML controls. It checks the decisions for 1–32 columns,
   including an identical repeat of each call. The loops make 65,536
   checks with repeats and cover 12 fallback conditions in two ways.
   Some starting states are identical. It simulates a panel reappearing
   with old settings. It cannot cause a real XAML panel replacement,
   run a deferred rebuild or prove object lifetimes. Use `-Compiler`
   with a path to `clang++.exe` to check with Clang.
3. In the same shell, run the [button indicator test](../tests/Test-ButtonIndicators.ps1).
   It uses the mod’s actual checks for a recycled button, retry logic and
   decisions to return painting to Windows. It tries all 4,096 combinations
   of 12 conditions with a panel that reports it is unloaded. Only the intact, visible
   arrangement should pass. It also tests the ordinary path, a late
   child, a busy button, unknown states, attention requests, high
   contrast and failure to read that setting. It runs the mod's clip
   code against a model that retains the last insets after a clip is
   removed. It checks repeated use, a competing clip, an existing binding,
   a counter wrap and reuse after 65,535 other masks. These objects are
   stand-ins. Finding the shell's parts, attaching event handlers and
   rendering real pixels still require Windows tests.
4. Run the [tray lifetime test](../tests/Test-TrayLifetime.ps1). It checks
   the mod's tracking and release decisions over 512 simulated tray changes,
   including an expired control, a replacement at the same address and a
   final cleanup with work pending. The live measurements below check what
   happened to the controls inside Explorer.
5. Run the [offline scenarios](../tests/Test-TrayScenarios.ps1). The 28
   cases include a battery-free layout, a percentage readout, an extra
   status icon, misplaced controls, empty rows before apps, overflow
   placement and an editor floating above its column.
6. With all menus closed, run the [read-only checker](../tests/Test-TaskbarLayout.ps1)
   in Windows PowerShell. Choose a height with a full Search box for
   the last check and click inside it within 15 seconds. Leave it open
   with the input focused. Change the counts for a different machine.

```powershell
.\tests\Test-TrayGrid.ps1
.\tests\Test-ButtonIndicators.ps1
.\tests\Test-TrayLifetime.ps1
.\tests\Test-TrayScenarios.ps1
.\tests\Test-TaskbarLayout.ps1 -ExpectedRows 3 -IntegratedTray -ExpectedStatusIcons 3
.\tests\Test-TaskbarLayout.ps1 -ExpectedRows 3 -IntegratedTray -CheckSearch -Verbose
```

The checker reads UI Automation bounds, control types, focus and IDs.
It doesn't log queries, window titles, SSIDs or audio devices. A hidden
Search window can still be in the foreground, so the live check also
requires the panel to be visible. For an offline check, supply a
`-Snapshot` of the button positions and a `-SearchSnapshot` of the open
panel. Both contain arrays of objects with `Class`, `Id`, `X`, `Y`, `W`
and `H` in physical pixels. Include a Boolean `Focus` for the editor.
The panel check expects the full-height box, a `SearchTextBox` and the
matching WebView2 results surface on this version of Windows. It checks
vertical centering, horizontal alignment, focus and clearance above the
taskbar. It cannot check a screen reader or detect a blank drawing inside
an otherwise correct button.

### Regression cases

- Drag repeatedly through one, two, three and four rows. Reverse the
  direction while holding the mouse down. Check that each status icon stays
  visible during the change. On a settled single row, measure the original
  Windows spacing again.
- Fill the last column with ordinary icons and system controls. Pick up
  one of the ordinary icons, move it across a row break and drop it. The
  temporary arrow may add a column. The drag should continue. Drag back,
  verify the order and click the icon. With **Show all** off, drag an
  icon to the arrow, open the menu, then drag the same icon back out.
- Open the tooltips and context menus near both ends of each of the three
  system controls. Check the hover highlight during a slow sweep and on
  leaving. Click into a panel, move out of the taskbar, dismiss the panel,
  then press **Win+A**. The whole Quick Settings group should light up.
  Repeat while moving away immediately after clicking.
- Toggle the direct shortcuts. With each supported icon, press the mouse
  down on one and release it over another. That gesture should never
  start a shortcut. Check Enter, Space and the directional keys as well.
- Open Search repeatedly without changing the process. Try three rows at
  row heights of 48, 45, 49 and 48, including both an empty and a typed
  query each time. On this screen the normal 180-pixel bar puts the
  40-pixel-high editor at Y=970. At height 45 the bar is 169 pixels tall
  and the editor should be centered to within one pixel.
- Enable the battery percentage, touch keyboard and emoji controls where
  available. Add and remove notification icons. Check that row widths
  change and each icon remains usable. Restore the original settings.
- Save work and sign in at one and three rows. Watch the whole bottom
  edge from the first solid row. Check the full bar again after apps have
  finished starting. Look for Explorer errors and any Windhawk alert.
  Also test turning the mod off and back on with the pointer over a status
  control. Use [the recovery instructions](user-guide.md#compatibility-and-recovery)
  if a problem appears.

### Search fix

The width and height of the launcher can be correct even when the actual
editor is displaced. At 125% a custom height of 45 produced a requested
43.6-unit inset. Windows returned 43.599998474. Comparing the two values
exactly made the previous code leave the inset behind. Reopening Search
could add it again. One test moved the editor 171 pixels above its target
and reduced the results area by 342 pixels.

Version 2.1 tolerates less than 0.01 units of rounding in each component.
It also avoids layering insets over nonzero starting margins. It can't
identify which program wrote an existing margin. If upgrading from an
affected build with a displaced editor, sign out once after saving work.
The English prompt now uses the unbound launcher label when it reads
“Search”. Turning off Classic Search restores the native label. Windows
keeps its own editor and the button’s original accessible name.

### What the laptop showed

I tested the x64 build of the [single mod](../mods/andkon-multirow-taskbar.wh.cpp)
on 25–26 December 2026 UTC. Its SHA-256 with LF line endings was
`afb21cb6da83edd7de46d2561ce180df528d8771fff718eb1457215e18bc903e`.
The DLL on this laptop had SHA-256
`92a4d591653a5ffd289cd0d9ab58fef368e0cc83f8eb29961153552eb19bd487`.
A new compilation can produce a different DLL. The tests checked the installed
source and library, the loaded modules in Explorer and SearchHost, the
active settings and Windows application events. A temporary guard watched
for an unplanned shell exit or sustained hang. Test tools and the sign-in
recorder are separate from the mod.

This report separates three stages of the 2.1 tests. The filenames in
the private measurements archive use the following suffixes.

| Suffix | Which build | What to look for |
| --- | --- | --- |
| `rcbd` | Early 2.1, source `9ab6172b15db`, DLL `5f7891e5b2e1` | Original drag and overflow tests, before some indicator fixes |
| `rcbf` | RC6, source `1a5aee04c818`, DLL `231d25fbaa3c` | Longer comparison with 2.0 and diagnosis of memory growth |
| `rcbg` | Release, hashes above | Live upgrade, tray panel cleanup, motion, input and Search |
| `t27a` | Release | First paint after automatic sign-in |

The change after RC6 releases diagnostic references to the old tray
panel after changing between one row and several. It leaves the button
drawing and Search code unchanged. The sections below identify earlier
test results separately. The cleanup comparison used both builds on
the same running desktop. An observation of Windows with the mod
disabled is labeled as such even when its filename contains a build suffix.

#### Layout and input

With integration off, the first ordinary icon began at X=1572 and the
system group sat on the middle row. With integration on, the first icon
began at 1647. This reduced the width from that icon to the screen edge
from 348 to 273 pixels, **75 pixels saved per row**. The clock stayed at
the right. Each system control occupied 40 by 60 pixels on the bottom row.
At one row the original widths were 30, 30 and 35.

The checks below are from the earlier 2.1 tray build (`rcbd`).
On the release I repeated the center-click test, hover, focus,
individual context menus and the switch between integrated and
separate layout after a three-row restart. The .NET point lookup still
returned the taskbar for the status cells. Mouse clicks reached their
intended panels and keyboard focus moved to each named icon.

- I tested the middle and both horizontal ends of the three controls.
  All nine right clicks opened the corresponding network, audio or power
  menu. All nine hovers produced a tooltip that disappeared on leaving.
  The test counted popup windows without recording the tooltip text.
- The default left click opened Quick Settings from each control.
  With the direct option on, all nine click locations opened the expected
  panel. The test matched the Wi-Fi and sound headings and checked for a
  foreground Windows panel, then verified that it closed. A second click
  after opening closed the panel. Clicking the other control also closed
  it. Dragging from network to sound or back launched neither.
- A sweep over the controls, followed by a click and dismissal on each,
  recorded 416 brightness samples. None lit more than one cell. Moving
  away immediately or waiting 700 ms, dismissing and pressing **Win+A**
  lit the whole group correctly.
- **Win+B** and Right traversed the nine apps, network, sound, power and
  clock. Left traversed the three controls in reverse. Each received focus
  and had an accessible name. Enter and Space on each and two **Win+A**
  checks opened Quick Settings.
- The .NET UI Automation point lookup returned the desktop or the whole
  taskbar during the hover checks. It returned the parent taskbar at
  all six points before, during and after unloading. I repeated this
  with a per-monitor DPI-aware native UI Automation client. Across all
  18 checks, the client found the correct control directly or one level
  above the image it hit. All six controls could also be found in the
  accessibility tree. The two clients are different and the result
  doesn't establish the reason for their disagreement. A screen reader
  and voice control remain untested.
- The first exact-position comparison failed for Search. At 125% UI
  Automation put its left edge at X=72 before the scaling test and 71
  upon returning from 150%. Reloading the mod returned it to 72. Its size stayed 275
  by 180. All five other centers matched. A second unload and reload
  passed the original exact comparison at all six centers, and all 18
  additional native accessibility checks passed. Both runs are saved.
- Changing the battery percentage, touch keyboard and emoji settings and
  adding or removing icons gave 16 valid layouts. The power control grew
  to 77 pixels with percentage enabled. The all-icons switch gave nine
  ordinary icons, then eight plus a chevron, then nine again. Adding six
  temporary icons brought the total to 15. Removing them restored nine.
  All 34 original per-icon visibility choices matched afterwards.
- After switching between one and two rows, six clicks released 397–439 ms
  after the drag reached the clock, sound or a temporary app icon. The
  app confirmed delivery. The two Windows surfaces opened and closed.
- Nine more snapshots passed across dark and light taskbar themes, a
  temporary 1600 by 900 mode at 100%, and 1920 by 1080 at 125% and 150%.
  At 150% the three status cells measured 48 by 72 pixels and the full
  bar measured 216. A real temporary arrow (`SystemTray.AccentText`)
  joined the rows during the display test and disappeared after Settings
  closed. This demonstrates a transient indicator. It doesn't establish
  how a live microphone or combined privacy button will behave.

#### Dragging and switching

A full tray exposed a bug in an earlier test build. Picking up an icon
can bring up the overflow arrow and require another column. Replacing
the panel while Explorer was tracking the pointer lost the drag. The
final version adjusts the live grid in place. It checks the actual column
count again if Windows recreates that panel from an older template.

The initial series used the earlier 2.1 test build. I tested with nine existing app icons and up to six temporary ones. Only
the temporary icons were dragged. The tests checked the order of the
original nine, the identity of each temporary icon and the three system
controls. At the following sizes the arrow needed a new column.

| Rows | App icons | System controls | Columns before and during pickup |
| --- | --- | --- | --- |
| 2 | 15 | 3 | 9 to 10 |
| 3 | 12 | 3 | 4 to 5 |
| 3 | 15 | 3 | 6 to 7 |
| 4 | 13 | 3 | 4 to 5 |

All four cases passed three round trips. A four-row test also moved an icon
across a row break and back. Twenty more quick drags on a full three-row
tray kept the same Explorer process. Its handle count was 5,101 before
the first move and 5,096 after the last. This is a short check for growth.
It cannot rule out a leak during longer use.

The test app removed all six icons while the mouse button was still down.
The other nine kept their order. A separate run added and removed six
icons ten times and passed 22 layout checks. The same nine icons and
three system controls were present throughout the 970 recorded samples.
I unloaded and reloaded the mod with all six temporary icons present.
Windows returned to one row and restored all three on reload, including
the order of the temporary icons. A subsequent drag and return worked.
The 65,536 simulated layout sequences also covered replacement of the
live grid. Both MSVC and Clang passed all cases and 24 additional
fallback checks. The test caught deliberate changes that ignored a
recreated grid, accepted an unrelated panel or rebuilt a grid that
needed one more column. I did not force Windows to recreate the panel
during a live drag.

I also tested dragging an ordinary icon onto the overflow arrow and back.
With **Show all** off, the item appeared inside the menu, returned to the
bar and received a click. A separate click on a hidden icon reached the
right item. With **Show all** on, dropping on the temporary arrow still
moved the icon to the menu. Its saved visible choice stayed set. Returning
the icon manually, restarting the app or switching **Show all** off and
on brought it back. The relative order of the other app icons held.

The 34 original notification area choices matched the baseline. In
Windows Settings I turned on one of six hidden test icons. With the mod
enabled I saw all six and only the selected one was flagged as visible.
After unloading, only that one appeared. I turned it off again in
Settings and verified all six returned to overflow.

There is a distinction between a missing value and a saved setting.
Stock Windows left six unset entries alone when the test app registered
and removed its icons. With Show all on, the same six were visible and
still unset. Turning off Show all or unloading while the icons were
present changed all six to 0. They then behaved as hidden in either
case. Explicit 0 and 1 choices were preserved. The mod does not try to
delete newly written zeros because doing so could erase a choice made
in Settings at the same time.

I repeated two interrupted drags with the mod loaded at three rows, at
one row and with it fully unloaded. The results agreed.

- With **Esc** pressed and released during a drag, releasing the mouse
  over a new slot still moved the test icon. The key was down while
  Explorer had focus in both one-row tests.
- Releasing over an empty part of the desktop preserved the order.
  Windows UI Automation still reported an oversized app button nine
  seconds later, including after clicking two icons. At three rows it
  measured 312 by 180 pixels in place of 40 by 60. Stock Windows
  reported 747 by 60. The image hit tests were correct and the app
  confirmed which two icons received the clicks. A successful drag
  restored normal button bounds in all three cases. Tools using the
  reported rectangle could highlight the wrong area. I have not tested
  a screen reader or voice control.

The drag series covered 76 gestures in 18 runs and 8,541 screen samples.
It included 66 normal moves with the mod on, four interrupted drops and
one removal mid-drag. Five more gestures were controls with the mod
unloaded. Each run kept its original Explorer process. The scripted
checks found no lost app icons, collisions with system controls, blackouts
or bottom gaps in these samples. Sampling can miss a single display frame.
The test app acknowledged all 23 expected clicks.

In `reorderrcbd.csv` in the measurements archive, each digit of an order
is a temporary icon number. `dragType` 0 means a normal drop, 1 means Esc
before releasing, 2 means releasing outside and 3 means the app removed
its icons. The `samples` field counts each recording on the first row of
its group. `reportedOversizedMs` is the time since release at the last
check that found an enlarged rectangle. It is a lower bound.


I then repeated 49 gestures in eight runs on RC6 with the
same nine ordinary icons. I moved temporary icons on one to four rows,
including across a row break. All 48 moves landed as intended. During the
last type of test the app removed the icons mid-drag. The seven remaining
click checks reached the expected icons. None of 4,261 samples showed
a missing regular icon, an overlap with a system control, a blackout
or a bottom gap.

The default 205-pixel still image cut off the top of a four-row bar.
Both four-row checks used the same nine icons from the last three-row
image to search the full 264-pixel recordings. All nine were present
in all 865 samples at four rows. See `reorderrcbf.csv` for the later
series.

#### Moving an icon as the taskbar changes height

I alternated one and three rows with three temporary icons. One run
acted 35–336 ms after the test first saw each new height. The other
waited about three seconds. Between them I completed 16 moves and
four cancellations by releasing over the desktop. I also removed the
test icons just after shrinking and added them back after expanding.

The order was correct after every move and unchanged after each
cancellation. The canceled icon's accessibility bounds were too wide
in all four cases, including after clicking it and its neighbor. Its
20 × 20 image was still at its original center. The original program
confirmed all ten clicks by icon number. Completing another drag
restored the expected 40 × 60 bounds. I checked all nine ordinary
icons and three system controls across 3,418 samples. They stayed
visible and separate. I found no bottom gap or blackout.

I excluded two incomplete runs from these totals. One stopped at
the enlarged rectangle. The next used a test program that confirmed
a click without recording which icon received it. I switched to the
version that records both. All nine existing icons were visible in
both partial recordings. In one frame the screen showed three rows
while the taskbar window still reported two. The next reading agreed
43 ms later. The icon and clock centers were identical in the two
frames, and the area below them was fully painted.

#### Restarts and first paint

I restarted the laptop once at one row and once at three rows on the
release. Both sign-ins completed automatically. The recorder sampled
the bottom 264 pixels for about 62 seconds starting with Explorer.
The welcome screen and desktop can appear before Windows puts a
taskbar on screen. The times below start with the first solid row.

| Saved height | Full height | Start visible | Network, sound and battery at final row | Samples from Start |
| --- | ---: | ---: | ---: | ---: |
| 1 row | 0 ms | 0 ms | 0 ms | 1,215 |
| 3 rows | 52 ms | 344 ms | 730 ms | 1,198 |

In both runs I saw no gap below the bar or wallpaper through its
background after the first solid row. After reaching the saved height,
the bar stayed at that height. The three-row recording shows the Search field, icons and clock at
the top 285 ms after the first solid row. Search and the clock were
centered at the next sample, 59 ms later. The system icons moved
down again as apps loaded. Start was present in every subsequent sample.
I saw no new shell failures in the application log and no Windhawk alert.
Explorer and SearchHost both loaded the checked DLL.

I opened Search after each restart. Escape hid the panel and the
underlying desktop received the hit tests. With a hidden window as the
previous foreground app, Windows still reported SearchHost in the
foreground. I repeated the action from a visible test window to check
whether focus would return to that window. It did both times.

I stopped at one release restart per height and omitted the additional
idle runs. The recordings establish the behavior of those sign-ins.
They cannot rule out an intermittent failure or a missed display frame.
The first contact sheet check rejected the new run name. I corrected
the filename pattern and processed the original recording.

#### Resizing on the release

I dragged through 1 → 2 → 3 → 2 → 1 five times with 12 running windows
and five times with 24. All 40 changes kept mouse capture and reached
the intended height. The 17 pins and the visible windows gave 1,230
button positions. All matched the screen images. Across 3,882 samples
I saw no loss of Start, black band, bottom gap, missing ordinary tray
icon or clash with a system icon. The longest sampling interval was
61 ms. Three samples showed a shorter bar before Windows reported
the smaller height. The next reading agreed within 34 ms.

On this laptop, **When taskbar is full** changes icon size when the
layout crosses a threshold. With 12 windows that happened between
one and two rows. With 24 it happened between two and three. I saw
a brief blink in both directions every time Windows crossed those
thresholds, on 20 of 40 drags. It lasted 70–180 ms. Of 3,847 samples
from mouse-down onward, 67 showed just three recognizable pin images
and no test window images. All 17 pins were detectable in the other
3,780 samples. All 3,284 readings after the images settled had the
expected icon counts.

I repeated the same 20 drags with 24 windows for each of the two
fixed sizes. In Windows' **Show smaller taskbar buttons** setting,
**Never** kept the icons large and **Always** kept them small. That
choice matters if the blink bothers you.

| 24 open windows and 17 pins | Test drags | Pin blinks seen | Other visible buttons at one / two / three rows |
| --- | ---: | ---: | --- |
| When taskbar is full | 20 | 10 | 4 / 21 / 24 |
| Never | 20 | 0 | 1 group / 16 / 24 |
| Always | 20 | 0 | 4 / 21 / 24 |

All 1,315 settled positions in the two fixed-size runs matched.
All 17 pins were present in all 3,793 samples from mouse-down onward.
Window icons can still move through an intermediate layout. I found
no lost mouse capture, missing Start button or wallpaper gap in the
3,827 screen samples. The laptop was returned to **When taskbar is full**
and I checked that choice in Settings.

The initial large-icon image check stopped at the single grouped
button and flagged the last window on the two-row layout. Windows
identifies the group by app ID and shows the app's generic icon.
There's a six-pixel offset beside the overflow divider. The second
check used a group image from an independent 2.0 recording and the
measured divider geometry. It retained the same three-pixel tolerance
and correlation threshold for all images. The gallery shows the
individual runs. The extended speed chart uses the earlier RC6 data.

#### Resizing and wrapping

The next four sections cover the extended series on RC6, before the
final tray cleanup change. The following release checks are separate.

I recorded 200 drags on RC6. Each of ten runs did five
cycles through one, two, three, two and one row. Eight runs are the
2.1 timed trials below. One had only the pins and one used a slower
drag with 12 extra windows. Each gesture reached the requested size and
retained mouse capture at all 12 sampled points in the gesture.
I compared 5,800 settled button positions with the taskbar image and
checked the height, saved row count, app bounds and tray layout.

The bottom of the screen was sampled 19,381 times. The longest interval
was 68 ms. In these samples I saw no gap below the bar, loss of Start,
blackout or new Explorer process. The nine ordinary tray icon images
remained detectable. The checks looked for missing or misplaced network,
volume, battery and date images as well. A single display refresh can
fall between samples.

In 21 samples during a shrink, the bar looked shorter before Windows
reported the change. The next reading agreed in at most 51 ms. Three
samples during growth showed the taller bar early. The next image
was identical in each case and the height reading caught up in
28–32 ms. The measurements retain the original readings.

I also checked direct jumps including one to four rows, four back to
one and ten consecutive round trips between two and three. With 24
test windows I checked 75 layouts, including snapshots after a further
1.59 seconds in the repeated and jump tests. The 46 drags while the
windows were open all reached their target. One extra drag returned
the empty test desktop to one row before opening the windows. I found
no clipped app images in 2,786 button positions. At three rows all
17 pins and 24 windows fit.

#### Running lines during resizes

For the nine recordings with open windows, I checked each visible test
window in the initial view and after each of 20 resizes. In those 189
views, **2,436 of 2,436** buttons had the expected line and no second
mark. The 75 jump and repeated-resize views added another **1,511 of
1,511**. In one 12-drag sequence the earlier test build lost 21 of 209
lines. RC6 passed all 209. Across all these views, each inactive
line was nine or ten pixels shorter than the button.

I also looked for small gray shapes immediately above long gray lines
while the buttons moved. The detector found all 24 unwanted dots in
a saved image from a build with the known problem. Across 3,214 recorded
images from the ten runs, 11 samples contained 187 candidate shapes.
All matched the lower left corner of the test program’s icon. The
comparison used a separate settled image of the icon and required
a correlation above 0.995 over an 18 by 19 pixel region. Some icons
briefly sat low in their cells as a row appeared. The next sample
followed in 28–40 ms.

No duplicate inactive marker was evident in those dark-theme recordings.
This detector requires an existing gray line at the measured color.
It can't identify a missing line, verify active highlights or rule out
a change between samples. The per-button checks above used the final
positions and cover missing lines separately.

#### Comparing the same resizes in 2.0 and 2.1

Here, 2.1 refers to RC6. I used the same 17 pins, Windows' automatic button sizing, eight positions
along the grip and 12 or 24 labeled test windows. The
comparison covers four sets of five cycles for each load on each version.
It includes 160 drags per version. Each row below summarizes 20 drags
per version. An arrow in a results column means **2.0 → 2.1**. Time is in
milliseconds. Button counts include visible pins and test windows.

| Windows | Resize | Buttons | Median to settle | Longest to settle | Median blink | Longest blink |
| ---: | :---: | ---: | ---: | ---: | ---: | ---: |
| 12 | 1 → 2 | 29 → 29 | 619.5 → 683 | 702 → 733 | 142 → 100.5 | 173 → 135 |
| 12 | 2 → 3 | 29 → 29 | 328 → 323.5 | 364 → 347 | 0 → 0 | 0 → 0 |
| 12 | 3 → 2 | 29 → 29 | 360 → 280.5 | 407 → 324 | 0 → 0 | 0 → 0 |
| 12 | 2 → 1 | 21 → 21 | 475 → 499 | 551 → 542 | 63 → 73 | 75 → 151 |
| 24 | 1 → 2 | 37 → 38 | 373.5 → 469.5 | 422 → 503 | 0 → 0 | 0 → 0 |
| 24 | 2 → 3 | 41 → 41 | 674.5 → 684.5 | 743 → 758 | 166 → 175 | 183 → 206 |
| 24 | 3 → 2 | 37 → 38 | 658.5 → 631 | 711 → 694 | 135 → 127 | 161 → 142 |
| 24 | 2 → 1 | 21 → 21 | 346.5 → 266 | 394 → 287 | 0 → 0 | 0 → 0 |

**Growing from one row took longer.** The median increased by 63.5 ms
with 12 windows and 96 ms with 24. With 24 windows, one more usable
button fit at two rows. Returning from two rows to one was 80.5 ms quicker
with 24 windows but 24 ms slower with 12. With 12 windows, shrinking
from three rows to two saved 79.5 ms.

With 12 windows, the median blink when adding the second row shortened
from 142 to 100.5 ms. In the reverse direction the longest blink rose
from 75 to 151 ms. Eight of the 20 runs took over 90 ms to restore the
pins, compared with zero in 2.0. With 24 windows the longest blink
when adding a third row rose from 183 to 206 ms.

- **Settle** starts at the estimated mouse press, including the time it
  takes to cross the drag threshold. It ends at the first sample after
  which all visible app images match their final positions and the bar
  reports the requested height for the remainder of the observation.
  I allowed three pixels of movement in either axis and a minimum template
  correlation of 0.77. Each build supplies its own final positions. A
  wrong but stable arrangement can pass. I checked button and tray
  geometry separately. This timing excludes labels, underlines, Search,
  the notification area and clock. The measurements include a second
  interval from the first reported new height.
- **Blink** measures when the normal concentration of colorful pixels
  in the pin area fell sharply and returned. I used the same cutoff for
  both builds. I counted samples with fewer than 1,100 strongly saturated
  pixels in the most colorful of several 36-pixel strips. This detects
  widespread icon clearing during automatic size changes. It can miss
  a partial blink, including a whole row if another stays colorful. A
  zero means the check saw no such interval.
- Windows can change icon size during a resize. The mod limits the
  overlap between that change and moving apps to new rows. It cannot
  keep native images visible throughout a Windows redraw. The
  [fixed size option](user-guide.md#if-an-icon-briefly-disappears-while-resizing)
  is available if the blink is distracting. I restored the laptop's
  automatic preference after testing.

All four 2.0 sets ran before the 2.1 sets. This keeps each build
consistent during its trials, though background work can vary over
time. Samples were usually about 32 ms apart and up to 72 ms apart.
They can miss a shorter blink. Treat small differences cautiously.

#### How much of the taskbar blinks

I rechecked the same recordings by matching each of the 17 distinct
pinned images at both icon sizes. I also counted the matching test
window images. That gives an independent check on the color threshold
above, using the same screen samples. From the first press through the
end of the captures I checked 15,012 samples on 2.0 and 15,309 on 2.1.

On each version the automatic size changed on 80 out of 160 drags.
Those were the 80 drags where I saw the blink. It could affect most
pins together. In all 291 flagged samples on 2.0 and 272 on 2.1, three
pin images remained recognizable, the same 14 were missing, and the
test window icons could not be matched. The labels and running lines
were still present in the frames I inspected. All 17 pins matched in
every other sample. I found no conflicting pin positions on either build.

The number of visible windows can also dip while Windows lays out the
new rows. For example, resizing from three to two with 24 windows on 2.1
briefly showed 16 window images before reaching 21. Counting the blink,
the median time with fewer window images than either endpoint was about
386 ms in that direction. On 2.0 it was 383 ms. On both versions the
expected count was back at the measured settle point and stayed there.
The window images are identical, so this count cannot establish order.
No sampling test rules out a change between captures.

#### Search and upgrades

A local upgrade from 2.0.0 preserved the saved two-row height and all 18
shared settings. The new shortcut setting started off. I enabled it on
the test laptop for the remaining checks. On the earlier 2.1 build I disabled and re-enabled the
mod with a focused full Search box, with the pointer over sound and during
the highlight fade. In each test Explorer and SearchHost kept their process
IDs and let go of the old module. The native row returned, followed by the
saved three rows. This checks the Windhawk runtime. It doesn't exercise a
catalog install.

The quantitative Search series below used the early 2.1 build
(`rcbd`). The release check covered a compact Search icon at one
row, a full-height box at three rows, focus, typed input and launching
Calculator. With the release I counted 147 settled samples after six
dismissals on one row. All had a centered magnifier. At three rows, the 275 by 40
pixel editor appeared at X=72, Y=970 on the 180-pixel bar. The typed
text stayed in the box. Enter launched Calculator.

The height test used 14 steps, 13 different values between 40 and 56,
with three openings at each step. One was empty and two typed. The same
SearchHost process handled all **42 openings**. The editor stayed within
half a physical pixel of center, with no drift across repeated openings.
The gap between the results and the bar was 15–17 pixels.

I repeated the display scale changes by opening Search between changes.
An initial test job ran only the Settings inspection. The first typing
run stopped on the fifth click because the reported button bounds
changed after typing. The follow-up recorded the bounds at every step.
Three queries at 125%, three at 150% and three back at 125% all worked,
including clicks eight pixels inside the left and right edges. In all
nine the editor was vertically centered. The gap was 16 pixels at 125%
and 20 at 150%. Scaling returned to the original 125%.

Two of nine comparisons failed the stricter check for identical button
bounds before and during typing. The reported left edge moved one pixel.
At 125% the white area stayed at X=72 in all 24 captures. At 150%, it
moved from X=86 to 87 during the third opening. The inner 307 by 48
pixels, including the magnifier and typed query, were identical in the
three typed images at 150%. The small shift at the edge remains.

At three rows I clicked 10 pixels below the top edge and 8 pixels above
the bottom edge. Calculator launched via Enter and by selecting its
result. Across 473 samples, every scan line in the Search field stayed
mostly white, with all dark ink between Y=977 and 1000. A match against
the idle prompt flagged 298 samples, including frames with the typed
query where the prompt should be gone. The placement check above uses
the editor itself.

In six more openings the focused editor started at Y=970 each time. The
original image test expected text beside the magnifier. It flagged 24 of
37 pre-dismissal samples, all from the four empty searches. They showed
a 24-pixel caret at X=118, with no other dark text. All 13 from the two
typed searches showed the text and the caret at X=139. The magnifier
stayed centered within two pixels in all 37. The original test caught
the earlier misplaced editor in 37 of 37 samples.

After Escape or an outside click, all 151 post-dismissal samples on three
rows showed the full prompt. All 150 on one row showed a centered
magnifier. It can stay blue after dismissal, including with the mod
disabled. In the comparison Windows hid Search and returned focus to
Explorer each time. The launcher prompt showed faintly through the
empty field for about 0.15–0.17 seconds as Windows faded the editor out
after an outside click. The effect cleared as the prompt returned.

I opened Search after leaving each layout alone for about seven
seconds. With 24 windows and three rows I got eight openings from
the compact button and four from the full box. With 12 windows and
two rows I got six of each. I alternated an empty Search with typing
`cal`. The editor appeared and took focus all 24 times. It displayed
all 12 queries. In every view the results ended 16 pixels above the
bar. The full editor was centered in its column. The compact button
opened the regular editor near the top of the results. The button
width was unchanged across the wait and both openings in each test.

#### Crowded taskbars and the menu under the three dots

With 17 pins and 24 open windows, two rows held the pins plus 21
window buttons. The last button also appeared in the overflow menu.
That explained an apparent extra item. My initial check assumed three
entries and a separate small popup window. It missed the menu entirely.
I located it inside a full-screen Explorer host. A native UI Automation
check found its four entries and identified them as windows 21–24.
One three-row attempt returned the parent input site. I repeated that
test with a fresh group of windows.

| Layout | Open windows | Window buttons on bar | In menu | Also on bar | Selected in turn |
| --- | ---: | ---: | ---: | ---: | ---: |
| One row, mod off before launch | 8 | 4 | 5 | 1 | 5 |
| One row | 8 | 4 | 5 | 1 | 5 |
| Two rows | 24 | 21 | 4 | 1 | 4 |
| Three rows | 40 | 38 | 3 | 1 | 3 |

Here I checked window identity and foreground ownership, in addition
to the icon and position measurements. I clicked the last button on
the bar, then selected each menu entry while it was hidden. In each
of these runs Windows promoted the intended window to the last slot, the menu
closed and all other slots kept their order. Every window was reachable.
I then closed the windows in the menu, checked that the three dots had
gone and activated a remaining button.

The menu opens above the **…** button and temporarily covers part of
the preceding rows. In a separate two-row test I checked 176 points,
including 80 where the menu crossed the resize strip. The menu took
priority at all 176. Four clicks over the strip selected the correct
windows and kept the bar at two rows. With the mod enabled the four
tests covered 28 snapshots and 1,026 visible button positions.

About a tenth of a second after releasing a one-to-two-row drag,
I closed a window and opened another. All 17 pins and 12 windows settled 446 ms after the height
changed. The new window was there, the closed one was gone, and the
11 survivors were still in order. A first comparison used tray icons
in accessibility tree order and flagged all 269 samples. The tree order
had changed after the earlier display tests. Comparing instead with
the nine original icons in screen order from the resize tests found
all nine in order in all 269 samples. In a separate launch 1.075 seconds
after releasing the edge, Calculator opened and closed with no missing
icon detected in 82 samples.

#### A missing entry on first opening

I saw an intermittent Windows overflow problem on one row. A newly
opened window could be missing from both the bar and the **…** menu.
**Closing the menu and opening it again** brought the entry back in
the matched tests below. The window itself stayed open.

I first saw this when unloading the mod with eight windows running, and
again before unloading in another trial. To check the effect of loading
the mod, I alternated blocks with it on and off, changing it before the
windows opened. On the preceding test build, in 20 fresh sets of eight windows per
condition, I found
no missing entries on either side. In each condition, 14 sets launched
windows about 75 ms apart and six spaced them about 350 ms apart.

I then repeated the actions from the preceding session. Select the last
button and each of five overflow entries in turn, close those five
windows, then close the three remaining ones. Open eight fresh windows
and open **…**. The first menu showed four entries and left out the
fifth window. After closing and reopening, all five entries were there.
I reproduced it on earlier builds with the mod both on and off.
The gallery uses the RC6 images for this example. On the same sequence
with the release, the first menu and the reopened menu both included
all five entries. This intermittent behavior is still worth watching.
I checked the identities with UI Automation, the live
windows with their handles and the icon counts in screenshots.

On the earlier 2.1 test build with the same overflow code,
at two and three rows I checked ten fresh sets of 24 and ten of
40 windows, respectively. All were reachable on the first opening.
Repeating the earlier sequence of selecting and closing menu entries
before opening a new set also left all 24 and all 40 reachable.
When I kept 24 windows open and dragged from three rows down to two,
then to one, two and three, every window was available at each stop.
The menu showed 4, 21 and 4 entries at the intermediate heights. All
24 buttons came back in order and the dots vanished at three rows.

On one row with 24 windows open, a strict test for a 40-pixel menu
button width failed. Windows reported 39 pixels for one entry. I
checked this both with the mod enabled and disabled. Icon centers
were 40 pixels apart in both. At 80 sampled points around the 20
boundaries in each case, the same windows answered. The pixel at each
nominal boundary went to the button on the left. The next pixel
went to the right. All ten test clicks around the narrower entry
activated the expected window, five in each configuration.

In one of those runs with the mod disabled before launching the windows,
the first menu showed 20 entries instead of 21 and left out the sixth
window. It came back on reopening. The first-opening issue can affect
more than one particular window position.

#### Underlines after shrinking the taskbar

With 17 pins and 24 test windows, dragging from four rows down to three
could bring back Windows' small dots on the last seven buttons. Progress
could end with a dot and a line together. When Explorer reused the buttons,
their inner panels reported they were unloaded. Their parents and visible
indicators were already loaded and on screen.

The mod now retries those buttons. For a panel that still reports it is
unloaded, the mod requires a visible panel with positive dimensions,
the original loaded task button directly above it, a loaded running
indicator directly below it and the same live XAML root for all three.
An unrecognized button keeps its native behavior. The fix doesn't search
inside Search or change a window's running or progress state.

Before the indicator fix, 98 of 400 button checks in a repeatable sequence
found native dots. All 400 had a line and no dot after the fix. In an
offline copy I restored each old check separately. The button test
rejected both versions. It also caught six other changes to the parent,
size, root, child, contrast or attention checks. The unmodified source
passed with MSVC and Clang.

On RC6 I repeated **3 → 4 → 3 → 1 → 4 → 3 → 1 → 3** forty times in eight
batches with the same Explorer process. Each batch opened 24 windows,
ran 35 drags and closed the windows. All 280 drags reached the target.
One row had four windows beside 17 pins and the overflow control. Three
and four rows showed all 24 windows. The geometry test passed across
9,880 button positions, 2,520 ordinary tray icons and 840 system icons.

All 5,120 visible window positions had an underline nine or ten pixels
shorter than the button, with no second dot. At 16 checks on the last
button, the line grew to 108 pixels for hover and activation and
returned to 98 after minimizing.

#### Native dots returning above running lines

A second defect affected both ordinary and recycled buttons. Switching
**Windows 10 running lines and highlights** off and on with 24 windows open left a native dot
above all 24 new lines. Switching between three and four rows did not
clear the dots. Stopping an app's request for attention could also
leave a dot behind. In one replay, the extra dot appeared in 27 samples.

In a diagnostic build I compared the clip on the XAML element with
the clip on the layer that draws it. XAML still held the mod's mask.
The layer underneath showed four zero insets, which left the entire
original indicator visible. This happened with both a zero-size rectangle
and a one-unit rectangle outside the button.

Microsoft's [published rendering code](https://github.com/microsoft/microsoft-ui-xaml/blob/main/dxaml/xcp/components/comptree/HWCompNodeWinRT.cpp)
compares new insets with their cached values in `UpdateInsetClip`.
A newly created clip can go without an update when the numbers haven't
changed. That code is from WinUI. The Windows XAML build inside Explorer
may differ. The behavior matches the measurements on this laptop.

The mod now varies the position of a small clipping rectangle each time
it hides a part. The rectangle stays outside the part. Showing the part
restores its original clip setting if the mod still owns the clip.
This leaves the native layout, animations and drawing layer under
Windows' control. A trace of the first app button through switches
and an alert found no open clip among 275 paired readings for the
indicator and 275 for the background. Both layers had another 18
readings before the clip was available. The distributed build contains
no such tracing.

On RC6 I ran 30 off-and-on cycles of the running lines with 24 windows
open. At each height I ran five cycles directly and another five after
resizing away and back. The one-row layout only had room for four of
these windows beside the pins.

| Height | Native marks with the setting off | Lines with the setting on | Wrong marks |
| --- | ---: | ---: | ---: |
| One row | 40 | 52 | 0 |
| Three rows | 240 | 312 | 0 |
| Four rows | 240 | 312 | 0 |

There were another 120 views of an individual button at rest, hovered,
pressed, active and minimized. The 60 views after the first and fifth
cycles matched the starting state in all six runs. I allowed a difference
of ten levels per color channel at each pixel.

#### Repeating the check on 2.0 and upgrading

I put the saved 2.0 build back on this laptop and ran the same sequence
with 24 windows, including a switch off and on of the running lines,
a resize and a reload. I measured the same 13 stages on each version,
including the two one-row stages when the mod was disabled.

| What the test found | 2.0 | 2.1 |
| --- | ---: | ---: |
| Expected mark for that stage | 168 | 272 |
| Dot and line together | 80 | 0 |
| Dot where a line was expected | 24 | 0 |

Counts are visible button readings. They include repeated views of
the same window. In one view every window had both marks in 2.0.
See `legacy20markers.csv` and `tryexcessstatesprogresstoggler3rcbg-result.csv`
for the stage counts. I checked each mark against its own button bounds.

I dragged the saved build to two rows, then used a test script to
switch Windhawk to the 2.1 source and DLL and apply only the missing
defaults from the source. For the downgrade, the script had explicitly
removed the two newer settings. The two rows and the values and registry types
of all 18 common settings survived. The new layout defaulted to on and
the optional direct clicks to off. After restoring direct clicks, all 20
settings matched the laptop's starting values. I returned it to three
rows. Explorer and SearchHost kept their process IDs. This checks an
in-place change of the local mod. I did not test how the Windhawk editor
or catalog handles options from a newer version.

The **Indicators** tab of the offline gallery shows a separate test.
I left all 24 windows open during the upgrade. Just before the switch,
every window had both marks. After the switch, all 24 had a single
line. Five views, including another resize, gave 120 correct readings.
I also hovered over, pressed, activated and minimized the first and
last windows. Both lines extended by ten pixels on hover and returned
to their starting width on minimize. The windows and the test app,
Explorer and SearchHost all kept their identities. Both images use the
small Search icon, so you can also see what changed in the tray.

#### Reloading during an alert

All three RC6 runs used 24 windows and four unloads and reloads per run.
The mod returned to three rows each time. All 1,056 button readings
showed one appropriate mark, including those taken with the mod off.
Nine of the twelve unloads started with an alert on screen.
The other three are excluded from the alert count. In the first run I
clicked another window in the same test app on the first unload.
The color cleared and was absent at the next three unloads.

I then requested attention before each unload. The color survived all
four unloads. It cleared on the two occasions when I activated another
window in the test app and remained on the other two. Finally I left a
single alert running without touching another window. All four unloads
and reloads kept the color. Activating the window let the full line
return. Minimizing it shortened the line again. I found no simultaneous
line and colored alert in 216 additional samples. Across all three runs
the alert survived six of six reloads without a click on another test window. It cleared in
the three with such a click. I did not isolate which part of Windows
or the app cleared it.

#### Alerts, progress and badges

I repeated the 24-window progress sequence three times and twice more
with Windows badges enabled, once after extra resizing. Each run checked
432 button positions and 14 progress readings, including normal, paused,
error and simultaneous progress on the first and last windows. All five
runs passed. Badges appeared on both targets and cleared when requested.
Windows' badge and flashing preferences were restored after these tests.

In three repeats of the previously failing finite alert, I did not see a
dot together with the running line. A separate recording continued after
stopping the alert. The native color gave way to the line.

One check expected the alert to end within the first few samples after
a click. All three buttons exceeded that limit. The active line was
visible at the next settled reading. I repeated the test with longer recordings
and timestamps. I verified each of three windows in the foreground in
turn. I ran the one-row versions in both orders, giving six activations
per version. The three-row run had three. The change falls between each
button's last colored sample and its first clear one.

| Layout | Last colored sample | First clear sample |
| --- | ---: | ---: |
| One row with the mod unloaded | 2,223–2,290 ms | 2,425–2,497 ms |
| One row with the mod loaded | 1,630–1,661 ms | 1,821–1,867 ms |
| Three rows after a 3 → 4 → 3 resize | 1,599–1,788 ms | 1,787–1,978 ms |

Windows retains the alert briefly even without the mod. The time is
shorter here with the mod loaded. I did not measure the exact start
or duration of Windows' own fade. All nine activations with the mod
loaded finished with a full line when active, a line ten pixels
shorter when minimized, and no second mark. An earlier diagnostic attempt on RC6
stopped when a diagnostic read conflicted with an append to
the test log. That attempt is excluded.

On RC6 I compared one row with the mod unloaded and loaded, with three
windows and badges on. Each run provided 39 readings. The first check
expected a 30-pixel progress track and flagged every progress reading
on both runs. The one-row buttons actually used the smaller Windows
icons. Their progress tracks measured 20 pixels. At that size the badge
appeared as a small dot on the top right of the icon. A badge on the
larger icon showed a red X. The small dot changed 21 pixels on the
target icon in both runs. The area returned to its original appearance
when the badge was cleared. All six progress shapes matched at the
same brightness threshold. A strict comparison of colors found a
difference of up to five levels per channel, also present in the empty
background above the icon.

#### When pins move into overflow

With one row I temporarily switched the laptop display from 1920 × 1080
at 125% to 1024 × 768. Windows automatically used 100% scaling there.
In earlier tests, one attempt stopped before changing the resolution because the
capture helper passed an unsigned dimension to the bitmap constructor.
Another stopped on the automatic scale change and restored the panel.
I repeated it with the expected 48-pixel row at 100% and checked for a
60-pixel row on return.

At the smaller size, 11 buttons fit with Calculator closed or minimized.
Its pin was in overflow. With Calculator active, ten buttons fit and
Windows kept the app at the right with a 71-pixel button and a full line.
The accessibility tree identified it by app ID there. A check that
looked only for its window handle initially missed it. I verified its
original app ID, active window, label and appearance.

All three returns to 1920 × 1080 restored the 17 positions in order.
The active and hover lines were 134 pixels long, the minimized line
was 124, and the closed pin had no line. The images showed no extra
dot, and opening, minimizing, restoring and closing all worked.

At three rows on RC6, all 17 pins remained on the bar at 1024 × 768. The
Calculator pin had no line while closed. The active line measured
107 pixels and the minimized one 99. The laptop returned to 1920 × 1080
and 125% scaling after each of the three changes. At that size, active
and hovered lines were 132–134 pixels and minimized lines were 123–124.
Closing the app left the pin with no line.

#### Live changes to a notification icon

I added a temporary app icon to the nine ordinary icons and changed it
from information to error, then warning and back to information. It
stayed at (1607, 900) in a 40 × 60 cell. Each click reached the program
and returned the current state. Screenshots show all four matching
tooltips. At the four settled readings, no other notification or status
cell changed by more than ten levels in any color channel. Removing the
test icon brought the original twelve rectangles back.

Two earlier runs stopped when a strict name check failed. Windows kept
the initial text at the start of the icon's accessible name and included
the new text as well. I checked the same UI Automation runtime ID,
position and current status for all four clicks. UI Automation did not
locate the tooltip as a separate window in Explorer. This check covers
the visible text and the icon's name, with no screen reader test.

I repeated the name check at one row with the mod unloaded, one row
with it loaded and three rows with it loaded. The test icon was inside
the hidden-icons menu in the first case and directly on the bar in the
others. The four names matched exactly across all three runs. The
intermediate names combined the original text, a space and the new
text. A screen reader may announce both. After closing the program
I removed its test cache entry and verified that all pre-existing
notification icon keys were still present.

#### Resizing with a window in the foreground

These foreground, density and theme tests were on RC6.

With 12 windows I activated the first, shrank from three rows to one,
then changed from one to two and back in dark, light and dark mode.
I restored three rows and minimized the first window. The eight
drags kept mouse capture throughout the 12 readings per gesture.
At 14 checks before and after the changes, the same test window was
active and held keyboard focus.

At each of the 111 visible test button positions the line color matched
the Windows accent shade for the current theme. The active line spanned
the full button. Inactive lines were nine or ten pixels shorter. The
active backgrounds matched the blend with the system accent within a
level per channel. No extra dot was visible. This measures the settled
state. The inactive recording test above used a different method.

The first attempt stopped on the number of visible windows. I expected
four at one row. With the first window active, Windows showed three.
I repeated the test recording the count and checking every window that
was visible, then checked the contents of the overflow menu separately.

The number depends on how the bar reaches one row.

| Twelve open windows with the first active | Visible on bar | In menu | On both |
| --- | ---: | ---: | ---: |
| Start at one row, mod unloaded before opening windows | 4 | 9 | 1 |
| Start at one row, mod enabled | 4 | 9 | 1 |
| Drag from three rows to one | 3 | 9 | 0 |
| Unload the mod at three rows, returning to one | 3 | 9 | 0 |

I read the window handles for all entries twice per case. Every window
was available on both readings. When four were on the bar, window 4 was
also in the menu. In all four tests I picked the first window that was
only in the menu. It became the fourth visible button and received
keyboard focus. I checked the earlier three-button layout a second time
after waiting another two seconds before opening the menu. It hadn't
changed.

The first menu probe stopped when a point fell outside the popup.
I repeated the scan at 40-pixel intervals within the popup host. I
used the accessibility rectangles to check the center of the chosen
entry before clicking it. The Windows control without this mod cannot start at three rows.
These results don't isolate the cause of the difference.

I resized from three rows to four and back with 24 windows running.
I switched the taskbar to light and back to dark twice. Of 217 checks,
192 covered line positions in the different layouts. For the other 25
I sampled the last button at rest, with the pointer over it, while
pressed, when active and after minimizing it. Each state returned to
its original appearance in the same theme. I found no second mark.

#### Resource use

The following diagnostic measurements up to [Releasing old tray panels](system-tray.md#releasing-old-tray-panels)
use RC6. The [paired trials](system-tray.md#comparing-the-two-cleanup-policies)
compare that build with the release.

I measured Explorer as a whole. These are private bytes, including
Windows and all loaded extensions. I opened 24 minimized windows per
batch, sampled the taskbar 35 times, activated and minimized one
window twice, then closed the 24 windows. I used the reading about
17 seconds after they closed. The measurement tools also use Explorer.

| Test | Private memory after each batch in MiB | Handles after each batch |
| --- | --- | --- |
| Seven-step resize sequence, first four batches | 379.23, 379.86, 382.07, 384.20 | 5,257, 5,254, 5,253, 5,258 |
| Same sequence, next four batches | 386.02, 388.08, 388.94, 391.10 | 5,269, 5,264, 5,271, 5,268 |
| Keep three rows, no drags | 388.65, 390.37, 390.97, 391.26 | 5,210, 5,206, 5,216, 5,204 |

Each batch took about 184 seconds from the first reading with the
windows open to the last reading before closing. The no-drag test
began at 391.04 MiB. Its 140 layouts and 3,360 inactive lines passed.
The resize series gained 11.87 MiB between the first and eighth
post-close readings. The four runs at a fixed height ended within
0.23 MiB of their initial reading with the windows open. Neither
comparison alone can distinguish a cache from a slow leak.

I then changed just which heights I visited, using 36 drags in a
batch. Each drag moved from three rows to one other height or back to
three, in ten mouse movements. Each test started with 24 minimized
windows and included two trips to an active window and back. The
order was two batches at 3↔4 rows, four at 3↔1 and two at 3↔4.
Each ended at three rows. All 288 positions passed the layout
checks, covering 10,368 app buttons, 2,592 notification icons,
864 system controls and 5,472 inactive lines. The last window
also passed hover, activation and minimization checks twice per batch.

| Row changes | Post-close private memory in MiB, in order | Explorer CPU seconds per batch |
| --- | --- | --- |
| 3↔4 | 392.92, 392.25 | 11.27–11.33 |
| 3↔1 | 395.70, 398.62, 401.72, 405.11 | 35.62–35.88 |
| 3↔4 | 403.20, 403.42 | 11.30–11.44 |

The middle four batches grew by 12.86 MiB between the end of the
second and sixth batches. The median increase from the reading with
the windows open to the one after closing them was 3.12 MiB at 3↔1
and −0.38 MiB at 3↔4. On a one-row bar Windows moved 20 of the 24
windows off the bar, changed the icon size and reduced Search to an icon.
The CPU numbers include the work of switching in and out of overflow, reading the controls and updating the screen during about
190 seconds. They do not measure idle use.

I repeated 3↔1 with **One line in the middle** for notification
icons, keeping the app rows and custom lines. The four readings
were 405.96, 405.66, 407.68 and 406.86 MiB. The median change
within a batch was −0.05 MiB, with 21.75–22.26 CPU seconds per batch.
All 144 positions passed for 4,464 buttons, 1,296 notification icons
and 2,016 inactive lines. No shared system cells were expected with
that setting. I restored **Fill the rows** and checked all 20 settings.

When the bar is busy, the same height can give different Search
widths. In both versions, 17 pins and 12 windows gave a centered
icon on one row and a 275-pixel-wide box on three. In 2.1 I saw an
icon every time I grew from one to two rows, and a box every time I
shrank from three to two. In 2.0 Search stayed compact on two rows
in both directions. Each direction was tested 20 times per build.

With 24 windows I saw a Search icon on all three heights in both
builds when changing one row at a time. Separate direct drags from
one to three rows on 2.1 left a 55-pixel-wide icon in 48 of the
72 readings and a full box in 24. All 41 app buttons fit in both cases.

#### Releasing old tray panels

Going from three rows to one replaces the notification grid with
Windows' original kind of panel. Expanding creates another grid.
An earlier build kept the diagnostics handle of the parent used to
find the icon list. It needed that parent only for the lookup.

To find out what survived a replacement, I added weak references to
two temporary builds. I made 18 trips from three rows to one and back
with 24 windows open. At the end I checked the old objects after the
deferred releases had run.

| Old objects still alive, out of 18 sampled | With the old handle policy | With the new policy |
| --- | ---: | ---: |
| Multi-row grids | 17 | 0 |
| Windows one-row panels | 17 | 0 |
| Grid templates | 0 | 0 |

The 17 surviving grids and 17 one-row panels were distinct, empty
and detached. Both runs passed all 36 layout and order checks. The
sampled images of the ordinary notification icons matched the reference.
One set of sampled grid children was still reachable in each run.
The test doesn't tell us which other objects Windows may cache.

An earlier probe received removal events and called the unregister
method, but could still use [the XAML diagnostics lookup](https://learn.microsoft.com/en-us/windows/win32/api/xamlom/nf-xamlom-ixamldiagnostics-getiinspectablefromhandle)
to retrieve each of the 17 detached grids. [Microsoft's WinUI source](https://github.com/microsoft/microsoft-ui-xaml/blob/13dc8e5de8031cdc46d6e8506670004d93008b92/dxaml/xcp/components/xamlDiagnostics/RuntimeElement.cpp#L75-L123)
suggested checking the parent. That source describes a related
implementation. The counts above come from the laptop itself.

The release keeps a weak reference to that parent and lets the
diagnostics handle go after the normal delay. The icon list still
has its own cleanup and event handlers. If Windows recycles an
address, an expired entry can no longer hide a replacement. The
extra probes are absent from the release. The archive identifies the
two diagnostic builds as studies 41 and 40, respectively.

I also disabled the release and turned it back on eight times with 24
windows open, alternating shrink and expansion. Six requests went out
within 500 ms of seeing the new height. In three cases I could confirm
that Explorer had already unloaded the DLL at 277, 302 and 397 ms.
These timings are measured from observing the height. I could not see
the exact instant when Windows drained its internal work queue.

All eight cycles restored the selected row count. All 16 views after
reload passed for 496 visible app buttons. I checked 32 native marks
with the mod off and 224 lines with it back on. All 256 were correct.
Explorer and SearchHost kept the same process IDs.

#### Comparing the two cleanup policies

With the uninstrumented builds I repeated the 3↔1 test. Both used
24 windows, 36 drags and two checks of hover, activation and
minimization per batch. I ran the previous build first in four pairs
and the release first in four more. I kept the same Explorer session
throughout. The archive lists the previous build as 6 and the release
as 7 in `sidebysidercbg.csv`.

The following are changes in Explorer private memory in MiB. Each
starts with the test windows open and ends about 17 seconds after
they close. Each column within a pair uses its own starting reading.

| First build in each pair | Previous build | Release |
| --- | --- | --- |
| Previous | 8.21, 3.63, 6.87, 3.14 | 1.32, 3.95, 1.73, 2.04 |
| Release | 6.12, 1.79, 2.99, 4.06 | 3.49, 1.48, 3.06, 1.33 |

The release grew less in six of eight pairs. Across all eight batches
per build, the medians were 3.84 and 1.88 MiB. Median Explorer CPU use
was similar at 35.57 and 35.81 seconds per batch. Median handle counts
at the end were 5,287 and 5,286. The largest reading was 5,488, followed
by 5,294 in the next batch.

I also compared the first and last returns to three rows with all
windows still open. The median changes were 3.12 and 2.48 MiB. In
the four pairs run with the release first, this particular measure
favored the previous build. The evidence for releasing the old panels
is stronger than the evidence for any particular memory saving. Memory
still grew during repeated resizing.

All 576 positions passed, covering 17,856 app buttons, 8,064 running
lines, 5,184 ordinary notification icons and 1,728 system controls.
All 32 checks of hover, activation and minimization passed.

### Remaining limits

- A taskbar with room for all pins on its first row will keep them
  there. Open more labeled windows to see wrapping. Windows can put
  the same button on the bar and in the overflow menu.
- The three system controls stay adjacent in Windows order. They each
  have a mouse target. You cannot drag one between app icons, send
  it to overflow or make a separate battery popup. With a single row,
  Windows manages their spacing. See [Using system controls](system-tray.md#using-system-controls)
  for the optional Wi-Fi and sound shortcuts.
- Dismiss Search before switching between modes, especially before
  restoring the box from an icon with the panel open. A mode change
  can clear the query or leave focus in a hidden editor. Press **Win+S**
  to reopen it. Search can briefly show two labels during a fade. A
  one-pixel change at the edge is possible after a scale change.
- A canceled drag can leave an oversized accessibility rectangle. A
  successful move restores it. The visible targets worked in the
  tests, including the one-row Windows control. A screen reader or
  voice control could interpret those bounds differently.
- The tests used one physical laptop screen, a bottom taskbar, English,
  left alignment and the Windows build above. I did not verify a
  physical second monitor, an actual sleep and wake cycle, high contrast
  on this device, right-to-left layout, a screen reader or voice control.
  A simulated fallback only tests the decision made by the mod.
- I did not start a recording, activate a camera, eject a device, change
  network connections or adjust sound levels. I checked the menus
  without selecting a device or applying changes. An ordinary temporary
  icon and a transient Windows arrow do not prove the behavior of a
  live privacy indicator or every hardware combination.
- The results cover the measured intervals. An intermittent issue
  could still recur. After a Windows update, check the first sign-in
  and try a resize and a click on each control. Use the
  [recovery steps](user-guide.md#compatibility-and-recovery) if Explorer
  becomes unstable. A Windhawk warning alone doesn't identify a cause.
