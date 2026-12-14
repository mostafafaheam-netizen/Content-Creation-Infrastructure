#Requires -Version 5.1
<#
قالب كامل: فكرة → سكريبت → صوت → ترجمة → فيديو — نسخة ويندوز (PowerShell).

الاستخدام:
  .\Workflows\01_full_video_pipeline.ps1 -Topic "فكرة الفيديو" -Scenes 6 -Seconds 45
#>
[CmdletBinding()]
param(
    [string]$Topic   = "موضوع تجريبي",
    [int]   $Scenes  = 6,
    [int]   $Seconds = 60
)

$ErrorActionPreference = "Stop"
Set-Location -Path (Join-Path $PSScriptRoot "..")
. (Join-Path $PSScriptRoot "../scripts/common.ps1")

$PY = Find-PythonCommand
if ($null -eq $PY) { throw "Python is not installed. Install Python 3.10+ and add it to PATH. | Python غير مثبت. ثبّت Python 3.10+ وأضفه إلى PATH." }

New-Item -ItemType Directory -Force -Path "output", "assets/ready" | Out-Null

"[EN] Step 1/5: writing the script"
"     1/5 توليد السكريبت"
Invoke-Python $PY "Scripts/idea_to_script.py" $Topic --scenes $Scenes --seconds $Seconds --out "output/script.md"

"[EN] Step 2/5: making the voice"
"     2/5 توليد الصوت"
# نظّف السكريبت من علامات Markdown قبل تحويله إلى كلام
$lines = Get-Content "output/script.md" -Encoding UTF8 |
    Where-Object { $_ -notmatch '^#' -and $_.Trim() -ne '' }
[IO.File]::WriteAllText(
    (Join-Path (Get-Location) "output/voice_script.txt"),
    (($lines -join "`n") + "`n"),
    (New-Object System.Text.UTF8Encoding($false))
)
& (Join-Path $PSScriptRoot "../Audio/tts_local.ps1") -InputFile "output/voice_script.txt" -OutFile "output/voice_raw.wav"

"[EN] Step 3/5: cleaning the audio"
"     3/5 تحسين الصوت"
& (Join-Path $PSScriptRoot "../Audio/enhance_audio.ps1") -In "output/voice_raw.wav" -OutFile "output/voice.wav"

"[EN] Step 4/5: making the subtitles"
"     4/5 توليد الترجمة"
$model = if ($env:WHISPER_MODEL) { $env:WHISPER_MODEL } else { "small" }
Invoke-Python $PY "Audio/transcribe.py" "output/voice.wav" --lang ar --model $model

"[EN] Step 5/5: building the video"
"     5/5 تجميع الفيديو"
$images = @(Get-ChildItem -Path "assets/ready" -File -ErrorAction SilentlyContinue |
    Where-Object { $_.Extension -match '^\.(jpg|jpeg|png)$' })
if ($images.Count -eq 0) {
    "[EN] No images in assets/ready. Add images, then run step 5 again."
    "     لا توجد صور في assets/ready — أضف صوراً ثم أعد خطوة 5 فقط."
    exit 0
}
& (Join-Path $PSScriptRoot "../Video_Automation/make_video.ps1") `
    -ImagesDir "assets/ready" -Audio "output/voice.wav" -Subs "output/voice.srt" -Out "output/final.mp4"

"[EN] Final video: output/final.mp4"
"     الناتج النهائي: output/final.mp4"
