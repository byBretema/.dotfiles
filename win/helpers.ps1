# Shared by install.ps1 and profile.ps1 (dot-sourced).

function _wget([string]$uri, [string]$out) {
    Invoke-WebRequest -UserAgent "Wget" -URI $uri -OutFile $out
}

function rmrf() {
    Remove-Item -Recurse -Force $args 2>$null
}

# Downloads that get executed or installed must pass a SHA256.
function download_to_temp([string]$url, [string]$name = "", [string]$expectedHash = "") {
    if ($name.Length -lt 1) { $name = $url.Split("/")[-1] }
    Write-Host "@ Downloading : $name"
    $tmp_file = "${env:TEMP}\$name"
    _wget $url $tmp_file
    if ($expectedHash) {
        $actualHash = (Get-FileHash $tmp_file -Algorithm SHA256).Hash
        if ($actualHash -ne $expectedHash.ToUpper()) {
            Remove-Item $tmp_file -Force
            throw "Hash mismatch for $name! Expected $expectedHash, got $actualHash"
        }
        Write-Host "@ Hash verified : $name"
    }
    return $tmp_file
}

function install_exe_from_url([Parameter(Mandatory)][string]$url, [Parameter(Mandatory)][string]$expectedHash, [string]$filename = "") {
    & "$(download_to_temp $url $filename $expectedHash)"
}

function unzip([string]$path, [string]$folder = "${path}_unzip", [switch]$NoOpen) {
    Write-Host "@ Unzip : $folder"
    rmrf $folder
    $null = Start-Process -FilePath "${env:ProgramFiles}\7-Zip\7zG.exe" -ArgumentList "x `"$path`" -o`"$folder`" -aou" -PassThru -Wait
    if (-not $NoOpen) { Start-Process $folder }
}

function path_to_windows([string]$path) {
    return "$path".Replace("/", "\")
}

function lns([string]$from, [string]$to) {
    $from = path_to_windows $from
    $to = path_to_windows $to
    Write-Host "@ Linking : $from to $to"
    $null = New-Item -ItemType Directory -Path (Split-Path $to) -Force
    $null = New-Item -Path "$to" -ItemType SymbolicLink -Value "$from" -Force
}
