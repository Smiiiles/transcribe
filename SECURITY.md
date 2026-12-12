# Security policy

## Supported versions

Only the latest release gets fixes.

## Scope

This covers the `transcribe` CLI, standalone builds, SSH server mode and installers (`install.sh`, `install.ps1`) in this repository, especially installer download URLs, SSH and shell argument handling and shared-folder cleanup.

Report vulnerabilities in upstream tools (whisper.cpp, yt-dlp, ffmpeg, deno) to those projects instead, unless the issue comes from how this repository wraps or installs them.

## Verifying releases

Standalone binaries are not code-signed (see [CODE_SIGNING.md](CODE_SIGNING.md)). Release assets include GitHub build provenance attestations, and releases after v1.0.2 also include a `SHA256SUMS` file.

- **Attestation:** `gh attestation verify <file> -R Smiiiles/transcribe`
- **Checksum:** compare the file's SHA-256 hash against `SHA256SUMS` on the release page

## Reporting a vulnerability

Please don't open a public issue. Use one of these instead:

- **GitHub:** open the Security tab and click Report a vulnerability. This creates a private advisory that only you and I can see.
- **Email:** smiles.foil072@passinbox.com

Include what's affected, how to reproduce it and what an attacker could do with it. Confirmed issues get fixed in a new release, and you get credited in the advisory unless you'd rather stay anonymous.
