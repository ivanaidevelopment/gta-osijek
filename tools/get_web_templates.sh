#!/usr/bin/env bash
# Downloads the part of Godot that builds the browser version.
set -euo pipefail
version=$(cat "$(dirname "$0")/godot_version.txt")
folder="${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/${version/-/.}"
[ -f "$folder/web_nothreads_release.zip" ] && exit 0
download=$(mktemp -d)
cd "$download"
for file in "Godot_v${version}_export_templates.tpz" SHA512-SUMS.txt; do
  curl -fsSLO --retry 3 "https://github.com/godotengine/godot/releases/download/$version/$file"
done
sha512sum --check --ignore-missing --strict --quiet SHA512-SUMS.txt
mkdir -p "$folder"
unzip -qoj "Godot_v${version}_export_templates.tpz" templates/web_nothreads_release.zip -d "$folder"
rm -r "$download"
