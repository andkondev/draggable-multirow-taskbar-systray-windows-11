# Read-only smoke test for a settled, visible Windows 11 bottom taskbar.
# Screenshots, window titles, app names and document names are not collected.
[CmdletBinding()]
param(
    [Parameter(Mandatory)][ValidateRange(1, 10)][int]$ExpectedRows,
    [ValidateRange(0, 1000)][int]$ExpectedButtons = 0,
    [string]$Snapshot
)
$ErrorActionPreference = 'Stop'

function Get-VisibleControls {
    Add-Type -AssemblyName UIAutomationClient, UIAutomationTypes
    $tree = [System.Windows.Automation.TreeScope]
    $ui = [System.Windows.Automation.AutomationElement]
    $condition = [System.Windows.Automation.PropertyCondition]::new(
        $ui::ClassNameProperty, 'Shell_TrayWnd')
    $bar = $ui::RootElement.FindFirst($tree::Children, $condition)
    if (!$bar) { throw 'No primary taskbar in this session.' }

    foreach ($item in $bar.FindAll($tree::Descendants, [System.Windows.Automation.Condition]::TrueCondition)) {
        $control = $item.Current
        $r = $control.BoundingRectangle
        if ($r.Width -le 0 -or $r.Height -le 0) { continue }
        $class = $control.ClassName
        $id = ''
        if ($class -eq 'ToggleButton' -or $class -eq 'Taskbar.TaskbarFrameAutomationPeer') {
            $id = $control.AutomationId
        }
        [pscustomobject]@{ Class=$class; Id=$id; X=$r.Left; Y=$r.Top; W=$r.Width; H=$r.Height }
    }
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
$lastEdge = $frame.X
foreach ($control in $controls) {
    if ($control.X -lt $lastEdge - 1) { throw 'Overlapping launcher controls.' }
    $lastEdge = $control.X + $control.W
    if ([math]::Abs(($control.Y + $control.H / 2) - ($frame.Y + $frame.H / 2)) -gt 2) {
        throw "Off-center $($control.Id)."
    }
}
foreach ($button in (@($apps + $more) | Sort-Object Y, X)) {
    $row = [int][math]::Round(($button.Y - $frame.Y) / $rowHeight)
    if ($row -lt 0 -or $row -ge $ExpectedRows -or
        [math]::Abs($button.H - $rowHeight) -gt 2 -or
        [math]::Abs($button.Y - $frame.Y - $row * $rowHeight) -gt 2) {
        throw "Button at ($($button.X), $($button.Y)) is outside the expected grid."
    }
    $gap = $button.X - $edges[$row]
    if ($gap -lt -1 -or $gap -gt [math]::Max(8, 0.15 * $rowHeight)) {
        throw "Unexpected $gap pixel gap on row $($row + 1) at x=$($button.X)."
    }
    $edges[$row] = $button.X + $button.W
    if ($edges[$row] -gt $right + 1) { throw "Button crosses into the tray on row $($row + 1)." }
    if ($button.Id -ne 'OverflowButton') { $counts[$row]++ }
}
[pscustomobject]@{
    Height = $frame.H
    VisibleButtons = $apps.Count
    ButtonsPerRow = $counts -join ', '
    Overflow = $more.Count -gt 0
    VisibleTrayIcons = $tray.Count
}
