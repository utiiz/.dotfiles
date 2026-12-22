# reload_yasb.ps1
Get-Process -Name "pythonw" | Stop-Process -Force
Start-Sleep -Milliseconds 500
& "$env:APPDATA\Microsoft\Windows\Start Menu\Programs\Startup\yasb-dev.lnk"
