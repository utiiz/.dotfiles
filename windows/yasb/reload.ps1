# Restart yasb only (other pythonw processes are left alone)
Get-CimInstance Win32_Process -Filter "Name = 'pythonw.exe'" |
    Where-Object { $_.CommandLine -like '*\yasb\src\main.py*' } |
    ForEach-Object { Stop-Process -Id $_.ProcessId -Force -ErrorAction SilentlyContinue }
Start-Sleep -Milliseconds 500
Start-Process "$([Environment]::GetFolderPath('Startup'))\yasb-dev.lnk"
