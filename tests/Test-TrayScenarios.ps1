# Exercise the UIA geometry checker offline. These synthetic controls carry no
# window titles, network names, device details or live application IDs.
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
$checker = Join-Path $PSScriptRoot 'Test-TaskbarLayout.ps1'
$file = [IO.Path]::GetTempFileName()
$surface = [IO.Path]::GetTempFileName()
$script:passed = 0

function New-Box($class, $id, $x, $y, $width, $height = 60) {
    [pscustomobject]@{ Class=$class; Id=$id; X=$x; Y=$y; W=$width; H=$height }
}

function New-TraySnapshot {
    New-Box Taskbar.TaskbarFrameAutomationPeer TaskbarFrame 0 900 1920 180
    New-Box ToggleButton StartButton 0 960 60
    New-Box Taskbar.TaskListButtonAutomationPeer '' 60 900 184
    # Position the last ordinary icon on row 3. Its three neighbors
    # belong to the native status group. The clock is centered separately.
    for ($i = 0; $i -lt 9; ++$i) {
        New-Box SystemTray.NormalButton NotifyItemIcon (1647 + 40 * ($i % 4)) (900 + 60 * [math]::Floor($i / 4)) 40
    }
    New-Box SystemTray.AccentButton SystemTrayIcon 1687 1020 40
    New-Box SystemTray.OmniButtonCenter SystemTrayIcon 1727 1020 40
    New-Box SystemTray.AccentButton SystemTrayIcon 1767 1020 40
    New-Box SystemTray.OmniButton SystemTrayIcon 1812 960 87
    New-Box SystemTray.ShowDesktopButton SystemTrayIcon 1904 900 15 180
}

function Assert-Layout($items, $expected = 3, $reject = '', $buttons = 1) {
    $items | ConvertTo-Json | Set-Content -LiteralPath $file -Encoding UTF8
    try {
        $actual = & $checker -Snapshot $file -ExpectedRows 3 -ExpectedButtons $buttons -IntegratedTray -ExpectedStatusIcons $expected
    } catch {
        if (!$reject -or $_.Exception.Message -notlike "*$reject*") { throw }
        $script:passed++
        return
    }
    if ($reject) { throw "Accepted an invalid snapshot, expected '$reject'." }
    if ($actual.StatusIcons -ne $expected) { throw 'Incorrect status count.' }
    $script:passed++
}

try {
    $items = @(New-TraySnapshot)
    Assert-Layout $items
    $arrow = New-Box SystemTray.AccentText SystemTrayIcon 1607 960 40
    Assert-Layout ($items + $arrow)
    $arrow.X = 1647
    Assert-Layout ($items + $arrow) 3 'Overlapping tray icons'
    $arrow.X = 1604
    Assert-Layout ($items + $arrow) 3 'off its column'
    # UIA can return notification icons in a different order.
    [array]::Reverse($items)
    Assert-Layout $items

    $items = @(New-TraySnapshot)
    $desktop = @($items | Where-Object { $_.X -ne 1767 -or $_.Y -ne 1020 })
    Assert-Layout $desktop 2
    Assert-Layout $desktop 3 'Missing or unexpected'

    $items = @(New-TraySnapshot)
    $items[14].W = 77
    foreach ($item in $items | Where-Object { $_.X -ge 1647 -and $_.X -lt 1812 }) { $item.X -= 40 }
    Assert-Layout $items
    $items[14].W = 150
    Assert-Layout $items 3 'beyond the clock'

    $items = @(New-TraySnapshot)
    $items[12].X += 4
    $items[12].W -= 4
    Assert-Layout $items 3 'off its column'
    $items = @(New-TraySnapshot)
    $items[13].H = 51
    Assert-Layout $items 3 'off its row'
    $items = @(New-TraySnapshot)
    $items[12].X = 1647
    Assert-Layout $items 3 'Overlapping tray icons'
    $items = @(New-TraySnapshot)
    $items[15].Y = 900
    Assert-Layout $items 3 'Clock or desktop'
    $items = @(New-TraySnapshot)
    $items[14].Y += 5
    Assert-Layout $items 3 'outside the frame'
    $items = @(New-TraySnapshot)
    $items[13].W = 0
    Assert-Layout $items 3 'Empty taskbar control'
    # A centered button can still extend beyond a row or the surface.
    $items = @(New-TraySnapshot)
    $items[1].Y = 898
    $items[1].H = 184
    Assert-Layout $items 3 'Launcher outside'
    $items = @(New-TraySnapshot)
    $items[2].Y = 960
    Assert-Layout $items 3 'Empty row'
    $items = @(New-TraySnapshot)
    $next = New-Box Taskbar.TaskListButtonAutomationPeer '' 60 960 184
    $items += $next
    $more = New-Box ToggleButton OverflowButton 244 960 43
    $items += $more
    Assert-Layout $items -buttons 2
    $next.Y = 1020
    $more.Y = 1020
    Assert-Layout $items 3 'Empty row' 2
    $next.Y = 960
    $more.Y = 900
    Assert-Layout $items 3 'follows the overflow' 2
    $more.Y = 960
    $more.X = 241
    Assert-Layout $items 3 'pixel gap' 2
    $next.W = 1546
    $more.X = 1606
    Assert-Layout $items 3 'crosses into the tray' 2
    # Search placement must be checked while the real editor owns focus.
    # Earlier builds could center the launcher but put the input above it.
    $items = @(New-TraySnapshot)
    $items[2].X = 340
    $items += New-Box ToggleButton SearchButton 60 900 280 180
    $items | ConvertTo-Json | Set-Content -LiteralPath $file -Encoding UTF8
    function Assert-Search($y, $end, $focused, $reject = '', $x = 60, $width = 280) {
        @([pscustomobject]@{ Class='RichEditBox'; Id='SearchTextBox'; X=$x; Y=$y; W=$width; H=40; Focus=$focused }
          New-Box WebView2Standalone.Controls.WebView2 '' 61 60 968 ($end - 60)
        ) | ConvertTo-Json | Set-Content -LiteralPath $surface -Encoding UTF8
        try {
            $actual = & $checker -Snapshot $file -ExpectedRows 3 -SearchSnapshot $surface -IntegratedTray
        } catch {
            if (!$reject -or $_.Exception.Message -notlike "*$reject*") { throw }
            $script:passed++
            return
        }
        if ($reject) { throw "Accepted an invalid Search layout, expected '$reject'." }
        $report = $actual.SearchPlacement
        if (!$report -or $report.EditorCenterOffset -ne $y - 970 -or $report.ResultsGap -ne 900 - $end) {
            throw 'Incorrect Search placement report.'
        }
        $script:passed++
    }
    Assert-Search 970 884 $true
    Assert-Search 971 884 $true
    # At 125% the 224-DIP launcher slot contains a 220-DIP editor.
    # UIA rounds the left gutter to either two or three physical pixels.
    Assert-Search 970 884 $true -x 62 -width 275
    Assert-Search 970 884 $true -x 63 -width 275
    Assert-Search 970 884 $true 'Center offset' -x 64 -width 275
    Assert-Search 970 884 $true 'Center offset' -x 56 -width 288
    Assert-Search 972 884 $true 'Center offset'
    Assert-Search 799 542 $true 'Center offset'
    Assert-Search 970 912 $true 'Unexpected clearance'
    Assert-Search 970 542 $true 'Unexpected clearance'
    Assert-Search 970 884 $false 'focused Search editor'
    Write-Output "PASS $script:passed offline tray and Search checks"
} finally {
    Remove-Item -LiteralPath $file, $surface
}
