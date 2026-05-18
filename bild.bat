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
set TOOLSET=ClangCL

REM LLVM version if custom install used
REM set LLVM_VERSION=18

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

call PCbuild\clean.bat
if errorlevel 1 goto :error

rmdir /s /q externals 2>nul

rmdir /s /q PCbuild\amd64 2>nul
rmdir /s /q PCbuild\win32 2>nul
rmdir /s /q PCbuild\obj 2>nul
rmdir /s /q PCbuild\tcltk64 2>nul

REM =========================================================
REM EXTERNALS
REM =========================================================

echo.
echo ==== GET EXTERNALS ====

call PCbuild\get_externals.bat
if errorlevel 1 goto :error

call Tools\msi\get_externals.bat
if errorlevel 1 goto :error

REM =========================================================
REM BUILD
REM =========================================================

echo.
echo ==== BUILD ====

call PCbuild\build.bat -p %PLATFORM% -c %CONFIG% --disable-gil --pgo -m -v "/p:PlatformToolset=%TOOLSET%" "/p:WITH_COMPUTED_GOTOS=%WITH_COMPUTED_GOTOS%" "/p:UsePymallocHugepages=%UsePymallocHugepages%"
if errorlevel 1 goto :error

REM =========================================================
REM TEST
REM =========================================================

echo.
echo ==== TEST ====

call PCbuild\rt.bat -q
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