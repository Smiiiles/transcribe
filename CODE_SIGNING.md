# Code signing policy

Status: applying to the [SignPath Foundation](https://signpath.org) open source program. Once approved, Windows release binaries get: free code signing provided by [SignPath.io](https://signpath.io), certificate by [SignPath Foundation](https://signpath.org).

## What gets signed

Only `transcribe-windows-x86_64.exe` from this repository's [releases](https://github.com/Smiiiles/transcribe/releases). It is built from a tagged commit by [the release workflow](.github/workflows/release.yml) on GitHub Actions. No binaries are built or signed by hand.

## Team

- Committers and reviewers: [Smiiiles](https://github.com/Smiiiles)
- Approvers: [Smiiiles](https://github.com/Smiiiles)

## Privacy

This program will not transfer any information to other networked systems unless specifically requested by the user or the person installing or operating it. It only downloads URLs the user passes to it (through yt-dlp), and in server mode it connects over SSH to a server the user configured.
