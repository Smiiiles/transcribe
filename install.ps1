# transcribe installer for Windows 10/11 x64. Run in a normal (not admin) PowerShell:
#   irm https://github.com/Smiiiles/transcribe/releases/latest/download/install.ps1 | iex
# Options, when saved and run as a file: -Client (server-mode client only, no whisper.cpp or models), -Sv (Swedish model)
param([switch]$Client, [switch]$Sv)
$ErrorActionPreference = "Stop"
$ProgressPreference = "SilentlyContinue"
$repo = "Smiiiles/transcribe"
$bin = "$HOME\.local\bin"
$models = "$HOME\.local\share\whisper-models"
$cfg = "$env:APPDATA\transcribe"
$envFile = "$cfg\env"

function Say($m) { Write-Host ">> $m" }
function Install-Pkg($id, $have) {
    if ($have -and (& $have)) { Say "$id already installed"; return }
    winget.exe install -e --id $id --accept-package-agreements --accept-source-agreements --disable-interactivity | Out-Null
    if ($LASTEXITCODE -ne 0 -and $LASTEXITCODE -ne -1978335189 -and $LASTEXITCODE -ne -1978335212) { throw "winget install $id failed ($LASTEXITCODE)" }
}
function Refresh-Path { $env:Path = [Environment]::GetEnvironmentVariable("Path", "Machine") + ";" + [Environment]::GetEnvironmentVariable("Path", "User") }
function Set-EnvLine($name, $value) {
    New-Item -ItemType Directory -Force $cfg | Out-Null
    $lines = @()
    if (Test-Path $envFile) { $lines = @(Get-Content $envFile) -notmatch "^$name=" }
    @($lines) + "$name=$value" | Set-Content -Encoding utf8 $envFile
}

if ([Environment]::Is64BitOperatingSystem -eq $false -or $env:PROCESSOR_ARCHITECTURE -eq "ARM64") { throw "only Windows x64 is supported" }
if (-not (Get-Command winget -ErrorAction SilentlyContinue)) { throw "winget is missing: install App Installer from the Microsoft Store" }

Say "installing ffmpeg, yt-dlp and deno"
Install-Pkg Gyan.FFmpeg { Get-Command ffmpeg -ErrorAction SilentlyContinue }
Install-Pkg yt-dlp.yt-dlp { Get-Command yt-dlp -ErrorAction SilentlyContinue }
Install-Pkg DenoLand.Deno { Get-Command deno -ErrorAction SilentlyContinue }
Refresh-Path
$cur = $null
if (Test-Path $envFile) { $cur = ((Get-Content $envFile) -match "^TRANSCRIBE_YTDLP=" | Select-Object -Last 1) -replace "^TRANSCRIBE_YTDLP=", "" }
$ok = $false
if ($cur -and (Test-Path $cur)) { try { $ok = [bool](& $cur --version 2>$null) } catch { } }
if (-not $ok) {
    $yt = (Get-Command yt-dlp -ErrorAction SilentlyContinue).Source
    if ($yt) { Set-EnvLine TRANSCRIBE_YTDLP $yt; Say "yt-dlp: $yt" }
}

Say "downloading transcribe.exe"
New-Item -ItemType Directory -Force $bin | Out-Null
Invoke-WebRequest "https://github.com/$repo/releases/latest/download/transcribe-windows-x86_64.exe" -OutFile "$bin\transcribe.exe"
Remove-Item -ErrorAction SilentlyContinue "$bin\transcribe.cmd", "$bin\transcribe.py"

$p = [Environment]::GetEnvironmentVariable("Path", "User")
if (";$p;" -notlike "*;$bin;*") { [Environment]::SetEnvironmentVariable("Path", "$p;$bin", "User"); Say "added $bin to your PATH" }

if (-not $Client) {
    $w = $null
    if (Test-Path $envFile) { $w = ((Get-Content $envFile) -match "^TRANSCRIBE_WHISPER=" | Select-Object -Last 1) -replace "^TRANSCRIBE_WHISPER=", "" }
    if (-not ($w -and (Test-Path $w))) { $w = (Get-Command whisper-cli -ErrorAction SilentlyContinue).Source; if ($w) { Set-EnvLine TRANSCRIBE_WHISPER $w } }
    if ($w -and (Test-Path $w)) {
        Say "whisper.cpp already set up: $w"
    } else {
        $gpu = [bool](Get-Command nvidia-smi -ErrorAction SilentlyContinue)
        $pat = if ($gpu) { "(cublas|cuda).*x64.*\.zip$" } else { "bin(-win)?-x64\.zip$" }
        Say ("finding the newest whisper.cpp " + $(if ($gpu) { "CUDA" } else { "CPU" }) + " build")
        $a = (Invoke-RestMethod "https://api.github.com/repos/ggml-org/whisper.cpp/releases?per_page=30") | ForEach-Object { $_.assets | Where-Object { $_.name -match $pat } | Sort-Object name -Descending | Select-Object -First 1 } | Select-Object -First 1
        if (-not $a.browser_download_url) { throw "no whisper.cpp Windows build found" }
        Say "downloading $($a.name)"
        $dir = "$env:LOCALAPPDATA\transcribe\whisper"
        Remove-Item -Recurse -Force -ErrorAction SilentlyContinue $dir
        New-Item -ItemType Directory -Force $dir | Out-Null
        $zip = "$env:TEMP\whisper-win.zip"
        Invoke-WebRequest $a.browser_download_url -OutFile $zip
        tar.exe -xf $zip -C $dir
        Remove-Item $zip
        $w = (Get-ChildItem -Recurse -Filter whisper-cli.exe $dir | Select-Object -First 1).FullName
        if (-not $w) { throw "whisper-cli.exe not found in $($a.name)" }
        Set-EnvLine TRANSCRIBE_WHISPER $w
    }

    New-Item -ItemType Directory -Force $models | Out-Null
    $want = @(, @("large-v3-turbo-q5_0.bin", "https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo-q5_0.bin"))
    if ($Sv) { $want += , @("kb-whisper-large-q5_0.bin", "https://huggingface.co/KBLab/kb-whisper-large/resolve/main/ggml-model-q5_0.bin") }
    foreach ($m in $want) {
        if (Test-Path "$models\$($m[0])") { Say "$($m[0]) already there"; continue }
        Say "downloading $($m[0])"
        curl.exe -fL --progress-bar -o "$models\$($m[0]).part" $m[1]
        if ($LASTEXITCODE -ne 0) { throw "download failed: $($m[0])" }
        Move-Item -Force "$models\$($m[0]).part" "$models\$($m[0])"
    }
}

Say "done. Open a new PowerShell window, then run: transcribe --help"
Say "server mode: see Settings in https://github.com/$repo#settings"
