# Code signing policy

Status: not code-signed. The [SignPath Foundation](https://signpath.org) open source program turned the application down in November 2026 because the project is still new, and invited a new application once it is more widely used. Until then, check any download with its GitHub attestation: `gh attestation verify <file> -R Smiiiles/transcribe`.

## What gets signed

Only `transcribe-windows-x86_64.exe` from this repository's [releases](https://github.com/Smiiiles/transcribe/releases). It is built from a tagged commit by [the release workflow](.github/workflows/release.yml) on GitHub Actions. No binaries are built or signed by hand.

## Team

- Committers and reviewers: [Smiiiles](https://github.com/Smiiiles)
- Approvers: [Smiiiles](https://github.com/Smiiiles)

## Privacy

This program will not transfer any information to other networked systems unless specifically requested by the user or the person installing or operating it. It only downloads URLs the user passes to it (through yt-dlp), and in server mode it connects over SSH to a server the user configured.
