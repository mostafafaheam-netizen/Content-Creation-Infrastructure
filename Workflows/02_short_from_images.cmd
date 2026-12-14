@echo off
chcp 65001 >nul
rem فيديو قصير عمودي 9:16 من الصور في assets\ready
rem Short vertical 9:16 video from the images in assets\ready
rem شغّل بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: 02_short_from_images
rem يفحص الأدوات الناقصة أولاً.
set "RC="

call "%~dp0..\scripts\preflight.cmd" ffmpeg ffprobe
if errorlevel 1 goto failed
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp002_short_from_images.ps1" %*
set "RC=OK"
goto report

:failed
set "RC=FAILED"

:report
if not "%~1"=="" exit /b 0
echo.
if "%RC%"=="OK" echo [EN] Finished. Check the output folder.
if "%RC%"=="OK" echo انتهى التشغيل.
if not "%RC%"=="OK" echo [EN] Nothing started. Install the missing tools above, then try again.
if not "%RC%"=="OK" echo لم يبدأ العمل. ثبّت الأدوات الناقصة أعلاه ثم أعد المحاولة.
echo [EN] Press any key to close this window.
echo اضغط أي زر لإغلاق النافذة.
pause >nul
