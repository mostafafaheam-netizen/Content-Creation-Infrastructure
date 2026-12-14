#Requires -Version 5.1
<#
أدوات مشتركة لملفات PowerShell. لا تنفّذ هذا الملف وحده — تستدعيه القوالب الأخرى.
#>

# إيجاد بايثون الصحيح على ويندوز.
#   Exe  = مسار البرنامج
#   Args = وسائط إضافية (مثل -3 مع py)
#   Text = نص الأمر كاملاً لاستخدامه داخل cmd
function Find-PythonCommand {
    $candidates = @(
        @{ Name = "python"; Args = @() },
        @{ Name = "py";     Args = @("-3") }
    )
    foreach ($c in $candidates) {
        # كل المسارات، لا الأول فقط: نسخة متجر ويندوز تكون في المقدمة وتفتح المتجر.
        $cmds = @(Get-Command $c.Name -CommandType Application -All -ErrorAction SilentlyContinue)
        foreach ($cmd in $cmds) {
            $exe = $cmd.Source
            if (-not $exe) { continue }
            # نتجاهل نسخة متجر ويندوز (WindowsApps) لأنها لا تنفّذ بايثون.
            if ($exe -like "*\WindowsApps\*") { continue }
            $a = $c.Args
            # نتأكد أن البرنامج يعمل فعلاً.
            $old = $ErrorActionPreference
            $ErrorActionPreference = "Continue"
            $null = & $exe @a -c "import sys" 2>&1
            $ok = ($LASTEXITCODE -eq 0)
            $ErrorActionPreference = $old
            if (-not $ok) { continue }
            $text = '"' + $exe + '"'
            if ($a.Count -gt 0) { $text += " " + ($a -join " ") }
            return [pscustomobject]@{ Exe = $exe; Args = $a; Text = $text }
        }
    }
    return $null
}

# سبب فشل استيراد حزمة بايثون (أول سطر من رسالة الخطأ).
function Get-PythonImportError {
    param(
        [Parameter(Mandatory = $true)]$Python,
        [Parameter(Mandatory = $true)][string]$Module
    )
    $old = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $out = & $Python.Exe @($Python.Args) -c "import $Module" 2>&1 | Out-String
    $ErrorActionPreference = $old
    $line = ($out -split "`r?`n" | Where-Object { $_.Trim() -ne "" } | Select-Object -Last 1)
    if ($line) { return $line.Trim() }
    return $null
}

# هل حزمة بايثون مثبتة؟
function Test-PythonImport {
    param(
        [Parameter(Mandatory = $true)]$Python,
        [Parameter(Mandatory = $true)][string]$Module
    )
    $old = $ErrorActionPreference
    $ErrorActionPreference = "Continue"
    $null = & $Python.Exe @($Python.Args) -c "import $Module" 2>&1
    $ok = ($LASTEXITCODE -eq 0)
    $ErrorActionPreference = $old
    return $ok
}

# تشغيل سكربت بايثون من جذر المستودع
function Invoke-Python {
    param(
        [Parameter(Mandatory = $true)]$Python,
        [Parameter(ValueFromRemainingArguments = $true)][string[]]$Arguments
    )
    & $Python.Exe @($Python.Args) @Arguments
    if ($LASTEXITCODE -ne 0) { throw "The Python script failed | فشل تنفيذ سكربت بايثون" }
}
