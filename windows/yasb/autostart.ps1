# Start yasb with Windows (shortcut in shell:startup)
$yasb     = "$HOME\.bin\yasb"
$startup  = [Environment]::GetFolderPath('Startup')
$shortcut = (New-Object -ComObject WScript.Shell).CreateShortcut("$startup\yasb-dev.lnk")
$shortcut.TargetPath       = "$yasb\.venv\Scripts\pythonw.exe"
$shortcut.Arguments        = "`"$yasb\src\main.py`""
$shortcut.WorkingDirectory = "$yasb\src"
$shortcut.WindowStyle      = 7
$shortcut.Save()
