@echo off
setlocal EnableDelayedExpansion

REM =========================================================
REM CONFIG
REM =========================================================

set ROOT=%~dp0
cd /d "%ROOT%"

set CONFIG=Release
set PLATFORM=x64

REM MSVC or ClangCL
set TOOLSET=MSVC


REM Optional
set WITH_COMPUTED_GOTOS=true
set UsePymallocHugepages=true

REM Parallel build
set CPU_COUNT=%NUMBER_OF_PROCESSORS%

REM =========================================================
REM CLEAN
REM =========================================================

echo.
echo ==== CLEAN ====


rmdir /s /q externals 2>nul

rmdir /s /q PCbuild\amd64 2>nul
rmdir /s /q PCbuild\win32 2>nul
rmdir /s /q PCbuild\obj 2>nul
rmdir /s /q PCbuild\tcltk64 2>nul
rmdir /s /q externals

call PCbuild\clean.bat
if errorlevel 1 goto :error

REM =========================================================
REM EXTERNALS
REM =========================================================

echo.
echo ==== GET EXTERNALS ====

call PCbuild\get_externals.bat --openssl-src --tkinter-src --no-openssl --no-tkinter -c
if errorlevel 1 goto :error


REM =========================================================
REM BUILD
REM =========================================================

echo.
echo ==== BUILD ====

call PCbuild\build.bat -p %PLATFORM% -c %CONFIG% --disable-gil --pgo
@REM  -e --pgo "/p:PlatformToolset=%TOOLSET%" "/p:WITH_COMPUTED_GOTOS=%WITH_COMPUTED_GOTOS%" "/p:UsePymallocHugepages=%UsePymallocHugepages%"
@REM call PCbuild\build.bat -p x64 -c Release --disable-gil -e --pgo "/p:WITH_COMPUTED_GOTOS=true" "/p:UsePymallocHugepages=true"
if errorlevel 1 goto :error

REM =========================================================
REM TEST
REM =========================================================

echo.
echo ==== TEST ====

call PCbuild\rt.bat -q --disable-gil -p %PLATFORM% -c %CONFIG%
if errorlevel 1 goto :error

REM =========================================================
REM DONE
REM =========================================================

echo.
echo ==========================================
echo BUILD SUCCESS
echo ==========================================

pause
exit /b 0

:error

echo.
echo ==========================================
echo BUILD FAILED
echo ==========================================

pause
exit /b 1