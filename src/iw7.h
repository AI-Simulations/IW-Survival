#pragma once
void say(const char* format, ...);   // test build: a log; release: nothing
#include <string>
void consoleHint();                         // names the console's keys on screen, once
void cheatLine(const char* text);           // a typed line for the script
bool cheatAnswer(std::string& text);        // the script's next answer, if there is one
std::string runRules();                     // the settings of the run going on, as the script left them
void cheatStep(bool loaded);                // hands lines over; called all the time by the watching thread
