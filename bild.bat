@echo off

echo START PCbuild\get_externals.bat
call PCbuild\get_externals.bat
if errorlevel 1 goto :error

echo START Tools\msi\get_externals.bat
call Tools\msi\get_externals.bat
if errorlevel 1 goto :error

echo START PCbuild\build.bat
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