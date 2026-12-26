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

# Exercise the real app panel check, the retry in SyncOne and the part of
# Paint that hands control back to Windows. Keep the test independent of XAML.
$mod = Join-Path (Split-Path $PSScriptRoot -Parent) 'mods/andkon-multirow-taskbar.wh.cpp'
$src = [IO.File]::ReadAllText($mod).Replace("`r`n", "`n")
function Get-Excerpt([string] $From, [string] $To) {
    $begin = $src.IndexOf($From, [StringComparison]::Ordinal)
    if ($begin -lt 0) { throw "Mod no longer contains $From" }
    $end = $src.IndexOf($To, $begin + $From.Length, [StringComparison]::Ordinal)
    if ($end -lt 0) { throw "Cannot locate $To" }
    $src.Substring($begin, $end - $begin)
}
$canBind = Get-Excerpt 'bool CanBind(Button&' 'void Bind(InstanceHandle'
$part = Get-Excerpt 'struct Part {' 'struct Button {'
$gate = Get-Excerpt '        if (!panel || !g_settings.classicButtons' '        // Only inspect an app'
$retry = Get-Excerpt '            b->lastPass = pass;' '        buttons.erase(it);'
$paint = Get-Excerpt 'void Paint(Button&' '    if (!colors) {'

$harness = @'
#include <algorithm>
#include <cstdint>
#include <cstdio>
#include <memory>
#include <utility>
#include <cstdlib>
#include <string_view>

#define CHECK(test) do { if (!(test)) { \
    std::fprintf(stderr, "Indicator check failed on line %d: %s\n", __LINE__, #test); \
    std::exit(1); \
} } while (false)

// Model a clip being recreated while the renderer still remembers the
// last insets. At constant size, an identical rectangle leaves a new
// clip fully open. Names below mirror those used in the real Part.
namespace clipping {
struct Rect {
    float x, y, width, height;
    bool operator==(const Rect&) const = default;
};
namespace wuxm {
struct RectangleGeometry {
    std::shared_ptr<clipping::Rect> value;
    RectangleGeometry(): value(std::make_shared<clipping::Rect>()) {}
    RectangleGeometry(std::nullptr_t) {}
    void Rect(clipping::Rect r) { *value = r; }
    explicit operator bool() const { return bool(value); }
    bool operator==(const RectangleGeometry&) const = default;
};
}
namespace wux {
struct UIElement { static int ClipProperty() { return 1; } };
struct DependencyProperty { static int UnsetValue() { return -1; } };
}
struct Surface {
    wuxm::RectangleGeometry mask{nullptr};
    int local = wux::DependencyProperty::UnsetValue();
    Rect previous{};
    bool cached = false, visible = true;
    int writes = 0;
};
struct Element {
    Surface* p{};
    explicit operator bool() const { return p != nullptr; }
    auto Clip() const { return p->mask; }
    void Clip(wuxm::RectangleGeometry r) {
        ++p->writes;
        p->mask = r;
        p->local = r ? 1 : 0;
        p->visible = true;
        if (r && (!p->cached || *r.value != p->previous)) {
            Rect v = *r.value;
            p->previous = v;
            p->cached = true;
            p->visible = v.width > 0 && v.height > 0 &&
                         v.x + v.width > 0 && v.y + v.height > 0;
        }
    }
    void ClearValue(int) { Clip(nullptr); p->local = -1; }
    int ReadLocalValue(int) const { return p->local; }
};
namespace winrt {
template<class T> struct weak_ref {
    T target{};
    T get() const { return target; }
};
}
// Cross the 32-bit wrap while exercising both halves of the identifier.
uint32_t GetTickCount() { return 0xfffffffcu; }

// CLIP_IMPL

void CheckClip() {
    Surface surface;
    Element e{&surface};
    Part a;
    a.element.target = e;
    for (int initial : {-1, 0}) {
        surface.local = initial;
        for (int i = 0; i < 8; ++i) {
            CHECK(surface.visible && a.Hide() && !surface.visible);
            auto count = surface.writes;
            CHECK(a.Hide() && surface.writes == count);
            a.Show();
            CHECK(surface.visible && surface.local == initial && !e.Clip());
        }
    }
    CHECK(a.Hide());
    auto earlier = surface.previous;
    a.Show();
    // Another 65,535 masks may be attached across a long-running shell.
    // The original button must still clip when the low word repeats.
    Part b;
    Surface neighbor;
    b.element.target = Element{&neighbor};
    for (int i = 0; i < 65535; ++i) {
        CHECK(b.Hide() && !neighbor.visible);
        b.Show();
    }
    CHECK(a.Hide() && !surface.visible && surface.previous != earlier);
    wuxm::RectangleGeometry foreign;
    foreign.Rect({0, 0, 4, 4});
    e.Clip(foreign);
    CHECK(!a.Hide());
    a.Show();
    CHECK(e.Clip() == foreign && !a.Hide());
    e.ClearValue(1);
    surface.local = 2; // A binding that currently yields no geometry.
    CHECK(!a.Hide() && surface.local == 2);
    a.element.target = {};
    CHECK(!a.Hide());
    a.Show();
}
} // namespace clipping

