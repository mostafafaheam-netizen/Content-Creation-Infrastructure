@echo off
chcp 65001 >nul
rem فحص الأدوات المثبتة على جهازك
rem شغّل بنقرة مزدوجة، أو اكتب اسمه في نافذة cmd: check_env
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0check_env.ps1" %*
if "%~1"=="" (
  echo.
  echo انتهى التشغيل. اضغط أي زر لإغلاق النافذة.
  pause >nul
)
