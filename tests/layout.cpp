// Build with a C++20 compiler. No Windows SDK, Windhawk or desktop session needed.
#define ANDKON_GEOMETRY_TEST
#include "../mods/andkon-multirow-taskbar.wh.cpp"

#include <array>
#include <cstdlib>
#include <iostream>
#include <random>
#include <vector>

using namespace RowGeometry;

static void check(bool ok, int line) {
    if (!ok) {
        std::cerr << "Layout regression at line " << line << '\n';
        std::exit(1);
    }
}
#define CHECK(...) check((__VA_ARGS__), __LINE__)

static void searchDocking() {
    for (double scale : {1.0, 1.25, 1.5, 1.75, 2.0, 2.25, 2.5, 3.0}) {
        auto px = [scale](int v) { return int(std::round(v * scale)); };
        for (int rows = 1; rows <= 4; ++rows) {
            for (int step = 40; step <= 80; ++step) {
                for (int start : {43, 55}) {
                    const auto anchor = px(start) + px(2);
                    const auto bar = px(step * rows);
                    const auto dock = PlaceSearch(px(1536), px(864), bar,
                                                  px(800), px(750), anchor, scale);
                    CHECK(static_cast<bool>(dock));
                    CHECK(dock.x + dock.left == anchor);
                    CHECK(dock.right - dock.left == px(220));
                    CHECK(dock.right < dock.width);
                    CHECK(dock.y + dock.height == px(864));
                    CHECK(dock.results == dock.height - bar);
                    CHECK(dock.top >= dock.results + px(2));
                    CHECK(dock.bottom < dock.height);
                    CHECK(std::abs(dock.bottom + dock.top - 2 * dock.height + bar) <= 1);
                }
            }
        }
    }

    // One row with small icons, then a four-row bar with large icons.
    CHECK(PlaceSearch(1920, 1080, 60, 1000, 938, 57, 1.25) ==
          SearchDock{42, 142, 1000, 938, 878, 15, 290, 887, 929});
    CHECK(PlaceSearch(1920, 1080, 240, 1000, 938, 72, 1.25) ==
          SearchDock{57, 142, 1000, 938, 698, 15, 290, 797, 839});
    CHECK(!PlaceSearch(1024, 768, 60, 1000, 720, 57, 1.25));
    CHECK(!PlaceSearch(1920, 1080, 2, 1000, 938, 57, 1.25));
    CHECK(!PlaceSearch(1920, 1080, 60, 1000, 1100, 57, 1.25));
    CHECK(!PlaceSearch(1920, 1080, 720, 1000, 938, 57, 1.25));
    CHECK(!PlaceSearch(1920, 1080, 60, 1000, 938, 0, 1.25));
}

static void searchMargins() {
    struct Thickness { double Left, Top, Right, Bottom; };
    // XAML stores a 43.6-DIP inset (45-unit rows at 125%) rounded to
    // single precision. Both margins must still be recognized on unload.
    Thickness desired{0, 0, 0, (169.0 / 1.25 - 48) / 2};
    auto observed = desired;
    observed.Bottom = static_cast<float>(observed.Bottom);
    CHECK(desired.Bottom != observed.Bottom);
    CHECK(SameThickness(desired, observed));
    for (double scale : {1.0, 1.25, 1.5, 1.75, 2.0}) {
        for (int rows = 2; rows <= 10; ++rows) {
            for (int h = 24; h <= 200; ++h) {
                double pixels = std::round(rows * h * scale);
                desired.Bottom = (pixels / scale - 48) / 2;
                observed.Bottom = static_cast<float>(desired.Bottom);
                CHECK(SameThickness(desired, observed));
                observed.Bottom += 1 / scale;
                CHECK(!SameThickness(desired, observed));
            }
        }
    }
    for (auto m : {Thickness{1, 0, 0, 0}, Thickness{0, 1, 0, 0},
                   Thickness{0, 0, 1, 0}, Thickness{0, 0, 0, 1}})
        CHECK(!SameThickness(m, Thickness{}));
}

