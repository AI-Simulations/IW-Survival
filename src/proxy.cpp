// d3d11.dll proxy for Infinite Warfare: hands every call to the system's d3d11.dll.
#include <windows.h>
#include <d3d11.h>
void consoleDevice(ID3D11Device* device);
static HMODULE real() {
    static HMODULE m = [] { wchar_t p[MAX_PATH]; GetSystemDirectoryW(p, MAX_PATH); wcscat_s(p, L"\\d3d11.dll"); return LoadLibraryW(p); }();
    return m;
}
template <class F> static F get(const char* n) { return (F)GetProcAddress(real(), n); }
extern "C" {
HRESULT WINAPI D3D11CreateDevice(IDXGIAdapter* a, D3D_DRIVER_TYPE t, HMODULE s, UINT f, const D3D_FEATURE_LEVEL* l, UINT n, UINT v, ID3D11Device** d, D3D_FEATURE_LEVEL* o, ID3D11DeviceContext** c) {
    static auto fn = get<PFN_D3D11_CREATE_DEVICE>("D3D11CreateDevice");
    HRESULT h = fn(a, t, s, f, l, n, v, d, o, c);
    if (SUCCEEDED(h) && d && *d) consoleDevice(*d);
    return h;
}
HRESULT WINAPI D3D11CreateDeviceAndSwapChain(IDXGIAdapter* a, D3D_DRIVER_TYPE t, HMODULE s, UINT f, const D3D_FEATURE_LEVEL* l, UINT n, UINT v, const DXGI_SWAP_CHAIN_DESC* sd, IDXGISwapChain** sc, ID3D11Device** d, D3D_FEATURE_LEVEL* o, ID3D11DeviceContext** c) {
    static auto fn = get<PFN_D3D11_CREATE_DEVICE_AND_SWAP_CHAIN>("D3D11CreateDeviceAndSwapChain");
    return fn(a, t, s, f, l, n, v, sd, sc, d, o, c);
}
HRESULT WINAPI D3D11CoreCreateDevice(void* a, void* b, UINT f, const void* l, UINT n, void** d) {
    static auto fn = get<HRESULT(WINAPI*)(void*, void*, UINT, const void*, UINT, void**)>("D3D11CoreCreateDevice"); return fn(a, b, f, l, n, d);
}
HRESULT WINAPI D3D11On12CreateDevice(void* a, UINT f, const void* l, UINT n, void* q, UINT nq, UINT m, void** d, void** c, void* o) {
    static auto fn = get<HRESULT(WINAPI*)(void*, UINT, const void*, UINT, void*, UINT, UINT, void**, void**, void*)>("D3D11On12CreateDevice"); return fn(a, f, l, n, q, nq, m, d, c, o);
}
HRESULT WINAPI CreateDirect3D11DeviceFromDXGIDevice(void* a, void** b) { static auto fn = get<HRESULT(WINAPI*)(void*, void**)>("CreateDirect3D11DeviceFromDXGIDevice"); return fn(a, b); }
HRESULT WINAPI CreateDirect3D11SurfaceFromDXGISurface(void* a, void** b) { static auto fn = get<HRESULT(WINAPI*)(void*, void**)>("CreateDirect3D11SurfaceFromDXGISurface"); return fn(a, b); }
}
