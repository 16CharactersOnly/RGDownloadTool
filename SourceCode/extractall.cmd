@echo off
cd /d "%~dp0"
title Extracting...

:: --- SETTINGS ---
set "sevenzip_exe=%~dp0bin\7za.exe"
set "target_dir=tmp"
set "pass=ms_by_rgadguard"

:: 1. Check if 7za.exe exists
if not exist "%sevenzip_exe%" (
    echo ERROR: Cannot find 7za.exe in "bin" folder!
	title  
    exit
)

:: 2. Check if tmp folder exists
if not exist "%target_dir%" (
    echo ERROR: Folder "%target_dir%" not found. 
    echo Please make sure your archives are inside the "tmp" folder.
 title 
    exit
)

echo Looking for .7z archives in /%target_dir%...
echo.

:: 3. Extraction Loop
set "found=0"
for %%F in ("%target_dir%\*.7z*") do (
    set "found=1"    
    :: x - extract, -p - password, -o - output to folder with same name, -y - yes to all
    "%sevenzip_exe%" x "%%~fF" -p%pass% -o"%%~dpnF" -y
    
    if %errorlevel% equ 0 (
        echo Successfully unpacked!
    ) else (
        echo ERROR: Failed to unpack "%%~nxF". Check integrity.
    )
)

if "%found%"=="0" (
    echo No .7z archives found in "/%target_dir%", Skip.
)
echo Well done!
echo 7-zip archive password: %pass%
title 
