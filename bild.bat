@echo off
setlocal

echo START CLEAN
call PCbuild\clean.bat
if errorlevel 1 goto :error

echo DELETE LEFTOVER BUILD DIRS (important)
rmdir /s /q PCbuild\amd64 2>nul
rmdir /s /q PCbuild\obj 2>nul

echo START PCbuild\get_externals.bat
call PCbuild\get_externals.bat
if errorlevel 1 goto :error

echo START Tools\msi\get_externals.bat
call Tools\msi\get_externals.bat
if errorlevel 1 goto :error

echo START BUILD (FULL FRESH)
call PCbuild\build.bat -p x64 -c Release --disable-gil --pgo
if errorlevel 1 goto :error

echo.
echo BUILD SUCCESS
pause
exit /b 0

:error
echo.
echo BUILD FAILED
pause
exit /b 1