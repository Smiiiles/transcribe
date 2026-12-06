# Changelog

All notable changes to this project are documented in this file.

The format is based on [Keep a Changelog](https://keepachangelog.com/en/1.1.0/), and this project adheres to [Semantic Versioning](https://semver.org/spec/v2.0.0.html).

## [Unreleased]

## [1.0.2] - 2026-11-29

### Added

- First public release: `transcribe` turns a video or audio file, or a link yt-dlp can download, into a transcript with whisper.cpp, locally or offloaded to a server.
- Standalone binaries for Linux (x86_64, aarch64), macOS (Apple Silicon) and Windows (x64), plus the plain Python script.
- One-line installers for Linux, macOS and Windows that install ffmpeg, yt-dlp, deno, whisper.cpp and the `large-v3-turbo` model, and reuse what is already installed.

[unreleased]: https://github.com/Smiiiles/transcribe/compare/v1.0.2...HEAD
[1.0.2]: https://github.com/Smiiiles/transcribe/releases/tag/v1.0.2
