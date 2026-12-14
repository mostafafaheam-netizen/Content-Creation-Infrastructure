#Requires -Version 5.1
<#
نص → كلام باستخدام Piper (مجاني وبدون إنترنت بعد تنزيل النموذج) — نسخة ويندوز.

الاستخدام:
  .\Audio\tts_local.ps1 -InputFile output\voice_script.txt -OutFile output\voice_raw.wav

التثبيت (مرة واحدة):
  pip install piper-tts

إن لم يكن النموذج موجوداً، ينزّله السكربت تلقائياً (مرة واحدة فقط، 61 ميجابايت).
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory = $true)][string]$InputFile,
    [Parameter(Mandatory = $true)][string]$OutFile,
    [string]$Voice = ""
)

$ErrorActionPreference = "Stop"
Set-Location -Path (Join-Path $PSScriptRoot "..")
. (Join-Path $PSScriptRoot "../scripts/common.ps1")

$voiceName = if ($env:PIPER_VOICE) { $env:PIPER_VOICE } else { "ar_JO-kareem-medium" }
$modelBase = if ($env:MODEL_DIR)   { $env:MODEL_DIR }   else { "./models" }
$modelDir  = Join-Path $modelBase "piper"
if ($Voice -eq "") { $Voice = Join-Path $modelDir "$voiceName.onnx" }

if (-not (Test-Path $InputFile -PathType Leaf)) { throw "File not found: $InputFile | الملف غير موجود: $InputFile" }
if ((Get-Item $InputFile).Length -eq 0)         { throw "The file is empty: $InputFile | الملف فارغ: $InputFile" }

# 1) إيجاد أمر Piper: piper-tts أو piper أو بايثون
$runner = $null          # نص أمر يُنفَّذ داخل cmd
if (Get-Command piper-tts -ErrorAction SilentlyContinue) {
    $runner = '"' + (Get-Command piper-tts).Source + '"'
} elseif (Get-Command piper -ErrorAction SilentlyContinue) {
    $runner = '"' + (Get-Command piper).Source + '"'
} else {
    $py = Find-PythonCommand
    if ($null -eq $py) { throw "Piper is not installed. Run:  pip install piper-tts | Piper غير مثبت. نفّذ:  pip install piper-tts" }
    if (-not (Test-PythonImport $py "piper_tts")) { throw "Piper is not installed. Run:  pip install piper-tts | Piper غير مثبت. نفّذ:  pip install piper-tts" }
    $runner = $py.Text + " -m piper_tts"
}

# 2) تنزيل النموذج تلقائياً عند الحاجة
if (-not (Test-Path $Voice -PathType Leaf)) {
    "[EN] Voice model not found. Downloading it: $voiceName"
    "     نموذج الصوت غير موجود، جاري تنزيله: $voiceName"
    New-Item -ItemType Directory -Force -Path $modelDir | Out-Null
    $py = Find-PythonCommand
    if ($null -eq $py) { throw "Download the model by hand from: https://huggingface.co/rhasspy/piper-voices | نزّل النموذج يدوياً من: https://huggingface.co/rhasspy/piper-voices" }
    & $py.Exe @($py.Args) -m piper_tts.download_voices $voiceName --data-dir $modelDir
    if ($LASTEXITCODE -ne 0) { throw "The voice model download failed | فشل تنزيل نموذج الصوت" }
}
if (-not (Test-Path $Voice -PathType Leaf)) { throw "Voice model not found: $Voice | نموذج الصوت غير موجود: $Voice" }

New-Item -ItemType Directory -Force -Path (Split-Path -Parent $OutFile) | Out-Null

# 3) التحويل — Piper يقرأ النص من المدخل القياسي.
#    نستخدم cmd و type حتى تمرّ الحروف العربية كبايتات UTF-8 سليمة.
$tmp = Join-Path $env:TEMP ("piper_text_" + [guid]::NewGuid().ToString("N") + ".txt")
$text = [IO.File]::ReadAllText((Resolve-Path $InputFile).Path, [Text.Encoding]::UTF8)
[IO.File]::WriteAllText($tmp, $text, (New-Object Text.UTF8Encoding($false)))

try {
    $voicePath = (Resolve-Path $Voice).Path
    $outPath = [IO.Path]::GetFullPath((Join-Path (Get-Location) $OutFile))
    $cmdLine = 'type "' + $tmp + '" | ' + $runner + ' -m "' + $voicePath + '" -f "' + $outPath + '"'
    & cmd /d /s /c $cmdLine
    if ($LASTEXITCODE -ne 0) { throw "Piper could not make the voice | فشل Piper في توليد الصوت" }
} finally {
    Remove-Item $tmp -Force -ErrorAction SilentlyContinue
}

if (-not (Test-Path $OutFile -PathType Leaf)) { throw "No audio file was made: $OutFile | لم يُنتج ملف الصوت: $OutFile" }
"[EN] Voice ready: $OutFile"
"     الصوت جاهز: $OutFile"
