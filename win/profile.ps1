
###############################################################################
# Pre

# winget install --id Starship.Starship -e
# winget install --id eza-community.eza -e

###############################################################################
# Settings

# Telemetry opt-out must exist before pwsh starts: persist it for the next sessions
if (-not [Environment]::GetEnvironmentVariable('POWERSHELL_TELEMETRY_OPTOUT', 'User')) {
    [Environment]::SetEnvironmentVariable('POWERSHELL_TELEMETRY_OPTOUT', '1', 'User')
}
Set-PSReadLineOption -HistoryNoDuplicates:$True  # Avoid duplicates

if ($PSVersionTable.PSVersion.Major -lt 7) {
    $ProgressPreference = "SilentlyContinue"
}

# This file is linked into Documents, and $PSScriptRoot is the link's folder: resolve to the repo
$dot_win = Split-Path ((Get-Item $PSCommandPath).Target ?? $PSCommandPath)

###############################################################################
# Navigation

# Built-in aliases win over functions, so drop them first
Remove-Item Alias:ls -Force -ErrorAction SilentlyContinue

# Same flags as linux/scripts/profile/aliases
function l    { eza -a --icons auto --git -s type --hyperlink auto $args }
function ls   { l $args }
function ll   { l -l --no-user $args }
function tree { l -T --ignore-glob=.git $args }

Set-Alias o Start-Process
function oo([string]$path = ".") { o $path }

###############################################################################
# Helpers

. "$dot_win\helpers.ps1"

function trash([string]$path) {
	$path = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath("$path")
	$shell = New-Object -comobject "Shell.Application"
	$item = $shell.Namespace(0).ParseName("$Path")
	$item.InvokeVerb("delete")
}

###############################################################################
# Prompt: Starship

# Read from the repo, like STARSHIP_CONFIG in linux/scripts/profile/exports
$env:STARSHIP_CONFIG = (Resolve-Path "$dot_win\..\configs\starship.toml").Path
$env:EDITOR = "hx"

Invoke-Expression (&starship init powershell)
