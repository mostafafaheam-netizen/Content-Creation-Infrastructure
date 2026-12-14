#Requires -Version 5.1
<#
مسار الصوت فقط: نص → تعليق صوتي + ترجمة — نسخة ويندوز (PowerShell).

الاستخدام:
  .\Workflows\03_voiceover_only.ps1 -ScriptFile output\voice_script.txt -Lang ar
#>
[CmdletBinding()]
param(
    [string]$ScriptFile = "output/voice_script.txt",
    [string]$Lang       = "ar"
)

$ErrorActionPreference = "Stop"
Set-Location -Path (Join-Path $PSScriptRoot "..")
. (Join-Path $PSScriptRoot "../scripts/common.ps1")

$PY = Find-PythonCommand
if ($null -eq $PY) { throw "Python is not installed. Install Python 3.10+ and add it to PATH. | Python غير مثبت. ثبّت Python 3.10+ وأضفه إلى PATH." }

New-Item -ItemType Directory -Force -Path "output" | Out-Null

& (Join-Path $PSScriptRoot "../Audio/tts_local.ps1") -InputFile $ScriptFile -OutFile "output/voice_raw.wav"
& (Join-Path $PSScriptRoot "../Audio/enhance_audio.ps1") -In "output/voice_raw.wav" -OutFile "output/voice.wav"

$model = if ($env:WHISPER_MODEL) { $env:WHISPER_MODEL } else { "small" }
Invoke-Python $PY "Audio/transcribe.py" "output/voice.wav" --lang $Lang --model $model

"[EN] Voice: output/voice.wav | Subtitles: output/voice.srt"
"     الصوت: output/voice.wav | الترجمة: output/voice.srt"