static void packing() {
    // A short last slot leaves a gap. Keep the three leading controls'
    // columns reserved for the entire height. The fourth app overflows.
    Pack p{340, 100, 2};
    double x = 0;
    CHECK(p.Next(100, x) && x == 0);
    CHECK(p.Next(100, x) && x == 100);
    CHECK(p.Next(100, x) && x == 200);
    CHECK(p.Next(150, x) && x == 100 && p.row == 1);
    CHECK(!p.Next(110, x) && !p.Next(44, x));
    CHECK(p.extent == 300 && p.gaps == 40);
    CHECK(p.RightMargin(0, false) == -200);
    CHECK(p.RightMargin(-4, false) == -196);
    CHECK(p.RightMargin(0, true) == 0);

    // A fractional rounding difference must not move a whole group.
    Pack rounded{300, 80, 3};
    CHECK(rounded.Next(80, x));
    CHECK(rounded.Next(220.4, x) && rounded.row == 0);
    CHECK(rounded.Next(70, x) && rounded.row == 1 && x == 80);
    CHECK(rounded.gaps == 0);

    // A 1920px, 125% display with 17 pins and 24 labeled windows. The
    // wider proposal fits only at the narrow Search and button size. If
    // Windows takes that proposal the larger buttons overflow again.
    CHECK(RepeatsOverflow(-2129.6, -2169.6, 323.2, 107.2, 3));
    CHECK(!RepeatsOverflow(-2129.6, -2169.6, 107.2, 107.2, 3));
    CHECK(!RepeatsOverflow(-1686.4, -2169.6, 323.2, 107.2, 3));
    CHECK(RepeatsOverflow(-2169.5, -2169.6, 107.2, 323.2, 3));
    CHECK(!RepeatsOverflow(-1700.0, -2169.6, 323.2, 107.2, 2));

    // Simulate two independent displays in alternating layout passes.
    Pack left{1100, 240, 3}, right{500, 160, 3};
    CHECK(left.Next(240, x) && right.Next(160, x));
    for (int i = 0; i < 9; ++i) {
        CHECK(left.Next(100, x) && left.row == i / 8 && x == 240 + 100 * (i % 8));
        CHECK(right.Next(100, x) && right.row == i / 3 && x == 160 + 100 * (i % 3));
    }
    CHECK(!right.Next(100, x) && left.Next(100, x));

    std::mt19937 rng(74163);
    for (int pass = 0; pass < 20000; ++pass) {
        const int rows = 1 + int(rng() % 10);
        const double available = 540 + rng() % 2400;
        const double indent = 40 + rng() % 320;
        Pack mixed{available, indent, rows};
        CHECK(mixed.Next(indent, x) && x == 0);
        double rightEdge = indent;
        int row = 0;
        double gaps = 0;
        for (int j = 0; j < 80; ++j) {
            const double width = 28 + (rng() % 600) / 4.0;
            if (rightEdge + width > available + 0.5) {
                ++row;
                if (row < rows) gaps += std::max(0.0, available - rightEdge);
                rightEdge = indent;
            }
            if (row == rows) {
                CHECK(!mixed.Next(width, x) && !mixed.Next(20, x));
                break;
            }
            CHECK(mixed.Next(width, x));
            CHECK(mixed.row == row && x == rightEdge && x >= indent);
            CHECK(x + width <= available + 0.5);
            rightEdge += width;
        }
        CHECK(mixed.gaps == gaps && mixed.extent <= available + 0.5);
        CHECK(mixed.RightMargin(0, true) == 0);
        CHECK(mixed.RightMargin(0, false) <= 0);
    }
}

