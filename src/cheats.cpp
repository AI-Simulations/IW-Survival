// The line between the console and the script: two console variables the script makes. A line is handed over by
// pointing the first one's text at ours, and taken back when the script has answered in the second.
#include <windows.h>
#include <cstdio>
#include <cstring>
#include <deque>
#include <mutex>
#include <string>
#include "iw7.h"
static const char READY[] = "cheats: ready for a line", NONE[] = "cheats: no answer so far";
struct Var { unsigned hash, flags; char type[8]; const char* value; };   // one entry is 0x60 bytes
static Var *in, *out; static const char* idle;
static bool text(const char* p, char* b, size_t n) { __try { size_t i = 0; for (; i + 1 < n && p[i]; i++) b[i] = p[i]; b[i] = 0; return true; } __except (1) { return false; } }
static bool is(const char* p, const char* t) { __try { return !strcmp(p, t); } __except (1) { return false; } }
static const char* value(const Var* v) { __try { return v->value; } __except (1) { return nullptr; } }
static bool point(Var* v, const char* t) { __try { v->value = t; return true; } __except (1) { return false; } }
static Var* find(const char* t) {
    __try {
        for (auto p = (char*)0x147300000; p < (char*)0x147400000; p += 8) {
            const char* q = *(char**)(p + 0x10);
            if ((*(unsigned*)(p + 4) & 0xFFFF) == 0x100 && q > (char*)0x140000000 && q < (char*)0x150000000 && is(q, t)) return (Var*)p;
        }
    } __except (1) {}
    return nullptr;
}
static void findRules(char* b, size_t n) {
    static const char START[] = "survival rules "; b[0] = 0;
    __try {
        for (auto p = (char*)0x147300000; p < (char*)0x147400000; p += 8) {
            const char* q = *(char**)(p + 0x10);
            if ((*(unsigned*)(p + 4) & 0xFFFF) == 0x100 && q > (char*)0x140000000 && q < (char*)0x150000000 && text(q, b, n) && !strncmp(b, START, sizeof START - 1)) return;
            b[0] = 0;
        }
    } __except (1) { b[0] = 0; }
}
std::string runRules() { static char b[1024]; findRules(b, sizeof b); return b; }
static std::mutex lock; static std::deque<std::string> lines, answers; static char line[512]; static int number; static bool waiting, silent; static ULONGLONG since;
// The terminal's screen and the opening film take keys and the mouse while the script's value "sv_ui" says so.
static const char* const UI[] = { "survival ui: off", "survival ui: menu", "survival ui: film" };
static Var* ui; static volatile int mode; static std::string events, at; static const char* dead;   // dead: the value the script left without answering
int uiMode() { return mode; }
void uiEvent(const std::string& e) { std::lock_guard g(lock); if (events.size() < 300) events += " " + e; }
void uiAt(int x, int y) { std::lock_guard g(lock); at = " at " + std::to_string(x) + " " + std::to_string(y); }
static void uiStep(ULONGLONG now) {
    static ULONGLONG looked; char b[32];
    if (ui) { const char* v = value(ui); int m = -1; if (v && text(v, b, sizeof b)) for (int i = 0; i < 3; i++) if (!strcmp(b, UI[i])) m = i; if (v == dead) m = 0; if (m < 0) ui = nullptr; else if (m != mode) { mode = m; std::lock_guard g(lock); events.clear(); at.clear(); } }
    if (!ui) { mode = 0; if (now - looked < 500) return; looked = now; for (auto t : UI) if ((ui = find(t))) break; }
}
// The minimap's two values: what moves (20 times a second) and the arena's ground (once a run). Looked for only while
// a survival script is running (its cheat line is known), and dropped as soon as the value no longer starts right.
static const char* const MAPS[] = { "survival map: ", "survival grid: " }; static Var* maps[2];
static Var* findStart(const char* t) {
    const size_t n = strlen(t); char b[24];
    __try {
        for (auto p = (char*)0x147300000; p < (char*)0x147400000; p += 8) {
            const char* q = *(char**)(p + 0x10);
            if ((*(unsigned*)(p + 4) & 0xFFFF) == 0x100 && q > (char*)0x140000000 && q < (char*)0x150000000 && text(q, b, sizeof b) && !strncmp(b, t, n)) return (Var*)p;
        }
    } __except (1) {}
    return nullptr;
}
bool mapValue(int i, char* b, size_t n) {
    static ULONGLONG looked[2]; const size_t k = strlen(MAPS[i]);
    for (int pass = 0; pass < 2; pass++) {
        if (maps[i]) { const char* v = value(maps[i]); if (v && text(v, b, n) && !strncmp(b, MAPS[i], k)) return true; maps[i] = nullptr; }
        const ULONGLONG now = GetTickCount64(); if (pass || !in || now - looked[i] < 500) return false;
        looked[i] = now; maps[i] = findStart(MAPS[i]);
    }
    return false;
}
void cheatLine(const char* t) { std::lock_guard g(lock); lines.emplace_back(t); }
bool cheatAnswer(std::string& a) { std::lock_guard g(lock); if (answers.empty()) return false; a = answers.front(); answers.pop_front(); return true; }
static void say1(const char* t) { std::lock_guard g(lock); answers.emplace_back(t); say("cheat: %s", t); }
static bool back() { const char* t = value(in); if (t == line) point(in, idle); waiting = false; silent = false; return true; }
void cheatStep(bool loaded) {
    static ULONGLONG looked; const ULONGLONG now = GetTickCount64();
    if (!loaded) { if (waiting) back(); in = out = ui = nullptr; mode = 0; return; }
    uiStep(now);
    if (!in || !out) {
        if (now - looked < 500) return; looked = now;
        if (!in && (in = find(READY))) { idle = value(in); say("cheat line at %p, flags %x", in, in->flags); }
        if (!out && (out = find(NONE))) { say("cheat answer at %p", out); consoleHint(); }
        if (!in || !out) { std::lock_guard g(lock); if (!lines.empty() && lines.size() > 0) { lines.clear(); answers.emplace_back("Start or resume a mission first."); } return; }
    }
    char b[1200];
    if (waiting) {
        const char* o = value(out); const size_t n = std::to_string(number).size();
        if (o && text(o, b, sizeof b) && atoi(b) == number && b[n] == ' ') { const bool s = silent; back(); if (!s) say1(b + n + 1); }
        else if (now - since > 3000) { const bool s = silent; back(); if (!s) say1("The game did not answer. Cheats need a running mission."); else if (ui) { dead = value(ui); mode = 0; } }   // a stopped script must not keep Esc
        return;
    }
    const char* v = value(in);
    if (!v || !text(v, b, sizeof b) || strcmp(b, READY)) { in = nullptr; return; }
    idle = v; std::lock_guard g(lock);
    static const int first = (int)(GetTickCount64() % 100000) * 100; if (!number) number = first;
    if (!lines.empty()) { snprintf(line, sizeof line, "%d %s", ++number, lines.front().c_str()); lines.pop_front(); }
    else if (mode && (!events.empty() || !at.empty())) { snprintf(line, sizeof line, "%d ui%s%s", ++number, events.c_str(), at.c_str()); events.clear(); at.clear(); silent = true; }
    else return;
    waiting = point(in, line); since = now;
}
