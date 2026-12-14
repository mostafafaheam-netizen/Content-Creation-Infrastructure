@echo off
chcp 65001 >nul
rem نص إلى كلام (Piper)
rem شغّل بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: tts_local -InputFile output\voice_script.txt -OutFile output\voice_raw.wav
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0tts_local.ps1" %*
if "%~1"=="" (
  echo.
  echo انتهى التشغيل. اضغط أي زر لإغلاق النافذة.
  pause >nul
)
