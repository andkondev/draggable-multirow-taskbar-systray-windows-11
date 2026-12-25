// Build with a C++20 compiler. No Windows SDK, Windhawk or desktop session needed.
#define ANDKON_GEOMETRY_TEST
#include "../mods/andkon-multirow-taskbar.wh.cpp"

#include <array>
#include <cstdlib>
#include <iostream>
#include <random>

using namespace RowGeometry;

static void check(bool ok, int line) {
    if (!ok) {
        std::cerr << "Layout regression at line " << line << '\n';
        std::exit(1);
    }
}
#define CHECK(...) check((__VA_ARGS__), __LINE__)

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

int main() {
    packing();
    monitors();
    drags();
    std::cout << "PASS: row packing, monitor coordinates, auto-hide edges and drag thresholds\n";
}
