@echo off
chcp 65001 >nul
rem تحسين الصوت (إزالة ضجيج + ضبط مستوى)
rem شغّل بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: enhance_audio -In output\voice_raw.wav -OutFile output\voice.wav
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0enhance_audio.ps1" %*
if "%~1"=="" (
  echo.
  echo انتهى التشغيل. اضغط أي زر لإغلاق النافذة.
  pause >nul
)