static void monitors() {
    for (auto m : std::array<Bounds, 5>{{
            {0, 0, 1920, 1080}, {-2560, -360, 0, 1080}, {1920, 0, 5760, 2160},
            {0, -1080, 1920, 0}, {0, 1080, 1600, 1980}}}) {
        for (int dpi : {96, 120, 144, 168, 192, 240}) {
            const int grip = 4 * dpi / 96;
            for (int rows = 1; rows <= 4; ++rows) {
                const int h = rows * 48 * dpi / 96;
                Bounds e{};
                bool bottom = false;
                Bounds bar{m.left, m.bottom - h, m.right, m.bottom};
                CHECK(VisibleEdge(bar, m, grip, e, bottom) && bottom);
                CHECK(e.left == m.left && e.right == m.right);
                CHECK(e.top == bar.top && e.bottom == bar.top + grip);
                bar = {m.left, m.top, m.right, m.top + h};
                CHECK(VisibleEdge(bar, m, grip, e, bottom) && !bottom);
                CHECK(e.top == bar.bottom - grip && e.bottom == bar.bottom);
                // The reveal strip and partially sliding bars cannot take input.
                for (int y : {2, h / 2, h - 2}) {
                    bar = {m.left, m.bottom - h + y, m.right, m.bottom + y};
                    CHECK(!VisibleEdge(bar, m, grip, e, bottom));
                    bar = {m.left, m.top - y, m.right, m.top + h - y};
                    CHECK(!VisibleEdge(bar, m, grip, e, bottom));
                }
                CHECK(!VisibleEdge({m.left, m.top, m.left + 48, m.bottom}, m, grip, e, bottom));
                CHECK(!VisibleEdge({m.left, m.bottom - 2, m.right, m.bottom}, m, grip, e, bottom));
            }
        }
    }
}

static void drags() {
    // While growing to two rows, the old one-row surface can't hold
    // the centered clock. The same applies to two -> four, but the
    // exact bottom of a centered three-row clock fits in two rows.
    CHECK(!CenteredTrayFits(48, 96, 48));
    CHECK(!CenteredTrayFits(96, 192, 48));
    CHECK(CenteredTrayFits(96, 144, 48));
    CHECK(CenteredTrayFits(95.75, 144, 48));
    CHECK(!CenteredTrayFits(95.0, 144, 48));
    for (int units : {32, 40, 48, 52, 64}) {
        for (int rows = 1; rows <= 10; ++rows) {
            double frame = rows * units;
            CHECK(CenteredTrayFits(frame, frame, units));
            for (int visible = 1; visible <= rows; ++visible) {
                CHECK(CenteredTrayFits(visible * units, frame, units) ==
                      (visible * 2 >= rows + 1));
            }
        }
    }

    CHECK(RowsAtDrag(2, 29, 60, 1, 4) == 2);
    CHECK(RowsAtDrag(2, 30, 60, 1, 4) == 3);
    CHECK(RowsAtDrag(2, -30, 60, 1, 4) == 1);
    CHECK(RowsAtDrag(2, 150, 0, 1, 4) == 2);
    CHECK(RowsAtDrag(3, -600, 60, 2, 4) == 2);
    for (int row = 1; row <= 10; ++row) {
        for (int dest = 1; dest <= 10; ++dest) {
            for (int px : {24, 48, 55, 60, 72, 96, 144, 300}) {
                CHECK(RowsAtDrag(row, (dest - row) * px, px, 1, 10) == dest);
                int prev = 1;
                for (int y = -1200; y <= 1200; ++y) {
                    int now = RowsAtDrag(row, y, px, 1, 10);
                    CHECK(now >= prev && now <= 10);
                    prev = now;
                }
            }
            for (int stage = row; stage > dest;) {
                int next = ShrinkStep(stage, dest);
                CHECK(next == stage - 1 && next >= dest && stage <= 2 * next);
                stage = next;
            }
        }
    }
}

