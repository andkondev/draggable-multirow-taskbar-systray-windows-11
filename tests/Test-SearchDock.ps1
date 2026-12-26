# Run in Developer PowerShell for Visual Studio. Uses the C++20 compiler
# and Windows SDK. Does not load the mod or connect to Explorer.
[CmdletBinding()]
param([string] $Compiler = 'cl.exe')

$ErrorActionPreference = 'Stop'
$tool = Get-Command -Name $Compiler -CommandType Application -ErrorAction Stop |
    Select-Object -First 1
if ($tool.Name -notin 'cl.exe', 'clang++.exe') {
    throw 'Choose cl.exe or clang++.exe.'
}

# Use the live window checks with test doubles for DWM and user32. In
# particular, a normal topmost test window can sit behind the Search UI.
$mod = Join-Path (Split-Path $PSScriptRoot -Parent) 'mods/andkon-multirow-taskbar.wh.cpp'
$src = [IO.File]::ReadAllText($mod).Replace("`r`n", "`n")
function Get-Method([string]$signature) {
    $i = $src.IndexOf($signature, [StringComparison]::Ordinal)
    if ($i -lt 0 -or $i -ne $src.LastIndexOf($signature, [StringComparison]::Ordinal)) {
        throw "Missing or ambiguous Search method $signature"
    }
    $end = $src.IndexOf("`n    }", $i, [StringComparison]::Ordinal)
    if ($end -lt 0) { throw "Missing end of $signature" }
    $src.Substring($i, $end + 6 - $i)
}

$harness = @'
#ifdef NDEBUG
#undef NDEBUG
#endif
#include <cassert>
#include <cmath>
#include <cstdio>
#include <utility>
namespace Simulated {
using HWND = const char*;
using DWORD = unsigned;
constexpr int GA_ROOT=2, GWL_EXSTYLE=-20, DWMWA_CLOAKED=14, WS_EX_TOPMOST=8;
constexpr int SWP_NOSIZE=1, SWP_NOMOVE=2, SWP_NOZORDER=4,
              SWP_NOACTIVATE=16, SWP_NOOWNERZORDER=512;
constexpr HWND HWND_TOP=nullptr;
struct POINT { int x, y; };
struct RECT { int left, top, right, bottom; };
bool FAILED(int result) { return result < 0; }

struct Scenario {
    HWND window="Search", barWindow="Explorer", other="floating tool";
    HWND hit=window, foreground=window;
    bool raised=false, cloaked=false, allowRaise=true;
    int windowStyle=WS_EX_TOPMOST, raises=0, resizes=0, visibility=0;
    struct { int x=42, y=142, left=15, right=290, top=887, bottom=929; } target;
    RECT shortened{42,0,1042,900}, actual=shortened, barRect{0,840,1920,1080};
    int priorHeight=938;
    static constexpr int moveFlags=SWP_NOSIZE|SWP_NOACTIVATE|SWP_NOZORDER|SWP_NOOWNERZORDER;

    int DwmGetWindowAttribute(HWND w, int what, DWORD* out, unsigned size) {
        assert(w == window && what == DWMWA_CLOAKED && size == sizeof(DWORD));
        if (visibility < 0) return -1;
        *out = static_cast<DWORD>(visibility);
        return 0;
    }
    HWND GetAncestor(HWND at, int type) { assert(type == GA_ROOT); return at; }
    HWND WindowFromPoint(POINT p) { assert(p.x == 194 && p.y == 1050); return hit; }
    HWND GetForegroundWindow() { return foreground; }
    int GetWindowLongPtr(HWND w, int id) {
        assert(w == window && id == GWL_EXSTYLE);
        return windowStyle;
    }
    bool GetWindowRect(HWND w, RECT* rect) {
        assert(w == window || w == barWindow);
        *rect = w == window ? actual : barRect;
        return true;
    }
    void SetWindowPos(HWND w, HWND after, int, int, int width, int height, int how) {
        assert(w == window && after == HWND_TOP);
        assert((how & (SWP_NOACTIVATE|SWP_NOMOVE|SWP_NOOWNERZORDER)) ==
                      (SWP_NOACTIVATE|SWP_NOMOVE|SWP_NOOWNERZORDER));
        if (how & SWP_NOSIZE) {
            assert(!(how & SWP_NOZORDER));
            ++raises;
            if (allowRaise) hit = window;
        } else {
            assert((how & SWP_NOZORDER) && width == 1000 && height == 938);
            ++resizes;
        }
    }

    // visibility
    // hit testing
    // recovery
};

void TestCalls() {
    Scenario app;
    for (int i = 0; i < 100; ++i) {
        app.visibility = 2;
        assert(!app.CheckVisibility(app.window));
        app.visibility = -1; // An unavailable DWM read must not swallow the next opening.
        assert(!app.CheckVisibility(app.window));
        app.visibility = 0;
        assert(app.CheckVisibility(app.window));
        assert(!app.CheckVisibility(app.window));
    }

    app.hit = app.other;
    assert(app.CanEdit() && !app.raises);
    app.hit = app.barWindow;
    app.foreground = app.other;
    assert(!app.CanEdit() && !app.raises);
    app.foreground = app.window;
    app.windowStyle = 0;
    assert(!app.CanEdit() && !app.raises);
    app.windowStyle = WS_EX_TOPMOST;
    assert(app.CanEdit() && app.raises == 1);
    app.raised = app.allowRaise = false;
    app.hit = app.barWindow;
    assert(!app.CanEdit() && !app.CanEdit() && app.raises == 2);

    for (int i = 0; i < 10; ++i) {
        Scenario test;
        if (i == 1) test.actual.bottom = test.barRect.top; // Continued drag after fallback.
        if (i == 2) test.actual.left++;
        if (i == 3) test.actual.top++;
        if (i == 4) test.actual.right++;
        if (i == 5) test.actual.bottom = 880;
        if (i == 6) test.actual.bottom = test.priorHeight;
        if (i == 7) test.actual.bottom = test.barRect.top - 5; // Ten rounded rows.
        if (i == 8) test.actual.bottom = test.barRect.top - 6;
        if (i == 9) test.actual.bottom = test.barRect.top + 1;
        test.UndoShortening(test.window);
        test.UndoShortening(test.window);
        assert(test.resizes == (i < 2 || i == 7 ? 1 : 0) && !test.priorHeight);
    }
}
} // namespace Simulated

