// The console for the cheats: the key left of 1, F1 or Shift+Enter opens it. Drawn over the finished frame; keys are
// taken from the game's window. Calls of Direct3D and the window are passed on; none of the game's code is touched.
#define NOMINMAX
#define _CRT_SECURE_NO_WARNINGS
#include <windows.h>
#include <d3d11_1.h>
#include <d3dcompiler.h>
#include <algorithm>
#include <cmath>
#include <cstdio>
#include <map>
#include <cstring>
#include <deque>
#include <mutex>
#include <string>
#include <vector>
#include "iw7.h"
#ifdef IW7_TEST
void testFrame(IDXGISwapChain* chain);
#endif
namespace {
const char* const NAMES[] = { "cg_drawGun", "cg_fov", "cheats", "clear", "demigod", "enemy", "give", "god", "help", "hero", "jump_height", "kill", "killall", "money", "noclip", "notarget", "player_sustainAmmo", "r_fullbright",
    "set", "setviewpos", "sf_use_ignoreammo", "support", "take", "timescale", "ufo", "unlockall", "wave", "weapons", "where" };
const char* const HELP[] = { "god, demigod, notarget, noclip, ufo, kill", "give all | ammo | health | rifles | smgs | lmgs | snipers | shotguns | pistols | launchers | <weapon>", "take all | ammo | <weapon>     weapons: lists them",
    "where     setviewpos x y z [yaw pitch]", "timescale 0.05-10     cg_fov 1-160     cg_drawGun 0|1     jump_height n", "player_sustainAmmo 1: never reload     sf_use_ignoreammo 1: spare ammo never runs out", "killall     unlockall     set <variable> <value>", "Survival: wave n, money [n], enemy, hero, support (each says more when typed alone)" };
std::mutex lock; bool open, eatChar; std::string input; std::deque<std::string> lines; std::vector<std::string> history; size_t historyAt, scroll;
WNDPROC gameProc; HWND window; bool unicode; ULONGLONG hint;
const size_t MOST = 300;
void print(const std::string& s) { for (size_t a = 0; a <= s.size();) { size_t e = std::min(s.find('|', a), s.size()); lines.push_back(s.substr(a, e - a)); a = e + 1; } while (lines.size() > MOST) lines.pop_front(); }
void submit() {
    std::string line = input.substr(std::min(input.find_first_not_of(" /\\"), input.size())); input.clear(); scroll = 0;
    if (line.empty()) return;
    if (history.empty() || history.back() != line) history.push_back(line);
    historyAt = history.size(); lines.push_back("]" + line);
    if (!_stricmp(line.c_str(), "clear")) lines.clear();
    else if (!_stricmp(line.c_str(), "help") || !_stricmp(line.c_str(), "cheats")) for (auto h : HELP) lines.push_back(h);
    else cheatLine(line.c_str());
}
void recall(int step) { if (history.empty()) return; historyAt = (size_t)std::clamp((int)historyAt + step, 0, (int)history.size()); input = historyAt < history.size() ? history[historyAt] : ""; }
void complete() {
    if (input.empty() || input.find(' ') != std::string::npos) return;
    std::vector<std::string> n; for (auto x : NAMES) if (!_strnicmp(x, input.c_str(), input.size())) n.push_back(x);
    if (n.empty()) return;
    size_t c = n[0].size(); for (auto& x : n) for (size_t i = 0; i < c; i++) if (i >= x.size() || tolower(x[i]) != tolower(n[0][i])) c = i;
    if (n.size() > 1 && c <= input.size()) for (auto& x : n) lines.push_back("    " + x);
    input = n[0].substr(0, c) + (n.size() == 1 ? " " : "");
}
void key(WPARAM vk) {
    switch (vk) {
    case VK_RETURN: submit(); break;
    case VK_BACK: if (!input.empty()) input.pop_back(); break;
    case VK_TAB: complete(); break;
    case VK_UP: recall(-1); break;
    case VK_DOWN: recall(1); break;
    case VK_PRIOR: scroll = std::min(scroll + 8, lines.size()); break;
    case VK_NEXT: scroll -= std::min<size_t>(scroll, 8); break;
    case VK_ESCAPE: open = false; break;
    }
}
// A terminal's screen: these keys and the mouse go to the script instead of the game (WASD, use and melee stay the game's).
float cursorX = 0.5f, cursorY = 0.5f, aspect = 16.0f / 9; int uiWas;
const char* uiKey(WPARAM vk) {
    switch (vk) {
    case VK_ESCAPE: return "esc"; case VK_BACK: return "back"; case VK_RETURN: return "enter"; case VK_SPACE: return "enter"; case VK_UP: return "up"; case VK_DOWN: return "down";
    case VK_LEFT: return "left"; case VK_RIGHT: return "right"; case VK_PRIOR: return "pgup"; case VK_NEXT: return "pgdn"; case VK_HOME: return "home"; case VK_END: return "end"; case VK_TAB: return "tab";
    }
    return nullptr;
}
void cursorMoved() { uiAt((int)((cursorX - 0.5f) * aspect * 480), (int)(cursorY * 480)); }
bool uiMouse(const RAWMOUSE& m) {   // true: eaten
    if (!(m.usFlags & MOUSE_MOVE_ABSOLUTE) && (m.lLastX || m.lLastY)) {
        const float s = 1.0f / 1080; cursorX = std::clamp(cursorX + m.lLastX * s / aspect, 0.0f, 1.0f); cursorY = std::clamp(cursorY + m.lLastY * s, 0.0f, 1.0f); cursorMoved();
    }
    if (m.usButtonFlags & RI_MOUSE_LEFT_BUTTON_DOWN) { cursorMoved(); uiEvent("click"); }
    if (m.usButtonFlags & RI_MOUSE_RIGHT_BUTTON_DOWN) uiEvent("esc");
    if (m.usButtonFlags & RI_MOUSE_WHEEL) uiEvent((short)m.usButtonData > 0 ? "wheelup" : "wheeldown");
    return true;
}
bool uiInput(UINT msg, WPARAM wp, LPARAM lp) {   // true when the screen used the message
    const int mode = uiMode();
    if (mode != uiWas) { uiWas = mode; cursorX = 0.5f; cursorY = 0.5f; }
    if (!mode || open) return false;
    if (msg == WM_KEYDOWN || msg == WM_SYSKEYDOWN) { const char* k = uiKey(wp); if (!k) return false; eatChar = true; if (!(lp & 1 << 30) || strcmp(k, "esc")) uiEvent(k); return true; }
    if (msg == WM_KEYUP || msg == WM_SYSKEYUP) return uiKey(wp) != nullptr;
    if (msg == WM_CHAR && eatChar) return true;
    if (msg >= WM_MOUSEFIRST && msg <= WM_MOUSELAST) return mode == 1;
    if (msg == WM_INPUT) {
        RAWINPUT r; UINT n = sizeof r; if (GetRawInputData((HRAWINPUT)lp, RID_INPUT, &r, &n, sizeof r.header) == (UINT)-1) return false;
        if (r.header.dwType == RIM_TYPEKEYBOARD) return uiKey(r.data.keyboard.VKey) != nullptr;
        if (r.header.dwType == RIM_TYPEMOUSE) return mode == 1 ? uiMouse(r.data.mouse) : false;
    }
    return false;
}
bool handle(UINT msg, WPARAM wp, LPARAM lp) {   // true when the console used the message
    if (msg == WM_INPUT) return false;
    std::lock_guard g(lock);
    if (msg == WM_KEYDOWN) {
        eatChar = (lp >> 16 & 0xFF) == 0x29 || wp == VK_F1 || (wp == VK_RETURN && GetKeyState(VK_SHIFT) < 0);
        if (eatChar) { if (!(lp & 1 << 30)) open = !open; return true; }
        if (!open) return uiInput(msg, wp, lp);
        eatChar = wp == VK_RETURN || wp == VK_BACK || wp == VK_TAB || wp == VK_ESCAPE; key(wp); return true;
    }
    if (msg == WM_CHAR || msg == WM_DEADCHAR) {
        if (eatChar) return true;
        if (!open) return uiInput(msg, wp, lp);
        if (msg == WM_CHAR && wp >= 32 && wp < 127 && input.size() < 250) input += (char)wp;
        return true;
    }
    return uiInput(msg, wp, lp);
}
bool rawKey(LPARAM lp) { RAWINPUTHEADER h; UINT n = sizeof h; return open && GetRawInputData((HRAWINPUT)lp, RID_HEADER, &h, &n, sizeof h) == sizeof h && h.dwType == RIM_TYPEKEYBOARD; }
LRESULT CALLBACK windowProc(HWND w, UINT m, WPARAM a, LPARAM b) {
    if (handle(m, a, b)) return 0;
    if (m == WM_INPUT && (rawKey(b) || [&] { std::lock_guard g(lock); return uiInput(m, a, b); }())) return unicode ? DefWindowProcW(w, m, a, b) : DefWindowProcA(w, m, a, b);
    return unicode ? CallWindowProcW(gameProc, w, m, a, b) : CallWindowProcA(gameProc, w, m, a, b);
}
void takeKeys(IDXGISwapChain* sc) {
    DXGI_SWAP_CHAIN_DESC d; if (window && IsWindow(window)) return;
    if (FAILED(sc->GetDesc(&d)) || !d.OutputWindow) return;
    window = d.OutputWindow; unicode = IsWindowUnicode(window);
    gameProc = (WNDPROC)(unicode ? SetWindowLongPtrW(window, GWLP_WNDPROC, (LONG_PTR)windowProc) : SetWindowLongPtrA(window, GWLP_WNDPROC, (LONG_PTR)windowProc));
    say("window %p, keys from %p", window, gameProc);
}
// ---- drawing ----
const int ATLAS = 512; const UINT QUADS = 12000;
struct Vertex { float x, y, u, v; unsigned color; };
struct Pipe {
    ID3D11Device* device{}; ID3DDeviceContextState* state{}; ID3D11VertexShader* vs{}; ID3D11PixelShader* ps{}; ID3D11InputLayout* layout{}; ID3D11Buffer* vb{}; ID3D11ShaderResourceView* atlas{};
    ID3D11BlendState* blend{}; ID3D11RasterizerState* raster{}; ID3D11DepthStencilState* depth{}; ID3D11SamplerState* sampler{}; ID3D11RasterizerState* clip{}; bool ok{};
} pipe; int cellW, cellH, fontH;
const char SHADER[] = "struct V{float4 p:SV_Position;float2 t:T;float4 c:C;};Texture2D t:register(t0);SamplerState s:register(s0);"
    "V vs(float2 p:P,float2 u:T,float4 c:C){V o;o.p=float4(p,0,1);o.t=u;o.c=c;return o;}float4 ps(V v):SV_Target{return float4(v.c.rgb,v.c.a*(v.t.x<0?1:t.Sample(s,v.t).r));}";
void drop() { for (IUnknown* u : std::initializer_list<IUnknown*>{ pipe.state, pipe.vs, pipe.ps, pipe.layout, pipe.vb, pipe.atlas, pipe.blend, pipe.raster, pipe.depth, pipe.sampler, pipe.clip }) if (u) u->Release(); pipe = {}; }
bool makeAtlas(ID3D11Device* d, int height) {
    BITMAPINFO info{}; info.bmiHeader = { sizeof info.bmiHeader, ATLAS, -ATLAS, 1, 32, BI_RGB }; void* bits = nullptr;
    HDC dc = CreateCompatibleDC(nullptr); HBITMAP bmp = CreateDIBSection(dc, &info, DIB_RGB_COLORS, &bits, nullptr, 0);
    HFONT font = CreateFontA(-height, 0, 0, 0, FW_NORMAL, 0, 0, 0, ANSI_CHARSET, 0, 0, ANTIALIASED_QUALITY, FIXED_PITCH, "Consolas");
    if (!dc || !bmp || !font || !bits) return false;
    HGDIOBJ ob = SelectObject(dc, bmp), of = SelectObject(dc, font); TEXTMETRICA tm; GetTextMetricsA(dc, &tm); cellW = tm.tmAveCharWidth; cellH = tm.tmHeight;
    SetTextColor(dc, RGB(255, 255, 255)); SetBkColor(dc, 0);
    for (int c = 0; c < 95; c++) { const char ch = (char)(32 + c); TextOutA(dc, c % 16 * (cellW + 2), c / 16 * (cellH + 2), &ch, 1); }
    GdiFlush(); std::vector<unsigned char> px(ATLAS * ATLAS); for (size_t i = 0; i < px.size(); i++) px[i] = ((unsigned char*)bits)[i * 4 + 1];
    DeleteObject(SelectObject(dc, of)); DeleteObject(SelectObject(dc, ob)); DeleteDC(dc);
    D3D11_TEXTURE2D_DESC t{ (UINT)ATLAS, (UINT)ATLAS, 1, 1, DXGI_FORMAT_R8_UNORM, { 1, 0 }, D3D11_USAGE_IMMUTABLE, D3D11_BIND_SHADER_RESOURCE }; D3D11_SUBRESOURCE_DATA sd{ px.data(), (UINT)ATLAS };
    ID3D11Texture2D* x = nullptr; if (FAILED(d->CreateTexture2D(&t, &sd, &x))) return false;
    const bool ok = SUCCEEDED(d->CreateShaderResourceView(x, nullptr, &pipe.atlas)); x->Release(); return ok;
}
bool make(ID3D11Device* d, int height) {
    if (pipe.device == d && fontH == height) return pipe.ok;
    drop(); pipe.device = d; fontH = height;
    static auto compile = (pD3DCompile)(void*)[] { wchar_t p[MAX_PATH]; GetSystemDirectoryW(p, MAX_PATH); wcscat_s(p, L"\\d3dcompiler_47.dll"); HMODULE m = LoadLibraryW(p); return m ? GetProcAddress(m, "D3DCompile") : nullptr; }();
    ID3DBlob *v = nullptr, *p = nullptr; ID3D11Device1* d1 = nullptr; const D3D_FEATURE_LEVEL fl = d->GetFeatureLevel();
    const D3D11_INPUT_ELEMENT_DESC in[] = { { "P", 0, DXGI_FORMAT_R32G32_FLOAT, 0, 0 }, { "T", 0, DXGI_FORMAT_R32G32_FLOAT, 0, 8 }, { "C", 0, DXGI_FORMAT_R8G8B8A8_UNORM, 0, 16 } };
    D3D11_BUFFER_DESC bd{ QUADS * 6 * (UINT)sizeof(Vertex), D3D11_USAGE_DYNAMIC, D3D11_BIND_VERTEX_BUFFER, D3D11_CPU_ACCESS_WRITE };
    D3D11_BLEND_DESC b{}; b.RenderTarget[0] = { TRUE, D3D11_BLEND_SRC_ALPHA, D3D11_BLEND_INV_SRC_ALPHA, D3D11_BLEND_OP_ADD, D3D11_BLEND_ONE, D3D11_BLEND_ONE, D3D11_BLEND_OP_ADD, 0xF };
    D3D11_RASTERIZER_DESC r{ D3D11_FILL_SOLID, D3D11_CULL_NONE }; r.DepthClipEnable = TRUE; D3D11_DEPTH_STENCIL_DESC z{}; D3D11_SAMPLER_DESC s{ D3D11_FILTER_MIN_MAG_MIP_POINT, D3D11_TEXTURE_ADDRESS_CLAMP, D3D11_TEXTURE_ADDRESS_CLAMP, D3D11_TEXTURE_ADDRESS_CLAMP };
    pipe.ok = compile && SUCCEEDED(compile(SHADER, sizeof SHADER - 1, nullptr, nullptr, nullptr, "vs", "vs_4_0", 0, 0, &v, nullptr)) && SUCCEEDED(compile(SHADER, sizeof SHADER - 1, nullptr, nullptr, nullptr, "ps", "ps_4_0", 0, 0, &p, nullptr))
        && SUCCEEDED(d->CreateVertexShader(v->GetBufferPointer(), v->GetBufferSize(), nullptr, &pipe.vs)) && SUCCEEDED(d->CreatePixelShader(p->GetBufferPointer(), p->GetBufferSize(), nullptr, &pipe.ps))
        && SUCCEEDED(d->CreateInputLayout(in, 3, v->GetBufferPointer(), v->GetBufferSize(), &pipe.layout)) && SUCCEEDED(d->CreateBuffer(&bd, nullptr, &pipe.vb)) && SUCCEEDED(d->CreateBlendState(&b, &pipe.blend))
        && SUCCEEDED(d->CreateRasterizerState(&r, &pipe.raster)) && [&] { D3D11_RASTERIZER_DESC r2 = r; r2.ScissorEnable = TRUE; return SUCCEEDED(d->CreateRasterizerState(&r2, &pipe.clip)); }() && SUCCEEDED(d->CreateDepthStencilState(&z, &pipe.depth)) && SUCCEEDED(d->CreateSamplerState(&s, &pipe.sampler)) && makeAtlas(d, height)
        && SUCCEEDED(d->QueryInterface(__uuidof(ID3D11Device1), (void**)&d1)) && SUCCEEDED(d1->CreateDeviceContextState(d->GetCreationFlags() & D3D11_CREATE_DEVICE_SINGLETHREADED ? D3D11_1_CREATE_DEVICE_CONTEXT_STATE_SINGLETHREADED : 0, &fl, 1, D3D11_SDK_VERSION, __uuidof(ID3D11Device1), nullptr, &pipe.state));
    if (v) v->Release(); if (p) p->Release(); if (d1) d1->Release(); say("console drawing: %d", pipe.ok); return pipe.ok;
}
struct Page {
    std::vector<Vertex> v; float w, h;
    void quad(float x, float y, float cx, float cy, unsigned color, float u, float t, float du, float dt) {
        auto at = [&](float a, float b, float c, float e) { return Vertex{ a / w * 2 - 1, 1 - b / h * 2, c, e, color }; };
        const Vertex a = at(x, y, u, t), b = at(x + cx, y, u + du, t), c = at(x, y + cy, u, t + dt), e = at(x + cx, y + cy, u + du, t + dt); v.insert(v.end(), { a, b, c, c, b, e });
    }
    void poly(const float* xs, const float* ys, int n, unsigned color) {   // a triangle or a four-cornered shape, solid
        auto at = [&](int i) { return Vertex{ xs[i] / w * 2 - 1, 1 - ys[i] / h * 2, -1, -1, color }; };
        v.insert(v.end(), { at(0), at(1), at(2) }); if (n == 4) v.insert(v.end(), { at(0), at(2), at(3) });
    }
    void text(float x, float y, const std::string& s, unsigned color) {
        for (unsigned char c : s) { if (c > 32 && c < 127) quad(x, y, (float)cellW, (float)cellH, color, (float)((c - 32) % 16 * (cellW + 2)) / ATLAS, (float)((c - 32) / 16 * (cellH + 2)) / ATLAS, (float)cellW / ATLAS, (float)cellH / ATLAS); x += cellW; }
    }
};

// ---- the minimap: the script sends where things are 20 times a second; drawn every frame, each thing sliding from where
// it was shown to where it was last sent over one server frame, the view turning with the player.
struct Blip { float x, y, fx, fy, tx, ty; char kind; int flags; unsigned seen; };
struct Minimap {
    unsigned count = 0, gen = 0; ULONGLONG got = 0, gridAt = 0; float span = 50; bool on = false;
    float x = 0, y = 0, yaw = 0, fx = 0, fy = 0, fyaw = 0, tx = 0, ty = 0, tyaw = 0;
    std::map<int, Blip> blips; std::string grid; float gx = 0, gy = 0, step = 0, wide = 0; int reach = 0; std::vector<char> cells;
} mm;
float turnTo(float a, float b) { return fmodf(b - a + 540.f, 360.f) - 180.f; }
bool mapFrame() {
    static char b[4096]; const ULONGLONG now = GetTickCount64();
    if (now - mm.gridAt > 500) {   // the ground: new each run
        mm.gridAt = now;
        if (mapValue(1, b, sizeof b) && mm.grid != b) {
            mm.grid = b; char hex[2100] = ""; float gx, gy, st, wd; int r;
            mm.cells.clear(); mm.step = 0;
            if (sscanf(b + 15, "%f %f %f %d %f %2099s", &gx, &gy, &st, &r, &wd, hex) == 6 && r > 0 && r < 60) {
                mm.gx = gx; mm.gy = gy; mm.step = st; mm.reach = r; mm.wide = wd; const size_t n = (size_t)(2 * r + 1) * (2 * r + 1);
                mm.cells.assign(n, 0); say("map ground: reach %d step %.0f edge %.0f", r, st, wd);
                for (size_t i = 0; i < n && i / 4 < strlen(hex); i++) { const char c = hex[i / 4]; const int v = c <= '9' ? c - '0' : c - 'a' + 10; mm.cells[i] = (v >> (3 - i % 4)) & 1; }
            }
        }
    }
    if (!mapValue(0, b, sizeof b)) return mm.on = false;
    unsigned count; int on, used = 0; float x, y, yaw;
    if (sscanf(b + 14, "%u %d %f %f %f%n", &count, &on, &x, &y, &yaw, &used) != 5) return mm.on = false;
    if (count != mm.count) {   // a new server frame: everything starts from where it is shown now
        const bool first = !mm.count || now - mm.got > 1000;
        mm.span = first ? 50.f : std::clamp((float)(now - mm.got), 30.f, 150.f); mm.count = count; mm.got = now; mm.gen++;
        mm.fx = first ? x : mm.x; mm.fy = first ? y : mm.y; mm.fyaw = first ? yaw : mm.yaw; mm.tx = x; mm.ty = y; mm.tyaw = yaw;
        if (std::abs(x - mm.x) + std::abs(y - mm.y) > 600) { mm.fx = x; mm.fy = y; }
        const char* q = b + 14 + used; char kind; int id, n, flags;
        while (sscanf(q, " %c%d %f %f%n", &kind, &id, &x, &y, &n) == 4) {
            q += n; flags = 0; if (kind == 'e' && sscanf(q, " %d%n", &flags, &n) == 1) q += n;
            auto [it, fresh] = mm.blips.try_emplace(kind * 100000 + id, Blip{ x, y, x, y, x, y, kind, flags, mm.gen });
            Blip& e = it->second; e.flags = flags; e.seen = mm.gen;
            if (fresh || std::abs(x - e.x) + std::abs(y - e.y) > 400) { e.fx = e.x = x; e.fy = e.y = y; } else { e.fx = e.x; e.fy = e.y; }
            e.tx = x; e.ty = y;
        }
        for (auto i = mm.blips.begin(); i != mm.blips.end();) i = i->second.seen == mm.gen ? std::next(i) : mm.blips.erase(i);
    }
    const float k = std::min(1.0f, (float)(now - mm.got) / mm.span);
    mm.x = mm.fx + (mm.tx - mm.fx) * k; mm.y = mm.fy + (mm.ty - mm.fy) * k; mm.yaw = mm.fyaw + turnTo(mm.fyaw, mm.tyaw) * k;
    for (auto& [id, e] : mm.blips) { e.x = e.fx + (e.tx - e.fx) * k; e.y = e.fy + (e.ty - e.fy) * k; }
    return mm.on = on && now - mm.got < 400;   // a paused or loading game sends nothing: no map
}
void mapDraw(Page& p) {
    const float s = p.h / 480, L = 12 * s, T = 12 * s, S = 114 * s, cx = L + 57 * s, cy = T + 57 * s, k = 0.036f * s, rim = 57 * s;
    const float a = mm.yaw * 3.14159265f / 180, sn = sinf(a), cs = cosf(a);
    auto at = [&](float wx, float wy, float& sx, float& sy) { const float dx = wx - mm.x, dy = wy - mm.y; sx = (dx * sn - dy * cs) * k; sy = (dx * cs + dy * sn) * k; };
    p.quad(L, T, S, S, 0x8C100A05, -1, -1, 0, 0);
    if (mm.step > 0) {   // the ground
        const int r = mm.reach, n = 2 * r + 1; const float h = mm.step * 0.52f;
        for (int i = 0; i < n; i++) for (int j = 0; j < n; j++) {
            if (!mm.cells[(size_t)i * n + j]) continue;
            const float wx = mm.gx + (i - r) * mm.step, wy = mm.gy + (j - r) * mm.step; float mx, my; at(wx, wy, mx, my);
            if (std::abs(mx) > rim + h * k * 1.5f || std::abs(my) > rim + h * k * 1.5f) continue;
            float xs[4], ys[4]; const float ox[4] = { -h, h, h, -h }, oy[4] = { -h, -h, h, h };
            for (int c = 0; c < 4; c++) { at(wx + ox[c], wy + oy[c], xs[c], ys[c]); xs[c] = cx + xs[c]; ys[c] = cy - ys[c]; }
            p.poly(xs, ys, 4, 0x47DBC29E);
        }
        for (int i = 0; i < 96; i++) {   // the arena's edge
            float xs[4], ys[4]; const float a0 = i * 6.2831853f / 96, a1 = (i + 1) * 6.2831853f / 96;
            const float rr[4] = { mm.wide - 25, mm.wide - 25, mm.wide + 25, mm.wide + 25 }, aa[4] = { a0, a1, a1, a0 };
            for (int c = 0; c < 4; c++) { at(mm.gx + cosf(aa[c]) * rr[c], mm.gy + sinf(aa[c]) * rr[c], xs[c], ys[c]); xs[c] = cx + xs[c]; ys[c] = cy - ys[c]; }
            p.poly(xs, ys, 4, 0xCC3366FF);
        }
    }
    for (int pass = 0; pass < 3; pass++) for (auto& [id, e] : mm.blips) {   // terminals, then allies, then enemies on top
        if (e.kind != "dfe"[pass]) continue;
        float mx, my; at(e.x, e.y, mx, my); const float half = (e.kind == 'd' ? 3.5f : 2.75f) * s, most = rim - half;
        if (std::abs(mx) > most || std::abs(my) > most) { if (e.kind == 'f' || e.kind == 'e' && !(e.flags & 2)) continue; mx = std::clamp(mx, -most, most); my = std::clamp(my, -most, most); }
        const unsigned color = e.kind == 'd' ? 0xFF4DD1FF : e.kind == 'f' ? 0xFF80FF66 : (e.flags & 1 ? 0x803340FF : 0xFF3340FF);
        p.quad(cx + mx - half, cy - my - half, 2 * half, 2 * half, color, -1, -1, 0, 0);
    }
    { const float xs[3] = { cx, cx - 4 * s, cx + 4 * s }, ys[3] = { cy - 6 * s, cy + 4 * s, cy + 4 * s }; p.poly(xs, ys, 3, 0xF2FFFFFF); }   // the player
    for (int i = 0; i < 4; i++) p.quad(i == 2 ? L + S - s : L, i == 1 ? T + S - s : T, i < 2 ? S : s, i < 2 ? s : S, 0x66CCB399, -1, -1, 0, 0);
}
void draw(IDXGISwapChain* sc) {
    { std::string a; while (cheatAnswer(a)) { std::lock_guard g(lock); print(a); } }
    takeKeys(sc); const bool tip = !open && GetTickCount64() < hint, cursor = !open && uiMode() == 1, map = mapFrame() && !open; if (!open && !tip && !cursor && !map) return;
    ID3D11Texture2D* bb = nullptr; ID3D11Device* d = nullptr; ID3D11DeviceContext* c = nullptr; ID3D11DeviceContext1* c1 = nullptr; ID3D11RenderTargetView* rt = nullptr;
    if (FAILED(sc->GetBuffer(0, __uuidof(ID3D11Texture2D), (void**)&bb))) return;
    D3D11_TEXTURE2D_DESC t; bb->GetDesc(&t); bb->GetDevice(&d); d->GetImmediateContext(&c);
    if (make(d, std::clamp((int)t.Height / 60, 14, 32)) && SUCCEEDED(d->CreateRenderTargetView(bb, nullptr, &rt)) && SUCCEEDED(c->QueryInterface(__uuidof(ID3D11DeviceContext1), (void**)&c1))) {
        Page p{ {}, (float)t.Width, (float)t.Height }; if (map) mapDraw(p); const UINT mapped = (UINT)p.v.size();
        { std::lock_guard g(lock); aspect = p.w / p.h;
          if (cursor) {   // an arrow: a dark edge, then the light inside
              const float s = std::max(1.0f, p.h / 1080), x = cursorX * p.w, y = cursorY * p.h;
              for (int pass = 0; pass < 2; pass++) for (int i = 0; i < 18; i++) {
                  const float wd = i < 13 ? i * 0.75f + 1 : (18 - i) * 0.6f + 1, e = pass ? 0 : 1.5f;
                  p.quad(x - e * s + (i >= 13 ? (i - 12) * 1.2f * s : 0), y + (i - e) * s, (wd + 2 * e) * s, (1 + (pass ? 0 : 2 * e)) * s, pass ? 0xFF4CD1FF : 0xE0101010, -1, -1, 0, 0);
              }
          }
          if (tip || open) {
          if (tip) { const char* s = "Cheats: F1 or Shift+Enter, then help"; p.text(p.w - (float)(strlen(s) + 2) * cellW, 8, s, 0xFFFFFFFF); }
          const float h = tip ? 0 : (float)((int)t.Height / 2); const int rows = (int)h / cellH - 1; const size_t wide = (size_t)std::max(20, (int)t.Width / cellW - 2);
          if (!tip) {
          p.quad(0, 0, p.w, h, 0xD0101010, -1, -1, 0, 0); p.quad(0, h, p.w, 2, 0xFF3080B0, -1, -1, 0, 0);
          p.text(6, h - cellH - 2, "]" + input + (GetTickCount64() / 400 % 2 ? "_" : ""), 0xFFFFFFFF);
          std::vector<std::string> shown; for (size_t i = lines.size() - std::min(scroll, lines.size()); i-- > 0 && (int)shown.size() < rows;) {
              std::vector<std::string> part; std::string s = lines[i]; while (s.size() > wide) { size_t e = s.rfind(' ', wide); if (e == std::string::npos || !e) e = wide; part.push_back(s.substr(0, e)); s = "  " + s.substr(std::min(e + 1, s.size())); }
              part.push_back(s); shown.insert(shown.end(), part.rbegin(), part.rend()); }
          for (int i = 0; i < rows && i < (int)shown.size(); i++) p.text(6, h - (i + 2) * cellH - 2, shown[i], 0xFFD0D0D0); } } }
        if (p.v.size() > QUADS * 6) p.v.resize(QUADS * 6);
        ID3DDeviceContextState* old = nullptr; c1->SwapDeviceContextState(pipe.state, &old);
        D3D11_MAPPED_SUBRESOURCE m; if (SUCCEEDED(c->Map(pipe.vb, 0, D3D11_MAP_WRITE_DISCARD, 0, &m))) {
            memcpy(m.pData, p.v.data(), p.v.size() * sizeof(Vertex)); c->Unmap(pipe.vb, 0);
            const UINT stride = sizeof(Vertex), off = 0; D3D11_VIEWPORT vp{ 0, 0, p.w, p.h, 0, 1 };
            c->OMSetRenderTargets(1, &rt, nullptr); c->OMSetBlendState(pipe.blend, nullptr, ~0u); c->OMSetDepthStencilState(pipe.depth, 0); c->RSSetState(pipe.raster); c->RSSetViewports(1, &vp);
            c->IASetInputLayout(pipe.layout); c->IASetPrimitiveTopology(D3D11_PRIMITIVE_TOPOLOGY_TRIANGLELIST); c->IASetVertexBuffers(0, 1, &pipe.vb, &stride, &off);
            c->VSSetShader(pipe.vs, nullptr, 0); c->PSSetShader(pipe.ps, nullptr, 0); c->PSSetShaderResources(0, 1, &pipe.atlas); c->PSSetSamplers(0, 1, &pipe.sampler);
            if (mapped) { const float s = p.h / 480; const D3D11_RECT box{ (LONG)(12 * s), (LONG)(12 * s), (LONG)(126 * s + 1), (LONG)(126 * s + 1) }; c->RSSetScissorRects(1, &box); c->RSSetState(pipe.clip); c->Draw(mapped, 0); c->RSSetState(pipe.raster); }
            if (p.v.size() > mapped) c->Draw((UINT)p.v.size() - mapped, mapped);
            ID3D11RenderTargetView* none = nullptr; c->OMSetRenderTargets(1, &none, nullptr);
        }
        c1->SwapDeviceContextState(old, nullptr); if (old) old->Release();
    }
    if (c1) c1->Release(); if (rt) rt->Release(); if (c) c->Release(); if (d) d->Release(); bb->Release();
}
using Present = HRESULT(STDMETHODCALLTYPE*)(IDXGISwapChain*, UINT, UINT);
using Create = HRESULT(STDMETHODCALLTYPE*)(IDXGIFactory*, IUnknown*, DXGI_SWAP_CHAIN_DESC*, IDXGISwapChain**);
Present present0; Create create0;
void entry(void* obj, int slot, void* fn, void** old) {
    void** v = *(void***)obj; DWORD p; if (v[slot] == fn || !VirtualProtect(&v[slot], 8, PAGE_READWRITE, &p)) return;
    *old = v[slot]; v[slot] = fn; VirtualProtect(&v[slot], 8, p, &p);
}
HRESULT STDMETHODCALLTYPE present1(IDXGISwapChain* sc, UINT i, UINT f) {
    if (!(f & DXGI_PRESENT_TEST)) draw(sc);
#ifdef IW7_TEST
    testFrame(sc);
#endif
    return present0(sc, i, f);
}
HRESULT STDMETHODCALLTYPE create1(IDXGIFactory* fa, IUnknown* dev, DXGI_SWAP_CHAIN_DESC* d, IDXGISwapChain** sc) {
    HRESULT h = create0(fa, dev, d, sc);
    if (d) say("swap chain %ux%u windowed %d -> %lx", d->BufferDesc.Width, d->BufferDesc.Height, d->Windowed, h);
    if (SUCCEEDED(h) && sc && *sc) entry(*sc, 8, (void*)present1, (void**)&present0);
    return h;
}
}
void consoleHint() { if (!hint) hint = GetTickCount64() + 30000; }
void consoleDevice(ID3D11Device* device) {
    IDXGIDevice* x = nullptr; IDXGIAdapter* a = nullptr; IDXGIFactory* f = nullptr;
    if (SUCCEEDED(device->QueryInterface(__uuidof(IDXGIDevice), (void**)&x)) && SUCCEEDED(x->GetAdapter(&a)) && SUCCEEDED(a->GetParent(__uuidof(IDXGIFactory), (void**)&f))) entry(f, 10, (void*)create1, (void**)&create0);
    say("device, factory %p", f);
    if (f) f->Release(); if (a) a->Release(); if (x) x->Release();
}
