#!/usr/bin/env bash
# Downloads the Godot version this project uses, for AI tools and Linux computers.
# Prints the path of the program. Usage: godot=$(tools/get_godot.sh)
set -euo pipefail
version=$(cat "$(dirname "$0")/godot_version.txt")
folder="${XDG_CACHE_HOME:-$HOME/.cache}/osijek-godot-$version"
program="$folder/Godot_v${version}_linux.x86_64"
if [ ! -x "$program" ]; then
  mkdir -p "$folder"
  cd "$folder"
  for file in "Godot_v${version}_linux.x86_64.zip" SHA512-SUMS.txt; do
    curl -fsSLO --retry 3 "https://github.com/godotengine/godot/releases/download/$version/$file"
  done
  sha512sum --check --ignore-missing --strict --quiet SHA512-SUMS.txt >&2
  unzip -qo "Godot_v${version}_linux.x86_64.zip"
fi
echo "$program"