// Use real GDI regions, but never touch an actual window.
#define WIN32_LEAN_AND_MEAN
#define NOMINMAX
#include <windows.h>
#define ANDKON_GEOMETRY_TEST
#include "andkon-multirow-taskbar.wh.cpp"

namespace Regions {
struct Surface { HRGN saved = nullptr; ~Surface() { if (saved) DeleteObject(saved); } };
using HWND = Surface*;
int SetWindowRgn(HWND w, HRGN value, BOOL) {
    if (w->saved) DeleteObject(w->saved);
    w->saved = value;
    return 1;
}
int GetWindowRgn(HWND w, HRGN out) {
    return w->saved ? CombineRgn(out, w->saved, nullptr, RGN_COPY) : ERROR;
}

// region type

struct Case {
    RowGeometry::SearchDock target{}, shown{};
    Region original, applied;
    int corrections = 0;
    // region clipping
};

void TestClips() {
    for (double scale : {1., 1.25, 1.5, 1.75, 2.}) {
        auto px = [=](int dip) { return static_cast<int>(std::round(dip * scale)); };
        auto at = [=](int rows) {
            return RowGeometry::PlaceSearch(px(1536), px(864), px(48 * rows),
                px(800), px(750), px(45), scale);
        };
        Surface window;
        Case dock;
        for (int from = 1; from <= 4; ++from) {
            for (int to = 1; to <= 4; ++to) {
                auto before = at(from), after = at(to);
                assert(before && after);
                dock.target = after;
                dock.shown = {};
                assert(dock.Clip(&window));
                assert(PtInRegion(window.saved, 0, after.results - 1));
                assert(!PtInRegion(window.saved, after.left, after.top));
                dock.shown = before;
                assert(dock.Clip(&window));
                auto in = [&](int x, int y) { return PtInRegion(window.saved, x, y) != 0; };
                // Growth from one row would expose stale results. Growth
                // by one row on a taller bar can admit both editors.
                const bool fits = to <= from || (from >= 2 && to == from + 1);
                assert(in(after.left, after.top) == fits);
                assert(in(before.left, before.top));
                assert(!in(after.left - 1, after.top) && !in(after.right, after.top));
                dock.shown = after;
                assert(dock.Clip(&window));
                assert(in(after.left, after.top) && in(after.right - 1, after.bottom - 1));
                assert(!in(after.left, after.top - 1) && !in(after.left, after.bottom));
                assert(!dock.corrections && !dock.original.value);
            }
        }
    }
}
} // namespace Regions

int main() {
    Simulated::TestCalls();
    Regions::TestClips();
    std::puts("Passed Search visibility, occlusion, size recovery and 80 clip transitions.");
}
'@
$harness = $harness.Replace('// visibility', (Get-Method 'bool CheckVisibility(HWND hwnd) noexcept {'))
$harness = $harness.Replace('// hit testing', (Get-Method 'bool CanEdit() {'))
$harness = $harness.Replace('// recovery', (Get-Method 'void UndoShortening(HWND hwnd) noexcept {'))

$start = $src.IndexOf("struct Region {", [StringComparison]::Ordinal)
$end = $src.IndexOf("struct Dock {", [StringComparison]::Ordinal)
if ($start -lt 0 -or $end -le $start) { throw 'Missing Search region type' }
$harness = $harness.Replace('// region type', $src.Substring($start, $end - $start))
$harness = $harness.Replace('// region clipping', (Get-Method 'bool Clip(HWND hwnd) {'))
$include = Split-Path -Parent $mod
$dir = Join-Path ([IO.Path]::GetTempPath()) ('search-dock-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $dir
try {
    $source = Join-Path $dir 'dock.cpp'
    $object = Join-Path $dir 'dock.obj'
    $program = Join-Path $dir 'dock.exe'
    [IO.File]::WriteAllText($source, $harness)
    if ($tool.Name -eq 'cl.exe') {
        & $tool.Source /nologo /std:c++20 /EHsc /W4 /WX /utf-8 /O2 "/I$include" "/Fo$object" "/Fe$program" $source gdi32.lib
    } else {
        & $tool.Source -std=c++20 -Wall -Wextra -Werror -O2 "-I$include" -o $program $source -lgdi32
    }
    if ($LASTEXITCODE) { throw 'Search dock test compilation failed.' }
    & $program
    if ($LASTEXITCODE) { throw 'Search dock test failed.' }
} finally {
    foreach ($path in $source, $object, $program) {
        if (Test-Path -LiteralPath $path -PathType Leaf) { Remove-Item -LiteralPath $path }
    }
    [IO.Directory]::Delete($dir, $false)
}
