// Puts the mod's scripts in place of a level's own while the level loads. Only the level's data is written:
// the asset table entry and the bytes it points at. No code of the game is read, hooked or changed.
#include <windows.h>
#include <cstddef>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <string>
#include <vector>
#include "iw7.h"
struct ScriptFile { const char* name; int compressed, size, code; const char* buffer; char* bytecode; };
struct Entry { ScriptFile f; };
static const int SLOTS = 2048;
static const char* const MOVIES[] = { "\\europa_load.bik", "\\pearl_maptrans_dropship_crash.bik", "\\moon_maptrans_hud_assault_briefing.bik", "\\moon_maptrans_hud_well_deck.bik", "\\titan_maptrans_dropship_turbulence.bik", "\\titan_maptrans_hud_jackal_briefing.bik", "\\rogue_maptrans_world_readings.bik", "\\mars_maptrans_blackout.bik", "\\mars_maptrans_cutscene_crash_site.bik", "\\mars_maptrans_hud_dropship_briefing.bik", "\\mars_maptrans_hud_yard_briefing.bik", "\\prisoner_maptrans_hud_dropship_hvt.bik", "\\heist_maptrans_om_shipyard_ftl.bik", "\\heist_maptrans_hvt_fall_impact.bik", "\\sc_assault_hud_vips_briefing.bik", "\\sc_assault_hud_assassination_briefing.bik", "\\sc_assault_maptrans_jackal_launch.bik" };
static ScriptFile* const pool = (ScriptFile*)0x14370ABA0;   // launch build, 2016-11-18
static const DWORD BUILD = 1479524310;

