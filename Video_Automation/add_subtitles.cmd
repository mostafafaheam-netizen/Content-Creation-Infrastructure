@echo off
chcp 65001 >nul
rem حرق ترجمة على فيديو موجود
rem شغّل بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: add_subtitles
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0add_subtitles.ps1" %*
if "%~1"=="" (
  echo.
  echo انتهى التشغيل. اضغط أي زر لإغلاق النافذة.
  pause >nul
)