static void notificationArea() {
    struct Run { int span, row = -1, column = -1; };
    std::vector<Run> items(9, {1});
    items.push_back({3});
    CHECK(!PlaceTrayRuns(items, 0));
    CHECK(PlaceTrayRuns(items, 1) == 12);
    CHECK(items.back().column == 9 && items.back().row == 0);
    CHECK(VisibleTrayRows(3, 0, 168.0 / 1.25, 45) == 3);
    for (double scale : {1.0, 1.25, 1.5, 1.75, 2.0}) {
        for (int rows = 2; rows <= 10; ++rows) {
            for (int h = 24; h <= 200; ++h) {
                double surface = (std::floor(rows * h * scale) - 1) / scale;
                CHECK(VisibleTrayRows(rows, 0, surface, h) == rows);
                CHECK(VisibleTrayRows(rows, 0, surface - h, h) == rows - 1);
                CHECK(VisibleTrayRows(rows, rows - 1, surface, h) == rows - 1);
            }
        }
    }
    for (int rows = 1; rows <= 10; ++rows) {
        for (int height : {24, 40, 48, 60, 72, 96, 200}) {
            for (int visible = 1; visible <= 10; ++visible) {
                for (int pending = 0; pending <= 10; ++pending) {
                    int limited = std::min(rows, pending ? pending : rows);
                    CHECK(VisibleTrayRows(rows, pending, height * visible, height)
                          == std::min(limited, visible));
                    CHECK(VisibleTrayRows(rows, pending, height * visible - 0.25, height)
                          == std::min(limited, visible));
                    CHECK(VisibleTrayRows(rows, pending, height * visible - 3, height)
                          == std::min(limited, std::max(1, visible - 1)));
                }
            }
        }
    }
    CHECK(PlaceTrayRuns(items, 3) == 4);
    CHECK(items.back().column == 1 && items.back().row == 2);
    CHECK(PlaceTrayRuns(items, 2) == 6);
    CHECK(items.back().column == 3 && items.back().row == 1);
    CHECK(PlaceTrayRuns(items, 4) == 3);
    CHECK(items.back().column == 0 && items.back().row == 3);
    items.back().span = 4; // Power with percentage.
    CHECK(PlaceTrayRuns(items, 3) == 5 && items.back().row == 2);
    items.back().span = 2; // No battery on a desktop.
    CHECK(PlaceTrayRuns(items, 3) == 4 && items.back().row == 2);
    items.insert(items.end() - 1, {2});
    CHECK(PlaceTrayRuns(items, 3) == 5 && items.back().row == 2);
    items.back().span = 0;
    CHECK(!PlaceTrayRuns(items, 2));
    items.back().span = -1;
    CHECK(!PlaceTrayRuns(items, 3));
    items.assign(2, {2048});
    CHECK(PlaceTrayRuns(items, 2) == 2048);
    items.push_back({1});
    CHECK(!PlaceTrayRuns(items, 3));
    items.clear();
    CHECK(!PlaceTrayRuns(items, 3));

    // Independent minimax partition. Tab order must agree with row order
    // even when placing a later icon in an earlier gap would save space.
    std::mt19937 rng(26300);
    for (int pass = 0; pass < 5000; ++pass) {
        items.assign(rng() % 24, Run{1});
        int extra = rng() % 6;
        for (int i = 0; i < extra; ++i)
            items.push_back({1 + static_cast<int>(rng() % 4)});
        items.push_back({2 + static_cast<int>(rng() % 4)});
        int n = static_cast<int>(items.size());
        std::vector<int> best(n + 1, 0);
        for (int j = 1; j <= n; ++j)
            best[j] = best[j - 1] + items[j - 1].span;
        for (int rows = 2; rows <= 10; ++rows) {
            for (int j = n; j > 0; --j) {
                int width = 0;
                for (int cut = j - 1; cut >= 0; --cut) {
                    width += items[cut].span;
                    best[j] = std::min(best[j], std::max(width, best[cut]));
                }
            }
            int columns = PlaceTrayRuns(items, rows);
            CHECK(columns == best[n]);
            int row = 0, col = 0;
            for (auto const& part : items) {
                CHECK(part.row < rows && part.column >= 0);
                CHECK(part.column + part.span <= columns);
                CHECK((part.row == row && part.column == col) ||
                      (part.row == row + 1 && part.column == 0));
                row = part.row;
                col = part.column + part.span;
            }
        }
    }
}

int main() {
    searchDocking();
    searchMargins();
    notificationArea();
    packing();
    monitors();
    drags();
    std::cout << "PASS: row packing, monitor coordinates, auto-hide edges, drag thresholds\n"
                 "      45,000 notification layouts, Search docking, margins and rounding cases\n";
}