static std::string moduleDir() {
    HMODULE m; char b[MAX_PATH]{}; GetModuleHandleExA(GET_MODULE_HANDLE_EX_FLAG_FROM_ADDRESS | GET_MODULE_HANDLE_EX_FLAG_UNCHANGED_REFCOUNT, (LPCSTR)&moduleDir, &m);
    GetModuleFileNameA(m, b, MAX_PATH); std::string s = b; return s.substr(0, s.find_last_of('\\'));
}
static bool exists(const std::string& p) { return GetFileAttributesA(p.c_str()) != INVALID_FILE_ATTRIBUTES; }
static bool slurp(const std::string& p, std::vector<char>& out) {
    FILE* f; if (fopen_s(&f, p.c_str(), "rb")) return false;
    fseek(f, 0, SEEK_END); out.resize(ftell(f)); fseek(f, 0, SEEK_SET); bool ok = fread(out.data(), 1, out.size(), f) == out.size(); fclose(f); return ok;
}
// The table belongs to the game and changes under us, so every read is guarded.
static bool readName(const ScriptFile* s, char* out, size_t n) { __try { if (!s->name) return false; size_t i = 0; for (; i + 1 < n && s->name[i]; i++) out[i] = s->name[i]; out[i] = 0; return true; } __except (1) { return false; } }
static bool readSlot(int i, ScriptFile* s) { __try { *s = pool[i]; return true; } __except (1) { return false; } }
static bool place(ScriptFile* at, const ScriptFile* room, const char* stack, int cl, int sl, const char* code, int bl) {
    __try {
        memcpy(room->bytecode, code, bl); at->bytecode = room->bytecode; at->buffer = stack; at->compressed = cl; at->size = sl; at->code = bl; return true;
    } __except (1) { return false; }
}
static std::vector<std::vector<char>> kept;   // script texts stay allocated: the game may read them again on a restart
static void swap(const std::string& file, ScriptFile* at, const ScriptFile* room, int roomSize) {
    std::vector<char> d; if (!slurp(file, d)) { say("no %s", file.c_str()); return; }
    size_t i = strnlen(d.data(), d.size()) + 1; if (i + 12 > d.size()) { say("bad %s", file.c_str()); return; }
    int cl, sl, bl; memcpy(&cl, &d[i], 4); memcpy(&sl, &d[i + 4], 4); memcpy(&bl, &d[i + 8], 4);
    if (cl < 0 || bl < 0 || i + 12 + cl + bl != d.size()) { say("bad %s", file.c_str()); return; }
    if (bl > roomSize) { say("%s: %d bytes do not fit in %d", file.c_str(), bl, roomSize); return; }
    kept.push_back(std::move(d)); const char* p = kept.back().data() + i + 12;
    say("%s -> %p: %d", file.c_str(), at, place(at, room, p, cl, sl, p + cl, bl));
}
// Menu files (Lua): the table entry is pointed at the mod's own file. name, length, flags, text.
struct LuaFile { const char* name; int size, flags; const char* text; };
static const int LUAS = 2048;
static LuaFile* const luas = (LuaFile*)0x14377A548;
static bool readLua(int i, LuaFile* l) { __try { *l = luas[i]; return true; } __except (1) { return false; } }
static bool writeLua(int i, const char* t, int n) { __try { luas[i].text = t; luas[i].size = n; return true; } __except (1) { return false; } }
// The Survival menu shows what was chosen last: "sv_cash=02" stands in both, with the number of the choice.
static void remember(std::vector<char>& menu, const std::string& rules) {
    for (size_t i = 0; (i = rules.find(" sv_", i)) != std::string::npos; i++) {
        const size_t e = rules.find('=', i); if (e == std::string::npos || e + 2 >= rules.size() || !isdigit((unsigned char)rules[e + 1]) || !isdigit((unsigned char)rules[e + 2])) break;
        const std::string key = rules.substr(i + 1, e - i);
        for (size_t k = 0; k + key.size() + 2 <= menu.size(); k++) if (!memcmp(&menu[k], key.data(), key.size())) { memcpy(&menu[k + key.size()], &rules[e + 1], 2); break; }
    }
}
static void keepRules(const std::string& dir) {
    static std::string last; const std::string now = runRules(); if (now.empty() || now == last) return;
    FILE* f; if (!fopen_s(&f, (dir + "rules.txt").c_str(), "wb")) { fwrite(now.data(), 1, now.size(), f); fclose(f); last = now; say("%s", now.c_str()); }
}
static void menus(const std::string& dir) {
    static std::vector<const char*> seen(LUAS);
    for (int i = 0; i < LUAS; i++) {
        LuaFile l; if (!readLua(i, &l)) break;
        if (l.text == seen[i]) continue;
        seen[i] = l.text; char n[128]; ScriptFile s{ l.name };
        if (!l.text || l.size <= 0 || !readName(&s, n, sizeof n)) continue;
        std::string f = n; for (char& c : f) if (c == '/') c = '~';
        std::vector<char> d; if (f.rfind("ui~", 0) || !exists(dir + f) || !slurp(dir + f, d)) continue;
        if (std::vector<char> r; f == "ui~frontend~sp~campaignmenu.lua" && slurp(dir + "rules.txt", r)) remember(d, std::string(r.begin(), r.end()));
        kept.push_back(std::move(d)); auto& k = kept.back(); const int size = (int)k.size(); k.push_back(0);
        const bool ok = writeLua(i, k.data(), size); seen[i] = k.data(); say("menu %s slot %d: %d", n, i, ok);
    }
}
// The menus' value "start": Survival's row sets it to "survival", the menu's other rows empty it, and a mission
// without start points (like this one) changes it to something else, which says nothing.
enum { OTHER, EMPTY, SURVIVAL };
struct Dvar { unsigned hash, flags; char type[8]; const char* value; char more[0x48]; };
static_assert(sizeof(Dvar) == 0x60 && offsetof(Dvar, value) == 0x10);
static int start() {
    static const Dvar* dvar; char v[16]{};
    __try {
        if (!dvar) for (auto p = (const char*)0x147300000; p < (const char*)0x147400000; p += 8)
            if (*(const unsigned*)p == 0x93D41ECF && *(const unsigned*)(p + 4) == 0x100) { dvar = (const Dvar*)p; break; }
        if (!dvar || dvar->hash != 0x93D41ECF || !dvar->value) return OTHER;
        for (int i = 0; i < 15 && (v[i] = dvar->value[i]); i++);
    } __except (1) { return OTHER; }
    return !v[0] ? EMPTY : !strcmp(v, "survival") ? SURVIVAL : OTHER;
}
// The pause menu's title: the mission's name is changed in place while the mode runs.
static const char TITLE[] = "Rising Threat", TITLE2[] = "Survival";
static std::vector<char*> titles;
static bool put(char* p, const char* was, const char* now) { __try { if (strcmp(p, was)) return false; memcpy(p, now, strlen(now) + 1); return true; } __except (1) { return false; } }
static bool next(char*& p, char* e, const char* was, size_t n) {
    __try { for (; p < e && (p = (char*)memchr(p, was[0], e - p)); p++) if (!memcmp(p, was, n)) return true; } __except (1) {}
    return false;
}
static void rename() {
    static_assert(sizeof TITLE2 <= sizeof TITLE);
    MEMORY_BASIC_INFORMATION m; titles.clear();
    for (char* a = nullptr; VirtualQuery(a, &m, sizeof m); a = (char*)m.BaseAddress + m.RegionSize)
        if (m.State == MEM_COMMIT && m.Type == MEM_PRIVATE && m.Protect == PAGE_READWRITE && m.RegionSize > sizeof TITLE)
            for (char *p = (char*)m.BaseAddress, *e = p + m.RegionSize - sizeof TITLE; next(p, e, TITLE, sizeof TITLE); p++)
                if (put(p, TITLE, TITLE2)) titles.push_back(p);
    say("title changed in %d places", (int)titles.size());
}
static void unname() { int n = 0; for (char* p : titles) n += put(p, TITLE2, TITLE); if (!titles.empty()) say("title back in %d", n); titles.clear(); }
// Cheats: the script that takes the lines goes behind the game's own scripts in the memory set apart for them, and
// the loop that calls it gets a table of names that sends one call there. The game's own bytecode is not touched.
static const size_t CHEATS = 0, MODE = 0x1800, LEVEL = 0xF000, END = 0x10000;   // the parts of the room
static char* roomAt;
static bool room(char* beside, char** out, size_t part, size_t n) {
    MEMORY_BASIC_INFORMATION m; if (part + n > (part == CHEATS ? MODE : part == MODE ? LEVEL : END) || !VirtualQuery(beside, &m, sizeof m)) return false;
    char* base = (char*)((uintptr_t)m.BaseAddress & ~(uintptr_t)0xFFFF); char* at = base + 0x3F0000;   // of 0x480000 bytes set apart; a call reaches 0x400000 at most
    MEMORY_BASIC_INFORMATION r{}; VirtualQuery(at, &r, sizeof r); say("scripts from %p, room at %p: state %lx", base, at, r.State);
    if (r.State == MEM_RESERVE && !VirtualAlloc(at, END, MEM_COMMIT, PAGE_READWRITE)) return false;
    roomAt = at; *out = at + part; return r.State == MEM_RESERVE || r.State == MEM_COMMIT;
}
static bool put(char* at, const ScriptFile& s, ScriptFile* to) { __try { if (at) memcpy(at, s.bytecode, s.code); *to = s; return true; } __except (1) { return false; } }
static int cheatsAt = -1, loopAt = -1;
// A script of the game's keeps its bytecode and gets another table of names, if it is the one the table was made for.
static bool names(const std::string& file, int i, const ScriptFile& s) {
    std::vector<char> d; int h[4]; if (!slurp(file, d) || d.size() < 16) return false;
    memcpy(h, d.data(), 16); if (d.size() != 16 + (size_t)h[0] || s.compressed != h[1] || s.size != h[2] || s.code != h[3]) { say("another %s", file.c_str()); return false; }
    kept.push_back(std::move(d)); ScriptFile f = s; f.buffer = kept.back().data() + 16; f.compressed = h[0];
    return put(nullptr, f, &pool[i]);
}
static void cheatScripts(const std::string& dir, int i, const ScriptFile& s, const char* n) {
#ifdef IW7_TEST
    if (exists(dir + "nocheat")) return;
#endif
    const bool mode = !strcmp(n, "2614");
    if (mode || !strcmp(n, "2613")) {
        std::vector<char> d; char* at; if (!slurp(dir + n + ".gscbin", d)) return;
        size_t k = strnlen(d.data(), d.size()) + 1; if (k + 12 > d.size()) return;
        ScriptFile f{ s.name }; memcpy(&f.compressed, &d[k], 12); if (f.compressed <= 0 || f.code <= 0 || k + 12 + f.compressed + f.code != d.size()) return;
        if (!room(s.bytecode, &at, mode ? MODE : CHEATS, f.code)) return;
        kept.push_back(std::move(d)); f.buffer = kept.back().data() + k + 12; f.bytecode = at;
        ScriptFile from = f; from.bytecode = (char*)f.buffer + f.compressed;
        const bool ok = put(at, from, &pool[i]) && put(nullptr, f, &pool[i]); if (ok && !mode) cheatsAt = i; say("script %s in slot %d at %p: %d", n, i, at, ok);
    } else if (!strcmp(n, "2869") && cheatsAt >= 0) {
        if (names(dir + "2869.stack", i, s)) loopAt = i; say("cheat loop in slot %d: %d", i, loopAt == i);
    }
}
static void restore(const std::string& dir);
static bool keep(const std::string& dir);
static bool armed;
static DWORD WINAPI watch(void*) {
    auto nt = (IMAGE_NT_HEADERS*)((char*)GetModuleHandleA(nullptr) + ((IMAGE_DOS_HEADER*)GetModuleHandleA(nullptr))->e_lfanew);
    if (nt->FileHeader.TimeDateStamp != BUILD) { say("another build: %lu", nt->FileHeader.TimeDateStamp); return 0; }
    const std::string game = moduleDir(), dir = game + "\\survival\\"; std::vector<const char*> seen(SLOTS); std::vector<std::string> names(SLOTS);
    for (;; Sleep(1)) {
        menus(dir);
        static int was = OTHER;
        if (const int now = start(); now != was) {
            was = now; say("start %d", now);
            if (now == SURVIVAL) { armed = true; say("survival, save kept %d", keep(game)); }
            if (now == EMPTY && armed) { armed = false; restore(game); }
        }
        static int ours = -1; int changed = 0, total = 0;
        for (int i = 0; i < SLOTS; i++) {
            ScriptFile s; if (!readSlot(i, &s)) break;
            if (!s.buffer || !s.bytecode || s.compressed <= 0) { if (seen[i]) { if (i == ours) { ours = -1; unname(); restore(game); } if (i == loopAt) loopAt = -1; if (i == cheatsAt) cheatsAt = -1; seen[i] = nullptr; names[i].clear(); changed++; } continue; }
            total++; if (s.buffer == seen[i]) continue;
            char n[128]; seen[i] = s.buffer; changed++; names[i] = readName(&s, n, sizeof n) ? n : "";
            if (names[i] == "2613" || names[i] == "2614" || names[i] == "2869") { cheatScripts(dir, i, s, n); ScriptFile now; if (readSlot(i, &now)) seen[i] = now.buffer; continue; }
            if (!armed) continue;
            std::string f = names[i]; for (char& c : f) if (c == '/') c = '~';
            if (f.empty()) continue;
            if (exists(dir + f + ".stack")) {   // another mission: its own script calls the mode at its start
                if (cheatsAt < 0 || !roomAt) { say("no room for %s", f.c_str()); continue; }
                keep(game); ours = i; say("found %s in slot %d: %d", names[i].c_str(), i, ::names(dir + f + ".stack", i, s)); ScriptFile now; if (readSlot(i, &now)) seen[i] = now.buffer; continue;
            }
            if (!exists(dir + f + ".gscbin")) continue;
            ScriptFile rs = s; rs.bytecode = roomAt + LEVEL; if (cheatsAt < 0 || !roomAt) { say("no room for %s", f.c_str()); continue; }
            keep(game); ours = i; say("found %s in slot %d", names[i].c_str(), i);
            swap(dir + f + ".gscbin", &pool[i], &rs, (int)(END - LEVEL)); ScriptFile now; if (readSlot(i, &now)) seen[i] = now.buffer;
            rename();
        }
        if (static ULONGLONG at; armed && loopAt >= 0 && GetTickCount64() - at > 3000) { at = GetTickCount64(); keepRules(dir); }
        cheatStep(loopAt >= 0);
#ifdef IW7_TEST
        static const std::string ask = dir + "cheat.ask"; if (static int c; ++c % 50 == 0 && exists(ask)) { std::vector<char> d; if (slurp(ask, d) && !d.empty()) { DeleteFileA(ask.c_str()); cheatLine(std::string(d.begin(), d.end()).c_str()); } }
        if (changed) { MEMORY_BASIC_INFORMATION m{}; ScriptFile s; for (int i = 0; i < SLOTS; i++) if (readSlot(i, &s) && s.bytecode) { char* b = (char*)((uintptr_t)s.bytecode & ~(uintptr_t)0xFFFF); char* a = b; while (VirtualQuery(a, &m, sizeof m) && m.State == MEM_COMMIT) a = (char*)m.BaseAddress + m.RegionSize; say("scripts: %d changed, %d loaded, memory %p to %p", changed, total, b, a); break; } }
#endif
    }
}

