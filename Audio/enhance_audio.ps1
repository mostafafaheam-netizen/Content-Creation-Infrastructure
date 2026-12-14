#Requires -Version 5.1
<#
تحسين جودة الصوت بأمر واحد (FFmpeg): إزالة ضجيج + ضبط مستوى + مونو نظيف — نسخة ويندوز.

الاستخدام:
  .\Audio\enhance_audio.ps1 -In output\voice_raw.wav -OutFile output\voice.wav
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$In,
    [Parameter(Mandatory = $true)][string]$OutFile
)

$ErrorActionPreference = "Stop"
Set-Location -Path (Join-Path $PSScriptRoot "..")

$sr = if ($env:AUDIO_SAMPLE_RATE) { $env:AUDIO_SAMPLE_RATE } else { "48000" }

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue)) { throw "FFmpeg is not installed. See docs/setup.md section 1. | FFmpeg غير مثبت" }
if (-not (Test-Path $In -PathType Leaf)) { throw "File not found: $In | الملف غير موجود: $In" }

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $OutFile) | Out-Null

# afftdn  : تقليل الضجيج الثابت
# highpass/lowpass : حذف الترددات غير المفيدة للصوت البشري
# loudnorm: مستوى صوت ثابت مناسب للنشر
& ffmpeg -hide_banner -loglevel error -y -i $In `
    -af "highpass=f=80,lowpass=f=12000,afftdn=nf=-25,loudnorm=I=-16:TP=-1.5:LRA=11" `
    -ar $sr -ac 1 -c:a pcm_s16le $OutFile
if ($LASTEXITCODE -ne 0) { throw "FFmpeg could not clean the audio | فشل FFmpeg في تحسين الصوت" }

"[EN] Done: $OutFile"
"     تم: $OutFile"
