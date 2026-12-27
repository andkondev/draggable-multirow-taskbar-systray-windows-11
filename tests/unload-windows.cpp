// Included by Test-Unload.ps1. Real dispatch, cleanup passes, and unload order.
// Hidden test windows only. Stand-ins replace Explorer, XAML, and the pin call.
namespace RemovalTest {
std::atomic<int> g_activeDragCallbacks{};
std::mutex g_threadsMutex, g_fillClassMutex;
std::vector<DWORD> g_trackedThreads;
HWND mockBar;
constexpr WCHAR kGripClassName[] = L"Windhawk.Test.Multirow.Grip";
HMODULE GetCurrentModuleHandle() { return GetModuleHandle(nullptr); }
bool IsShellBar(HWND w) { return w == mockBar; }
LRESULT CALLBACK GripWndProc(HWND w, UINT m, WPARAM a, LPARAM b) {
    return DefWindowProc(w, m, a, b);
}
LRESULT CALLBACK FillProc(HWND w, UINT m, WPARAM a, LPARAM b) {
    return DefWindowProc(w, m, a, b);
}
// REMOVALS

namespace SearchLayout { constexpr bool isHost = false; void Stop(bool) {} }
namespace TrayVisibility { void Shutdown() {} }
namespace Taskbars { std::mutex windowsMutex; std::vector<HWND> windows; }
void JoinAdviseThreads() {}
void RequestTaskbarRecalc(bool) {}
bool pinned;
void KeepCallbackCodeLoaded(PCWSTR) { pinned = true; }
bool UnregisterGripClass() {
    return UnregisterClass(kGripClassName, GetCurrentModuleHandle()) ||
           GetLastError() == ERROR_CLASS_DOES_NOT_EXIST;
}
std::atomic<int> order;
void WINAPI RestoreAllForCurrentThread(void*) { CHECK(++order == 1); }
void WINAPI FinalDiagReleaseForCurrentThread(void*) { CHECK(++order == 2); }
struct Watcher {
    bool present;
    explicit operator bool() const { return present; }
    Watcher* operator->() { return this; }
    void Retire() {}
    Watcher TestHooks() { return *this; }
    void* get() { return nullptr; }
    auto GetCallbackThreadIds() { return g_trackedThreads; }
    bool Detached() { return true; }
    void detach() { present = false; }
    void operator=(std::nullptr_t) { present = false; }
};
Watcher ExchangeVisualTreeWatcher(std::nullptr_t) {
    return {!g_trackedThreads.empty()};
}
std::vector<Watcher> g_retiredWatchers;
// ORDER

enum class Mode { Normal, SettingsFill, BusyGrip, BusyFill, EarlyStall, Expired, Gone, Blocked };
void Check(Mode mode) {
    const bool grip = mode != Mode::BusyFill && mode != Mode::Blocked &&
                      mode != Mode::SettingsFill;
    const bool tracked = mode == Mode::Normal || mode == Mode::EarlyStall;
    const bool blocked = mode == Mode::Blocked;
    auto app = GetCurrentModuleHandle();
    pinned = false;
    order = 0;
    g_unloading = false;
    std::promise<HWND> ready;
    auto release = CreateEvent(nullptr, TRUE, FALSE, nullptr);
    CHECK(release);
    std::thread ui([&] {
        WNDCLASS wc{};
        wc.lpfnWndProc = grip ? GripWndProc : FillProc;
        wc.hInstance = app;
        wc.lpszClassName = grip ? kGripClassName : kBackingClass;
        CHECK(RegisterClass(&wc));
        mockBar = CreateWindowEx(WS_EX_NOACTIVATE, L"STATIC", L"", WS_POPUP,
                             0,0,1,1,nullptr,nullptr,app,nullptr);
        HWND target = CreateWindowEx(WS_EX_NOACTIVATE, wc.lpszClassName, L"",
                        grip ? WS_POPUP : WS_CHILD, 0,0,1,1,mockBar,nullptr,app,nullptr);
        CHECK(mockBar && target && !IsWindowVisible(target) && !IsWindowVisible(mockBar));
        MSG msg;
        PeekMessage(&msg, nullptr, 0,0, PM_NOREMOVE);
        ready.set_value(target);
        if (blocked) {
            CHECK(WaitForSingleObject(release, 45000) == WAIT_OBJECT_0);
        } else if (mode != Mode::Normal && mode != Mode::SettingsFill) {
            Sleep(3600);
            if (mode == Mode::Gone) CHECK(DestroyWindow(target));
        }
        while (GetMessage(&msg, nullptr,0,0) > 0) DispatchMessage(&msg);
        CHECK(DestroyWindow(mockBar));
    });
    HWND target = ready.get_future().get();
    auto tid = GetWindowThreadProcessId(target, nullptr);
    CHECK(tid && (grip || BackingFor(mockBar) == target));
    g_trackedThreads.clear();
    if (tracked) {
        g_trackedThreads.push_back(tid);
        Wh_ModBeforeUninit();
        CHECK(!!IsWindow(target) == (mode == Mode::EarlyStall));
    }
    if (mode == Mode::SettingsFill) {
        CHECK(StopBarFills());
    } else if (mode == Mode::Expired) {
        CHECK(StopGrips(1));
        CHECK(FinishUiCallbacks(g_activeDragCallbacks, 1));
        CHECK(UnregisterGripClass());
    } else {
        Wh_ModUninit();
        CHECK(pinned == blocked);
    }
    CHECK(order == (tracked ? 2 : 0));
    CHECK(!g_detachUncertain && !g_dispatchDepth && !g_activeDragCallbacks);
    CHECK(!!IsWindow(target) == blocked && IsWindow(mockBar));
    if (blocked) {
        SetEvent(release);
        CHECK(StopBarFills(GetTickCount64() + 6000));
        CHECK(!IsWindow(target));
    }
    CHECK(g_fenceThreads.empty());
    CHECK(PostThreadMessage(tid, WM_QUIT, 0,0));
    ui.join();
    CloseHandle(release);
}
void Run() {
    Check(Mode::Normal);
    Check(Mode::EarlyStall);
    puts("PASS tracked restore and diagnostic release in production unload order");
    Check(Mode::SettingsFill);
    puts("PASS settings change removed the background without unloading");
    Check(Mode::BusyGrip);
    Check(Mode::BusyFill);
    Check(Mode::Expired);
    Check(Mode::Gone);
    puts("PASS late grip and background removal, expired budget fence, disappearing target");
    Check(Mode::Blocked);
    puts("PASS blocked window requested retention and recovered after release");
}
} // namespace RemovalTest
