@echo off
chcp 65001 >nul
rem فيديو قصير عمودي 9:16 من الصور في assets\ready
rem شغّل بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: 02_short_from_images
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp002_short_from_images.ps1" %*
if "%~1"=="" (
  echo.
  echo انتهى التشغيل. اضغط أي زر لإغلاق النافذة.
  pause >nul
)
