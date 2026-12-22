# Check an install made by install.ps1
$failed = $false
function Test-That($name, [scriptblock]$test) {
    try { $result = & $test } catch { $result = $false; Write-Host "     $_" }
    if ($result) { Write-Host "ok   $name" } else { Write-Host "FAIL $name"; $script:failed = $true }
}
$startup = [Environment]::GetFolderPath('Startup')
$yasb = "$HOME\.bin\yasb"

foreach ($command in 'komorebic', 'whkd', 'uv', 'git') {
    Test-That $command { Get-Command $command -ErrorAction SilentlyContinue }
}
foreach ($file in "$HOME\komorebi.json", "$HOME\applications.json", "$HOME\.config\whkdrc",
    "$HOME\.config\yasb\config.yaml", "$HOME\.config\yasb\styles.css", "$HOME\.config\yasb\.env",
    "$startup\komorebi.lnk", "$startup\yasb-dev.lnk", "$yasb\.venv\Scripts\pythonw.exe") {
    Test-That $file { Test-Path $file }
}
Test-That 'komorebi.json has two monitors of 6 workspaces' {
    $config = Get-Content "$HOME\komorebi.json" -Raw | ConvertFrom-Json
    ($config.monitors | ForEach-Object { $_.workspaces.Count }) -join ',' -eq '6,6'
}
Test-That 'Windows Terminal profile' {
    Get-Content "$env:LOCALAPPDATA\Microsoft\Windows Terminal\Fragments\dotfiles\dotfiles.json" -Raw | ConvertFrom-Json
}
Test-That 'yasb loads the config and the GitLab widget' {
    $env:PYTHONPATH = "$yasb\src"
    $env:QT_QPA_PLATFORM = 'offscreen'
    & "$yasb\.venv\Scripts\python.exe" "$PSScriptRoot\check_yasb.py" | Out-Host
    $LASTEXITCODE -eq 0
}
if ($failed) { exit 1 }
