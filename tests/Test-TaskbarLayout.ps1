# Read-only smoke test for a settled, visible Windows 11 bottom taskbar.
# Screenshots, window titles, app names and document names are not collected.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateRange(1, 10)][int]$ExpectedRows,
    [ValidateRange(0, 1000)][int]$ExpectedButtons = 0,
    [switch]$IntegratedTray,
    [ValidateSet(2, 3)][int]$ExpectedStatusIcons,
    [string]$Snapshot,
    [switch]$CheckSearch,
    [string]$SearchSnapshot
)
$ErrorActionPreference = 'Stop'

# Some Explorer sessions expose a live InputSite with no enumerated
# children on Shell_TrayWnd. Read the same UIA provider from its window.
function Get-TaskbarDescendants([IntPtr]$Window) {
    $ui = [System.Windows.Automation.AutomationElement]
    $tree = [System.Windows.Automation.TreeScope]
    $condition = [System.Windows.Automation.Condition]::TrueCondition
    $frame = [System.Windows.Automation.PropertyCondition]::new(
        $ui::AutomationIdProperty, 'TaskbarFrame')
    $root = $ui::FromHandle($Window)
    if ($root.FindFirst($tree::Descendants, $frame)) {
        return ,$root.FindAll($tree::Descendants, $condition)
    }

    foreach ($handle in [AndkonPrimaryTaskbar]::Find($Window)) {
        $site = $ui::FromHandle($handle)
        if ($site.FindFirst($tree::Descendants, $frame)) {
            return ,$site.FindAll($tree::Descendants, $condition)
        }
    }
    throw 'No accessible taskbar frame under Shell_TrayWnd or its input sites.'
}

function Get-VisibleControls {
    Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
    if (!('AndkonPrimaryTaskbar' -as [type])) {
        Add-Type -TypeDefinition @'
using System;
using System.Collections.Generic;
using System.Runtime.InteropServices;
using System.Text;
public static class AndkonPrimaryTaskbar {
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    public static extern IntPtr FindWindow(string name, string title);
    private delegate bool Visit(IntPtr window, IntPtr data);
    [DllImport("user32.dll")]
    private static extern bool EnumChildWindows(IntPtr root, Visit callback, IntPtr data);
    [DllImport("user32.dll", CharSet = CharSet.Unicode)]
    private static extern int GetClassName(IntPtr window, StringBuilder name, int capacity);
    [DllImport("user32.dll")]
    private static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")]
    private static extern uint GetWindowThreadProcessId(IntPtr window, out int processId);
    [StructLayout(LayoutKind.Sequential)]
    private struct Point { public int X, Y; }
    [DllImport("user32.dll")]
    private static extern IntPtr WindowFromPoint(Point p);
    [DllImport("user32.dll")]
    private static extern IntPtr GetAncestor(IntPtr window, uint flags);
    public static bool Hit(IntPtr window, int x, int y) {
        var at = WindowFromPoint(new Point { X=x, Y=y });
        return at == window || GetAncestor(at, 2) == window;
    }
    [DllImport("dwmapi.dll")]
    private static extern int DwmGetWindowAttribute(IntPtr window, int attribute, out int value, int size);
    public static IntPtr VisibleSearch() {
        var window = GetForegroundWindow();
        int id, cloaked;
        if (window == IntPtr.Zero || GetWindowThreadProcessId(window, out id) == 0 ||
            DwmGetWindowAttribute(window, 14, out cloaked, 4) != 0 || cloaked != 0)
            return IntPtr.Zero;
        try {
            using (var p = System.Diagnostics.Process.GetProcessById(id))
                return p.ProcessName == "SearchHost" ? window : IntPtr.Zero;
        } catch (ArgumentException) { return IntPtr.Zero; }
    }
    public static IntPtr[] Find(IntPtr root) {
        var windows = new List<IntPtr>();
        EnumChildWindows(root, delegate(IntPtr child, IntPtr data) {
            var name = new StringBuilder(128);
            if (GetClassName(child, name, name.Capacity) > 0 &&
                name.ToString() == "Windows.UI.Input.InputSite.WindowClass")
                windows.Add(child);
            return true;
        }, IntPtr.Zero);
        return windows.ToArray();
    }
}
'@
    }
    $window = [AndkonPrimaryTaskbar]::FindWindow('Shell_TrayWnd', $null)
    if ($window -eq [IntPtr]::Zero) { throw 'No primary taskbar in this session.' }
    $entries = Get-TaskbarDescendants $window
    foreach ($item in $entries) {
        $control = $item.Current
        $r = $control.BoundingRectangle
        if ($r.Width -le 0 -or $r.Height -le 0) { continue }
        $class = $control.ClassName
        $id = ''
        if ($class -in 'ToggleButton','Taskbar.TaskbarFrameAutomationPeer' -or $class -like 'SystemTray.*') {
            $id = $control.AutomationId
        }
        [pscustomobject]@{ Class=$class; Id=$id; X=$r.Left; Y=$r.Top; W=$r.Width; H=$r.Height }
    }
}

