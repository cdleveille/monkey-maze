@echo off
rem 1. Change directory to PJ101 so Projector finds its DLLs and Xtras
cd /d "%~dp0Shockwave\PJ101"

rem 2. Launch Projector natively passing monkeymaze.dcr as the argument
start "" "Projector.exe" "%~dp0monkeymaze.dcr"

rem 3. Exit the command prompt window immediately
exit
