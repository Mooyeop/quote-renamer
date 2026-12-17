@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "STAGE=release"
set "DEFINE="
set "OUTPUT=installer_output\QuoteRenamer_Setup.exe"
if /I "%~1"=="--internal" (
    set "STAGE=release_internal"
    set "DEFINE=-dInternalBuild"
    set "OUTPUT=installer_output_internal\QuoteRenamer_Internal_Setup.exe"
) else if not "%~1"=="" (
    echo Usage: build_installer.bat [--internal]
    exit /b 1
)
if not "%~2"=="" exit /b 1
if not exist "%STAGE%\QuoteRenamer.exe" goto :stage_missing
if /I "%~1"=="--internal" (
    if not exist "company_aliases.local.json" goto :stage_missing
    if not exist "%STAGE%\company_aliases.json" goto :stage_missing
    fc /b "company_aliases.local.json" "%STAGE%\company_aliases.json" >nul
    if errorlevel 1 goto :stage_missing
)
set "ISCC=%LOCALAPPDATA%\Programs\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" set "ISCC=C:\Program Files (x86)\Inno Setup 6\ISCC.exe"
if not exist "%ISCC%" (
    echo [Error] Install Inno Setup first: https://jrsoftware.org/isdl.php
    pause
    exit /b 1
)
"%ISCC%" %DEFINE% installer.iss
if errorlevel 1 exit /b 1
echo Ready: "%OUTPUT%"
if /I "%~1"=="--internal" echo INTERNAL ONLY. Do not upload this installer.
pause
exit /b 0

:stage_missing
echo [Error] Run build_release.bat first, with the same option.
pause
exit /b 1
