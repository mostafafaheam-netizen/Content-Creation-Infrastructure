@echo off
chcp 65001 >nul
rem صوت وترجمة فقط من ملف نصي (output\voice_script.txt)
rem شغّل بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: 03_voiceover_only
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp003_voiceover_only.ps1" %*
if "%~1"=="" (
  echo.
  echo انتهى التشغيل. اضغط أي زر لإغلاق النافذة.
  pause >nul
)
