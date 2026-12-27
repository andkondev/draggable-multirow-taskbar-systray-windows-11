# Draggable, All-in-One Multirow Taskbar & Systray for Windows 11 (v2) — 2.0 validation

The reference system is an x64 Windows 11 laptop on build 26300.10251,
Windhawk 1.7.3, bottom taskbar, left alignment, labeled buttons, 17 pins,
1920 by 1080 at 125% scaling. A default 48-unit row measures 60 physical
pixels. The tests use the native shell. The old Andkon and Shaerif mods
were disabled throughout testing of the integrated build.

## Summary

| Check | Result on this laptop |
| --- | --- |
| Startup | Six automatic sign-ins at one and three rows. No wallpaper gaps after the first solid row. Search and the clock first painted on the top row in all three tall starts. |
| Dragging | 129 of 129 regular drags reached the target. Auto-hide, rapid reversals and disabling during a drag also passed separate checks. |
| Search | Top and bottom clicks, Enter and selecting a result passed. An open query survived 20 fast expansions. Close Search before changing its settings or enabling the mod. |
| Buttons | Inactive lines shortened by 10 pixels. The pins stayed in order through six launch and close cycles. Some icons can blink while Windows changes their size. |
| Notification area | All six additional icons appeared and the existing per-app preferences survived. This version keeps Quick Settings grouped. |
| Hardware limits | One screen at two resolutions. Multiple monitors, touch, real high contrast, right-to-left layouts and sleep or resume are unverified. |

## How to check another build

Use a test machine and save open work before testing shell extensions.
Check that the taskbar behaves normally with conflicting mods disabled.
Keep the previous working source available. Use Windhawk safe mode if
Explorer becomes unstable. Disable the suspect mod before continuing.

### Layout arithmetic

The [C++ test](../tests/layout.cpp) includes the same layout code as the
installed [single-file mod](../mods/andkon-multirow-taskbar.wh.cpp).
From an x64 Visual Studio developer prompt in the repository root, run

```bat
cl /nologo /std:c++20 /EHsc /W4 /WX /utf-8 /O2 /Fo"%TEMP%\andkon-layout.obj" /Fe"%TEMP%\andkon-layout.exe" tests\layout.cpp
"%TEMP%\andkon-layout.exe"
```

A C++20 compiler on another operating system also works for these tests.

```sh
c++ -std=c++20 -Wall -Wextra -Werror tests/layout.cpp -o /tmp/andkon-layout
/tmp/andkon-layout
```

The suite exercises 20,000 seeded mixed-width layouts, rounding at a
row boundary, independent display widths, negative and stacked monitor
coordinates, partially hidden bars, drag thresholds and the height needed
for the centered clock to fit. It also reproduces a problem
seen on the laptop. Increasing the available width made Windows expand
Search and enlarge the pins, which forced overflow again.
These are arithmetic tests. They do not exercise a second physical screen.

### Live button positions

With the taskbar fully visible and all menus closed, run the following
from a Windows PowerShell prompt on the test machine. Replace 3 with the
height in rows. Include the PowerShell button if counting visible buttons.

```powershell
.\tests\Test-TaskbarLayout.ps1 -ExpectedRows 3
```

The [read-only check](../tests/Test-TaskbarLayout.ps1) inspects the
primary taskbar using UI Automation. It does not click anything, change
preferences, capture images or print app names. The optional
`-ExpectedButtons` argument checks the visible app count. Overflow is
reported separately. An optional `-Snapshot` argument accepts a JSON
array of objects with fields `Class`, `Id`, `X`, `Y`, `W` and `H` in
screen pixels. App IDs can be left blank. The checker is for this
left-to-right layout, with a visible Start button, pins and tray icons.
It fails on an incomplete control tree. It cannot detect a mispainted
icon inside an otherwise correct button.

### Hardware checks

1. Open enough labeled windows to wrap. Drag the top edge above Start,
   Search, applications, gaps and the clock. Reverse direction, jump
   several rows and shrink to one. With 12 and then 24 windows, keep the mouse
   button down and drag between four and one rows several times. Look
   for exposed wallpaper at the bottom edge and any strip left behind
   after reversing. Check the work area with a maximized app. Try a
   full-screen app and ensure the old edge doesn't intercept clicks. Check
   settled positions again after a few seconds.
