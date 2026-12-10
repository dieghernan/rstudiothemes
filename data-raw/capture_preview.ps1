param(
    [Parameter(Mandatory = $true)] [string] $OutputPath,
    [long] $ExpectedWindow = 0
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.Drawing
Add-Type -TypeDefinition @'
using System;
using System.Runtime.InteropServices;

public static class PreviewWindow {
    [StructLayout(LayoutKind.Sequential)]
    public struct Rect { public int Left, Top, Right, Bottom; }
    [StructLayout(LayoutKind.Sequential)]
    public struct Point { public int X, Y; }

    [DllImport("user32.dll")] public static extern bool SetProcessDPIAware();
    [DllImport("user32.dll")] public static extern IntPtr GetForegroundWindow();
    [DllImport("user32.dll")] public static extern uint GetWindowThreadProcessId(IntPtr window, out int processId);
    [DllImport("user32.dll")] public static extern bool GetClientRect(IntPtr window, out Rect bounds);
    [DllImport("user32.dll")] public static extern bool ClientToScreen(IntPtr window, ref Point point);
}
'@

[void] [PreviewWindow]::SetProcessDPIAware()
$window = [PreviewWindow]::GetForegroundWindow()
$processId = 0
[void] [PreviewWindow]::GetWindowThreadProcessId($window, [ref] $processId)
if (!$processId -or (Get-Process -Id $processId).ProcessName -ne 'rstudio') {
    throw 'Keep the RStudio window in the foreground while generating previews.'
}
if ($ExpectedWindow -and $window.ToInt64() -ne $ExpectedWindow) {
    throw 'The RStudio window changed during capture.'
}

$bounds = New-Object PreviewWindow+Rect
$origin = New-Object PreviewWindow+Point
if (![PreviewWindow]::GetClientRect($window, [ref] $bounds) -or
    ![PreviewWindow]::ClientToScreen($window, [ref] $origin)) {
    throw 'Could not determine the bounds of the RStudio window.'
}

$bitmap = [System.Drawing.Bitmap]::new($bounds.Right, $bounds.Bottom)
try {
    $graphics = [System.Drawing.Graphics]::FromImage($bitmap)
    try {
        $graphics.CopyFromScreen($origin.X, $origin.Y, 0, 0, $bitmap.Size)
    } finally {
        $graphics.Dispose()
    }
    if ([PreviewWindow]::GetForegroundWindow() -ne $window) {
        throw 'The foreground window changed during capture.'
    }
    $bitmap.Save($OutputPath, [System.Drawing.Imaging.ImageFormat]::Png)
} finally {
    $bitmap.Dispose()
}
$window.ToInt64()