# Call this only after taking the resting button measurement. A cloaked
# SearchHost can stay in front even after Escape. Require a visible window.
function Get-OpenSearch {
    $ui = [System.Windows.Automation.AutomationElement]
    $tree = [System.Windows.Automation.TreeScope]
    $timer = [System.Diagnostics.Stopwatch]::StartNew()
    Write-Verbose 'Open the full Search box within 15 seconds and leave it open.'
    while ($timer.Elapsed.TotalSeconds -lt 15) {
        $handle = [AndkonPrimaryTaskbar]::VisibleSearch()
        if ($handle -ne [IntPtr]::Zero) {
            Start-Sleep -Milliseconds 450
            if ([AndkonPrimaryTaskbar]::VisibleSearch() -ne $handle) { continue }
            $root = $ui::FromHandle($handle)
            $editor = $root.FindFirst($tree::Descendants, [System.Windows.Automation.PropertyCondition]::new(
                    $ui::AutomationIdProperty, 'SearchTextBox'))
            $results = $root.FindFirst($tree::Descendants, [System.Windows.Automation.PropertyCondition]::new(
                    $ui::ClassNameProperty, 'WebView2Standalone.Controls.WebView2'))
            if ($editor -and $results -and $editor.Current.HasKeyboardFocus) {
                $rect = $editor.Current.BoundingRectangle
                if ($editor.Current.IsOffscreen -or $rect.IsEmpty -or
                    ![AndkonPrimaryTaskbar]::Hit($handle, ($rect.X + $rect.Width / 2), ($rect.Y + $rect.Height / 2))) {
                    throw 'The focused editor is off screen or its center is clipped.'
                }
                foreach ($item in $editor, $results) {
                    $control = $item.Current
                    $r = $control.BoundingRectangle
                    [pscustomobject]@{ Class=$control.ClassName; Id=$control.AutomationId
                        X=$r.Left; Y=$r.Top; W=$r.Width; H=$r.Height; Focus=$control.HasKeyboardFocus }
                }
                return
            }
        }
        Start-Sleep -Milliseconds 150
    }
    throw 'No visible Search window with a focused editor and results surface. Click in the full box and retry.'
}

