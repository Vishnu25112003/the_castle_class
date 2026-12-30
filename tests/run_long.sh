#!/bin/sh
# The long tests, about 10 minutes. Run them before a release and after changes in saving, attacks or scenes.
#   sh tests/run_long.sh
# 1. Closes the game at every checkpoint and opens it again. Every attack catches him first, then he escapes.
# 2. Watches every scene, then skips every scene. The story must be the same.
# 3. Plays with less flashing, less motion, more time and warning sounds as words.
# 4. Plays the whole game three times, each time in one run.
# JOBS=4 runs 4 at a time (normal: 8).
cd "$(dirname "$0")/.." || exit 1
out=$(mktemp -d)
export out
{
	for run in 1 2 3; do echo "whole$run test_chapters 1 whole"; done
	for chapter in 7 10 9 8 6 5 4 3 2 1 11; do
		echo "close$chapter test_reopen $chapter"
		[ $chapter = 11 ] || echo "skip$chapter test_reopen $chapter skip"  # run_all.sh skips the ending.
		echo "calm$chapter test_reopen $chapter calm"
	done
} | xargs -P "${JOBS:-8}" -L 1 sh -c '
	name=$0; script=$1; shift
	timeout 900 godot --headless --fixed-fps 60 --path . -s "tests/$script.gd" -- "$@" >"$out/$name" 2>&1; code=$?
	echo "$name: $(grep -E "[0-9]+ passed" "$out/$name") exit $code"
	grep -E "FAILED|SCRIPT ERROR|Parse Error" "$out/$name" | head
	[ $code = 0 ] && grep -qE "^[1-9][0-9]* passed, 0 failed" "$out/$name" && ! grep -q "SCRIPT ERROR" "$out/$name"'
bad=$?
rm -r "$out"
[ "$bad" = 0 ] && echo "All long tests passed." || echo "A long test FAILED."
exit "$bad"