2. In each row, activate a window, minimize it, hover, switch focus and
   restore it. Launch a pin, then close its last window. Confirm its icon
   remains, the label retracts and the line disappears. Close several
   windows in succession and look for labels crossing the tray.
3. Choose Search box in Windows. Click near the top and bottom of a
   full-width Search control, type a local app name and try both Enter
   and clicking the result. Dismiss with Escape. Also try Win+S,
   Search icon, compact and hidden modes. If the full box shrinks to an
   icon at one row, open it and type a query. Drag up to three rows
   without dismissing Search. Check the text, keyboard focus and bottom
   of the results panel. Reverse the drag, grow again, press Escape
   and check that the wider box returns when there is room.
4. Check a thumbnail, a jump list, Start, Task View, Quick Settings,
   clock and Show Desktop. Turn the all-icons option off and on and
   check Windows still has the original per-app choices.
5. With another app focused, enable auto-hide. Let the bar hide fully,
   approach the bottom edge, reveal it and drag above the clock. Move
   away and confirm it hides again. Restore the original preference.
6. Disable and enable the mod with Search open. Verify that the native
   height returns, the grip disappears, and the selected row count
   comes back. Also disable the mod partway through a drag. Check
   for leftover windows or a lost grip after re-enabling it. Restart
   Windows at one and three rows. Record the first visible
   desktop frames and inspect Application events for
   unexpected Explorer or SearchHost exits and hangs.
7. If two displays are available, repeat the edge, auto-hide, full-screen
   and Search tests on each. Include different scaling factors and a
   secondary screen above or left of the primary. Disconnect and
   reconnect it and check both work areas and restored settings.

## Observations on the reference system

Tested locally on 25 December 2026 with a dark taskbar and light
applications. Windhawk's x64 compiler used the options in the mod
header. The SHA-256 of the version 2.0.0 source with LF line endings is
`dd77ae2483d85a8bf6565743968e7f5b494c29d52527c39988f703bca2d9fdd9`.
The installed source and both processes were checked against the
test build. The compiled DLL on this laptop has SHA-256
`ed28b5cb410bd6181ab3cbf7b80303c508bb186a7848d5a6de90e9fd44c27b66`.
Recompiling can produce a different binary.

Build `1d9604b` corrected auto-hide while dragging. Build `0190c29`
moved the launchers with the pins as Windows switched icon sizes.
Build `91cf617` kept the resize background in place through delayed
work-area updates. The final build also positions the clock and
system buttons within the visible height while the size changes.

The arithmetic suite passed under MSVC and Clang with warnings treated
as errors. It also passed with Clang's undefined behavior checks
enabled in trap mode. These tests cover the layout calculations alone.
The snapshot checker rejected an earlier faulty layout with a 270-pixel
gap before the pins.

### Dragging on the final build

All **129 of 129 drags** reached the requested height and saved that row
count. They included 20 complete one, two, three, two, one cycles at
different speeds with zero, 12 or 24 extra windows. The other 49 drags
included repeated back-and-forth changes, jumps between one and four
rows and three positioning drags before those runs. The grip held the
mouse at all 12 checked points of each drag. Tests with auto-hide on
are counted separately.

In 155 checks after moving the edge, the button locations and tray
boundary passed the UI Automation checker. Comparing the icon pixels
against reference images found all 4,863 visible icons within three
pixels of the expected locations. The test windows share an icon,
so this checks position. Activation was checked separately.

The four cycle recordings contained 7,904 samples over 255 seconds.
No sample showed a visible gap at the bottom, a taskbar blackout or a
missing Start icon. All 20 two-to-one shrinks kept the temporary fill
until the bar arrived. The Wi-Fi, volume and battery group and the date
matched their intact reference images throughout. At all 155 settled
checks, the clock and system buttons were centered at the requested
height in both the pictures and the control tree.

The longest interval between samples was 71 ms. In six samples, the
painted bar was already shorter than the window bounds reported by
Windows. Start was in the new bar and the bottom stayed covered.
The reported height caught up within 51 ms in this test.

