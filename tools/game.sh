#!/usr/bin/env bash
# One command for AI tools and people without the Godot editor (Linux).
#   tools/game.sh test                    all checks, then plays every mission
#   tools/game.sh map jug2 [x z]          text map around a point in a kvart
#   tools/game.sh picture jug2 [x z]      two pictures of that point, if possible
set -euo pipefail
cd "$(dirname "$0")/.."
what=${1:-}
[[ $what =~ ^(test|map|picture)$ ]] || { sed -n '2,5p' "$0"; exit 1; }
if [ "$what" = test ]; then
  python3 tools/check_content.py
  python3 tests/test_tools.py 2>&1 | tail -3
fi
godot=$(tools/get_godot.sh)
"$godot" --headless --import > /dev/null 2>&1 || true
case $what in
  test)
    log=$(mktemp)
    timeout 60 "$godot" --headless --quit-after 60 > "$log" 2>&1 || true
    if ! grep -q CONTENT_OK "$log" || grep -qE 'SCRIPT ERROR|^ERROR:' "$log"; then
      cat "$log"; echo "FAILED: the game does not start cleanly"; exit 1
    fi
    timeout 300 "$godot" --headless --script tests/play_missions.gd 2>&1 | tee "$log" | grep -E 'Played|PROBLEM|ERROR|OK' || true
    grep -q MISSIONS_OK "$log" || { echo "FAILED: a mission can't be played, see above"; exit 1; }
    echo "ALL GOOD"
    ;;
  map)
    "$godot" --headless --script tests/look.gd -- "$@" 2>&1 | sed -n '/^MAP/,$p;/^Unknown/p'
    ;;
  picture)
    command -v xvfb-run > /dev/null || { echo "No pictures on this computer. Use the map instead, and look at the play link after sending."; exit 0; }
    xvfb-run -a "$godot" --rendering-driver opengl3 --resolution 900x600 --script tests/look.gd -- "$@" 2>&1 | grep -E '^PICTURE|^Unknown'
    ;;
esac
