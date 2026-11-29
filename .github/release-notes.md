## Install

Linux and macOS:

    curl -fsSL https://github.com/Smiiiles/transcribe/releases/latest/download/install.sh | bash

Windows (normal PowerShell, not admin):

    irm https://github.com/Smiiiles/transcribe/releases/latest/download/install.ps1 | iex

The installers install everything transcribe needs: ffmpeg, yt-dlp, deno, whisper.cpp (Vulkan build on Linux, Homebrew on macOS, CUDA or CPU build on Windows) and the `large-v3-turbo` model. Add `--client` (Windows: `-Client`) on a server-mode client that never transcribes itself, and `--sv` (`-Sv`) for the Swedish model. Options need the script saved first, for example `curl -fsSLO .../install.sh && bash install.sh --sv`.

## Supported

| Platform | Arch | Notes |
| --- | --- | --- |
| Linux (Fedora/Nobara, Ubuntu/Debian) | x86_64, aarch64 | glibc 2.35 or newer (Ubuntu 22.04+, Fedora 36+). Server and client |
| macOS 14+ | Apple Silicon (arm64) | Client. Needs Homebrew. Intel Macs: use `transcribe.py` |
| Windows 10/11 | x64 | Client. CUDA build with an NVIDIA GPU, CPU build otherwise |

## Files

| File | What it is |
| --- | --- |
| `install.sh` | Installer for Linux and macOS |
| `install.ps1` | Installer for Windows |
| `transcribe-linux-x86_64` | Standalone binary, Linux x86_64 |
| `transcribe-linux-aarch64` | Standalone binary, Linux ARM64 |
| `transcribe-macos-arm64` | Standalone binary, macOS Apple Silicon |
| `transcribe-windows-x86_64.exe` | Standalone binary, Windows x64 |
| `transcribe.py` | The plain Python script (Python 3.10+, standard library only), for any other platform |

Every file is attested by GitHub, so you can check it was built from this repo by the release workflow:

    gh attestation verify transcribe-linux-x86_64 -R Smiiiles/transcribe

The binaries are not code-signed yet. Windows SmartScreen may warn on first run (More info, Run anyway). On macOS the installer downloads with curl, which skips the Gatekeeper quarantine; a binary downloaded in a browser needs `xattr -d com.apple.quarantine transcribe-macos-arm64`.