namespace wux { enum class Visibility { Visible, Collapsed }; }
struct Node {
    bool alive = true, loaded = true;
    double width = 90, height = 48;
    int id, parent, root = 1;
    wux::Visibility visible = wux::Visibility::Visible;
    Node(int n, int up): id(n), parent(up) {}
    explicit operator bool() const { return alive; }
    bool operator==(int value) const { return value == id; }
    bool IsLoaded() const { return loaded; }
    double ActualWidth() const { return width; }
    double ActualHeight() const { return height; }
    auto Visibility() const { return visible; }
    int XamlRoot() const { return root; }
    Node get() const { return *this; }
};
namespace wuxc { using Panel = Node; }
namespace wuxm {
struct VisualTreeHelper { static int GetParent(Node n) { return n.parent; } };
}
struct Group {
    std::wstring_view name;
    bool get() const { return !name.empty(); }
};
auto State(Group g) { return g.name; }
struct Part { Node element; };
struct Button {
    Node button{1,0}, panel{2,1};
    Part pill{{3,2}}, plate{{4,2}};
    Group running{}, common{};
    bool busy = false, reset = false;
    int lastPass = 0, needParts = 0, scans = 0;
    void Reset() { reset = true; }
};
void DiscoverParts(Button& b, Node) { ++b.scans; }

// CAN_BIND
struct { bool classicButtons = true; } g_settings;
// Use the actual retry branch for an existing panel. Bind and Update
// record which path it chose, without registering real event handlers.
void Bind(Button* b) {
    auto panel = b->panel.get();
// GATE
    b->running.name = L"InactiveRunningIndicator";
    b->common.name = L"InactiveNormal";
}
void Update(Button* b) { ++b->needParts; }
void Retry(Button* b, int pass) {
    auto key = b;
    auto panel = b->panel;
    if (panel) {
// RETRY
}

bool g_unloading = false, readable = true, contrastOn = false;
struct HIGHCONTRASTW { unsigned cbSize; unsigned dwFlags = 0; };
constexpr int SPI_GETHIGHCONTRAST = 1, HCF_HIGHCONTRASTON = 1;
bool SystemParametersInfoW(int, int, HIGHCONTRASTW* c, int) {
    c->dwFlags = contrastOn ? HCF_HIGHCONTRASTON : 0;
    return readable;
}
// PAINT
    (void)animate;
}

