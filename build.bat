@echo off
rem build.bat test: the test d3d11.dll in build\test
call "C:\Program Files\Microsoft Visual Studio\2022\Enterprise\VC\Auxiliary\Build\vcvars64.bat" >nul 2>nul || exit /b 1
cd /d "%~dp0"
set OUT=build
set EX=
if "%1"=="test" (set OUT=build\test) & if "%1"=="test" set EX=/DIW7_TEST src\testshot.cpp
if not exist %OUT% mkdir %OUT%
cl /nologo /W3 /O2 /MT /EHsc /std:c++20 /LD %EX% src\proxy.cpp src\swap.cpp src\cheats.cpp src\console.cpp /Fo:%OUT%\ /Fe:%OUT%\d3d11.dll /link /DEF:src\d3d11.def user32.lib gdi32.lib
