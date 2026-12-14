@echo off
chcp 65001 >nul
rem شغّل هذا الملف بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: 01_full_video_pipeline
rem لتغيير الموضوع من الطرفية: 01_full_video_pipeline -Topic "فكرتك" -Scenes 6 -Seconds 45
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp001_full_video_pipeline.ps1" %*
if "%~1"=="" (
  echo.
  echo انتهى التشغيل. اضغط أي زر لإغلاق النافذة.
  pause >nul
)