int main() {
    clipping::CheckClip();
    Button b;
    // The ordinary path avoids scanning for extra parts.
    Retry(&b, 1);
    CHECK(b.running.get() && b.scans == 0);
    Button disabled;
    g_settings.classicButtons = false;
    Retry(&disabled, 1);
    CHECK(!disabled.running.get() && disabled.reset);
    g_settings.classicButtons = true;
    Button busy;
    busy.busy = true;
    Retry(&busy, 1);
    CHECK(!busy.running.get() && busy.lastPass == 1);
    int allowed = 0;
    for (int mask = 0; mask < (1 << 12); ++mask) {
        Button test;
        test.panel.loaded = false;
        if (mask & 1)    test.button.alive = false;
        if (mask & 2)    test.button.loaded = false;
        if (mask & 4)    test.panel.width = 0;
        if (mask & 8)    test.panel.height = 0;
        if (mask & 16)   test.panel.visible = wux::Visibility::Collapsed;
        if (mask & 32)   test.panel.parent = 9;
        if (mask & 64)   test.button.root = 0;
        if (mask & 128)  test.panel.root = 9;
        if (mask & 256)  test.pill.element.alive = false;
        if (mask & 512)  test.pill.element.loaded = false;
        if (mask & 1024) test.pill.element.root = 9;
        if (mask & 2048) test.pill.element.parent = 9;
        Retry(&test, 2);
        CHECK(test.running.get() == (mask == 0));
        allowed += test.running.get();
    }
    CHECK(allowed == 1);
    Button detached;
    detached.panel.loaded = false;
    detached.button.root = detached.panel.root = detached.pill.element.root = 0;
    Retry(&detached, 1);
    CHECK(!detached.running.get());
    Button recycled;
    recycled.panel.loaded = recycled.pill.element.loaded = false;
    Retry(&recycled, 1);
    CHECK(!recycled.running.get());
    recycled.pill.element.loaded = true;
    Retry(&recycled, 2);
    CHECK(recycled.running.get());
    int scans = recycled.scans;
    Retry(&recycled, 3);
    CHECK(recycled.lastPass == 3 && recycled.scans == scans);
    recycled.needParts = 1;
    Retry(&recycled, 4);
    CHECK(recycled.needParts == 2);
    recycled.needParts = 4;
    Retry(&recycled, 5);
    CHECK(recycled.needParts == 4);
    auto paint = [&] {
        recycled.reset = false;
        Paint(recycled, false);
        return !recycled.reset;
    };
    CHECK(paint());
    contrastOn = true;
    CHECK(!paint());
    contrastOn = false;
    readable = false;
    CHECK(!paint());
    readable = true;
    recycled.common.name = L"RequestingAttention";
    CHECK(!paint());
    recycled.common.name = L"RequestingAttentionPointerOver";
    CHECK(!paint());
    recycled.common.name = L"InactiveNormal";
    recycled.running.name = L"UnknownState";
    CHECK(!paint());
    recycled.running.name = L"ActiveRunningIndicator";
    CHECK(paint());
    g_settings.classicButtons = false;
    CHECK(!paint());
    g_settings.classicButtons = true;
    g_unloading = true;
    CHECK(!paint());
    std::puts("Passed mask reuse and ownership, 4096 panel combinations, rebinding and native paint fallbacks.");
}
'@
$harness = $harness.Replace('// CLIP_IMPL', $part)
$harness = $harness.Replace('// CAN_BIND', $canBind).Replace('// GATE', $gate)
$harness = $harness.Replace('// RETRY', $retry).Replace('// PAINT', $paint)

$dir = Join-Path ([IO.Path]::GetTempPath()) ('button-paint-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $dir
try {
    $source = Join-Path $dir 'buttons.cpp'
    $object = Join-Path $dir 'buttons.obj'
    $program = Join-Path $dir 'buttons.exe'
    [IO.File]::WriteAllText($source, $harness)
    if ($tool.Name -eq 'cl.exe') {
        & $tool.Source /nologo /std:c++20 /EHsc /W4 /WX /utf-8 /O2 "/Fo$object" "/Fe$program" $source
    } else {
        & $tool.Source -std=c++20 -Wall -Wextra -Werror -O2 -o $program $source
    }
    if ($LASTEXITCODE) { throw 'Button test compilation failed.' }
    & $program
    if ($LASTEXITCODE) { throw 'Button test failed.' }
} finally {
    foreach ($path in $source, $object, $program) {
        if (Test-Path -LiteralPath $path -PathType Leaf) { Remove-Item -LiteralPath $path }
    }
    [IO.Directory]::Delete($dir, $false)
}
