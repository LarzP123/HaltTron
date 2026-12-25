@echo off
rem builds a program, shows any errors, and runs it:  halt hello.halt
setlocal
if /i not "%~x1"==".halt" echo use: halt hello.halt& exit /b 1
if not exist "%~f1" echo there is no file called %~1& exit /b 1

rem build in a temporary folder, so only the exe ends up next to your file
set "work=%TEMP%\haltron%RANDOM%%RANDOM%"
set "bad="
set "exe=%~dpn1.exe"
md "%work%"
copy "%~f1" "%work%\" >nul
pushd "%work%"
"%~dp0haltron.exe" "%~nx1"
if not exist "%~n1.c" set "bad=1"
if not defined bad gcc -O2 "%~n1.c" -o "%exe%" || set "bad=1"
popd
rd /s /q "%work%"
if defined bad exit /b 1

rem anything after the file name goes to the program
set "words="
:next
shift
if not "%~1"=="" set words=%words% %1& goto next
"%exe%"%words%
