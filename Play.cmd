@echo off
setlocal
cd /d "%~dp0"
set "ENGINE="
for %%G in (godot4.exe godot.exe) do if not defined ENGINE if not "%%~$PATH:G"=="" set "ENGINE=%%~$PATH:G"
for %%G in ("%~dp0Godot_v4*_win64.exe" "%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe") do if not defined ENGINE if exist "%%~G" set "ENGINE=%%~G"
if defined ENGINE goto run
where winget >nul 2>&1 || goto manual
echo Godot was not found. Installing the standard Godot editor using Windows Package Manager.
winget install --id GodotEngine.Godot --exact --source winget
if exist "%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe" set "ENGINE=%LOCALAPPDATA%\Microsoft\WinGet\Links\godot.exe"
if not defined ENGINE goto manual
:run
set "PATH=%PATH%;%LOCALAPPDATA%\Microsoft\WinGet\Links"
where ffmpeg.exe >nul 2>&1 && goto import
if not exist "..\*_Battle_Base_Idle.mp4" goto import
where winget >nul 2>&1 || goto import
choice /M "Install FFmpeg from winget for local MP4 playback"
if errorlevel 2 goto import
winget install --id Gyan.FFmpeg --exact --source winget
:import
echo Importing local artwork...
start "" /wait "%ENGINE%" --headless --path "%CD%" --import
if errorlevel 1 goto manual
start "" "%ENGINE%" --path "%CD%"
exit /b
:manual
echo Open project.godot in Godot 4 and press F5.
echo If necessary, get standard Godot 4 at https://godotengine.org/download/windows/
echo You can also place the extracted Godot_v4..._win64.exe alongside Play.cmd.
pause
