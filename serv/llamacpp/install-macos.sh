#!/bin/bash
set -e
set -o pipefail

# References
# --------------------
# https://github.com/ggml-org/llama.cpp/releases
# https://github.com/mostlygeek/llama-swap/releases

# Apple Silicon only, runs with Metal, no compiler needed.
# Homebrew has no bottle for macOS 14, it would build from source.
LLAMA_CPP_VERSION="b13597"
LLAMA_CPP_SHA256="3bbd1c19990ab24a46a4b1642ccaf8cb4aacd15b8ec00cf941d77dc30fb7d2d9"
LLAMA_SWAP_VERSION="286"
LLAMA_SWAP_SHA256="e6711fbe1731db39bba6758acbcdf06b67c81b1b1702bc81a73e62f9248063c5"

fullpath=$(dirname "$0")
rootpath=$(cd "$fullpath" && pwd)

if [ "$(uname -s)" != "Darwin" ] || [ "$(uname -m)" != "arm64" ]; then
  echo "This script is only for macOS on Apple Silicon."
  exit 1
fi

llms_dir="$HOME/llms"
bin_dir="$llms_dir/bin"
models_dir="$llms_dir/models/llamacpp"
tmp_dir=$(mktemp -d)
trap 'rm -rf "$tmp_dir"' EXIT

mkdir -p "$bin_dir" "$models_dir"

# Downloads a file and aborts if its checksum does not match.
fetch() {
  local url="$1" sha="$2" dest="$3"
  curl -fsSL -o "$dest" "$url"
  echo "$sha  $dest" | shasum -a 256 -c -
  xattr -d com.apple.quarantine "$dest" 2>/dev/null || true
}

llama_dir="$llms_dir/llama.cpp-$LLAMA_CPP_VERSION"
if [ ! -x "$llama_dir/llama-server" ]; then
  echo "Installing llama.cpp $LLAMA_CPP_VERSION ..."
  fetch "https://github.com/ggml-org/llama.cpp/releases/download/$LLAMA_CPP_VERSION/llama-$LLAMA_CPP_VERSION-bin-macos-arm64.tar.gz" \
    "$LLAMA_CPP_SHA256" "$tmp_dir/llama.tar.gz"
  tar -xzf "$tmp_dir/llama.tar.gz" -C "$tmp_dir"
  rm -rf "$llama_dir"
  mv "$tmp_dir/llama-$LLAMA_CPP_VERSION" "$llama_dir"
  xattr -dr com.apple.quarantine "$llama_dir" 2>/dev/null || true
fi
ln -sfn "$llama_dir" "$llms_dir/llama.cpp"

if ! "$bin_dir/llama-swap" --version 2>/dev/null | grep -q "$LLAMA_SWAP_VERSION"; then
  echo "Installing llama-swap v$LLAMA_SWAP_VERSION ..."
  fetch "https://github.com/mostlygeek/llama-swap/releases/download/v$LLAMA_SWAP_VERSION/llama-swap_${LLAMA_SWAP_VERSION}_darwin_arm64.tar.gz" \
    "$LLAMA_SWAP_SHA256" "$tmp_dir/swap.tar.gz"
  tar -xzf "$tmp_dir/swap.tar.gz" -C "$tmp_dir" llama-swap
  mv "$tmp_dir/llama-swap" "$bin_dir/llama-swap"
  chmod +x "$bin_dir/llama-swap"
fi

# Same layout as install.sh, models live under the home directory.
mkdir -p "$rootpath/data"
if [ ! -e "$rootpath/data/models" ]; then
  ln -s "$models_dir" "$rootpath/data/models"
fi
bash "$rootpath/link-models-yml.sh" "${1:-}"

echo "Done."
echo "  llama.cpp:  $llms_dir/llama.cpp/llama-server"
echo "  llama-swap: $bin_dir/llama-swap"
echo "  models:     $models_dir (download them with: python3 $rootpath/models.py)"
