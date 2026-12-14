@echo off
chcp 65001 >nul
rem شغّل هذا الملف بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: 01_full_video_pipeline
rem لتغيير الموضوع من الطرفية: 01_full_video_pipeline -Topic "فكرتك" -Scenes 6 -Seconds 45
rem إذا نقرت مرتين بدون معاملات، يسألك عن الموضوع أولاً.

if not "%~1"=="" goto with_args

echo.
echo ما موضوع الفيديو؟
echo.
set "TOPIC="
set /p "TOPIC=اكتب الموضوع ثم اضغط Enter  (أو اضغط Enter فقط للموضوع التجريبي): "
echo.
if not defined TOPIC goto default_topic
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp001_full_video_pipeline.ps1" -Topic "%TOPIC%"
goto done

:default_topic
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp001_full_video_pipeline.ps1"
goto done

:with_args
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp001_full_video_pipeline.ps1" %*

:done
echo.
echo انتهى التشغيل. اضغط أي زر لإغلاق النافذة.
pause >nul
