# Set up Windows (komorebi, whkd, yasb), then Debian in WSL. Safe to run again.
#
#   irm https://raw.githubusercontent.com/utiiz/.dotfiles/2027/install.ps1 | iex
#   .\install.ps1             everything
#   .\install.ps1 -SkipWsl    Windows only
#   .\install.ps1 -NoStart    do not start komorebi and yasb
#
# ASCII only: Windows PowerShell 5.1 misreads UTF-8 files without BOM.
param([switch]$SkipWsl, [switch]$NoStart)

$ErrorActionPreference = 'Stop'
$ProgressPreference = 'SilentlyContinue'
$branch     = if ($env:DOTFILES_BRANCH) { $env:DOTFILES_BRANCH } else { '2027' }
$repo       = 'https://github.com/utiiz/.dotfiles.git'
$cloneDir   = "$HOME\.dotfiles"
$yasbDir    = "$HOME\.bin\yasb"
# The GitLab widget is written for this version of yasb
$yasbCommit = '2499461d96b2b68b0c146eae4c51b0277da6701b'
$script:warnings = @()

function Write-Step($text) { Write-Host "`n==> $text" -ForegroundColor Blue }
function Add-Warning($text) { Write-Host "!!  $text" -ForegroundColor Yellow; $script:warnings += $text }
function Test-Command($name) { [bool](Get-Command $name -ErrorAction SilentlyContinue) }

# Native programs do not raise PowerShell errors: check their exit code
function Invoke-Native {
    param([string]$File, [string[]]$Arguments)
    $previous = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try { & $File @Arguments | Out-Host } finally { $ErrorActionPreference = $previous }
    if ($LASTEXITCODE -ne 0) { throw "$File $($Arguments -join ' ') failed (exit code $LASTEXITCODE)" }
}

# git, uv and curl ignore the Windows proxy settings: pass them on for this session
function Set-SessionProxy {
    if ($env:HTTPS_PROXY) { return }
    $target = [Uri]'https://github.com'
    $proxy = [Net.WebRequest]::GetSystemWebProxy().GetProxy($target)
    if ($proxy -and $proxy.Host -ne $target.Host) {
        $env:HTTPS_PROXY = $proxy.AbsoluteUri.TrimEnd('/')
        $env:HTTP_PROXY = $env:HTTPS_PROXY
        Write-Host "    proxy: $env:HTTPS_PROXY"
    }
}

