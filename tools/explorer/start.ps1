# Starts a program in the signed-in desktop session (SSH runs outside it): start.ps1 <exe> [arguments] [-Task name]
param([string]$Exe, [string]$Arguments = "", [string]$Task = "FinimalStart")
$a = if ($Arguments) { New-ScheduledTaskAction -Execute $Exe -Argument $Arguments } else { New-ScheduledTaskAction -Execute $Exe }
$p = New-ScheduledTaskPrincipal -UserId $env:USERNAME -LogonType Interactive
Register-ScheduledTask -TaskName $Task -Action $a -Principal $p -Force | Out-Null
Start-ScheduledTask -TaskName $Task
