#!/usr/bin/env bash
# Installs the GDScript style tools this project uses into a private folder.
# Prints the folder with the programs. Usage: tools=$(tools/get_gdtoolkit.sh)
set -euo pipefail
requirements="$(cd "$(dirname "$0")" && pwd)/requirements.txt"
version=$(sed -n 's/^gdtoolkit==//p' "$requirements")
folder="${XDG_CACHE_HOME:-$HOME/.cache}/osijek-gdtoolkit-$version"
if [ ! -x "$folder/bin/gdlint" ]; then
  python3 -m venv "$folder" >&2
  "$folder/bin/pip" install --quiet --requirement "$requirements" >&2
fi
echo "$folder/bin"
