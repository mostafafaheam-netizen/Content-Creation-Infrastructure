#Requires -Version 5.1
<#
فحص البيئة على ويندوز: يخبرك أي أداة موجودة وأي أداة ناقصة. لا يثبت شيئاً.

الاستخدام:
  .\scripts\check_env.ps1
#>
Set-Location -Path (Join-Path $PSScriptRoot "..")
. (Join-Path $PSScriptRoot "common.ps1")

function Say-Ok   ($name) { Write-Host "  [OK] $name" -ForegroundColor Green }
function Say-Miss ($name, $hint) { Write-Host "  [X]  $name  ->  $hint" -ForegroundColor Red }

function Test-Tool ($name, $hint) {
    if (Get-Command $name -CommandType Application -ErrorAction SilentlyContinue) { Say-Ok $name }
    else { Say-Miss $name $hint }
}

"[EN] System tools"
"== أدوات النظام =="
Test-Tool "ffmpeg"   "Install FFmpeg and add it to PATH | ثبّت FFmpeg وأضفه إلى PATH"
Test-Tool "ffprobe"  "It comes with FFmpeg | يأتي مع FFmpeg"
Test-Tool "git"      "Install Git | ثبّت Git"
Test-Tool "magick"   "Install ImageMagick | ثبّت ImageMagick"
Test-Tool "ollama"   "Download Ollama from ollama.com | نزّل Ollama من ollama.com"

"[EN] Python"
"== بايثون =="
$PY = Find-PythonCommand
if ($null -eq $PY) {
    Say-Miss "python" "Install Python 3.10+ and tick Add python.exe to PATH | ثبّت Python 3.10+ وعلّم Add python.exe to PATH"
} else {
    Say-Ok ("python works | python يعمل: " + $PY.Exe + " " + ($PY.Args -join " "))
}

"[EN] Python packages"
"== حزم بايثون =="
if ($null -ne $PY) {
    $pairs = @(
        @{ Mod = "faster_whisper"; Pip = "faster-whisper" },
        @{ Mod = "rembg";          Pip = "rembg" },
        @{ Mod = "moviepy";        Pip = "moviepy" },
        @{ Mod = "PIL";            Pip = "pillow" }
    )
    foreach ($p in $pairs) {
        if (Test-PythonImport $PY $p.Mod) { Say-Ok $p.Mod }
        else {
            Say-Miss $p.Mod ("pip install " + $p.Pip)
            $why = Get-PythonImportError $PY $p.Mod
            if ($why) { Write-Host ("       [EN] Reason | السبب: " + $why) -ForegroundColor DarkYellow }
        }
    }
} else {
    Say-Miss "Python packages | حزم بايثون" "Install Python first | ثبّت Python أولاً"
}

"[EN] Piper"
"== Piper =="
$piperTree = $null
foreach ($n in @("piper-tts", "piper")) {
    if (Get-Command $n -CommandType Application -ErrorAction SilentlyContinue) { $piperTree = $n; break }
}
if ($piperTree) {
    Say-Ok $piperTree
} elseif ($null -ne $PY) {
    if (Test-PythonImport $PY "piper_tts") { Say-Ok "piper_tts (Python package | حزمة بايثون)" } else { Say-Miss "piper" "pip install piper-tts" }
} else {
    Say-Miss "piper" "pip install piper-tts"
}

""
"[EN] Check finished. Install only the tools marked [X]."
"انتهى الفحص. ثبّت فقط ما ظهر بعلامة [X]."
