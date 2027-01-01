#!/bin/sh
# Runs every test group at the same time. Ends with 1 if anything fails.
# With little memory: JOBS=12 sh tests/run_all.sh runs 12 groups at a time.
# On a slow computer: LIMIT=540 gives each group 540 seconds, not 150. Windows needs this.
cd "$(dirname "$0")/.." || exit 1
out=$(mktemp -d)
started=0
run() { [ "$started" -ge "${JOBS:-999}" ] && wait && started=0; started=$((started + 1)); name=$1; shift; { timeout "${LIMIT:-150}" godot --headless --path . "$@" >"$out/$name" 2>&1; echo "exit $?" >>"$out/$name"; } & }
run base -s tests/run_tests.gd
for part in 1 2 3; do run "player$part" --fixed-fps 60 -s tests/test_player.gd -- "$part/3"; done
for group in saves checkpoints attacks scenes menus updates buttons layout; do run "$group" --fixed-fps 60 -s tests/test_story.gd -- "$group"; done
for chapter in 1 2 3 4 5 6 7 8 9 10 11; do for run in 1 2 3; do run "chapter${chapter}_run$run" --fixed-fps 60 -s tests/test_chapters.gd -- $chapter; done; done
run chapter5_swing_first --fixed-fps 60 -s tests/test_chapters.gd -- 5 c
run chapter6_lost_things --fixed-fps 60 -s tests/test_chapters.gd -- 6 lost
run chapter8_mistakes --fixed-fps 60 -s tests/test_chapters.gd -- 8 lost
run chapter9_mistakes --fixed-fps 60 -s tests/test_chapters.gd -- 9 lost
for part in lost d9 d18; do run "chapter10_$part" --fixed-fps 60 -s tests/test_chapters.gd -- 10 $part; done
run ending_skip --fixed-fps 60 -s tests/test_chapters.gd -- 11 skip
run attacks_30fps --fixed-fps 30 -s tests/test_story.gd -- attacks
wait
bad=0
for file in "$out"/*; do
	echo "$(basename "$file"): $(grep -E '[0-9]+ passed' "$file") $(tail -1 "$file")"
	grep -E 'FAILED|SCRIPT ERROR|Parse Error|^ERROR|^ +at: .*\.gd' "$file" | head -20
	grep -q '^exit 0$' "$file" || bad=1
	grep -q 'SCRIPT ERROR' "$file" && bad=1
	grep -qE '^[1-9][0-9]* passed' "$file" || bad=1
done
rm -r "$out"
exit $bad
