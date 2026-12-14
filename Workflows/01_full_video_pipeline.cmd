@echo off
chcp 65001 >nul
rem شغّل هذا الملف بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: 01_full_video_pipeline
rem لتغيير الموضوع من الطرفية: 01_full_video_pipeline -Topic "فكرتك" -Scenes 6 -Seconds 45
rem إذا نقرت مرتين بدون معاملات، يسألك عن الموضوع أولاً.
rem يفحص الأدوات الناقصة أولاً، ولا يبدأ إذا كانت أداة مفقودة.
set "RC="

call "%~dp0..\scripts\preflight.cmd" ffmpeg ffprobe python piper whisper ollama
if errorlevel 1 goto failed

if not "%~1"=="" goto with_args

echo.
echo [EN] What is the topic of the video?
echo ما موضوع الفيديو؟
echo.
set "TOPIC="
set /p "TOPIC=[EN] Type the topic, then press Enter. Press Enter alone for the demo topic: "
echo.
if not defined TOPIC goto default_topic
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp001_full_video_pipeline.ps1" -Topic "%TOPIC%"
set "RC=OK"
goto report

:default_topic
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp001_full_video_pipeline.ps1"
set "RC=OK"
goto report

:with_args
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp001_full_video_pipeline.ps1" %*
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
