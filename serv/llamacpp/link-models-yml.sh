#!/usr/bin/env bash
# Symlinks host/<host>/data/llamacpp/models.yml to data/models.yml so models.py can read it.
# The host is the first argument, else the folder named like this machine,
# else the only host that declares a models.yml, else it stops and lists them.
set -euo pipefail

rootpath="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
hosts_dir="$rootpath/../../host"
wanted="${1:-}"

if [ -z "$wanted" ]; then
  machine="$(scutil --get LocalHostName 2>/dev/null || hostname -s)"
  [ -f "$hosts_dir/$machine/data/llamacpp/models.yml" ] && wanted="$machine"
fi

candidates=()
for file in "$hosts_dir"/*/data/llamacpp/models.yml; do
  [ -f "$file" ] && candidates+=("$(basename "$(dirname "$(dirname "$(dirname "$file")")")")")
done

if [ -z "$wanted" ] && [ "${#candidates[@]}" -eq 1 ]; then
  wanted="${candidates[0]}"
fi

if [ -z "$wanted" ]; then
  [ "${#candidates[@]}" -eq 0 ] && exit 0
  echo "More than one host has a models.yml and none matches this machine, run again with the host name:" >&2
  printf '  %s\n' "${candidates[@]}" >&2
  exit 1
fi

source_file="$hosts_dir/$wanted/data/llamacpp/models.yml"
if [ ! -f "$source_file" ]; then
  echo "No models.yml for host '$wanted' at $source_file" >&2
  exit 1
fi

mkdir -p "$rootpath/data"
ln -sf "$(cd "$(dirname "$source_file")" && pwd)/models.yml" "$rootpath/data/models.yml"
echo "models.yml -> host/$wanted"
