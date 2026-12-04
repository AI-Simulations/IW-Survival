#pragma once
void say(const char* format, ...);   // test build: a log; release: nothing
#include <string>
void consoleHint();                         // names the console's keys on screen, once
void cheatLine(const char* text);           // a typed line for the script
bool cheatAnswer(std::string& text);        // the script's next answer, if there is one
std::string runRules();                     // the settings of the run going on, as the script left them
void cheatStep(bool loaded);                // hands lines over; called all the time by the watching thread
int uiMode();                               // 0: the game has keys and mouse; 1: a terminal's screen (cursor); 2: the opening film
void uiEvent(const std::string& e);         // a key or click for the screen, sent to the script with the next line
void uiAt(int x, int y);
bool mapValue(int which, char* text, size_t size);   // 0: the minimap's moving things, 1: the arena's ground; false if none                    // where the cursor is, in the script's screen units (only the last one is sent)
