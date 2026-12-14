#Requires -Version 5.1
<#
يغيّر خط نافذة cmd الحالية إلى خط يدعم العربية. لا يطبع أي رسالة ولا يوقف أي شيء.
Changes the font of the current console window to one that shows Arabic.
يُستدعى من preflight.cmd ثم يكمل عمله بصمت.
#>
$ErrorActionPreference = "SilentlyContinue"

$code = @"
using System;
using System.Runtime.InteropServices;

public static class ConsoleFontNative
{
    [StructLayout(LayoutKind.Sequential, CharSet = CharSet.Unicode)]
    public struct CONSOLE_FONT_INFO_EX
    {
        public uint cbSize;
        public uint nFont;
        public short dwFontSizeX;
        public short dwFontSizeY;
        public int FontFamily;
        public int FontWeight;
        [MarshalAs(UnmanagedType.ByValTStr, SizeConst = 32)]
        public string FaceName;
    }

    [DllImport("kernel32.dll", SetLastError = true)]
    public static extern IntPtr GetStdHandle(int nStdHandle);

    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern bool SetCurrentConsoleFontEx(IntPtr hConsoleOutput, bool bMaximumWindow, ref CONSOLE_FONT_INFO_EX lpConsoleCurrentFontEx);

    [DllImport("kernel32.dll", SetLastError = true, CharSet = CharSet.Unicode)]
    public static extern bool GetCurrentConsoleFontEx(IntPtr hConsoleOutput, bool bMaximumWindow, ref CONSOLE_FONT_INFO_EX lpConsoleCurrentFontEx);
}
"@

foreach ($face in @("Courier New", "Consolas")) {
    try {
        if (-not ("ConsoleFontNative" -as [type])) {
            Add-Type -TypeDefinition $code -Language CSharp
        }
        $h = [ConsoleFontNative]::GetStdHandle(-11)
        if ($h -eq [IntPtr]::Zero -or $h -eq ([IntPtr](-1))) { return }

        $current = New-Object "ConsoleFontNative+CONSOLE_FONT_INFO_EX"
        $current.cbSize = [uint32][Runtime.InteropServices.Marshal]::SizeOf($current)
        if (-not [ConsoleFontNative]::GetCurrentConsoleFontEx($h, $false, [ref]$current)) { return }
        if ($current.FaceName -eq $face) { return }

        $font = New-Object "ConsoleFontNative+CONSOLE_FONT_INFO_EX"
        $font.cbSize = [uint32][Runtime.InteropServices.Marshal]::SizeOf($font)
        $font.FaceName = $face
        $font.FontFamily = 54   # FF_MODERN + TMPF_TRUETYPE
        $font.FontWeight = 400
        $font.dwFontSizeX = 0
        $font.dwFontSizeY = 16
        $ok = [ConsoleFontNative]::SetCurrentConsoleFontEx($h, $false, [ref]$font)
        if ($ok) { return }
    } catch { }
}

# لا شيء: النص الإنجليزي يبقى مقروءاً على أي حال.
exit 0
