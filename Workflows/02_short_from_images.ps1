#Requires -Version 5.1
<#
فيديو قصير عمودي (9:16) من صور جاهزة + صوت — نسخة ويندوز (PowerShell).

الاستخدام:
  .\Workflows\02_short_from_images.ps1 -ImagesDir assets\ready -Audio output\voice.wav
#>
[CmdletBinding()]
param(
    [string]$ImagesDir = "assets/ready",
    [string]$Audio     = "output/voice.wav"
)

$ErrorActionPreference = "Stop"
Set-Location -Path (Join-Path $PSScriptRoot "..")

$env:VIDEO_WIDTH  = "1080"
$env:VIDEO_HEIGHT = "1920"

New-Item -ItemType Directory -Force -Path "output" | Out-Null

& (Join-Path $PSScriptRoot "../Video_Automation/make_video.ps1") `
    -ImagesDir $ImagesDir -Audio $Audio -Subs "" -Out "output/short.mp4"

"[EN] Short video: output/short.mp4"
"     الفيديو القصير: output/short.mp4"
