# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

### Changed

- Windows: the `.exe` now shows its name, version and author, so antivirus programs have less reason to distrust it.

### Security

- The build tools are locked to exact versions, and only the release job can write to releases.

## [1.0.3] - 2026-12-30

### Fixed

- TikTok links: the speech in the video is transcribed, not the background song. yt-dlp's audio-only format for TikTok is the song.
- Windows: no crash when the title has an emoji and the output goes to a file or another program. That output is now UTF-8, so å, ä and ö in file names come out right.

## [1.0.2] - 2026-11-29

### Added

- First public release: `transcribe` turns a video or audio file, or a link yt-dlp can download, into a transcript with whisper.cpp, locally or offloaded to a server.
- Standalone binaries for Linux (x86_64, aarch64), macOS (Apple Silicon) and Windows (x64), plus the plain Python script.
- One-line installers for Linux, macOS and Windows that install ffmpeg, yt-dlp, deno, whisper.cpp and the `large-v3-turbo` model, and reuse what is already installed.

[unreleased]: https://github.com/Smiiiles/transcribe/compare/v1.0.3...HEAD
[1.0.3]: https://github.com/Smiiiles/transcribe/compare/v1.0.2...v1.0.3
[1.0.2]: https://github.com/Smiiiles/transcribe/releases/tag/v1.0.2
