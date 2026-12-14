@echo off
chcp 65001 >nul
rem فيديو من صور + صوت + ترجمة
rem شغّل بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: make_video
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0make_video.ps1" %*
if "%~1"=="" (
  echo.
  echo انتهى التشغيل. اضغط أي زر لإغلاق النافذة.
  pause >nul
)
