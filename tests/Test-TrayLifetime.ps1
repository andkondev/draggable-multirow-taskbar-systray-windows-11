# Run in Developer PowerShell for Visual Studio. Uses the C++20 compiler
# and standard library. Does not load the mod or connect to Explorer.
[CmdletBinding()]
param([string] $Compiler = 'cl.exe')

$ErrorActionPreference = 'Stop'
$tool = Get-Command -Name $Compiler -CommandType Application -ErrorAction Stop |
    Select-Object -First 1
if ($tool.Name -notin 'cl.exe', 'clang++.exe') {
    throw 'Choose cl.exe or clang++.exe.'
}

# Use the mod's actual release, pruning and replacement decisions. Only
# the shell, weak references and registration of a new entry are simulated.
$mod = Join-Path (Split-Path $PSScriptRoot -Parent) 'mods/andkon-multirow-taskbar.wh.cpp'
$src = [IO.File]::ReadAllText($mod).Replace("`r`n", "`n")

function Get-TrayFragment([string]$Start, [string]$Stop, [bool]$IncludeStop = $true) {
    $i = $src.IndexOf($Start, [StringComparison]::Ordinal)
    if ($i -lt 0) { throw "Missing code for $Start" }
    $j = $src.IndexOf($Stop, $i + $Start.Length, [StringComparison]::Ordinal)
    if ($j -lt 0) { throw "Missing end of $Start" }
    if ($IncludeStop) { $j += $Stop.Length }
    return $src.Substring($i, $j - $i)
}
$pieces = @{
    Enum = Get-TrayFragment 'enum class ElementKind {' "`n};"
    Find = Get-TrayFragment 'TrackedElement* FindTracked(InstanceHandle handle) {' "`n}"
    Forget = Get-TrayFragment 'void ForgetHandle(InstanceHandle handle) {' "`n}"
    Prune = Get-TrayFragment 'void PruneExpiredTrayParents() {' "`n}"
    Flush = Get-TrayFragment 'void FlushDiagReleases(' "`n}"
    Track = Get-TrayFragment 'ElementKind kind) {' 'RememberCurrentThread();' $false
}
$pieces.Track = $pieces.Track.Substring($pieces.Track.IndexOf('{') + 1)
if ($pieces.Track.Length -gt 1000 -or $pieces.Track -notmatch 'FindTracked\(handle\)') {
    throw 'Check the duplicate handle guard against TrackElement.'
}

$harness = @'
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <cstdlib>
#include <deque>
#include <utility>
#include <vector>
using InstanceHandle = uint64_t;
#define CHECK(test) do { if (!(test)) { \
    std::fprintf(stderr, "Tray lifetime check failed on line %d: %s\n", __LINE__, #test); \
    std::exit(1); \
} } while (false)

// Enum

// A zero identity means the original element has expired.
struct Element {
    unsigned id;
    unsigned get() const { return id; }
};
struct TrackedElement {
    InstanceHandle handle;
    ElementKind kind;
    Element element;
    bool dead{}, trayParent{};
};
struct IXamlDiagnosticsTestHooks {
    std::vector<InstanceHandle> released;
    void UnregisterInstance(InstanceHandle h) { released.push_back(h); }
};

std::deque<TrackedElement> g_tracked;
bool g_removalsPending = false;
std::vector<InstanceHandle> g_diagReleasePending, g_diagReleaseHeld;

// Find
// Forget
// Prune
// Flush

void Track(InstanceHandle handle, unsigned element, ElementKind kind) {
    // Track
    g_tracked.push_back({handle, kind, {element}});
}

void Retire() {
    CHECK(g_removalsPending);
    g_removalsPending = false;
    std::erase_if(g_tracked, [](const auto& item) { return item.dead; });
}

