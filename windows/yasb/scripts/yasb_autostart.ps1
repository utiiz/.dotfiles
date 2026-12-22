$pythonw = (Get-Command pythonw).Source
$src     = "$HOME\.bin\yasb\src"
$startup = "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup"

$ws = New-Object -ComObject WScript.Shell
$shortcut = $ws.CreateShortcut("$startup\yasb-dev.lnk")
$shortcut.TargetPath       = $pythonw
$shortcut.Arguments        = "`"$src\main.py`""
$shortcut.WorkingDirectory = $src
$shortcut.WindowStyle      = 7   # minimized/hidden
$shortcut.Save()

Write-Host "Shortcut created in startup folder." -ForegroundColor Green
