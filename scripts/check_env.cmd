@echo off
chcp 65001 >nul
rem فحص الأدوات المثبتة على جهازك
rem Check the tools installed on your computer
rem شغّل بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: check_env
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0console_font.ps1" >nul 2>nul
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0check_env.ps1" %*
if "%~1"=="" (
  echo.
  echo [EN] Finished. Press any key to close this window.
  echo انتهى التشغيل. اضغط أي زر لإغلاق النافذة.
  pause >nul
)
