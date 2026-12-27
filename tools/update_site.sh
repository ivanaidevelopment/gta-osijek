#!/usr/bin/env bash
# Usage: update_site.sh SITE BUILD FOLDER "OPEN_PR_NUMBERS"
# Puts BUILD on the site and removes previews of closed pull requests.
# The main game lives at the top of the site, each preview in pr-NUMBER/.
set -euo pipefail
site=$1 build=$2 folder=$3 open=" $(echo $4) "
[[ $folder == main || $folder =~ ^pr-[0-9]+$ ]] || { echo "Bad folder: $folder" >&2; exit 1; }
if [ "$folder" = main ]; then
  find "$site" -mindepth 1 -maxdepth 1 ! -name .git ! -name 'pr-*' -exec rm -rf {} +
  cp -r "$build/." "$site/"
else
  rm -rf "${site:?}/$folder"
  cp -r "$build" "$site/$folder"
fi
for preview in "$site"/pr-*; do
  [ -d "$preview" ] || continue
  number=${preview##*/pr-}
  [[ $open == *" $number "* ]] || rm -rf "$preview"
done
touch "$site/.nojekyll"
