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
        $cmd = Get-Command $c.Name -CommandType Application -ErrorAction SilentlyContinue
        if ($null -eq $cmd) { continue }
        $exe = $cmd.Source
        $a = $c.Args
        # نتأكد أن البرنامج يعمل فعلاً (نسخة متجر ويندوز تفتح المتجر ولا تنفّذ شيئاً)
        $old = $ErrorActionPreference
        $ErrorActionPreference = "Continue"
        $null = & $exe @a -c "import sys" 2>$null
        $ok = ($LASTEXITCODE -eq 0)
        $ErrorActionPreference = $old
        if (-not $ok) { continue }
        $text = '"' + $exe + '"'
        if ($a.Count -gt 0) { $text += " " + ($a -join " ") }
        return [pscustomobject]@{ Exe = $exe; Args = $a; Text = $text }
    }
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
    $null = & $Python.Exe @($Python.Args) -c "import $Module" 2>$null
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
    if ($LASTEXITCODE -ne 0) { throw "فشل تنفيذ سكربت بايثون" }
}
