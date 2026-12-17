@echo off
setlocal
cd /d "%~dp0" || exit /b 1
set "STAGE=release"
set "ALIASES=packaging\company_aliases.example.json"
if /I "%~1"=="--internal" (
    set "STAGE=release_internal"
    set "ALIASES=company_aliases.local.json"
) else if not "%~1"=="" (
    echo Usage: build_release.bat [--internal]
    exit /b 1
)
if not "%~2"=="" exit /b 1
if not exist "%ALIASES%" (
    echo [Error] Missing alias input: "%ALIASES%"
    exit /b 1
)
if not exist "venv\Scripts\activate.bat" (
    echo 먼저 setup.bat 을 실행해서 개발용 가상환경을 만들어주세요.
    pause
    exit /b 1
)

call "venv\Scripts\activate.bat"
if errorlevel 1 exit /b 1

where pyinstaller >nul 2>nul
if errorlevel 1 (
    echo pyinstaller 설치 중...
    pip install pyinstaller
    if errorlevel 1 exit /b 1
)

if not exist "%STAGE%\tesseract\tessdata" mkdir "%STAGE%\tesseract\tessdata"
copy /Y "%ALIASES%" "%STAGE%\company_aliases.json" >nul || exit /b 1

echo.
echo === exe 빌드 중 (몇 분 걸릴 수 있음) ===
pyinstaller --onefile --windowed --icon icon.ico --add-data "icon.ico;." --name "QuoteRenamer" --distpath dist --workpath build --specpath . app.py
if errorlevel 1 (
    echo [오류] 빌드 실패
    pause
    exit /b 1
)

copy /Y "dist\QuoteRenamer.exe" "%STAGE%\" >nul || exit /b 1

set "TESS_DIR=C:\Program Files\Tesseract-OCR"
if not exist "%TESS_DIR%\tesseract.exe" (
    echo.
    echo [경고] "%TESS_DIR%" 에서 Tesseract를 찾지 못해 release\tesseract 를 채우지 못했습니다.
    echo         이 PC에 Tesseract-OCR이 설치되어 있어야 배포판에 OCR 엔진을 담을 수 있습니다.
    echo         exe와 company_aliases.json 은 정상적으로 release 폴더에 준비되었습니다.
    pause
    exit /b 0
)

copy /Y "%TESS_DIR%\tesseract.exe" "%STAGE%\tesseract\" >nul || exit /b 1
copy /Y "%TESS_DIR%\*.dll" "%STAGE%\tesseract\" >nul || exit /b 1
copy /Y "%TESS_DIR%\tessdata\eng.traineddata" "%STAGE%\tesseract\tessdata\" >nul || exit /b 1
copy /Y "%TESS_DIR%\tessdata\kor.traineddata" "%STAGE%\tesseract\tessdata\" >nul || exit /b 1

echo.
echo === 완료! ===
echo "%STAGE%" is ready.
if /I "%~1"=="--internal" echo INTERNAL ONLY. Do not upload this folder.
echo Run build_installer.bat with the same option.
pause
exit /b 0
