#!/bin/bash
set -e
set -o pipefail

# OpenCode on the Mac, a terminal agent that talks to the local llama-swap.
# Run it on the Mac.
#
# NOTE:
# Homebrew has no prebuilt bottle for macOS 14, it would compile OpenCode
# with Rust, Zig and Bun for a long time, so the official release is used instead.

OPENCODE_VERSION="2.5.1"
OPENCODE_SHA256="f24bb17c7176a9064827b5098d953583aed4df89b01432ae99abfe3e6068e5ca"
OPENCODE_URL="https://github.com/anomalyco/opencode/releases/download/v${OPENCODE_VERSION}/opencode-darwin-arm64.zip"

fullpath=$(cd "$(dirname "$0")" && pwd)
config_dir="$HOME/.config/opencode"
bin_dir="/opt/homebrew/bin"
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

if ! "$bin_dir/opencode" --version 2>/dev/null | grep -q "v${OPENCODE_VERSION}$"; then
  curl -fsSL -o "$tmp_dir/opencode.zip" "$OPENCODE_URL"
  echo "$OPENCODE_SHA256  $tmp_dir/opencode.zip" | shasum -a 256 -c -
  unzip -q -o "$tmp_dir/opencode.zip" -d "$tmp_dir/out"
  install -m 755 "$tmp_dir/out/opencode" "$bin_dir/opencode"
fi

mkdir -p "$config_dir"
ln -sfn "$fullpath/opencode.json" "$config_dir/opencode.json"

echo "$("$bin_dir/opencode" --version) ready, run 'opencode' inside a project folder."
