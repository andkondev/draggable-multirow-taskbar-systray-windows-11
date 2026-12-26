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

# The mod is installed from a single file. Compile its actual column update
# method against a small test double so this test cannot drift to a copy.
$mod = Join-Path (Split-Path $PSScriptRoot -Parent) 'mods/andkon-multirow-taskbar.wh.cpp'
$src = [IO.File]::ReadAllText($mod).Replace("`r`n", "`n")
$begin = $src.IndexOf('    enum class GridUpdate ', [StringComparison]::Ordinal)
if ($begin -lt 0) { throw 'Cannot find the live grid update in the mod.' }
$end = $src.IndexOf("`n    }`n", $begin, [StringComparison]::Ordinal)
if ($end -lt 0) { throw 'Cannot find the end of the column update method.' }
$method = $src.Substring($begin, $end + 6 - $begin)
if ($method -notmatch 'GridUpdate SetGridColumns\(') {
    throw 'Check the test double against the current TrayLayout method.'
}

$harness = @'
#include <cstdio>
#include <cstdlib>
#include <limits>
#include <initializer_list>

#define CHECK(test) do { if (!(test)) { \
    std::fprintf(stderr, "Grid check failed on line %d: %s\n", __LINE__, #test); \
    std::exit(1); \
} } while (false)

namespace wuxc {
enum class Orientation { Horizontal, Vertical };
struct Properties {
    int columns = 4;
    int writes = 0;
    double width = 32;
    double height = 48;
    bool throwOnRead = false;
    bool throwOnWrite = false;
    Orientation direction = Orientation::Horizontal;
};
struct WrapGrid {
    Properties* p;
    WrapGrid(Properties* props) : p(props) {}
    explicit operator bool() const { return p != nullptr; }
    double ItemWidth() const { return p->width; }
    double ItemHeight() const { return p->height; }
    auto Orientation() const -> wuxc::Orientation { return p->direction; }
    int MaximumRowsOrColumns() const {
        if (p->throwOnRead) throw 1;
        return p->columns;
    }
    void MaximumRowsOrColumns(int n) {
        if (p->throwOnWrite) throw 2;
        ++p->writes;
        p->columns = n;
    }
};
struct Panel {
    Properties* grid;
    bool present = true;
    explicit operator bool() const { return present; }
    template<class T> T try_as() const { return T(grid); }
};
struct ItemsControl {
    Panel root;
    int identity = 3;
    int ItemsPanel() const { return identity; }
    Panel ItemsPanelRoot() const { return root; }
};
}

struct Layout {
    int wrapTemplate;
    int templateColumns;
    // PRODUCTION_METHOD
};

int main() {
    using Result = Layout::GridUpdate;
    int cases = 0;
    for (int requested = 1; requested <= 32; ++requested) {
        for (int original = 1; original <= 32; ++original) {
            for (int previous = 1; previous <= 32; ++previous) {
                // A recreated grid starts at its template's original width.
                for (bool recreated : {false, true}) {
                    wuxc::Properties props;
                    int initial = recreated ? original : previous;
                    props.columns = initial;
                    wuxc::ItemsControl list{{&props}};
                    Layout state{3, original};
                    auto result = state.SetGridColumns(list, previous, requested, 32, 48);
                    CHECK(props.columns == requested);
                    CHECK(props.writes == (initial == requested ? 0 : 1));
                    CHECK(result == (props.writes ? Result::Adjusted : Result::Unchanged));
                    int writes = props.writes;
                    CHECK(state.SetGridColumns(list, requested, requested, 32, 48)
                          == Result::Unchanged);
                    CHECK(props.writes == writes);
                    ++cases;
                }
            }
        }
    }

    int fallback = 0;
    for (int scenario = 0; scenario < 12; ++scenario) {
        Layout state{3, 4};
        wuxc::Properties props;
        props.columns = 6;
        wuxc::ItemsControl list{{&props}};
        switch (scenario) {
            case 0: list.identity = 5; break;
            case 1: list.root.present = false; break;
            case 2: list.root.grid = nullptr; break;
            case 3: props.direction = wuxc::Orientation::Vertical; break;
            case 4: props.width = 26; break;
            case 5: props.height = 47; break;
            case 6: props.columns = 9; break;
            case 7: state.wrapTemplate = 0; break;
            case 8: list.identity = 0; break;
            case 9: props.throwOnRead = true; break;
            case 10: props.throwOnWrite = true; break;
            case 11: props.width = std::numeric_limits<double>::quiet_NaN(); break;
        }
        int initial = props.columns;
        CHECK(state.SetGridColumns(list, 6, 6, 32, 48) == Result::Unchanged);
        CHECK(state.SetGridColumns(list, 6, 7, 32, 48) == Result::Rebuild);
        CHECK(props.writes == 0 && props.columns == initial);
        fallback += 2;
    }
    std::printf("Passed %d active or recreated grids with repeats and %d fallback checks.\n",
                cases, fallback);
}
'@

$dir = Join-Path ([IO.Path]::GetTempPath()) ('tray-grid-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $dir
try {
    $source = Join-Path $dir 'grid.cpp'
    $object = Join-Path $dir 'grid.obj'
    $program = Join-Path $dir 'grid.exe'
    [IO.File]::WriteAllText($source, $harness.Replace('    // PRODUCTION_METHOD', $method))
    if ($tool.Name -eq 'cl.exe') {
        & $tool.Source /nologo /std:c++20 /EHsc /W4 /WX /utf-8 /O2 "/Fo$object" "/Fe$program" $source
    } else {
        & $tool.Source -std=c++20 -Wall -Wextra -Werror -O2 -o $program $source
    }
    if ($LASTEXITCODE) { throw 'Grid test compilation failed.' }
    & $program
    if ($LASTEXITCODE) { throw 'Grid test failed.' }
} finally {
    foreach ($path in $source, $object, $program) {
        if (Test-Path -LiteralPath $path -PathType Leaf) { Remove-Item -LiteralPath $path }
    }
    [IO.Directory]::Delete($dir, $false)
}