### Keeping the clock and system buttons visible

On `91cf617`, the clock and system icons briefly sat too low on all 20
two-to-one shrinks. The cut-off ended in one to three samples (28 to
112 ms). During the reverse change the new tray could also be clipped
by the old surface for one to five samples (31 to 167 ms). Checking the
window bounds alone caught only three of the shrink cases.

An intermediate build moved the clock up with Start and kept it there
during growth from a single row. That worked for ordinary changes. When
dragging rapidly through several sizes, four rows could be requested
while the previous surface still showed two. This clipped the clock
on eight of ten rapid expansions with 12 windows and eight of ten with
24. The final build waits until the lower edge of a centered control
fits the actual surface. It uses the existing layout pass without an
extra timer. Windows can still repopulate the notification icons in
stages. This test used the default wrapped icons and icon-height
highlights. It does not cover alternative tray layouts.

### A single wallpaper frame during a rapid shrink

The ordinary drag tests on `0190c29` looked clean. Holding the mouse
button down and repeatedly reversing across the whole range exposed a
different case. With 12 open windows, a fast four-to-one shrink briefly
left a 60-pixel strip of wallpaper below the app row in one recorded
frame. Neighboring samples were 32 to 34 ms apart. The bar recovered
on its own. The temporary background had gone away before Explorer
finished moving the taskbar on six of six rapid four-to-one shrinks
across the three runs. Only one of those showed the wallpaper in a sample.

A diagnostic build logged a delayed work-area change from the previous
step while the shell was still two rows tall. The message hid the
background for the final step before it was applied. Version 2 now
keeps that background through this specific message. It still responds
to display, theme and DPI changes, loss of its position behind the bar
and loss of the bar's topmost state.

The final build passed ten fast four-to-one shrinks with 12 windows and
ten with 24, plus four shrinks to one row in the original reversal test.
The temporary background was present until the taskbar arrived on all
24. The three recordings contain 1,823 samples with no visible wallpaper
gap, blackout or missing Start button. The longest observed wait between
the background appearing and the bar reaching its final height was
351 ms. In 20 samples over the three runs the bar had already shrunk
by a row when the window still reported its previous height. Each
disagreement lasted one sample, or 33 to 52 ms. Start was inside
the visible bar and the bottom stayed covered.

The system icons and date were intact in all 1,823 samples. Separate
checks of both the control bounds and screen pixels confirmed centering
after each held sequence.

Reversing back to four rows 17, 95, 253 and 627 ms into a shrink
cleared the temporary background correctly. The recording had 450 samples
with the date and system controls intact. A full-screen app invoked
110 ms into a shrink took the whole screen including input at the bottom.
The grip and temporary background were out of the way.

The temporary background only applies when the solid background is
enabled and auto-hide is off. It does not accept clicks. Normally the
timer removes it after the height has been stable for at least 35 ms.
The fallback deadline is 750 ms from preparation. A stalled Explorer
can process that timer late. Unexpected loss of mouse capture can still
end the transition early.

### Overflow and recovery

With 40 test windows and 17 pins on three rows, overflow appeared.
Closing the windows one at a time cleared overflow at 35 windows without
dragging the edge. With 24 windows left, all 41 buttons were visible
and the last window could be activated. The position checker passed all
19 snapshots, covering 871 visible buttons and the adjacent tray.
The icon comparison matched all 854 visible buttons in the 18 snapshots
before cleanup. The final 17 were the pins left after closing the apps.

With Search open at three rows the native editor remained focused while
the mod was disabled and re-enabled. The bar returned to its normal 60
pixels and the resize grip disappeared. The editor moved from Y 970 to
1030 and back to 970 as the bar returned to 180 pixels. Both components
unloaded and reloaded without a change of process. Escape dismissed
Search.

When dragging from four rows to one, the test requested disable
107 ms into the move. The taskbar then measured 180 pixels. The grip
disappeared 222 ms after the request. At that point the bar was 120 pixels
high. It settled at the native height. Re-enabling restored four rows.
A separate test interrupted a two-to-one move after 23 ms. The grip
disappeared 234 ms later and the bar returned to one row. Re-enabling
restored two rows. These times cannot prove when Windhawk began
unloading. An earlier diagnostic build with a deliberately longer timer
logged a real unload with another shrink step pending. It was removed.

