@echo off
chcp 65001 >nul
rem فحص سريع للأدوات قبل بدء العمل. لا يثبت شيئاً.
rem الاستخدام: preflight.cmd ffmpeg ffprobe python piper whisper ollama
rem النتيجة: 0 = كل الأدوات موجودة | 1 = أداة ناقصة (وطُبعت رسالة عربية تشرح ما يجب تثبيته)

setlocal EnableExtensions
set "MISSING="
set "HEAD="
set "PYEXE="
set "PYARG="

rem --- إيجاد بايثون ---
rem نتجاهل نسخة متجر ويندوز (WindowsApps) لأنها تفتح المتجر ولا تنفّذ شيئاً.
for /f "delims=" %%P in ('where python 2^>nul') do (
    echo %%P | findstr /i /v "\WindowsApps\" >nul
    if not errorlevel 1 if not defined PYEXE set "PYEXE=%%P"
)
if defined PYEXE (
    "%PYEXE%" -c "import sys" >nul 2>nul
    if errorlevel 1 set "PYEXE="
)
if not defined PYEXE (
    where py >nul 2>nul
    if not errorlevel 1 (
        py -3 -c "import sys" >nul 2>nul
        if not errorlevel 1 (
            set "PYEXE=py"
            set "PYARG=-3"
        )
    )
)

if "%~1"=="" (
    echo كل الأدوات المطلوبة موجودة.
    exit /b 0
)

for %%T in (%*) do call :check "%%~T"

if not defined MISSING (
    echo كل الأدوات المطلوبة موجودة.
    exit /b 0
)

echo.
echo الشرح خطوة بخطوة في docs\setup.md
echo بعد التثبيت شغّل هذا الملف مرة أخرى.
exit /b 1

rem ===================== فحص كل أداة =====================

:check
if /i "%~1"=="ffmpeg"  goto chk_ffmpeg
if /i "%~1"=="ffprobe" goto chk_ffprobe
if /i "%~1"=="python"  goto chk_python
if /i "%~1"=="piper"   goto chk_piper
if /i "%~1"=="whisper" goto chk_whisper
if /i "%~1"=="ollama"  goto chk_ollama
exit /b 0

:chk_ffmpeg
call :have ffmpeg
if not errorlevel 1 exit /b 0
call :miss "FFmpeg" "ثبّته وأضف مجلد bin إلى PATH (docs\setup.md القسم 1)"
exit /b 0

:chk_ffprobe
call :have ffprobe
if not errorlevel 1 exit /b 0
call :miss "ffprobe" "يأتي مع FFmpeg — أعد تثبيت FFmpeg (docs\setup.md القسم 1)"
exit /b 0

:chk_python
if defined PYEXE exit /b 0
call :miss "Python 3.10 أو أحدث" "ثبّته من python.org وعلّم Add python.exe to PATH (docs\setup.md القسم 2)"
exit /b 0

:chk_piper
call :have piper
if not errorlevel 1 exit /b 0
call :have piper-tts
if not errorlevel 1 exit /b 0
if not defined PYEXE goto piper_missing
"%PYEXE%" %PYARG% -c "import piper_tts" >nul 2>nul
if not errorlevel 1 exit /b 0
:piper_missing
call :miss "Piper" "نفّذ: pip install piper-tts (docs\setup.md القسم 4)"
exit /b 0

:chk_whisper
if not defined PYEXE exit /b 0
"%PYEXE%" %PYARG% -c "import faster_whisper" >nul 2>nul
if not errorlevel 1 exit /b 0
call :miss "faster-whisper" "نفّذ: pip install faster-whisper (docs\setup.md القسم 5)"
exit /b 0

:chk_ollama
call :have ollama
if errorlevel 1 (
    call :miss "Ollama" "نزّله من ollama.com وشغّل التطبيق (docs\setup.md القسم 3)"
    exit /b 0
)
set "OMODEL=%OLLAMA_MODEL%"
if not defined OMODEL set "OMODEL=llama3.1:8b"
ollama list 2>nul | findstr /i /c:"%OMODEL%" >nul
if not errorlevel 1 exit /b 0
call :miss "نموذج Ollama: %OMODEL%" "شغّل تطبيق Ollama ثم نفّذ: ollama pull %OMODEL%  (أو الأخف: ollama pull qwen2.5:3b ثم set OLLAMA_MODEL=qwen2.5:3b)"
exit /b 0

rem ===================== أدوات مساعدة =====================

:have
where %~1 >nul 2>nul
if errorlevel 1 exit /b 1
exit /b 0

:miss
if not defined HEAD (
    echo.
    echo ^!^! لا يمكن البدء — أدوات ناقصة:
    echo.
    set "HEAD=1"
)
set "MISSING=1"
echo   - %~1
echo       %~2
exit /b 0