function Test-SearchColumn($button, $frame, $elements) {
    $edits = @($elements | Where-Object Id -eq 'SearchTextBox')
    $views = @($elements | Where-Object Class -eq 'WebView2Standalone.Controls.WebView2')
    if ($edits.Count -ne 1 -or $views.Count -ne 1 -or $edits[0].Focus -isnot [bool] -or !$edits[0].Focus) {
        throw 'Expected one focused Search editor and one results surface.'
    }
    $edit = $edits[0]
    $view = $views[0]
    foreach ($item in $edit, $view) {
        foreach ($field in 'X','Y','W','H') {
            if ($null -eq $item.$field -or [double]::IsNaN($item.$field) -or [double]::IsInfinity($item.$field)) {
                throw "Missing or invalid $field in the Search geometry."
            }
        }
        if ($item.W -le 0 -or $item.H -le 0) { throw 'Empty Search control.' }
    }
    $delta = $edit.Y + $edit.H / 2 - ($button.Y + $button.H / 2)
    $gap = $frame.Y - ($view.Y + $view.H)
    # The full template reports the white 220-DIP box. When the shell
    # chooses the icon template UIA reports its entire 224-DIP slot,
    # including the two 2-DIP gutters. Check the center in both cases.
    $dx = $edit.X + $edit.W / 2 - ($button.X + $button.W / 2)
    $full = [math]::Abs($edit.W - $button.W) -le 2
    $slot = [math]::Abs($edit.W * 224 / 220 - $button.W) -le 1
    if ([math]::Abs($delta) -gt 1 -or [math]::Abs($dx) -gt 1 -or
        !($full -or $slot) -or $edit.H -gt $button.H + 1 -or
        $edit.Y -lt $frame.Y - 1 -or $edit.Y + $edit.H -gt $frame.Y + $frame.H + 1) {
        throw "Search editor outside its column. Center offset ($dx, $delta), widths $($edit.W), $($button.W)."
    }
    if ($gap -lt 0 -or $gap -gt $edit.H) { throw "Unexpected clearance above the taskbar of $gap pixels." }
    [pscustomobject]@{ EditorCenterOffset=$delta; ResultsGap=$gap }
}

# The optional snapshot path accepts an array of these same six properties.
if ($Snapshot) {
    $items = Get-Content -LiteralPath $Snapshot -Encoding UTF8 -Raw | ConvertFrom-Json
} else {
    $items = @(Get-VisibleControls)
}
$frames = @($items | Where-Object Id -eq 'TaskbarFrame')
$apps = @($items | Where-Object Class -eq 'Taskbar.TaskListButtonAutomationPeer' | Sort-Object Y, X)
$controls = @($items | Where-Object Id -in 'StartButton','SearchButton','TaskViewButton' | Sort-Object X)
$tray = @($items | Where-Object Class -eq 'SystemTray.NormalButton' | Sort-Object X)
$more = @($items | Where-Object Id -eq 'OverflowButton')
$ordinaryCount = $tray.Count
if ($IntegratedTray) {
    # Ordinary app icons establish the cell width. The status group has
    # two or three controls and must respect the same rows and columns.
    $ordinary = @($tray | Where-Object Id -eq 'NotifyItemIcon' | Sort-Object Y, X)
    $status = @($items | Where-Object {
        $_.Id -eq 'SystemTrayIcon' -and $_.Class -in 'SystemTray.AccentButton','SystemTray.OmniButtonCenter'
    } | Sort-Object X)
    $clock = @($items | Where-Object {
        $_.Id -eq 'SystemTrayIcon' -and $_.Class -eq 'SystemTray.OmniButton'
    })
    $desktop = @($items | Where-Object Class -eq 'SystemTray.ShowDesktopButton')
    if (!$ordinary.Count -or $status.Count -notin 2,3 -or $clock.Count -ne 1 -or
        $desktop.Count -gt 1 -or ($ExpectedStatusIcons -and $status.Count -ne $ExpectedStatusIcons)) {
        throw 'Missing or unexpected tray, Quick Settings, clock or desktop controls.'
    }
    $transient = @($items | Where-Object {
        $_.Id -eq 'SystemTrayIcon' -and $_.Class -eq 'SystemTray.AccentText'
    })
    $ordinaryCount = $ordinary.Count
    $grid = @($tray + $transient + $status | Sort-Object Y, X)
    $tray = @($grid + $clock + $desktop | Sort-Object X)
} elseif ($ExpectedStatusIcons) {
    throw 'Use -IntegratedTray with -ExpectedStatusIcons.'
}
if ($frames.Count -ne 1 -or !$apps.Count -or !$controls.Count -or !$tray.Count) {
    throw 'Incomplete taskbar tree. Reveal the taskbar, close any flyout and retry after the layout settles.'
}
if (@($controls | Where-Object Id -eq 'StartButton').Count -ne 1 -or
    @($controls | Group-Object Id | Where-Object Count -gt 1).Count -or $more.Count -gt 1) {
    throw 'Missing Start or duplicate launcher or overflow controls.'
}
foreach ($item in ($frames + $apps + $controls + $tray + $more)) {
    foreach ($field in 'X','Y','W','H') {
        if ($null -eq $item.$field -or [double]::IsNaN($item.$field) -or [double]::IsInfinity($item.$field)) {
            throw "Missing or invalid $field in the taskbar geometry."
        }
    }
    if ($item.W -le 0 -or $item.H -le 0) { throw 'Empty taskbar control.' }
}
if ($ExpectedButtons -and $apps.Count -ne $ExpectedButtons) {
    throw "Expected $ExpectedButtons visible app buttons and found $($apps.Count)."
}
$frame = $frames[0]
$rowHeight = $frame.H / $ExpectedRows
$left = $controls[-1].X + $controls[-1].W
$right = $tray[0].X
$counts = [int[]]::new($ExpectedRows)
$edges = [double[]]::new($ExpectedRows)
for ($i = 0; $i -lt $ExpectedRows; $i++) { $edges[$i] = $left }