Two more tests reversed the shrink from two rows after 1 and 205 ms.
Both restored two rows without moving the pointer again. Across 224
samples the date and system group stayed whole.

### What Escape does after sign-in

On `897b075` one check after re-enabling the mod at one row found
SearchHost still in front after Escape. The same foreground reading
appeared on `0190c29` after a fresh sign-in without toggling.
A foreground process name and an accessible text field did not tell us
whether the panel was visible. On closer inspection, Windows had hidden
the panel and both points inside the reported rectangle hit the desktop.

A comparison restart with **all Windhawk mods disabled** reproduced
the reading. The previous foreground window belonged to a startup app
and was already hidden. Opening Search made two sample points belong
to SearchHost. After one Escape both hit Explorer again, the sampled
wallpaper brightness returned and Windows reported the Search window
as [hidden by the shell](https://learn.microsoft.com/en-us/windows/win32/api/dwmapi/ne-dwmapi-dwmwindowattribute)
(`DWMWA_CLOAKED` changed from 0 to 2). SearchHost remained the
foreground process. With a visible test app in front, the final mod
returned focus to that same window on Escape. The earlier event had
no simultaneous window visibility measurement, so its exact cause is
still unknown.

### Earlier resize checks

One fast two-to-three-row drag with 24 open windows left the taskbar at
two rows on `897b075`. The layout remained usable. This was the only
miss in 164 drags on that build. No input trace was running during the
miss, so the cause is unknown. The later tests record the drag coordinates
and whether the grip owns mouse capture. They cannot establish that the
miss is fixed.

In the next build (`1d9604b`), all 109 regular drags reached the right
height. In the 12-window run, each of the five two-to-one shrinks
briefly placed Task View over the first pin. The recorded intervals
were 71 to 145 ms, starting while the second row was still visible.
The final build moves those controls together when Windows reflows the
bar. A scan of all three rows found no contact in ten repeats of that
transition with the same load, five at each speed. The same check also
passed with Smooth launch turned off. In that four-drag run with 12
windows, all 404 samples showed Start and continuous coverage at the
bottom. Once, on the last shrink, the reported window height caught up
with the painted row in the next sample, 34 ms later. Smooth launch was
restored afterward.

### When Windows changes icon size

Under load, Windows can replace the large icons with smaller ones and
switch back as space opens up. Some desktop app icons briefly disappeared
during that switch. Across the tested builds, the gap lasted about 28 to
220 ms before the icons returned. On the final build the 12-window
and 24-window cycles showed 25 short gaps of 28 to 189 ms in the
colored icon pixels. Labels, running lines and the background stayed
visible. With the mod unloaded from Explorer and SearchHost, the
same pins disappeared for two samples (67 ms) while closing windows.
There was no dropout during the pins-only cycles at a fixed icon size.
The mod leaves the Windows preference unchanged.

Three short runs on the release build compared the Windows choices for
**Show smaller app icons** in Settings > Personalization > Taskbar. The [Windows setting](https://support.microsoft.com/en-us/servicing/os/windows-11/2025/06/june-26-2025-kb5060829-os-build-26100-4484-preview)
also appears under Taskbar behaviors as **Show smaller taskbar buttons**
on other versions. Each run started at one row with 17 pins, nine tray
icons and 12 open windows. The table counts visible app buttons,
excluding overflow. These three four-drag cycles are separate from
the 129 regular drags.

| Preference | One row | Two rows | Three rows | Dropout while resizing |
| --- | --- | --- | --- | --- |
| When taskbar is full | 21 | 29 | 29 | Two gaps, 126 and 31 ms, in 406 samples |
| Never | 18 | 29 | 29 | None seen in 400 samples |
| Always | 21 | 29 | 29 | None seen in 406 samples |

Never keeps the larger icons. Always trades icon size for room. The original
**When taskbar is full** choice was restored and checked after each
fixed-size run. The 806 fixed-size samples kept Start, the date and
system buttons visible. In one sample at the smaller icon size the
bar had shrunk by one row ahead of its reported bounds. The next
sample 40 ms later matched.

Capacity depends on label lengths, scaling, Search and the tray.

### Resizing with auto-hide

With the earlier build a slow upward drag could make Explorer slide the bar
off the screen while the grip still had mouse capture. Both recorded slow
holds reproduced this before a new row had even been requested. One
downward drag also hid early. A trace showed the taskbar receiving its hide
timer message just before both slides. The new grip defers that message
only while resizing with auto-hide on. Timer number 2 is an Explorer
implementation detail observed on this build. It may change in an update.

With another app focused, build `1d9604b` passed **30 drags above the
clock with auto-hide on**. These included eight fast drags, eight at
normal speed, eight paused for over three seconds partway through, and
six around the four-row limit. The pointer was held beyond that limit
twice. In 1,390 samples with mouse capture the bottom stayed in place
and the other app kept focus. The requested height was saved each time.
After each run, moving away hid the taskbar again. Auto-hide was returned
to its original off setting.

For recovery testing, a synthetic mouse move without the button flag and a
separate cancel message were sent to the grip while it held the mouse.
Each released capture without taking focus. In a third test the mod was
disabled mid-drag. The grip disappeared, both processes released the
DLL and the native 60-pixel taskbar hid. Re-enabling the mod restored
three rows, reveal and hide with the same Explorer and SearchHost
processes. The first attempt at each interruption ran a plain hide/reveal
check due to a test dispatch error. Only the corrected runs with explicit
traces of capture or unload count toward the recovery results.

The final build repeated all eight long holds and the six limit tests,
including two holds above the four-row maximum. All 1,182 mouse-capture
samples kept the bar on the bottom edge and the test app in front.
Disabling during a hold also unloaded both components, left the native
bar able to hide and restored all three rows on re-enable.

### Startup with one and three rows

All six restarts of the final build reached the desktop automatically.
The one-time recorder started with Explorer and sampled the bottom of
the display for 62 seconds on each run. It was a separate diagnostic.
It does not ship with the mod. Samples before the desktop became
accessible were excluded. Times below are measured between the first
frames showing each state. A zero means they fell in the same sample.

| Saved height | First solid row to full height, ms | Full height to Start, ms | Samples from Start onward |
| --- | --- | --- | --- |
| One row, three restarts | 0, 0, 0 | 222, 0, 0 | 3,586 |
| Three rows, three restarts | 79, 42, 35 | 301, 296, 307 | 3,632 |

All 7,218 samples from the appearance of Start onward showed the
expected height, a visible Start button centered within four pixels
and continuous coverage down to the bottom edge. A full-width strip
of wallpaper or a blackout under the buttons did not recur. Windows
can show a blank solid row before the full background and populate the
Search prompt and tray icons later. Sampling intervals varied, with a
longest interval after Start of 548 ms. Shorter events can be missed.

Both the system group and date matched their reference images from
the first Start icon in every run.
From that point, all 7,218 measurements placed them within two pixels
of the vertical center. This measured the Wi-Fi, volume and battery
buttons and the date, excluding the changing time and ordinary tray icons.

On the six runs, the first solid row appeared 712 to 1,308 ms
after the first accessible capture. Before any taskbar was painted,
Windows could show the desktop wallpaper alone. A visual review of
all 49 distinct early captures through the appearance of Start
found no floating taskbar buttons or wallpaper inside a painted row.

In each three-row start, one sample showed the first pins, empty
Search box, date and system controls on the top row of the already
solid bar. In the next sample, 88, 75 or 81 ms later, Start was
present, Search filled the column and the clock had centered.
The time between samples does not measure the exact visible duration.

Each recording had one Explorer process after Start appeared. Both
Explorer and SearchHost loaded the verified build. The Application log
was checked for matching crash, hang and error reports (IDs 1000, 1001
and 1002). No matching reports appeared. Checks for a visible Windhawk
toolkit or warning dialog before and after using Search found none.
An additional Windows restart with all mods off served as the Search
comparison described above. It is excluded from the six runs.

An earlier series on `0190c29` also passed six automatic sign-ins with
7,257 samples from Start onward. Startup CPU readings from that earlier
series varied. About 38 seconds after launch, Explorer had used 24 CPU
seconds on the all-mods-off restart and 25 seconds on one `0190c29`
restart. Other starts reached 34 CPU seconds before settling. These
values include all the shell's startup work. They do not isolate the
mod's cost or establish a performance improvement or regression.

### Search and the launcher buttons

At three rows, clicking 10 pixels from the top and 8 pixels from the
bottom of the full Search column opened the native editor. It stayed
focused while typing **calculator**, first launched with Enter and then
by clicking the matching result. The white column remained in place in
479 screen samples. The input field was 275 by 40 pixels and centered at
Y 990 within the 180-pixel taskbar. Search results ended 16 pixels above
the bar. Compact Search, the Search icon and Win+S with Search hidden
or set to the full box all accepted text and dismissed with Escape.

With one row, the full box changed to a 55-pixel Search icon as the
notification icons arrived. Typing worked in the panel, and toggling
the mod with that editor focused maintained the same edit coordinates.
At two rows the bottom of the 275 by 120 pixel column accepted a click.
At four rows the top of the 275 by 240 pixel column did too. Both
launched Calculator with Enter. At all four heights, including the
icon-only presentation at one row, results had 16 pixels of clearance.

After three separate edge drags, Start, Task View and Search were hovered
and clicked 391 to 418 ms after releasing the mouse. All opened
the intended surface and dismissed. With centered alignment, 17 pins
and 12 temporary windows, a third-row button activated the right window.
The original left alignment was restored.

### Desktop controls and screen size

The five-pixel grip spanned the full 1,920 pixels. Testing every other
horizontal pixel 0, 1 and 3 pixels down from the top found the grip,
including over the clock. At offsets of 6 and 9 pixels no test point hit
it. A maximized test window ended at Y 900. A full-screen window reached
Y 1080 and took input at the old grip position. Restoring the window
brought the grip back. Show Desktop minimized and restored the same app
using clicks in the upper and lower parts of the strip.

Start, Task View, the clock, Quick Settings, a thumbnail and a jump list
each produced the expected change in the sampled screen area and
dismissed. Switching this screen to 1600 by 900 at 100% changed the
three-row height from 180 to 144 pixels. It returned to 180 after
restoring 1920 by 1080 at 125%. The background tracked the light and
dark system themes. The original screen mode and theme were restored.

Six more clicks tested the notification area just after resizing.
The test dragged down to one row and back up to two before each
pair of clicks. The clock and Quick Settings opened on both rows.
Escape restored the covered area. A temporary notification icon
received both clicks. The time between releasing a drag and releasing
the click was 380 to 455 ms. All nine saved states in this sequence
showed the clock and Quick Settings centered at the chosen height.

With the show-all option on, Windows exposed nine ordinary tray icons.
Turning it off showed eight. Turning it back on showed nine, and all six
temporary icons appeared when added. After removing them the count
returned to nine. The 40 saved entries for notification icons matched
their earlier per-app choices. The live read-only layout test saw all
17 pins on the first row, a 180-pixel bar, nine tray icons and no overflow.

### Keeping Search readable during a live update

On an earlier candidate (`6a593ce5`), re-enabling the mod while Search
was open left black text on a dark, transparent background. The query
still worked. Focus checks and successful launches alone missed this.
The final version keeps the native input surface, including its fine
focus outline. It paints an opaque column independently of the
launcher's temporary transparent brush.

On build `527aa00c`, seven tests started with the full box open and **calculator** already
typed. They ran five times at three rows and once each at two and four
rows. Disabling the mod centered the editor at the bottom of the screen.
Re-enabling restored the correct position at each height and a full
column on the first capture after restoration. Both processes unloaded
and reloaded the DLL and retained their process IDs. The tests checked the
exact query before, during and after the toggle, then opened the box twice
more. All 35 checks passed. The test did not retype a lost query.

Turning off just **Classic Search** kept the native 275 by 40 pixel
launcher, centered on the three-row bar. Turning the feature back on
restored the 275 by 180 pixel column.

Testing both light and dark taskbars with light and dark app colors
covered all four combinations. The check included idle changes and four
app color changes while editing. A separate test changed the system
theme four times with the editor open. The same text stayed focused.
A first attempt at the latter test missed some Explorer windows and
changed only the editor color. The repeated test included the taskbar
window explicitly and checked both ends of the bar. Across 33 sampled
states, pixel estimates of contrast were at least 6.2 to 1 for the
prompt and 16.7 to 1 for the typed text. These samples cover only the tested
text, palettes and display. The laptop returned to a dark taskbar
and light apps.

The release build repeated the three-row unload and reload with the
full editor open. Five exact checks passed, including two reopens.
Two more color runs sampled 20 states, including all four combinations
of app and taskbar colors. The full column and readable text were
present in every one. The original Windows colors were restored.

### Keeping the query when resizing from one row

On this laptop the full Search box shrinks to a 55-pixel icon at one row.
With build `527aa00c`, growing the bar while typing in that panel made
Windows change the icon into a full box. The panel disappeared, the query
cleared and the hidden editor kept focus. Typing more letters put them
into that hidden editor. Trying to activate the shell or the grip instead
left Task View in focus. Neither experiment ships.

The fix delays expanding the app list on that display while the same
compact Search panel is in front. Windows keeps its native icon, focus
and query. The results panel gets a height adjustment without moving
the top, taking focus or changing the window order. The mod reads no
search text. A separate test used UI Automation to check the known
test word **calculator**. When the panel closes, the existing grip
timer lets the list use the extra width. Until then, overflow can stay
as it was on one row. The timer runs every 250 ms and can run late.

A first experiment waited for the timer and measured up to 349 ms of
overlap. On `2c88f2ed`, requesting more room as the drag began reduced
that to a single 142 ms interval in 16 tests. Those tests included
editing the query after resizing, switching to another window by
click and Alt+Tab, and opening Calculator from the resized panel. The
Windows key and Win+S left a panel open. Escape dismissed it. Every
case returned to the 275-pixel-wide box and reopened successfully.

The final build leaves room for the requested rows until Explorer
finishes moving, even if the mouse is released first. All 20 fast drags
from one row to three or four retained the focused query. Eight released
the mouse immediately at the end of the move. Across 2,666 samples of
the two window rectangles, the results did not overlap the rising bar.
The panel could move up first, leaving a gap for up to 62 ms. These
checks measured bounds, which can precede the pixels on screen.

Five more tests covered Escape and clicking Search immediately after
release, turning off the panel adjustment, resizing with auto-hide,
and deliberately ending the test SearchHost. All five reopened a full
box with a working focused editor. The shell loaded the same DLL in
the replacement SearchHost. A separate one, three, one, three reversal
kept the original text and focus. Disabling the mod in that situation
left the results at the taller bar's position until dismissal. Opening
Search after enabling it again restored the correct size.

These tests cover the Windows **Search box** preference with the mod
running before Search opened. Re-enabling the mod while the native
icon panel is open, changing the Windows Search setting or turning off
the panel adjustment can still dismiss Search. Dismiss the panel before
changing those settings. If the panel closes unexpectedly, click the box
or use Win+S before typing again.

On `527aa00c`, the full-width editor briefly appeared about 120 pixels above its
destination in one sample after turning Classic Search back on.
It was centered in the following sample 34 ms later. Twelve additional
openings used the top, center and bottom of the box four times each.
All 12 reached the expected position. None of the 874 captured samples
showed the displaced light editor above the taskbar.

### Running lines, button backgrounds and animation

The Windows 10 reference shows Calculator at 1:10, 1:15 and 1:19.
The measurements below come from the straight part of the line,
in screen pixels. The two systems have different scaling, button
widths and accent colors.

| Calculator state | Windows 10 recording | Windows 11 laptop |
| --- | --- | --- |
| Active | 179 | 134 |
| Minimized, pointer away | 169 | 124 |
| Minimized, pointer over button | 179 | 134 |

The active and hovered backgrounds differed from the resting one.
A click restored the 134-pixel line. Closing the window returned the
original 55-pixel pin with no line. With 12 temporary windows, the selected third-row button had a 110-pixel line.
Bringing Calculator forward changed it to 100 and changed its background.
All 12 inactive buttons then had shorter centered lines. Matching
the buttons by window ID also passed after closing Calculator and
two groups of three windows.

The seven-state test recorded 355 samples. Six more open and close
cycles recorded another 471. In both runs, the Calculator icon,
one pin to its left and four on its right stayed identifiable and in
order. The closest measured distance between neighboring icon centers
was 38 pixels using 30-pixel image patches. The moving icons reached
intermediate positions before settling. The largest interval between
samples was 77 ms. Brief motion between captures can be missed.

With ten long labels wrapping across three rows, 18 samples during
the last opening and 18 during a close showed the buttons moving.
The first 125 pixels of the tray matched the settled picture within
30 levels per color channel throughout both sequences. The foreground
window remained the same.

### Idle after resizing

The one-row run followed the pins-only cycles before the six restarts.
The three-row run followed the last restart and the application,
Search and tray tests. Each observation lasted five minutes. CPU
time is for each whole process. The measurements are rounded to the
nearest millisecond.

| Rows | Process | Elapsed, s | CPU, s | Working set, MiB | Handles |
| --- | --- | --- | --- | --- | --- |
| 1 | Explorer | 299.77 | 0.125 | 445 to 442 | 5,602 to 5,560 |
| 1 | SearchHost | 299.77 | 0.016 | 165 to 164 | 1,196 to 1,196 |
| 3 | Explorer | 299.78 | 0.297 | 332 to 330 | 4,612 to 4,593 |
| 3 | SearchHost | 299.78 | 0.047 | 166 to 161 | 1,377 to 1,217 |

The periodic checks also found the grip and the expected height every
time. Neither process restarted. Two brief observations cannot rule out
a slow resource leak or predict performance on other hardware.

### Repeated pointer movement

The pointer crossed Start, Search, Task View and the space under the
first several pins 48 times per run. Each test included two 12-second pauses.
CPU values in seconds refer to the whole process and include unrelated
shell work. The last column adds both pauses. A zero means no
measurable tick.

| Build | Motion, s | Explorer CPU, s | SearchHost CPU, s | Explorer during pauses, s |
| --- | --- | --- | --- | --- |
| 6a593ce5 | 30.96 | 1.594 | 0.000 | 0.047 |
| 527aa00c | 30.74 | 1.578 | 0.000 | 0.031 |
| Release, before restart | 30.88 | 2.219 | 0.063 | 0.031 |
| Release, after startup tests | 30.98 | 1.766 | 0.000 | 0.031 |
| Release, repeat | 30.73 | 2.250 | 0.000 | 0.000 |

The release runs ranged from 1.766 to 2.250 seconds of Explorer CPU.
These values were higher than the two earlier single runs. They do
not isolate the cost of the mod or establish a speed difference. The
release checks averaged about 0.5% to 0.6% of the machine's 12 logical
processors during motion. This includes Windows rendering the hover
states.

A separate run used 17 pins and 12 labeled windows. The pointer
crossed the app area 16 times on each row, from X 420 to 1473
and back. There were 18, 7 and 4 buttons on the three rows.
Over 30.61 seconds of movement, Explorer used 2.250 CPU seconds
and SearchHost used 0.016. Neither had a measurable CPU tick
during the two 12-second pauses.

### Limits of this evidence

Only the built-in laptop panel was connected. The multi-monitor code still
needs physical testing with independent DPIs and hot-plugging. Tests on
this laptop cannot establish compatibility with future Windows updates,
other Windhawk mods, non-English Search layouts, right-to-left layouts,
touch input or high contrast. Sleep and resume were not tested. The
centered layout with Widgets pinned at the far left was not exercised.
In that configuration a launcher may still glide briefly over a pin when
a crowded bar shrinks to one row. A few clean restarts cannot
exclude an intermittent startup defect. Screenshots sample discrete
frames and can miss shorter transitions. The initial secure desktop
and any frames before the first successful capture are outside the recording.
