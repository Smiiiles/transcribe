#!/usr/bin/env bash
# transcribe installer for Linux (Fedora/Nobara, Ubuntu/Debian) and macOS (Apple Silicon).
# Usage: install.sh [--client] [--sv]
#   --client  server-mode client only: skip whisper.cpp and the models
#   --sv      also download the Swedish model (kb-whisper-large, about 1 GB)
set -euo pipefail

CLIENT=0
SV=0
for a in "$@"; do
  case "$a" in
    --client) CLIENT=1 ;;
    --sv) SV=1 ;;
    *) echo "unknown option: $a (use --client, --sv)" >&2; exit 2 ;;
  esac
done

REPO=Smiiiles/transcribe
BIN="$HOME/.local/bin"
MODELS="$HOME/.local/share/whisper-models"
OS=$(uname -s)
ARCH=$(uname -m)

say() { printf '>> %s\n' "$*"; }
die() { printf 'error: %s\n' "$*" >&2; exit 1; }
have() { command -v "$1" >/dev/null 2>&1 || [ -x "$BIN/$1" ]; }

WCLI=$(sed -n 's/^\(export \)\{0,1\}TRANSCRIBE_WHISPER=//p' "$HOME/.config/transcribe/env" 2>/dev/null | tail -n 1 || true)
WCLI=${WCLI/#\~/$HOME}
[ -x "$WCLI" ] || WCLI=""
[ -n "$WCLI" ] || [ ! -x "$HOME/.local/src/whisper.cpp/build/bin/whisper-cli" ] || WCLI="$HOME/.local/src/whisper.cpp/build/bin/whisper-cli"
[ -n "$WCLI" ] || WCLI=$(command -v whisper-cli || true)
NEED_W=0
[ "$CLIENT" = 1 ] || [ -n "$WCLI" ] || NEED_W=1

case "$OS-$ARCH" in
  Linux-x86_64) ASSET=transcribe-linux-x86_64 ;;
  Linux-aarch64) ASSET=transcribe-linux-aarch64 ;;
  Darwin-arm64) ASSET=transcribe-macos-arm64 ;;
  *) die "unsupported platform: $OS $ARCH (supported: Linux x86_64/aarch64, macOS arm64)" ;;
esac

if [ "$OS" = Linux ]; then
  if command -v dnf >/dev/null; then PM=dnf
  elif command -v apt-get >/dev/null; then PM=apt
  else die "no dnf or apt-get found (supported: Fedora/Nobara, Ubuntu/Debian)"
  fi
  say "installing packages"
  if [ "$PM" = dnf ]; then
    P="curl unzip pipx"
    command -v ffmpeg >/dev/null || P="$P ffmpeg-free"
    [ "$NEED_W" = 0 ] || P="$P cmake gcc-c++ git vulkan-headers vulkan-loader-devel glslc glslang spirv-headers-devel"
    sudo dnf install -y $P
  else
    P="curl unzip pipx"
    have ffmpeg || P="$P ffmpeg"
    [ "$NEED_W" = 0 ] || P="$P cmake g++ git libvulkan-dev glslc glslang-tools spirv-headers"
    sudo apt-get update
    sudo apt-get install -y $P
  fi
else
  command -v brew >/dev/null || die "Homebrew is needed: https://brew.sh"
  say "installing packages"
  P=""
  for c in ffmpeg yt-dlp deno; do have $c || P="$P $c"; done
  [ "$NEED_W" = 0 ] || P="$P whisper-cpp"
  [ -z "$P" ] || brew install $P
fi

ffmpeg -hide_banner -encoders 2>/dev/null | grep libopus >/dev/null || die "this ffmpeg has no libopus encoder"

say "downloading $ASSET"
mkdir -p "$BIN"
curl -fL --progress-bar -o "$BIN/transcribe.new" "https://github.com/$REPO/releases/latest/download/$ASSET"
chmod 755 "$BIN/transcribe.new"
mv -f "$BIN/transcribe.new" "$BIN/transcribe"

if [ "$OS" = Linux ]; then
  if have yt-dlp; then say "yt-dlp already installed"; else say "installing yt-dlp"; pipx install "yt-dlp[default]"; fi
  if have deno; then
    say "deno already installed"
  else
    say "installing deno"
    case "$ARCH" in x86_64) D=x86_64-unknown-linux-gnu ;; aarch64) D=aarch64-unknown-linux-gnu ;; esac
    T=$(mktemp -d)
    curl -fL --progress-bar -o "$T/deno.zip" "https://github.com/denoland/deno/releases/latest/download/deno-$D.zip"
    unzip -o -q "$T/deno.zip" -d "$BIN"
    chmod +x "$BIN/deno"
    rm -rf "$T"
  fi

  if [ "$NEED_W" = 0 ]; then
    [ "$CLIENT" = 1 ] || say "whisper-cli already installed: $WCLI"
  else
    W="$HOME/.local/src/whisper.cpp"
    say "building whisper.cpp with Vulkan in $W"
    if [ -d "$W/.git" ]; then git -C "$W" pull --ff-only; else git clone --depth 1 https://github.com/ggml-org/whisper.cpp "$W"; fi
    cmake -S "$W" -B "$W/build" -DGGML_VULKAN=1 -DCMAKE_BUILD_TYPE=Release
    cmake --build "$W/build" -j"$(nproc)" --config Release
  fi
fi

if [ "$CLIENT" = 0 ]; then
  mkdir -p "$MODELS"
  get_model() {
    if [ -s "$MODELS/$1" ]; then say "$1 already there"; return; fi
    say "downloading $1"
    curl -fL --progress-bar -o "$MODELS/$1.part" "$2"
    mv -f "$MODELS/$1.part" "$MODELS/$1"
  }
  get_model large-v3-turbo-q5_0.bin https://huggingface.co/ggerganov/whisper.cpp/resolve/main/ggml-large-v3-turbo-q5_0.bin
  [ "$SV" = 0 ] || get_model kb-whisper-large-q5_0.bin https://huggingface.co/KBLab/kb-whisper-large/resolve/main/ggml-model-q5_0.bin
fi

case ":$PATH:" in
  *":$BIN:"*) ;;
  *) say "add $BIN to your PATH, for example: echo 'export PATH=\"\$HOME/.local/bin:\$PATH\"' >> ~/.bashrc" ;;
esac
say "done: $("$BIN/transcribe" --help >/dev/null 2>&1 && echo "$BIN/transcribe works" || echo "installed to $BIN/transcribe")"
say "server mode: see Settings in https://github.com/$REPO#settings"
