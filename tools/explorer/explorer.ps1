# Opens <folder> in the user's profile in Explorer at Medium icons, 1000x600 at the top left, optionally
# selects the first item whose name starts with <select> (wildcards allowed, no spaces), and saves the
# window to \\host.lan\Data\<name>.png: explorer.ps1 -Name <name> -Folder <folder> [-Select <start>]
param([string]$Name = "explorer", [string]$Folder = "sample", [string]$Select = "", [switch]$Here)
if (-not $Here) {
  & "$PSScriptRoot\start.ps1" powershell.exe "-NoProfile -ExecutionPolicy Bypass -WindowStyle Hidden -File \\host.lan\Data\explorer.ps1 -Name $Name -Folder $Folder -Select `"$Select`" -Here" -Task GrampusExplorer
  Start-Sleep 12; return
}
Add-Type -AssemblyName System.Windows.Forms, System.Drawing
Add-Type @"
using System; using System.Runtime.InteropServices;
public struct RECT { public int Left, Top, Right, Bottom; }
public static class W {
  [DllImport("user32.dll")] public static extern bool MoveWindow(IntPtr h, int x, int y, int w, int hh, bool r);
  [DllImport("user32.dll")] public static extern bool SetForegroundWindow(IntPtr h);
  [DllImport("user32.dll")] public static extern bool GetWindowRect(IntPtr h, out RECT r);
}
"@
$folder = "$env:USERPROFILE\$Folder"
$shell = New-Object -ComObject Shell.Application
foreach ($w in @($shell.Windows())) { try { $w.Quit() } catch {} }
Start-Sleep 1
Start-Process explorer.exe $folder
Start-Sleep 4
$win = @($shell.Windows()) | Where-Object { $_.Document.Folder.Self.Path -eq $folder } | Select-Object -First 1
$h = [IntPtr]$win.HWND
[W]::MoveWindow($h, 0, 0, 1000, 600, $true) | Out-Null
[W]::SetForegroundWindow($h) | Out-Null
Start-Sleep 1
$win.Document.CurrentViewMode = 1   # icons
$win.Document.IconSize = 48         # Medium icons
if ($Select) {
  $item = @($win.Document.Folder.Items()) | Where-Object { $_.Name -like "$Select*" } | Select-Object -First 1
  $win.Document.SelectItem($item, 1 + 4 + 8 + 16)
}
Start-Sleep 2
$r = New-Object RECT; [W]::GetWindowRect($h, [ref]$r) | Out-Null
$bmp = New-Object System.Drawing.Bitmap ($r.Right - $r.Left), ($r.Bottom - $r.Top)
[System.Drawing.Graphics]::FromImage($bmp).CopyFromScreen($r.Left, $r.Top, 0, 0, $bmp.Size)
$bmp.Save("\\host.lan\Data\$Name.png")
