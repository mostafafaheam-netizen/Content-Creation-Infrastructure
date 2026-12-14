#Requires -Version 5.1
<#
حرق الترجمة على فيديو موجود — نسخة ويندوز (PowerShell).

الاستخدام:
  .\Video_Automation\add_subtitles.ps1 -In output\final.mp4 -SrtFile output\voice.srt -Out output\final_subtitled.mp4
#>
[CmdletBinding()]
param(
    [string]$In      = "output/final.mp4",
    [string]$SrtFile = "output/voice.srt",
    [string]$Out     = "output/final_subtitled.mp4"
)

$ErrorActionPreference = "Stop"
Set-Location -Path (Join-Path $PSScriptRoot "..")

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) { throw "FFmpeg is not installed. See docs/setup.md section 1. | FFmpeg غير مثبت" }
if (-not (Test-Path $In -PathType Leaf))      { throw "Video not found: $In | الفيديو غير موجود: $In" }
if (-not (Test-Path $SrtFile -PathType Leaf)) { throw "Subtitle file not found: $SrtFile | الترجمة غير موجودة: $SrtFile" }

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Out) | Out-Null
New-Item -ItemType Directory -Force -Path "output/tmp" | Out-Null

$tmpSubs = "output/tmp/subs.srt"
Copy-Item $SrtFile $tmpSubs -Force

$style = "FontSize=22,PrimaryColour=&H00FFFFFF,OutlineColour=&H00000000,Outline=2,Shadow=0,MarginV=40"
$fontsDir = if ($env:SUBS_FONTS_DIR) { $env:SUBS_FONTS_DIR } else { "assets/fonts" }

if (Test-Path $fontsDir -PathType Container) {
    $fontsEsc = (Resolve-Path $fontsDir).Path -replace '\\', '/' -replace ':', '\:'
    $subFilter = "subtitles=output/tmp/subs.srt:fontsdir='$fontsEsc':force_style='FontName=Noto Naskh Arabic,$style'"
} else {
    Write-Warning "[EN] Fonts folder not found ($fontsDir). Arabic letters may not show. | مجلد الخطوط غير موجود ($fontsDir) — قد لا تظهر الحروف العربية."
    $subFilter = "subtitles=output/tmp/subs.srt:force_style='$style'"
}

$crf = if ($env:VIDEO_CRF) { $env:VIDEO_CRF } else { "23" }

& ffmpeg -hide_banner -loglevel error -y -i $In `
    -vf $subFilter `
    -c:v libx264 -preset medium -crf $crf `
    -c:a copy -movflags +faststart $Out
if ($LASTEXITCODE -ne 0) { throw "FFmpeg could not burn the subtitles | فشل FFmpeg في حرق الترجمة" }

"[EN] Done: $Out"
"     تم: $Out"