// Survival does not save. Should the game do it all the same, the campaign's save is set aside first and put back
// when the mission is left, when the game ends, or at the next start if it did not end well.
// The missions' loading films (up to two minutes) are out of the way meanwhile.
static void restore(const std::string& dir) {
    const std::string s = dir + "\\survival", save = dir + "\\players2\\savegame.svg", kept = s + "\\savegame.svg", last = s + "\\savegame.last.svg";
    for (auto m : MOVIES) if (exists(s + m) && !exists(dir + m)) MoveFileA((s + m).c_str(), (dir + m).c_str());
    if (!exists(kept)) return;
    std::vector<char> a, b; const bool same = slurp(kept, a) && slurp(save, b) && a == b;
    if (!same && exists(save)) CopyFileA(save.c_str(), last.c_str(), FALSE);   // what the run left, in case it is wanted
    if (same || CopyFileA(kept.c_str(), save.c_str(), FALSE)) { DeleteFileA(kept.c_str()); say("save %s", same ? "unchanged" : "put back"); }
    else say("save not put back: %lu", GetLastError());
}
static bool keep(const std::string& dir) {
    const std::string s = dir + "\\survival", save = dir + "\\players2\\savegame.svg", kept = s + "\\savegame.svg";
    for (auto m : MOVIES) MoveFileA((dir + m).c_str(), (s + m).c_str());
    if (exists(kept) || !exists(save)) return exists(kept);
    return CopyFileA(save.c_str(), (kept + ".part").c_str(), FALSE) && MoveFileA((kept + ".part").c_str(), kept.c_str());
}
BOOL WINAPI DllMain(HINSTANCE, DWORD why, void*) {
    static bool on;
    if (why == DLL_PROCESS_ATTACH) {
        char exe[MAX_PATH]{}; GetModuleFileNameA(nullptr, exe, MAX_PATH); const char* n = strrchr(exe, '\\');
        if (!n || _stricmp(n + 1, "iw7_ship.exe")) return TRUE;
        on = true; restore(moduleDir());
        if (HANDLE t = CreateThread(nullptr, 0, watch, nullptr, 0, nullptr)) CloseHandle(t);
    } else if (why == DLL_PROCESS_DETACH && on) restore(moduleDir());
    return TRUE;
}
#ifndef IW7_TEST
void say(const char*, ...) {}
#endif
