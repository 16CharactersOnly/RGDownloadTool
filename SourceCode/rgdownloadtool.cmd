@echo off
setlocal EnableExtensions EnableDelayedExpansion
cd /d "%~dp0"
title RGDownloadTool v1.2 (x86 Compatible)

:: --- SETTINGS ---
set "aria2_exe=%~dp0bin\aria2c.exe"
set "sevenzip_exe=%~dp0bin\7za.exe"
set "server=https://files.rg-adguard.net"
set "key=free"
set "pass=ms_by_rgadguard"
set "uuid="

echo =======================================================
echo                 RGDownloadTool v1.2
echo                 Made by PwntrickSt4r
echo              Edited by 16CharactersOnly
echo =======================================================
echo.

:: 1. Warn aria2c
if not exist "%aria2_exe%" (
    echo WARN: Cannot find aria2c.exe in "bin" folder, You won't be able to download any file!
    echo To solve this problem, please place the 32-bit aria2c.exe inside the bin folder.
    echo.
)

:: 1. Warn 7za
if not exist "%sevenzip_exe%" (
    echo WARN: Cannot find 7za.exe in "bin" folder, You won't be able to extract downloaded archives!
    echo To solve this problem, please place the 32-bit 7za.exe inside the bin folder.
)

:: 2. Prompt for UUID / Batch mode
if /I "%~1"=="-u" goto :mode_u
if /I "%~1"=="-f" goto :mode_f
goto :usage

:mode_u
set "uuid=%~2"
if "%~2"=="" (
    echo ERROR: UUID can't be empty!
    title 
    exit /b 1
)
call :do_download
exit /b 0

:mode_f
if "%~2"=="" (
    echo ERROR: Please provide a file!
    title 
    exit /b 1
)
if not exist "%~2" (
    echo ERROR: File Not Found: %~2
	title 
    exit /b 1
)
for /f "usebackq delims=" %%u in ("%~2") do (
    set "uuid=%%u"
    call :do_download
)
exit /b 0

:usage
echo Usage:
echo   %~nx0 -u ^<UUID^> Download single file
echo   %~nx0 -f ^<file^> Download multi file
title 
exit /b 1

:do_download
if "!uuid!"=="" (
    echo ERROR: Please provide a UUID
  title 
    exit /b 1
)

:: 3. Get file list
echo.
echo Current UUID: [UUID: !uuid!]
title Fetching file list for UUID: !uuid! ...
"%aria2_exe%" --allow-overwrite=true -o "list.txt" "%server%/file/!uuid!/list" --disable-ipv6
if errorlevel 1 (
    echo ERROR: Failed to fetch list!
	title 
    exit /b 1
)

:: 4. Generate direct download links
title Generating download links for UUID: !uuid! ...
"%aria2_exe%" --allow-overwrite=true -o "dl.txt" "%server%/dl/%key%/!uuid!" --disable-ipv6
if errorlevel 1 (
    echo ERROR: Failed to generate download links!
	title 
    exit /b 1
)

:: 5. Start downloading
echo.
title Downloading files for UUID: !uuid! ...
"%aria2_exe%" -i "dl.txt" -j1 -x16 -s16 -c -R --disable-ipv6

:: --- AUTO START EXTRACTOR ---
if exist "extractall.cmd" (
    echo.
    timeout /t 2 /nobreak >nul
    call "extractall.cmd"
)

exit /b 0