int main() {
    using K = ElementKind;
    IXamlDiagnosticsTestHooks hooks;
    // The host and icon-list entries can refer to the same object. The
    // icon list owns the event tokens under a different, synthetic handle.
    constexpr InstanceHandle host=10, list=20, frame=30, icon=40, bar=50, parent=60;
    Track(host, 1, K::TrayHost);
    Track(list, 1, K::TrayItems);
    Track(frame, 2, K::Frame);
    Track(icon, 3, K::Icon);
    Track(bar, 4, K::Repeater);
    Track(parent, 5, K::Inner);
    FindTracked(parent)->trayParent = true;

    // A synthetic handle is never reported by diagnostics. Repeated Add
    // reports queue the real host and include many copies of the same ID.
    for (unsigned i=0; i<512; ++i) {
        const InstanceHandle panel = 1000 + i;
        Track(host, 1, K::TrayHost);
        CHECK(g_tracked.size()==6 && !g_removalsPending);
        g_diagReleasePending = {host, bar, panel, frame, host, icon, panel, frame};
        hooks.released.clear();
        FlushDiagReleases(&hooks, false);
        CHECK((hooks.released == std::vector<InstanceHandle>{host, panel}));
        CHECK((g_diagReleaseHeld == std::vector<InstanceHandle>{frame, icon, bar}));
        CHECK(g_diagReleasePending.empty());
        CHECK(FindTracked(host)->element.get()==1 && FindTracked(list)->element.get()==1);
    }

    // Removing a tracked control makes its held handle releasable.
    ForgetHandle(icon);
    CHECK(!FindTracked(icon));
    Retire();
    hooks.released.clear();
    FlushDiagReleases(&hooks, false);
    CHECK((hooks.released == std::vector<InstanceHandle>{icon}));
    CHECK((g_diagReleaseHeld == std::vector<InstanceHandle>{frame, bar}));

    // A handle collision retires the old host in place. No deque
    // compaction during a callback, and no accidental duplicate entry.
    auto* old = FindTracked(host);
    Track(host, 6, K::TrayHost);
    CHECK(old->dead && g_tracked.size()==6);
    CHECK(FindTracked(host) != old && FindTracked(host)->element.get()==6);
    Retire();
    Track(bar, 8, K::TrayHost);
    CHECK(FindTracked(bar)->kind==K::Repeater && !g_removalsPending);

    FindTracked(host)->element.id = 0;
    FindTracked(list)->element.id = 0;
    FindTracked(parent)->element.id = 0;
    FindTracked(frame)->element.id = 0;
    PruneExpiredTrayParents();
    CHECK(!FindTracked(host) && !FindTracked(list) && !FindTracked(parent));
    CHECK(FindTracked(frame) && FindTracked(bar));
    Retire();
    Track(host, 9, K::TrayHost);
    Track(list, 9, K::TrayItems);
    PruneExpiredTrayParents();
    CHECK(!g_removalsPending && g_tracked.size()==4);
    FindTracked(host)->element.id = 0;
    Track(host, 10, K::Icon);
    CHECK(FindTracked(host)->kind==K::Icon && FindTracked(host)->element.get()==10);
    Retire();

    // A final drain hands back the remaining held IDs once each.
    g_diagReleasePending = {bar, host, 600, frame, host};
    hooks.released.clear();
    FlushDiagReleases(&hooks, true);
    CHECK((hooks.released == std::vector<InstanceHandle>{host, frame, bar, 600}));
    CHECK(g_diagReleaseHeld.empty() && g_diagReleasePending.empty());
    std::puts("Passed 512 tray panel cycles, expiry, handle reuse and final release.");
}
'@
$harness = $harness.Replace("`r`n", "`n")
foreach ($part in $pieces.Keys) {
    $harness = $harness.Replace("// $part`n", $pieces[$part] + "`n")
}

$dir = Join-Path ([IO.Path]::GetTempPath()) ('tray-lifetime-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $dir
try {
    $source = Join-Path $dir 'lifetime.cpp'
    $object = Join-Path $dir 'lifetime.obj'
    $program = Join-Path $dir 'lifetime.exe'
    [IO.File]::WriteAllText($source, $harness)
    if ($tool.Name -eq 'cl.exe') {
        & $tool.Source /nologo /std:c++20 /EHsc /W4 /WX /utf-8 /O2 "/Fo$object" "/Fe$program" $source
    } else {
        & $tool.Source -std=c++20 -Wall -Wextra -Werror -O2 -o $program $source
    }
    if ($LASTEXITCODE) { throw 'Tray lifetime test compilation failed.' }
    & $program
    if ($LASTEXITCODE) { throw 'Tray lifetime test failed.' }
} finally {
    foreach ($path in $source, $object, $program) {
        if (Test-Path -LiteralPath $path -PathType Leaf) { Remove-Item -LiteralPath $path }
    }
    [IO.Directory]::Delete($dir, $false)
}