function Install-Scoop {
    # A terminal opened before the first install does not have it in its PATH yet
    if (Test-Path "$HOME\scoop\shims") { $env:Path = "$HOME\scoop\shims;$env:Path" }
    if (-not (Test-Command scoop)) {
        Write-Step 'Scoop'
        try { Set-ExecutionPolicy RemoteSigned -Scope CurrentUser -Force } catch { Write-Host "    execution policy unchanged: $_" }
        $installer = [scriptblock]::Create((Invoke-RestMethod https://get.scoop.sh))
        $identity = [Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()
        if ($identity.IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            & $installer -RunAsAdmin
        } else {
            & $installer
        }
        $env:Path = "$HOME\scoop\shims;$env:Path"
    }
    if (-not (Test-Command git)) { scoop install git | Out-Host }
    if (-not (Test-Command git)) { throw 'git is not available' }
}

function Install-Packages {
    Write-Step 'Windows packages'
    $buckets = @(scoop bucket list | ForEach-Object { $_.Name })
    foreach ($bucket in 'extras', 'nerd-fonts') {
        if ($buckets -notcontains $bucket) { scoop bucket add $bucket | Out-Host }
    }
    foreach ($app in Get-Content "$dotfiles\windows\scoop.txt") {
        if (Test-Path "$HOME\scoop\apps\$app\current") { continue }
        scoop install $app | Out-Host
        if (-not (Test-Path "$HOME\scoop\apps\$app\current")) { Add-Warning "Scoop could not install $app" }
    }
}

# Link when Windows allows it (Developer Mode), copy otherwise.
# An existing, different file is kept as <target>.bak-<date>.
function Install-Config($source, $target) {
    $source = Join-Path $dotfiles $source
    $item = Get-Item $target -Force -ErrorAction SilentlyContinue
    if ($item -and $item.LinkType -eq 'SymbolicLink' -and @($item.Target)[0] -eq $source) { return }
    if ($item) {
        if (-not $item.LinkType -and (Get-FileHash $source).Hash -ne (Get-FileHash $target).Hash) {
            Move-Item $target "$target.bak-$(Get-Date -Format yyyyMMddHHmmss)"
            Write-Host "    saved: $target.bak-*"
        } else {
            Remove-Item $target -Force
        }
    }
    New-Item -ItemType Directory -Force (Split-Path $target) | Out-Null
    try {
        New-Item -ItemType SymbolicLink -Path $target -Target $source | Out-Null
        Write-Host "    $target (link)"
    } catch {
        Copy-Item $source $target
        Write-Host "    $target (copy)"
        $script:copied = $true
    }
}

function Install-Configs {
    Write-Step 'Config files'
    $script:copied = $false
    Install-Config 'windows\komorebi\komorebi.json' "$HOME\komorebi.json"
    Install-Config 'windows\komorebi\komorebi.bar.json' "$HOME\komorebi.bar.json"
    Install-Config 'windows\whkd\whkdrc' "$HOME\.config\whkdrc"
    Install-Config 'windows\yasb\config.yaml' "$HOME\.config\yasb\config.yaml"
    Install-Config 'windows\yasb\styles.css' "$HOME\.config\yasb\styles.css"

    # Windows Terminal reads extra profiles from here, its own settings stay untouched
    $fragments = "$env:LOCALAPPDATA\Microsoft\Windows Terminal\Fragments\dotfiles"
    New-Item -ItemType Directory -Force $fragments | Out-Null
    Copy-Item "$dotfiles\windows\terminal\dotfiles.json" $fragments -Force

    if (-not (Test-Path "$HOME\.config\yasb\.env")) {
        Copy-Item "$dotfiles\.env.example" "$HOME\.config\yasb\.env"
        Write-Host "    $HOME\.config\yasb\.env (to fill in)"
    }
    if ($script:copied) {
        Write-Host '    Files were copied: run install.ps1 again after each git pull, or enable Developer Mode to get links'
    }
}

function Install-Yasb {
    Write-Step 'yasb'
    if (-not (Test-Path $yasbDir)) {
        Invoke-Native git @('clone', '-q', 'https://github.com/amnweb/yasb', $yasbDir)
        Invoke-Native git @('-C', $yasbDir, 'checkout', '-q', $yasbCommit)
    }
    Copy-Item "$dotfiles\windows\yasb\widget\core" "$yasbDir\src" -Recurse -Force
    if (-not (Test-Path "$yasbDir\.venv\Scripts\pythonw.exe")) {
        Invoke-Native uv @('venv', '--quiet', '--python', '3.14', "$yasbDir\.venv")
    }
    Invoke-Native uv @('pip', 'install', '--quiet', '--python', "$yasbDir\.venv\Scripts\python.exe", '-r', "$yasbDir\pyproject.toml")
    & "$dotfiles\windows\yasb\autostart.ps1"
}

function Install-Komorebi {
    Write-Step 'komorebi'
    if (-not (Test-Path "$HOME\applications.json")) {
        Invoke-Native komorebic @('fetch-app-specific-configuration')
    }
    Invoke-Native komorebic @('enable-autostart', '--whkd')
}

function Start-Apps {
    Write-Step 'Starting komorebi and yasb'
    if (-not (Get-Process komorebi -ErrorAction SilentlyContinue)) {
        try { Invoke-Native komorebic @('start', '--whkd') } catch { Add-Warning "$_" }
    }
    & "$dotfiles\windows\yasb\reload.ps1"
}

function Install-Debian {
    Write-Step 'Debian (WSL)'
    $env:WSL_UTF8 = '1'
    $ErrorActionPreference = 'Continue'
    $distros = @(wsl.exe --list --quiet 2>$null | ForEach-Object { $_.Trim() })
    if ($distros -notcontains 'Debian') {
        Write-Host '    Windows may ask for admin rights, then Debian asks for a user name and a password.'
        Write-Host '    If a Debian prompt stays open afterwards, type "exit" to continue.'
        wsl.exe --install -d Debian
        $distros = @(wsl.exe --list --quiet 2>$null | ForEach-Object { $_.Trim() })
        if ($distros -notcontains 'Debian') {
            Add-Warning 'WSL is not ready: restart Windows, then run install.ps1 again'
            return
        }
    }
    if ((wsl.exe -d Debian --exec id -u) -eq '0') {
        Add-Warning "Debian has no user yet: run 'wsl -d Debian', create it, then run install.ps1 again"
        return
    }
    if ($env:HTTPS_PROXY) { $env:WSLENV = "HTTPS_PROXY:HTTP_PROXY:$env:WSLENV" }
    # apt and curl expect lowercase http_proxy
    $command = 'export http_proxy=$HTTP_PROXY https_proxy=$HTTPS_PROXY; ' +
        'command -v curl >/dev/null || { sudo -E apt-get update -qq && sudo -E apt-get install -y -qq curl ca-certificates; }; ' +
        "curl -fsSL https://raw.githubusercontent.com/utiiz/.dotfiles/$branch/install.sh -o /tmp/dotfiles-install.sh && DOTFILES_BRANCH=$branch bash /tmp/dotfiles-install.sh"
    wsl.exe -d Debian --cd '~' --exec bash -c $command
    if ($LASTEXITCODE -ne 0) { Add-Warning 'The Debian install failed: see the messages above' }
}

# ---- Main -------------------------------------------------------------
Set-SessionProxy
Install-Scoop

# Started with `irm | iex`: get the repository, then run its own copy
if (-not $PSScriptRoot) {
    if (-not (Test-Path $cloneDir)) {
        Write-Step "Cloning into $cloneDir"
        Invoke-Native git @('clone', '-q', '-b', $branch, $repo, $cloneDir)
    } elseif (-not (Test-Path "$cloneDir\install.ps1")) {
        throw "$cloneDir exists on another branch. Run: git -C $cloneDir fetch; git -C $cloneDir switch $branch"
    }
    & powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$cloneDir\install.ps1"
    return
}
$dotfiles = $PSScriptRoot

Install-Packages
Install-Configs
Install-Komorebi
Install-Yasb
if (-not $NoStart) { Start-Apps }
if (-not $SkipWsl) { Install-Debian }

Write-Step 'Done'
$script:warnings | ForEach-Object { Write-Host "    - $_" -ForegroundColor Yellow }
Write-Host "    Next: 'After the install' in README.md"
