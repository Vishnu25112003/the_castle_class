#!/bin/sh
# Builds the Android test app with a new number. Phones that have the app then offer the new version.
#   sh publish_apk.sh           builds build/android/the_castle_school.apk and version.json, and sends nothing
#   sh publish_apk.sh --send    also puts both on the GitHub page that the game reads, which must be public (scripts/systems/updates.gd)
#   sh publish_apk.sh --beside  builds another app, build/android/speed_test.apk. It stands beside the game and never
#                               changes the game or its save, so any computer can build it
# Always build on the same computer: Android takes an update only when it has the same key (~/.android/debug.keystore).
set -e
cd "$(dirname "$0")"
page=Vishnu25112003/the_castle_class
apk=build/android/the_castle_school.apk
number=$(($(date +%s) / 60))
mkdir -p build/android
cp export_presets.cfg build/export_presets.before
trap 'mv build/export_presets.before export_presets.cfg' EXIT
sed -i "s|^version/code=.*|version/code=$number|" export_presets.cfg
if [ "$1" = --beside ]; then
	apk=build/android/speed_test.apk
	sed -i 's|^package/unique_name=.*|package/unique_name="com.example.thecastleschool.speed"|; s|^package/name=.*|package/name="Castle speed test"|; s|^custom_features="github_updates"|custom_features=""|' export_presets.cfg
fi
echo "{ \"versionCode\": $number }" >version.json
rm -f "$apk"
godot --headless --path . --export-debug Android "$apk" >build/android/build.log 2>&1 || true
[ -s "$apk" ] && ! grep -q '^ERROR' build/android/build.log || { echo "The APK was not built. See build/android/build.log" >&2; exit 1; }
echo "Built: $apk, number $number"
[ "$1" = --send ] || exit 0
gh release create "v$number" "$apk" version.json --repo "$page" --title "Test version $number" --notes "Download the_castle_school.apk, open it and tap Install."
