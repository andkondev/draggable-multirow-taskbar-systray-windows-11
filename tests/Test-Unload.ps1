# Developer PowerShell, x64. Hidden and message-only windows, no taskbar or Windhawk.
$ErrorActionPreference = 'Stop'
$source = Join-Path (Split-Path $PSScriptRoot -Parent) 'mods/andkon-multirow-taskbar.wh.cpp'
$src = [IO.File]::ReadAllText($source).Replace("`r`n", "`n")
function Get-SourcePart([string]$first,[string]$after) {
    $a = $src.IndexOf($first,[StringComparison]::Ordinal)
    if ($a -lt 0) { throw "Missing $first" }
    $b = $src.IndexOf($after,$a+1,[StringComparison]::Ordinal)
    if ($b -lt 0) { throw "Missing $after" }
    $src.Substring($a,$b-$a)
}
$test = @'
#define UNICODE
#define NOMINMAX
#include <windows.h>
#include <algorithm>
#include <vector>
#include <atomic>
#include <mutex>
#include <unordered_map>
#include <condition_variable>
#include <thread>
#include <future>
#include <cstdio>
#include <cstdlib>
#define WH_MOD_ID L"unload-local-test"
#define Wh_Log(...) ((void)0)
#define CHECK(x) do { if (!(x)) { printf("FAIL line %d: %s\n", __LINE__, #x); std::exit(1); } } while(false)
namespace winrt { int to_hresult() { return 0; } }
std::atomic<bool> g_detachUncertain{}, g_unloading{};
std::atomic<int> g_watcherDepth{};
// HELPERS
// STATE
using InstanceHandle = unsigned;
std::vector<InstanceHandle> g_diagReleaseHeld, g_diagReleasePending;
struct IXamlDiagnosticsTestHooks {
    std::vector<unsigned> released;
    void UnregisterInstance(unsigned id) { released.push_back(id); }
};
enum class ElementKind { TrayHost };
struct Item { ElementKind kind; };
Item* FindTracked(unsigned) { return nullptr; }
// FLUSH
enum Mutation { Add, Remove };
struct Element { unsigned Handle; };
struct Relation { unsigned Parent; };
void QueueDiagRelease(unsigned id) { if(id) g_diagReleasePending.push_back(id); }
struct VisualTreeWatcher {
    WatchSubscription m_subscription;
    std::mutex m_callbackThreadIdsMutex;
    std::vector<DWORD> m_callbackThreadIds;
    bool m_disconnectFailed = false, failDisconnect = false;
    int disconnects = 0, applied = 0;
    void Disconnect() { ++disconnects; m_disconnectFailed = failDisconnect; }
    void FinishAdvise(bool);
    void RecordCallbackThread() { m_callbackThreadIds.push_back(GetCurrentThreadId()); }
    // RETIRE
    HRESULT Report(Mutation mutationType, Element element, Relation relation) {
        // REPORT
        ++applied;
        return S_OK;
    }
};
// COMPLETE
void CheckWatcher() {
    VisualTreeWatcher never;
    never.FinishAdvise(false);
    never.Retire();
    CHECK(!never.disconnects && never.Detached());
    VisualTreeWatcher replaced;
    replaced.Report(Add, {4}, {5});
    replaced.Retire();
    CHECK(replaced.disconnects == 0);
    replaced.Report(Add, {7}, {4});
    replaced.Report(Remove, {7}, {});
    replaced.FinishAdvise(true);
    replaced.Retire();
    CHECK(replaced.disconnects == 1 && replaced.applied == 1);
    IXamlDiagnosticsTestHooks hooks;
    FlushDiagReleases(&hooks, true);
    CHECK((hooks.released == std::vector<unsigned>{4,5,7}));
    for (bool success : {true, false}) {
        VisualTreeWatcher w;
        w.failDisconnect = true;
        w.Report(Add, {8}, {});
        w.FinishAdvise(success);
        w.Retire();
        CHECK(w.disconnects == 1 && !w.Detached());
    }
    for (int i = 0; i < 300; ++i) {
        WatchSubscription pending;
        bool worker = false;
        std::thread t([&]{ worker = pending.Complete(true); });
        bool main = pending.Retire();
        t.join();
        CHECK(worker != main && !pending.Retire());
    }
    puts("PASS subscription failures, retirement, late references, 300 ownership races");
}
// WINDOWS
struct Job { DWORD delay; std::atomic<int> calls{0}; };
void WINAPI Work(void* arg) {
    auto& j = *static_cast<Job*>(arg);
    ++j.calls;
    Sleep(j.delay);
}
int wmain(int argc, wchar_t** argv) {
    CHECK(argc == 2);
    auto path = argv[1];
    auto dll = LoadLibrary(path);
    CHECK(dll && FreeLibrary(dll) && !GetModuleHandle(path));
    dll = LoadLibrary(path);
    CHECK(dll);
    auto retain = GetProcAddress(dll, "Retain");
    CHECK(retain && retain());
    CHECK(FreeLibrary(dll) && GetModuleHandle(path) == dll);
    CHECK(!retain());
    puts("PASS disposable DLL unloaded normally, emergency pin survived release and refused reinit");
    CheckWatcher();
    RemovalTest::Run();
    std::promise<HWND> ready;
    auto handle = ready.get_future();
    HANDLE busy = CreateEvent(nullptr,FALSE,FALSE,nullptr);
    std::thread desktop([&] {
        HWND h = CreateWindowEx(0,L"STATIC",L"",0,0,0,0,0,HWND_MESSAGE,nullptr,nullptr,nullptr);
        ready.set_value(h);
        MSG m;
        while (GetMessage(&m,nullptr,0,0)>0) {
            if (m.message == WM_APP) { SetEvent(busy); Sleep((DWORD)m.wParam); }
            else DispatchMessage(&m);
        }
        DestroyWindow(h);
    });
    HWND h = handle.get();
    CHECK(h);
    auto id = GetWindowThreadProcessId(h,nullptr);
    std::atomic<int> depth{};
    auto drain = [&]{return FinishUiCallbacks(depth, GetTickCount64()+2000);};
    Job slow{3400};
    CHECK(RunFromWindowThread(h,Work,&slow));
    CHECK(slow.calls == 1 && !g_detachUncertain && !g_fenceThreads.empty());
    CHECK(drain());
    puts("PASS 3.4s in-flight job returned once, timed-out hook drained");
    auto block = [&](DWORD ms) {
        CHECK(PostMessage(h, WM_APP, ms, 0));
        CHECK(WaitForSingleObject(busy,2000)==WAIT_OBJECT_0);
    };
    block(3400);
    Job quick{0};
    CHECK(ReachUiThread(id,GetTickCount64()+6000,[&](HWND w) {
        return RunFromWindowThread(w,Work,&quick);
    }));
    CHECK(quick.calls == 1 && !g_detachUncertain && drain());
    int attempts=0;
    CHECK(ReachUiThread(id,1,[&](HWND) { return ++attempts == 2; }));
    CHECK(attempts == 2);
    puts("PASS busy thread recovered, stale ticket ignored, expired budget retried");
    RequireThreadFence(id);
    {
        CallbackFrame frame(g_dispatchDepth);
        CHECK(!FinishUiCallbacks(depth,GetTickCount64()+40));
    }
    CHECK(drain());
    block(3900);
    RequireThreadFence(id);
    CHECK(!FinishUiCallbacks(depth,GetTickCount64()+100));
    CHECK(PostThreadMessage(id,WM_QUIT,0,0));
    desktop.join();
    CloseHandle(busy);
    CHECK(!ThreadMayHaveCallbacks(id));
    RequireThreadFence(id);
    CHECK(drain());
    puts("PASS active callback and blocked thread refused, exited thread safe");
}
'@
$parts = @(
    (Get-SourcePart 'struct CallbackFrame {' 'void KeepCallbackCodeLoaded('),
    (Get-SourcePart 'using RunFromWindowThreadProc_t' 'void RequestTaskbarRecalc('),
    (Get-SourcePart 'HWND FindAnyWindowOfThread(' 'bool RunOnTrackedThreads('),
    (Get-SourcePart 'HWND FindAnyWindowOrMessageWindowOfThread(DWORD threadId) {' 'void Wh_ModBeforeUninit()')
)
$test = $test.Replace('// HELPERS',($parts -join [Environment]::NewLine))
$test = $test.Replace('// STATE',(Get-SourcePart 'class WatchSubscription {' 'class VisualTreeWatcher'))
$test = $test.Replace('// RETIRE',(Get-SourcePart 'void Retire() {' 'std::vector<DWORD> GetCallbackThreadIds()'))
$test = $test.Replace('// COMPLETE',(Get-SourcePart 'void VisualTreeWatcher::FinishAdvise(' 'void VisualTreeWatcher::Disconnect()'))
$test = $test.Replace('// FLUSH',(Get-SourcePart 'void FlushDiagReleases(IXamlDiagnosticsTestHooks* testHooks, bool final) {' 'void ArmDiagReleaseTimer('))
$test = $test.Replace('// REPORT',(Get-SourcePart 'CallbackFrame frame(g_watcherDepth);' "    if (mutationType == Add) {`n        // Cheap filter"))
$windows = [IO.File]::ReadAllText((Join-Path $PSScriptRoot 'unload-windows.cpp'))
$removals = @(
    (Get-SourcePart 'bool RunOnTrackedThreads(' 'void ApplyRowsEverywhere(bool forceRecalc = false) {'),
    (Get-SourcePart 'bool IsOurWindow(HWND hwnd) {' 'constexpr BYTE kGripAlpha').Replace('AndkonTaskbarRowFill','Windhawk.Test.Multirow.Fill'),
    (Get-SourcePart 'struct BarWindowRemoval {' 'void WINAPI CreateBarWindowsForCurrentThread'),
    (Get-SourcePart 'bool StopGrips(ULONGLONG' '////////////////////////////////////////////////////////////////////////////////')
)
$windows = $windows.Replace('// REMOVALS',($removals -join [Environment]::NewLine))
$windows = $windows.Replace('// ORDER',(Get-SourcePart 'void Wh_ModBeforeUninit() {' 'void Wh_ModSettingsChanged() {'))
$test = $test.Replace('// WINDOWS',$windows)
# Exercise the real Windows PIN flag only in a disposable child process.
$dll = @'
#define UNICODE
#include <windows.h>
#include <atomic>
std::atomic<bool> g_unloading{false};
void Wh_Log(PCWSTR, ...) {}
// PIN
extern "C" __declspec(dllexport) INT_PTR WINAPI Retain() {
    // GUARD
    g_unloading = true;
    KeepCallbackCodeLoaded(L"test");
    return TRUE;
}
'@
$dll = $dll.Replace('// PIN',(Get-SourcePart 'void KeepCallbackCodeLoaded(' 'using RunFromWindowThreadProc_t'))
$dll = $dll.Replace('// GUARD',(Get-SourcePart 'BOOL Wh_ModInit() {' '    WCHAR path[MAX_PATH];').Replace('BOOL Wh_ModInit() {',''))
$base = Join-Path $env:TEMP ('wh-unload-' + [guid]::NewGuid().ToString('N'))
try {
    [IO.File]::WriteAllText("$base.cpp", $test)
    [IO.File]::WriteAllText("$base-pin.cpp", $dll)
    & cl.exe /nologo /std:c++20 /EHsc /W4 /WX /utf-8 /LD /O2 "/Fo$base-pin.obj" "/Fe$base.dll" "$base-pin.cpp" /link "/IMPLIB:$base.lib"
    if ($LASTEXITCODE) {throw 'Disposable DLL did not compile'}
    & cl.exe /nologo /std:c++20 /EHsc /W4 /WX /utf-8 /O2 "/Fo$base.obj" "/Fe$base.exe" "$base.cpp" user32.lib
    if ($LASTEXITCODE) {throw 'Unload harness did not compile'}
    & "$base.exe" "$base.dll"
    if ($LASTEXITCODE) {throw "Unload harness failed ($LASTEXITCODE)"}
} finally {
    foreach ($suffix in '.cpp','.obj','.exe','-pin.cpp','-pin.obj','.dll','.lib','.exp') {
        if (Test-Path -LiteralPath "$base$suffix") {Remove-Item -LiteralPath "$base$suffix"}
    }
}
