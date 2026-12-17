<h1 align="center">transcribe</h1>

<p align="center">
  <a href="https://github.com/Smiiiles/transcribe/releases/latest"><img src="https://img.shields.io/github/v/release/Smiiiles/transcribe" alt="Latest release"></a>
  <a href="https://github.com/Smiiiles/transcribe/stargazers"><img src="https://img.shields.io/github/stars/Smiiiles/transcribe" alt="GitHub stars"></a>
  <a href="https://github.com/Smiiiles/transcribe/commits/main"><img src="https://img.shields.io/github/last-commit/Smiiiles/transcribe" alt="Last commit"></a>
  <a href="LICENSE"><img src="https://img.shields.io/github/license/Smiiiles/transcribe" alt="License"></a>
  <a href="https://ko-fi.com/smiiles"><img src="https://img.shields.io/badge/Ko--fi-support-FF5E5B?logo=kofi&logoColor=white" alt="Support on Ko-fi"></a>
</p>

Turn video and audio files, or links, into text with [whisper.cpp](https://github.com/ggml-org/whisper.cpp), on your own hardware. It runs on one machine, or a laptop can hand the work to a Linux server with a better GPU and get the transcript back. Nothing leaves your own machines, except URL downloads through yt-dlp.

## What it does

- **Files and links:** `transcribe FILE|URL ...` takes local video and audio files and any URL yt-dlp supports (YouTube and many more).
- **Picks the model per language:** Swedish goes to KBLab's Swedish fine-tune (`kb-whisper-large`), everything else to `large-v3-turbo`.
- **Uses real subtitles when they exist:** for URLs with manual subtitles in the detected language, the subtitles are used and Whisper is skipped.
- **Local or server:** with a server set up it sends the audio there over SSH and a shared folder. If the server is down, or with `--local`, it transcribes on the machine you are on.
- **Plain output:** a Markdown file in `~/Downloads/Transcripts`, plus .srt and .txt if you ask for them.

## Installing it

### 1. Pick a setup

| Setup | What you need |
| --- | --- |
| **Local only** (most people) | One machine with a GPU. Run the installer, done |
| **Server mode** | A Linux server with a GPU that does the work, and one or more clients (Linux, macOS or Windows) that send it audio. Run the installer on every machine, then do the server mode setup below |

A GPU is strongly recommended: Vulkan (AMD, Intel or NVIDIA) on Linux, Metal on Apple Silicon, CUDA on Windows. It also runs on the CPU alone, but about 12x slower (see [Speed](#speed)).

### 2. Run the installer

The installer downloads a standalone `transcribe` binary (no Python needed) to `~/.local/bin`, and installs ffmpeg, yt-dlp, deno, whisper.cpp and the `large-v3-turbo` model. Anything already installed is reused, so running it again is also how you update.

Linux and macOS:

```bash
curl -fsSL https://github.com/Smiiiles/transcribe/releases/latest/download/install.sh | bash
```

Windows, in a normal PowerShell window (not admin):

```powershell
irm https://github.com/Smiiiles/transcribe/releases/latest/download/install.ps1 | iex
```

Options:

| Linux, macOS | Windows | Effect |
| --- | --- | --- |
| `--sv` | `-Sv` | Also download the Swedish model (about 1 GB). Without it, Swedish goes to `large-v3-turbo` |
| `--client` | `-Client` | Server mode client that never transcribes itself: skips whisper.cpp and the models. Leave it out if you want the client to fall back to local transcription when the server is down |

Options only work with the script saved first:

```bash
curl -fsSLO https://github.com/Smiiiles/transcribe/releases/latest/download/install.sh && bash install.sh --sv
```

```powershell
irm https://github.com/Smiiiles/transcribe/releases/latest/download/install.ps1 -OutFile install.ps1; .\install.ps1 -Sv
```

What the installer supports:

| OS | Architecture | Notes |
| --- | --- | --- |
| Linux with dnf or apt (Fedora, Nobara, Ubuntu, Debian) | x86_64, aarch64 | glibc 2.35 or newer. Uses sudo. Builds whisper.cpp with Vulkan |
| macOS | Apple Silicon | Needs [Homebrew](https://brew.sh). whisper.cpp from Homebrew (Metal) |
| Windows 10, 11 | x64 | Needs winget. whisper.cpp CUDA build with an NVIDIA GPU, CPU build otherwise |

On Linux and macOS, make sure `~/.local/bin` is on your PATH (the installer tells you if it is not). On Windows, open a new PowerShell window afterwards. Then check it works:

```bash
transcribe --help
```

If you only want local mode, you are done. Skip to [Using it](#using-it).

### 3. Server mode setup

Do this on top of the installer. The server needs `transcribe` and whisper.cpp (step 2 without `--client`). Each client needs three things:

1. **SSH login to the server with a key**, no password prompt.
2. **One shared folder** both machines can write to, for example an SMB share.
3. **An env file** that names the server and the folder (see [Settings](#settings) for all options).

<details>
<summary><b>Linux client</b></summary>

SSH key (skip if you already log in without a password):

```bash
ssh-keygen -t ed25519
```

```bash
ssh-copy-id user@host
```

Mount the share at the same path the server uses for it, then write the settings with your own values:

```bash
mkdir -p ~/.config/transcribe
```

```bash
printf 'TRANSCRIBE_SERVER=user@host\nTRANSCRIBE_SHARE=/path/to/shared/folder\n' >> ~/.config/transcribe/env
```

</details>

<details>
<summary><b>macOS client</b></summary>

SSH key:

```bash
ssh-keygen -t ed25519
```

```bash
ssh-copy-id user@host
```

Mount the share. Finder puts it under `/Volumes/<share name>`:

```bash
open "smb://user@host/share"
```

Settings, with your own values. The path differs from the server's, so `TRANSCRIBE_REMOTE_SHARE` is the same folder as the server sees it:

```bash
mkdir -p ~/.config/transcribe
```

```bash
printf 'TRANSCRIBE_SERVER=user@host\nTRANSCRIBE_SHARE=/Volumes/share\nTRANSCRIBE_REMOTE_SHARE=/path/of/the/share/on/the/server\n' >> ~/.config/transcribe/env
```

</details>

<details>
<summary><b>Windows client</b></summary>

The OpenSSH client is built into Windows 10 and 11. SSH key, then copy it to the server (Windows has no `ssh-copy-id`):

```powershell
ssh-keygen -t ed25519
```

```powershell
Get-Content "$HOME\.ssh\id_ed25519.pub" | ssh user@host "mkdir -p ~/.ssh && cat >> ~/.ssh/authorized_keys"
```

Settings, with your own values. `TRANSCRIBE_SHARE` is the share as Windows sees it, `TRANSCRIBE_REMOTE_SHARE` the same folder on the server:

```powershell
New-Item -ItemType Directory -Force "$env:APPDATA\transcribe" | Out-Null; Add-Content -Encoding utf8 "$env:APPDATA\transcribe\env" "TRANSCRIBE_SERVER=user@host", "TRANSCRIBE_SHARE=\\host\share", "TRANSCRIBE_REMOTE_SHARE=/path/of/the/share/on/the/server"
```

</details>

Test it with a short file. If the server can't be reached, `transcribe` says why and falls back to local mode.

### Installing by hand

Only needed if you don't want the installer or your platform isn't covered. This uses the plain Python script instead of the binary, so it needs Python 3.10 or newer. ffmpeg needs the Opus encoder. Versions: whisper.cpp from current master or latest release (not pinned), models at q5_0, yt-dlp from pipx, Homebrew or pip.

<details>
<summary><b>Linux: whisper.cpp, models and yt-dlp</b> (server, or a client with local mode)</summary>

Fedora:

```bash
sudo dnf install cmake gcc-c++ git vulkan-headers vulkan-loader-devel glslc unzip pipx python3
```

Ubuntu 24.04 or newer (not tested):

```bash
sudo apt install cmake g++ git libvulkan-dev glslc unzip pipx python3 ffmpeg
```

On Fedora, check whether ffmpeg is already installed. RPM Fusion's ffmpeg is fine:

```bash
ffmpeg -version
```

If it is missing:

```bash
sudo dnf install ffmpeg-free
```

Check that ffmpeg has the Opus encoder:

```bash
ffmpeg -hide_banner -encoders | grep libopus
```

Build whisper.cpp with Vulkan:

```bash
git clone --depth 1 https://github.com/ggml-org/whisper.cpp ~/.local/src/whisper.cpp
```

```bash
cmake -S ~/.local/src/whisper.cpp -B ~/.local/src/whisper.cpp/build -DGGML_VULKAN=1 -DCMAKE_BUILD_TYPE=Release
```

```bash
cmake --build ~/.local/src/whisper.cpp/build -j"$(nproc)" --config Release
```

`large-v3-turbo` is required:

```bash
mkdir -p ~/.local/share/whisper-models && curl -L -o ~/.local/share/whisper-models/large-v3-turbo-q5_0.bin https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo-q5_0.bin
```

`kb-whisper-large` is only for Swedish:

```bash
curl -L -o ~/.local/share/whisper-models/kb-whisper-large-q5_0.bin https://huggingface.co/KBLab/kb-whisper-large/resolve/main/ggml-model-q5_0.bin
```

yt-dlp (only for URLs) plus deno, the JavaScript runtime yt-dlp needs for YouTube:

```bash
mkdir -p ~/.cache/deno-dl && curl -fL -o ~/.cache/deno-dl/deno.zip https://github.com/denoland/deno/releases/latest/download/deno-x86_64-unknown-linux-gnu.zip
```

```bash
unzip -o ~/.cache/deno-dl/deno.zip -d ~/.local/bin
```

```bash
chmod +x ~/.local/bin/deno && rm -r ~/.cache/deno-dl
```

```bash
pipx install --force "yt-dlp[default]" && pipx ensurepath
```

A server mode client that never transcribes itself only needs ffmpeg and Python:

```bash
sudo dnf install ffmpeg-free python3
```

</details>

<details>
<summary><b>macOS: ffmpeg, whisper.cpp and models</b></summary>

```bash
brew install python ffmpeg
```

For local mode (Metal on Apple Silicon):

```bash
brew install whisper-cpp yt-dlp deno
```

```bash
mkdir -p ~/.local/share/whisper-models && curl -L -o ~/.local/share/whisper-models/large-v3-turbo-q5_0.bin https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo-q5_0.bin
```

Only for Swedish:

```bash
curl -L -o ~/.local/share/whisper-models/kb-whisper-large-q5_0.bin https://huggingface.co/KBLab/kb-whisper-large/resolve/main/ggml-model-q5_0.bin
```

Homebrew's whisper-cpp provides `whisper-cli`. If `transcribe --local` says `whisper-cli not found`, set `TRANSCRIBE_WHISPER` to the binary's path.

Add `~/.local/bin` to your PATH if it is not there yet:

```bash
echo 'export PATH="$HOME/.local/bin:$PATH"' >> ~/.zprofile
```

</details>

<details>
<summary><b>Windows: Python, ffmpeg, whisper.cpp and models</b></summary>

Use a normal PowerShell window, not an admin one.

```powershell
winget install -e --id Python.Python.3.12
```

```powershell
winget install -e --id Gyan.FFmpeg
```

Put `~\.local\bin` on your PATH, then open a new PowerShell window:

```powershell
$b = "$HOME\.local\bin"; $p = [Environment]::GetEnvironmentVariable("Path", "User"); if (";$p;" -notlike "*;$b;*") { [Environment]::SetEnvironmentVariable("Path", "$p;$b", "User") }
```

For local mode: whisper.cpp's version tags (like v1.9.5) ship no binaries, so the first command finds the newest `bNNNN` build release with a Windows x64 CUDA build (about 650 MB). Without an NVIDIA GPU, change `(cublas|cuda).*x64.*\.zip$` to `bin(-win)?-x64\.zip$` (CPU build). The second command stops if nothing was found:

```powershell
$a = (Invoke-RestMethod "https://api.github.com/repos/ggml-org/whisper.cpp/releases?per_page=30") | ForEach-Object { $_.assets | Where-Object { $_.name -match "(cublas|cuda).*x64.*\.zip$" } | Sort-Object name -Descending | Select-Object -First 1 } | Select-Object -First 1; $a.name
```

```powershell
if (-not $a.browser_download_url) { throw "no asset found" }; curl.exe -fL -o "$env:TEMP\whisper-cublas.zip" $a.browser_download_url
```

```powershell
New-Item -ItemType Directory -Force "$env:LOCALAPPDATA\transcribe\whisper", "$env:APPDATA\transcribe" | Out-Null; tar.exe -xf "$env:TEMP\whisper-cublas.zip" -C "$env:LOCALAPPDATA\transcribe\whisper"
```

```powershell
Remove-Item "$env:TEMP\whisper-cublas.zip"
```

```powershell
$w = (Get-ChildItem -Recurse -Filter whisper-cli.exe "$env:LOCALAPPDATA\transcribe\whisper" | Select-Object -First 1).FullName; Add-Content -Encoding utf8 "$env:APPDATA\transcribe\env" "TRANSCRIBE_WHISPER=$w"
```

```powershell
New-Item -ItemType Directory -Force "$HOME\.local\share\whisper-models" | Out-Null; curl.exe -L -o "$HOME\.local\share\whisper-models\large-v3-turbo-q5_0.bin" https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo-q5_0.bin
```

Only for Swedish:

```powershell
curl.exe -L -o "$HOME\.local\share\whisper-models\kb-whisper-large-q5_0.bin" https://huggingface.co/KBLab/kb-whisper-large/resolve/main/ggml-model-q5_0.bin
```

Only for URLs in local mode:

```powershell
py -3 -m pip install -U "yt-dlp[default]"
```

```powershell
$e = "$env:APPDATA\transcribe\env"; $y = py -3 -c "import os, sysconfig; c = [os.path.join(sysconfig.get_path('scripts', s), 'yt-dlp.exe') for s in ('nt_user', sysconfig.get_default_scheme())]; print(next(p for p in c if os.path.isfile(p)))"; & $y --version; @(Get-Content $e) -notmatch '^TRANSCRIBE_YTDLP=' | Set-Content -Encoding utf8 $e; Add-Content -Encoding utf8 $e "TRANSCRIBE_YTDLP=$y"
```

```powershell
winget install -e --id DenoLand.Deno
```

</details>

<details>
<summary><b>Install the script</b> (every machine, client and server)</summary>

Updating is `git pull` in the clone, then the same install command again.

Linux and macOS:

```bash
git clone https://github.com/Smiiiles/transcribe ~/.local/src/transcribe
```

```bash
mkdir -p ~/.local/bin && install -m 755 ~/.local/src/transcribe/transcribe ~/.local/bin/transcribe
```

Windows needs git (`winget install -e --id Git.Git`). This writes `transcribe.py` plus a `transcribe.cmd` launcher:

```powershell
git clone https://github.com/Smiiiles/transcribe "$HOME\.local\src\transcribe"
```

```powershell
New-Item -ItemType Directory -Force "$HOME\.local\bin" | Out-Null; Copy-Item "$HOME\.local\src\transcribe\transcribe" "$HOME\.local\bin\transcribe.py"; Set-Content -Encoding ascii "$HOME\.local\bin\transcribe.cmd" '@py -3 "%~dp0transcribe.py" %*'
```

Then do the [server mode setup](#3-server-mode-setup) if you want it.

</details>

### Supported platforms

| Role | Linux | macOS | Windows |
| --- | --- | --- | --- |
| Client, server mode | yes | yes | yes |
| Client, local mode | yes (Vulkan) | yes (Metal) | yes (CUDA or CPU build) |
| Server | yes | not covered | no |

Tested before the Python rewrite: a Nobara 44 client (HP OmniBook X Flip 14) and a Fedora 44 server (Ryzen 5 2600, RX 480 4 GB). Windows local mode is tested with the Python version on Windows 11 (RTX 5070 Ti, whisper.cpp CUDA 12.4 build b5454, Python 3.14). Server mode on the Python version and macOS are not tested yet.

## Using it

1. Run `transcribe` with one or more files or URLs:

   ```bash
   transcribe ~/Videos/lecture.mkv "https://www.youtube.com/watch?v=..."
   ```

2. Find the result in `~/Downloads/Transcripts/<name>.md` (on every OS).

Full syntax:

```bash
transcribe [--local] [-l auto|sv|en|de] [-a N] [--tracks] [--autosubs|--nosubs] [--srt] [--txt] [--all] <file|url>...
```

| Flag | Effect |
| --- | --- |
| `--local` | Transcribe on this machine, never use the server |
| `-l auto` | Default. Whisper detects the language from the first 30 s of audio |
| `-l sv` / `-l en` / `-l de` | Force a language (any Whisper language code works) |
| `-a N` | Use audio track N of a local file (the numbers come from `--tracks`) |
| `--tracks` | List a file's audio tracks and exit |
| `--autosubs` | Also accept YouTube's auto-generated subtitles |
| `--nosubs` | Never use YouTube subtitles, always run Whisper |
| `--srt` / `--txt` / `--all` | Also save a .srt file, a .txt file, or both. By default only the .md is saved |

The .md file has a short YAML header with the title, the source, and the method used (Whisper and the model, or YouTube subtitles). A rerun with the same name overwrites the old files. Characters that Windows does not allow in file names are replaced with `-`.

## Settings

Settings go in the env file on each machine, one `NAME=value` per line (`export` is optional). The file is `~/.config/transcribe/env` on Linux and macOS, and `%APPDATA%\transcribe\env` on Windows. [env.example](env.example) lists every setting with its default.

| Variable | Where | Effect |
| --- | --- | --- |
| `TRANSCRIBE_SERVER=user@host` | client | SSH target of the server. Server mode only, leave it out to always run locally |
| `TRANSCRIBE_SHARE=/path` | client | Shared folder as the client sees it. Server mode only |
| `TRANSCRIBE_REMOTE_SHARE=/path` | client | Same folder as the server sees it. Default: same as `TRANSCRIBE_SHARE`. Needed on macOS and Windows |
| `TRANSCRIBE_REMOTE_BIN=.local/bin/transcribe` | client | `transcribe` on the server, relative to the server's home folder |
| `TRANSCRIBE_WHISPER=/path/whisper-cli` | worker | whisper-cli binary. Default: `~/.local/src/whisper.cpp/build/bin/whisper-cli`, then `whisper-cli` on the PATH |
| `TRANSCRIBE_MODELS=/path` | worker | Model folder. Default: `~/.local/share/whisper-models` |
| `TRANSCRIBE_YTDLP=/path` | worker | yt-dlp. Default: `~/.local/bin/yt-dlp`, then the PATH |
| `TRANSCRIBE_DENO=/path` | worker | deno. Default: `~/.local/bin/deno`, then the PATH. Without it yt-dlp runs without a JS runtime |

"worker" means the machine that transcribes: the server in server mode, or the client in local mode.

## How it works

One Python script (`transcribe`, standard library only) is used everywhere. The client runs it normally, and the machine that does the work runs it as `transcribe --serve`.

- **Where:** server mode when `TRANSCRIBE_SERVER` and `TRANSCRIBE_SHARE` are set, the share is writable within 5 s, and SSH answers within 3 s. Otherwise it runs on the client, if `whisper-cli` is installed there, and says why. Local jobs use the cache folder instead of the share (`~/.cache/transcribe/jobs`, on Windows `%LOCALAPPDATA%\transcribe\cache\jobs`).
- **Local files** (mkv, mp4, mp3, ...): the client extracts a 16 kHz mono Opus track with ffmpeg into the job folder. The default track is the English track with the most channels, skipping commentary and audio-description tracks. If there is no English track, ffmpeg picks its own default.
- **URLs:** yt-dlp runs on the machine that transcribes and downloads the audio there.
- **Language:** in auto mode, `large-v3-turbo` detects the language. Swedish goes to `kb-whisper-large` if it is installed. Everything else goes to `large-v3-turbo`. If detection returns nothing, English is used.
- **Subtitles** (URLs only): manual subtitles in the detected language are used if they exist, and Whisper is skipped. `--autosubs` also accepts auto-generated subtitles.
- **Lock:** two transcribe jobs never use the GPU of one machine at the same time. The second job waits, using `gpu.lock` in the cache folder.
- **Threads:** whisper.cpp uses half of that machine's logical CPUs.
- **Cleanup:** the job folder is deleted after every run, whether it succeeded or failed.

## Speed

Benchmark: 10 min of Swedish audio, `kb-whisper-large` q5_0.

| Machine | Backend | Time | Speed |
| --- | --- | --- | --- |
| Ryzen 5 2600, RX 480 4 GB, Fedora 44 | Vulkan | 2 min 6 s | 4.8x realtime |
| Ryzen 7 7800X3D, RTX 5070 Ti, Windows 11 | CUDA 12.4 (whisper.cpp b5454) | 50 s incl. download (10 min 9 s clip) | about 12x realtime |
| Ryzen 5 2600, Fedora 44 | CPU | 25 min 50 s | 0.4x realtime |

faster-whisper was dropped because CTranslate2 only accelerates on CUDA, so on an AMD card it would run on the CPU alone.

## Troubleshooting

| Message | Fix |
| --- | --- |
| `... not reachable or ... not writable, transcribing locally` | The share is not mounted on the client, or SSH does not answer within 3 s. Check both, or use `--local` on purpose |
| `whisper-cli is not installed here` | No server answered and the client has no local setup. Fix the server connection, or rerun the installer without `--client` |
| `whisper-cli not found` (on the server) | Build whisper.cpp there, or set `TRANSCRIBE_WHISPER` in the server's env file |
| `large-v3-turbo-q5_0.bin not found in ...` | Download the model (rerun the installer), or set `TRANSCRIBE_MODELS` |
| `yt-dlp could not read ...` | Sites change often, so update yt-dlp first: `pipx upgrade yt-dlp` (macOS: `brew upgrade yt-dlp`, Windows: `winget upgrade yt-dlp.yt-dlp`, or `py -3 -m pip install -U "yt-dlp[default]"` if installed by hand) |
| `not installed: ffmpeg` (or another program) | Rerun the installer, then open a new terminal |
| A password prompt on every run | The SSH key is not set up, see [server mode setup](#3-server-mode-setup) |
| `job folder not found` on the server | `TRANSCRIBE_REMOTE_SHARE` is wrong, or the share is mounted at a different path on the server |
| `'transcribe' is not recognized` (Windows) | `~\.local\bin` is not on the PATH, or the window was opened before it was added |
| `MESA: error: Opening /dev/dri/renderD129 failed: Permission denied` | Harmless. The GPU is still used |

## Known issues

- The Python version is only tested in Windows local mode so far. macOS is not tested at all.
- Language detection only listens to the first 30 s. A video that opens in a different language than the rest gets the wrong one. Force the language with `-l`.
- There is no GPU coordination with other GPU jobs on the server, for example another `llama-server`. On a 4 GB card with a desktop running, only about 2.5 GB of VRAM was free, so don't run both at once.
- KB-Whisper is only used for Swedish. Its English and German quality after the Swedish fine-tune is unknown.
- Windows: the release builds of whisper.cpp may only include CUDA and CPU builds, so AMD and Intel GPUs fall back to the CPU unless you build whisper.cpp with Vulkan yourself (not covered here).
- Windows, hand install only: Ctrl+C asks "Terminate batch job (Y/N)?" because `transcribe` is a `.cmd` file. Answer Y.
- The Ubuntu commands are not tested.

## Credits

- [whisper.cpp](https://github.com/ggml-org/whisper.cpp) does the transcription.
- [KB-Whisper](https://huggingface.co/KBLab/kb-whisper-large) from KBLab (National Library of Sweden) is the Swedish model.
- [yt-dlp](https://github.com/yt-dlp/yt-dlp) downloads URLs and subtitles.

## Code signing

The Windows binary is not code-signed. Every release file has a GitHub build provenance attestation instead, see [CODE_SIGNING.md](CODE_SIGNING.md).

## Notes

I work on this in my spare time, so updates land when I get to them. Found a bug or have an idea? Open an issue or send a PR. If something breaks, say which OS, GPU and mode (server, client or `--local`) you use, and include the full terminal output of the failing command.

## Contributing

Bug reports, ideas and pull requests are welcome. [CONTRIBUTING.md](CONTRIBUTING.md) explains how to get started. Everyone taking part in the project is expected to follow the [Code of Conduct](CODE_OF_CONDUCT.md).

## Support

If it's useful to you, starring the repo or buying me a coffee on [Ko-fi](https://ko-fi.com/smiiles) helps keep it going.

Questions, bugs or feature requests: open an [issue](https://github.com/Smiiiles/transcribe/issues), or email [smiles.foil072@passinbox.com](mailto:smiles.foil072@passinbox.com).

## License

MIT, see [LICENSE](LICENSE). The models and the tools above have their own licenses.

Written with Claude Opus 5.5.
