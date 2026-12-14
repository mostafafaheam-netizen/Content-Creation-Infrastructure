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
echo ما موضوع الفيديو؟
echo.
set "TOPIC="
set /p "TOPIC=اكتب الموضوع ثم اضغط Enter  (أو اضغط Enter فقط للموضوع التجريبي): "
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
if "%RC%"=="OK" echo انتهى التشغيل.
if not "%RC%"=="OK" echo لم يبدأ العمل. ثبّت الأدوات الناقصة أعلاه ثم أعد المحاولة.
echo اضغط أي زر لإغلاق النافذة.
pause >nul
