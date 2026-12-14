#Requires -Version 5.1
<#
فيديو من صور + صوت + ترجمة (FFmpeg فقط) — نسخة ويندوز (PowerShell).

الاستخدام:
  .\Video_Automation\make_video.ps1 -ImagesDir assets\ready -Audio output\voice.wav -Subs output\voice.srt -Out output\final.mp4

المقاس: 1920x1080 افتراضياً. لتغييره:
  $env:VIDEO_WIDTH="1080"; $env:VIDEO_HEIGHT="1920"
#>
[CmdletBinding()]
param(
    [string]$ImagesDir = "assets/ready",
    [string]$Audio     = "output/voice.wav",
    [string]$Subs      = "",
    [string]$Out       = "output/final.mp4"
)

$ErrorActionPreference = "Stop"
Set-Location -Path (Join-Path $PSScriptRoot "..")

$W   = if ($env:VIDEO_WIDTH)   { $env:VIDEO_WIDTH }   else { "1920" }
$H   = if ($env:VIDEO_HEIGHT)  { $env:VIDEO_HEIGHT }  else { "1080" }
$FPS = if ($env:VIDEO_FPS)     { $env:VIDEO_FPS }     else { "30" }
$CRF = if ($env:VIDEO_CRF)     { $env:VIDEO_CRF }     else { "23" }

if (-not (Get-Command ffmpeg -ErrorAction SilentlyContinue))  { throw "FFmpeg is not installed. See docs/setup.md section 1. | FFmpeg غير مثبت" }
if (-not (Get-Command ffprobe -ErrorAction SilentlyContinue)) { throw "ffprobe is not installed. It comes with FFmpeg. | ffprobe غير مثبت (يأتي مع FFmpeg)" }
if (-not (Test-Path $ImagesDir -PathType Container))          { throw "Images folder not found: $ImagesDir | مجلد الصور غير موجود: $ImagesDir" }
if (-not (Test-Path $Audio -PathType Leaf))                   { throw "Audio file not found: $Audio | ملف الصوت غير موجود: $Audio" }

# 1) مدة الصوت بالثواني
$durationText = & ffprobe -v error -show_entries format=duration -of "default=noprint_wrappers=1:nokey=1" $Audio
if ($LASTEXITCODE -ne 0) { throw "Cannot read the audio length: $Audio | تعذّر قراءة مدة الصوت: $Audio" }
$duration = [double]::Parse(($durationText | Out-String).Trim(), [Globalization.CultureInfo]::InvariantCulture)
$inv = [Globalization.CultureInfo]::InvariantCulture

# 2) الصور مرتبة (يدعم المسافات في أسماء الملفات)
$files = @(Get-ChildItem -Path $ImagesDir -File |
    Where-Object { $_.Extension -match '^\.(jpg|jpeg|png)$' } |
    Sort-Object Name)
$count = $files.Count
if ($count -eq 0) { throw "No images in $ImagesDir | لا توجد صور في $ImagesDir" }

$per = [string]::Format($inv, "{0:F3}", $duration / $count)
"[EN] Images: $count | audio: $duration s | each image: $per s"
"     الصور: $count | الصوت: $duration s | مدة الصورة: $per s"

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $Out) | Out-Null
New-Item -ItemType Directory -Force -Path "output/tmp" | Out-Null

# 3) ملف قائمة الصور لـ FFmpeg (مسار كامل بشرطات مائلة للأمام)
$listPath = "output/tmp/images.txt"
$lines = New-Object System.Collections.Generic.List[string]
foreach ($f in $files) {
    $full = $f.FullName -replace '\\', '/'
    $lines.Add("file '$full'")
    $lines.Add("duration $per")
}
$lines.Add("file '" + ($files[-1].FullName -replace '\\', '/') + "'")
[IO.File]::WriteAllText(
    (Join-Path (Get-Location) $listPath),
    ($lines -join "`n"),
    (New-Object System.Text.UTF8Encoding($false))
)

$base = "output/tmp/base.mp4"
& ffmpeg -hide_banner -loglevel error -y -f concat -safe 0 -i $listPath `
    -vf "scale=${W}:${H}:force_original_aspect_ratio=increase,crop=${W}:${H},fps=${FPS},format=yuv420p" `
    -c:v libx264 -preset medium -crf $CRF $base
if ($LASTEXITCODE -ne 0) { throw "FFmpeg could not build the base video | فشل FFmpeg في بناء الفيديو الأساسي" }

# 4) دمج الصوت + حرق الترجمة
$hasSubs = ($Subs -ne "") -and (Test-Path $Subs -PathType Leaf)
if ($hasSubs) {
    # ننسخ الترجمة إلى اسم بسيط داخل المجلد حتى لا تتعثر FFmpeg بمسافات أو حرف النقطتين
    $tmpSubs = "output/tmp/subs.srt"
    Copy-Item $Subs $tmpSubs -Force

    $fontsDir = if ($env:SUBS_FONTS_DIR) { $env:SUBS_FONTS_DIR } else { "assets/fonts" }
    if (Test-Path $fontsDir -PathType Container) {
        $fontsRel = (Resolve-Path $fontsDir).Path -replace '\\', '/'
        # مسار مطلق مع تهريب النقطتين (C:) بطريقة FFmpeg
        $fontsEsc = $fontsRel -replace ':', '\:'
        $style = "FontName=Noto Naskh Arabic,FontSize=22,Outline=2,MarginV=40"
        $subFilter = "subtitles=output/tmp/subs.srt:fontsdir='$fontsEsc':force_style='$style'"
    } else {
        Write-Warning "[EN] Fonts folder not found ($fontsDir). Arabic letters may not show. | مجلد الخطوط غير موجود ($fontsDir) — قد لا تظهر الحروف العربية."
        $subFilter = "subtitles=output/tmp/subs.srt:force_style='FontSize=22,Outline=2,MarginV=40'"
    }

    & ffmpeg -hide_banner -loglevel error -y -i $base -i $Audio `
        -vf $subFilter `
        -c:v libx264 -preset medium -crf $CRF -c:a aac -b:a 192k `
        -ar 48000 -shortest -movflags +faststart $Out
} else {
    & ffmpeg -hide_banner -loglevel error -y -i $base -i $Audio `
        -c:v copy -c:a aac -b:a 192k -ar 48000 -shortest -movflags +faststart $Out
}
if ($LASTEXITCODE -ne 0) { throw "FFmpeg could not build the final video | فشل FFmpeg في تجميع الفيديو النهائي" }

Remove-Item $base, $listPath -Force -ErrorAction SilentlyContinue
"[EN] Video ready: $Out"
"     الفيديو جاهز: $Out"
