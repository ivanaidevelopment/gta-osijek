#!/usr/bin/env bash
# One command for AI tools and people without the Godot editor (Linux).
#   tools/game.sh test                    every check, then plays every mission
#   tools/game.sh format                  puts all GDScript into the project's style
#   tools/game.sh map jug2 [x z]          text map around a point in a kvart
#   tools/game.sh picture jug2 [x z]      two pictures of that point, if possible
set -euo pipefail
cd "$(dirname "$0")/.."

fail() { echo "FAILED: $1"; exit 1; }

# Runs a Godot script and shows its output only when something is wrong.
# Usage: run_godot <text that means success> <what to say on failure> <arguments>
run_godot() {
  local success=$1 failure=$2 log
  shift 2
  log=$(mktemp)
  timeout 300 "$godot" --headless "$@" > "$log" 2>&1 || true
  if ! grep -q "$success" "$log" || grep -qE 'SCRIPT ERROR|^ERROR:' "$log"; then
    cat "$log"
    fail "$failure"
  fi
  grep -E "$success|^Played" "$log"
}

import_project() {
  godot=$(tools/get_godot.sh)
  "$godot" --headless --import > /dev/null 2>&1 || true
}

run_tests() {
  python3 tools/check_content.py || fail "a content file has a mistake, see above"
  python3 tools/check_structure.py || fail "the code breaks docs/ARCHITECTURE.md, see above"
  python3 tests/tools/test_tools.py 2>&1 | tail -20 || fail "the tests of tools/ do not pass, see above"
  local style
  style=$(tools/get_gdtoolkit.sh)
  "$style/gdformat" --check core tests tools 2>&1 | grep 'would reformat' && fail "run tools/game.sh format"
  "$style/gdlint" core tests tools || fail "the code style has a mistake, see above"
  import_project
  run_godot UNIT_TESTS_OK "a unit test does not pass, see above" --script tests/run_unit_tests.gd
  run_godot CONTENT_OK "the game does not start cleanly, see above" --quit-after 60
  run_godot CONTROLS_OK "walking or a language does not work, see above" --script tests/play_controls.gd
  run_godot MENUS_OK "a menu does not work, see above" --script tests/play_menus.gd
  run_godot MISSIONS_OK "a mission can't be played, see above" --script tests/play_missions.gd
  echo "ALL GOOD"
}

case ${1:-} in
  test)
    run_tests
    ;;
  format)
    "$(tools/get_gdtoolkit.sh)/gdformat" core tests tools
    ;;
  map)
    import_project
    "$godot" --headless --script tools/look.gd -- "$@" 2>&1 | sed -n '/^MAP/,$p;/^Unknown/p'
    ;;
  picture)
    command -v xvfb-run > /dev/null || {
      echo "No pictures on this computer. Use the map instead, and look at the play link after sending."
      exit 0
    }
    import_project
    xvfb-run -a "$godot" --rendering-driver opengl3 --resolution 900x600 --script tools/look.gd -- "$@" 2>&1 \
      | grep -E '^PICTURE|^Unknown'
    ;;
  *)
    sed -n '2,6p' "$0"
    exit 1
    ;;
esac
