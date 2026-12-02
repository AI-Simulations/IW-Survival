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
static std::mutex lock; static std::deque<std::string> lines, answers; static char line[512]; static int number; static bool waiting; static ULONGLONG since;
void cheatLine(const char* t) { std::lock_guard g(lock); lines.emplace_back(t); }
bool cheatAnswer(std::string& a) { std::lock_guard g(lock); if (answers.empty()) return false; a = answers.front(); answers.pop_front(); return true; }
static void say1(const char* t) { std::lock_guard g(lock); answers.emplace_back(t); say("cheat: %s", t); }
static bool back() { const char* t = value(in); if (t == line) point(in, idle); waiting = false; return true; }
void cheatStep(bool loaded) {
    static ULONGLONG looked; const ULONGLONG now = GetTickCount64();
    if (!loaded) { if (waiting) back(); in = out = nullptr; return; }
    if (!in || !out) {
        if (now - looked < 500) return; looked = now;
        if (!in && (in = find(READY))) { idle = value(in); say("cheat line at %p, flags %x", in, in->flags); }
        if (!out && (out = find(NONE))) { say("cheat answer at %p", out); consoleHint(); }
        if (!in || !out) { std::lock_guard g(lock); if (!lines.empty() && lines.size() > 0) { lines.clear(); answers.emplace_back("Start or resume a mission first."); } return; }
    }
    char b[1200];
    if (waiting) {
        const char* o = value(out); const size_t n = std::to_string(number).size();
        if (o && text(o, b, sizeof b) && atoi(b) == number && b[n] == ' ') { back(); say1(b + n + 1); }
        else if (now - since > 3000) { back(); say1("The game did not answer. Cheats need a running mission."); }
        return;
    }
    const char* v = value(in);
    if (!v || !text(v, b, sizeof b) || strcmp(b, READY)) { in = nullptr; return; }
    idle = v; std::lock_guard g(lock); if (lines.empty()) return;
    static const int first = (int)(GetTickCount64() % 100000) * 100; if (!number) number = first;
    snprintf(line, sizeof line, "%d %s", ++number, lines.front().c_str()); lines.pop_front();
    waiting = point(in, line); since = now;
}