# Permit fractional scaling and a shared one-pixel edge. A tall tray
# control can be intentional, but may not cover another notification icon.
for ($i = 0; $i -lt $tray.Count; $i++) {
    $icon = $tray[$i]
    if ($icon.Y -lt $frame.Y - 1 -or $icon.Y + $icon.H -gt $frame.Y + $frame.H + 1 -or
        $icon.X -lt $frame.X - 1 -or $icon.X + $icon.W -gt $frame.X + $frame.W + 1) {
        throw 'Tray icon outside the frame.'
    }
    for ($j = $i + 1; $j -lt $tray.Count; $j++) {
        $next = $tray[$j]
        if ($next.X -ge $icon.X + $icon.W - 1) { break }
        if ($next.Y -lt $icon.Y + $icon.H - 1 -and $icon.Y -lt $next.Y + $next.H - 1) {
            throw "Overlapping tray icons at x=$($next.X)."
        }
    }
}
if ($IntegratedTray) {
    $cell = $ordinary[0].W
    $origin = $tray[0].X
    $time = $clock[0]
    if ([math]::Abs($time.H - $rowHeight) -gt 2 -or
        [math]::Abs($time.Y + $time.H / 2 - ($frame.Y + $frame.H / 2)) -gt 2 -or
        ($desktop.Count -and $desktop[0].X -lt $time.X + $time.W - 1)) {
        throw 'Clock or desktop button outside its expected position.'
    }
    foreach ($item in $grid) {
        $row = [math]::Round(($item.Y - $frame.Y) / $rowHeight)
        if ([math]::Abs($item.H - $rowHeight) -gt 2 -or
            [math]::Abs($item.Y - $frame.Y - $row * $rowHeight) -gt 2 -or
            $item.X + $item.W -gt $time.X + 1) {
            throw 'Tray item off its row or beyond the clock.'
        }
        if ($ExpectedRows -gt 1) {
            $col = [math]::Round(($item.X - $origin) / $cell)
            if ([math]::Abs($item.X - $origin - $col * $cell) -gt 1 -or
                $item.W -lt $cell - 1 -or
                ($item.Id -eq 'NotifyItemIcon' -and $item.W -gt $cell + 1)) {
                throw 'Tray button off its column or wrong width.'
            }
        }
    }
    for ($i = 0; $i -lt $status.Count; ++$i) {
        $icon = $status[$i]
        if ([math]::Abs($icon.Y - $status[0].Y) -gt 1 -or ($ExpectedRows -gt 1 -and
            ([math]::Abs($icon.X - $status[0].X - $i * $cell) -gt 1 -or
            ($i -lt $status.Count - 1 -and [math]::Abs($icon.W - $cell) -gt 1)))) {
            throw 'Quick Settings controls are split or unevenly spaced.'
        }
    }
}
$lastEdge = $frame.X
foreach ($control in $controls) {
    if ($control.X -lt $lastEdge - 1) { throw 'Overlapping launcher controls.' }
    $lastEdge = $control.X + $control.W
    if ($lastEdge -gt $right + 1 -or $control.Y -lt $frame.Y - 1 -or
        $control.Y + $control.H -gt $frame.Y + $frame.H + 1) {
        throw "Launcher outside the available space at $($control.Id)."
    }
    if ([math]::Abs(($control.Y + $control.H / 2) - ($frame.Y + $frame.H / 2)) -gt 2) {
        throw "Off-center $($control.Id)."
    }
}
# A mostly empty taskbar may have unused rows at the bottom. Windows
# should never leave an empty row between apps or put one after More.
$pastMore = $false
foreach ($button in (@($apps + $more) | Sort-Object Y, X)) {
    $row = [int][math]::Round(($button.Y - $frame.Y) / $rowHeight)
    if ($row -lt 0 -or $row -ge $ExpectedRows -or
        [math]::Abs($button.H - $rowHeight) -gt 2 -or
        [math]::Abs($button.Y - $frame.Y - $row * $rowHeight) -gt 2) {
        throw "Button at ($($button.X), $($button.Y)) is outside the expected grid."
    }
    if ($pastMore) { throw 'App button follows the overflow button.' }
    if ($row -gt 0 -and !$counts[$row - 1]) {
        throw "Empty row before a button on row $($row + 1)."
    }
    $pastMore = $button.Id -eq 'OverflowButton'
    $gap = $button.X - $edges[$row]
    if ($gap -lt -1 -or $gap -gt [math]::Max(8, 0.15 * $rowHeight)) {
        throw "Unexpected $gap pixel gap on row $($row + 1) at x=$($button.X)."
    }
    $edges[$row] = $button.X + $button.W
    if ($edges[$row] -gt $right + 1) { throw "Button crosses into the tray on row $($row + 1)." }
    if (!$pastMore) { $counts[$row]++ }
}
$searchPlacement = $null
if ($CheckSearch -or $SearchSnapshot) {
    if ([bool]$Snapshot -ne [bool]$SearchSnapshot) { throw 'Supply both snapshot files or neither.' }
    $box = @($controls | Where-Object Id -eq 'SearchButton')
    if ($box.Count -ne 1 -or $box[0].W -lt 160 -or [math]::Abs($box[0].H - $frame.H) -gt 2) {
        throw 'Full-height Search box required. Icon and compact panels use a different layout.'
    }
    if ($SearchSnapshot) {
        $fields = Get-Content -LiteralPath $SearchSnapshot -Encoding UTF8 -Raw | ConvertFrom-Json
    } else {
        $fields = @(Get-OpenSearch)
    }
    $searchPlacement = Test-SearchColumn $box[0] $frame $fields
}
[pscustomobject]@{
    Height = $frame.H
    VisibleButtons = $apps.Count
    SearchPlacement = $searchPlacement
    ButtonsPerRow = $counts -join ', '
    Overflow = $more.Count -gt 0
    VisibleTrayIcons = $ordinaryCount
    OtherSystemIcons = if ($IntegratedTray) { $grid.Count - $ordinaryCount - $status.Count } else { $null }
    StatusIcons = if ($IntegratedTray) { $status.Count } else { $null }
}
