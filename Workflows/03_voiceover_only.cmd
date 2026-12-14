@echo off
chcp 65001 >nul
rem صوت وترجمة فقط من ملف نصي (output\voice_script.txt)
rem شغّل بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: 03_voiceover_only
rem يفحص الأدوات الناقصة أولاً.
set "RC="

call "%~dp0..\scripts\preflight.cmd" ffmpeg python piper whisper
if errorlevel 1 goto failed
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp003_voiceover_only.ps1" %*
set "RC=OK"
goto report

:failed
set "RC=FAILED"

:report
if not "%~1"=="" exit /b 0
echo.
if "%RC%"=="OK" echo انتهى التشغيل.
if not "%RC%"=="OK" echo لم يبدأ العمل. ثبّت الأدوات الناقصة أعلاه ثم أعد المحاولة.
echo اضغط أي زر لإغلاق النافذة.
pause >nul
