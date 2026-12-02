// Test build only: pictures of the game's frames, because a hidden desktop shows none.
#include <windows.h>
#include <d3d11.h>
#include <cstdio>
#include <string>
#include <vector>
static std::string dir() { char b[MAX_PATH]{}; GetEnvironmentVariableA("IW7_TEST_DIR", b, MAX_PATH); return b; }
void say(const char* f, ...) {
    va_list a; va_start(a, f); char b[2000]; vsnprintf(b, sizeof b, f, a); va_end(a);
    FILE* o; if (!fopen_s(&o, (dir() + "\\mod.txt").c_str(), "a")) { fprintf(o, "%6.1f %s\n", GetTickCount64() % 10000000 / 1000.0, b); fclose(o); }
}
static long frames;
static void save(IDXGISwapChain* sc, const std::string& out) {
    ID3D11Texture2D *bb = nullptr, *st = nullptr, *rs = nullptr; ID3D11Device* d = nullptr; ID3D11DeviceContext* c = nullptr;
    if (FAILED(sc->GetBuffer(0, __uuidof(ID3D11Texture2D), (void**)&bb))) return;
    bb->GetDevice(&d); d->GetImmediateContext(&c); D3D11_TEXTURE2D_DESC t; bb->GetDesc(&t); auto src = t;
    t.BindFlags = 0; t.MiscFlags = 0; t.SampleDesc = {1, 0}; t.Usage = D3D11_USAGE_DEFAULT;
    if (src.SampleDesc.Count > 1 && SUCCEEDED(d->CreateTexture2D(&t, nullptr, &rs))) c->ResolveSubresource(rs, 0, bb, 0, t.Format);
    t.Usage = D3D11_USAGE_STAGING; t.CPUAccessFlags = D3D11_CPU_ACCESS_READ;
    D3D11_MAPPED_SUBRESOURCE m;
    if (SUCCEEDED(d->CreateTexture2D(&t, nullptr, &st))) {
        c->CopyResource(st, rs ? rs : bb);
        if (SUCCEEDED(c->Map(st, 0, D3D11_MAP_READ, 0, &m))) {
            FILE* o; std::string tmp = out + ".tmp";
            if (!fopen_s(&o, tmp.c_str(), "wb")) {
                unsigned h[4] = {t.Width, t.Height, (unsigned)t.Format, 0}; fwrite(h, 1, 16, o);
                for (UINT y = 0; y < t.Height; y++) fwrite((char*)m.pData + y * m.RowPitch, 1, t.Width * 4, o);
                fclose(o); MoveFileExA(tmp.c_str(), out.c_str(), MOVEFILE_REPLACE_EXISTING);
            }
            c->Unmap(st, 0);
        } else say("map failed");
    } else say("staging failed");
    say("shot %ux%u format %u samples %u frame %ld", src.Width, src.Height, src.Format, src.SampleDesc.Count, frames);
    if (st) st->Release(); if (rs) rs->Release(); bb->Release(); c->Release(); d->Release();
}
void testFrame(IDXGISwapChain* sc) {
    if (!frames++) say("first frame");
    if (frames % 5 == 0) {
        static std::string want = dir() + "\\shot.ask";
        if (GetFileAttributesA(want.c_str()) != INVALID_FILE_ATTRIBUTES) { DeleteFileA(want.c_str()); save(sc, dir() + "\\frame.raw"); }
    }
    Sleep(15);
}
static LONG CALLBACK fault(EXCEPTION_POINTERS* e) {
    static int n; static MEMORY_BASIC_INFORMATION me{}; if (!me.AllocationBase) VirtualQuery((void*)fault, &me, sizeof me); MEMORY_BASIC_INFORMATION at{}; VirtualQuery(e->ExceptionRecord->ExceptionAddress, &at, sizeof at); if (at.AllocationBase != me.AllocationBase && e->ExceptionRecord->ExceptionCode == 0xC0000005 && n++ < 40) {
        auto c = e->ContextRecord; say("fault at %p, address %p, rcx %llx rdx %llx r8 %llx rax %llx rbx %llx rsi %llx", e->ExceptionRecord->ExceptionAddress, (void*)e->ExceptionRecord->ExceptionInformation[1], c->Rcx, c->Rdx, c->R8, c->Rax, c->Rbx, c->Rsi);
        void* s[12]{}; char b[400]{}; int k = 0; for (int i = 0; i < 400 && k < 12; i++) { auto v = ((unsigned long long*)c->Rsp)[i]; if (v > 0x140001000 && v < 0x141400000) s[k++] = (void*)v; }
        int o = 0; for (int i = 0; i < k; i++) o += snprintf(b + o, sizeof b - o, " %p", s[i]); say("stack%s", b);
    }
    return EXCEPTION_CONTINUE_SEARCH;
}
static void* handler = AddVectoredExceptionHandler(0, fault);
