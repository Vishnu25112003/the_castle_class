#!/bin/sh
# The robot plays all chapters from a finished PC build, not from the project folder.
#   sh tests/run_build.sh build/release_linux/the_castle_school.x86_64
#   sh tests/run_build.sh build/release_windows/the_castle_school.exe
# The tests are not inside the build, so they are added from a small zip while it runs. Saves go to a temporary folder.
# JOBS=8 runs 8 chapters at a time (normal: 5).
build=$(realpath "$1") && [ -f "$build" ] || exit 1
cd "$(dirname "$0")/.." || exit 1
out=$(mktemp -d)
export build out XDG_DATA_HOME="$out/saves"
python3 -c 'import glob, sys, zipfile
with zipfile.ZipFile(sys.argv[1], "w") as pack:
    for name in glob.glob("tests/*.gd"): pack.write(name)' "$out/tests.zip" || exit 1
cat >"$out/robot.gd" <<END
extends SceneTree
func _initialize() -> void:
	ProjectSettings.load_resource_pack("$out/tests.zip")
	(func(): root.add_child(load("res://tests/chapter_robot.gd").new())).call_deferred()
END
cd "$out" || exit 1
seq 1 11 | xargs -P "${JOBS:-5}" -I N sh -c '
	timeout 200 godot --headless --main-pack "$build" --fixed-fps 60 -s "$out/robot.gd" -- N >"$out/N.log" 2>&1; code=$?
	echo "chapter N: $(grep -E "[0-9]+ passed" "$out/N.log") exit $code"
	grep -E "FAILED|SCRIPT ERROR|Parse Error" "$out/N.log" | head
	[ $code = 0 ] && grep -qE "^[1-9][0-9]* passed, 0 failed" "$out/N.log" && ! grep -q "SCRIPT ERROR" "$out/N.log"'
bad=$?
rm -r "$out"
[ "$bad" = 0 ] && echo "The whole build passed." || echo "The build FAILED."
exit "$bad"
