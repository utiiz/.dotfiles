# Check an install made by install.ps1
$failed = $false
function Test-That($name, [scriptblock]$test) {
    $detail = ''
    try { $result = & $test } catch { $result = $false; $detail = "$_" }
    if ($result) { Write-Host "ok   $name"; return }
    Write-Host "FAIL $name $detail"
    # Show it on the GitHub run page
    if ($env:CI) { Write-Host "::error::${name}: $($detail -replace '\r?\n', '%0A')" }
    $script:failed = $true
}
# As in a new terminal: reload PATH from the registry
$env:Path = [Environment]::GetEnvironmentVariable('Path', 'Machine') + ';' + [Environment]::GetEnvironmentVariable('Path', 'User')
$startup = [Environment]::GetFolderPath('Startup')
$yasb = "$HOME\.bin\yasb"

foreach ($command in 'scoop', 'komorebic', 'whkd', 'uv', 'git') {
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
    # Python writes warnings to stderr: only the exit code matters
    $ErrorActionPreference = 'Continue'
    $output = cmd /c "`"$yasb\.venv\Scripts\python.exe`" `"$PSScriptRoot\check_yasb.py`" 2>&1" | Out-String
    if ($LASTEXITCODE -ne 0) { throw $output }
    $true
}
if ($failed) { exit 1 }
