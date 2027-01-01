# The Castle School: handoff

Written on 2026-12-31, changed on 2027-01-01. Read this first, then [Plan/CONTROL.md](Plan/CONTROL.md) (rules) and
[Plan/STATUS.md](Plan/STATUS.md) (phases). This page is public: no names, emails, phone numbers or keys here.

## Where the game is

- **Android only. There is no PC version.** The PC is used only to build and test.
- Godot 4.8, mobile renderer, 2.5D horror puzzle game. All 11 chapters can be played from start to end.
- Finished lately: logo, app icon, title screen, IM Fell English font, Aran as a 3D doll (13 years old) with all his
  movements, and a test app that offers new versions.
- Last full test run: 54 groups, 7,176 checks, 0 failures. On Windows use `LIMIT=540 JOBS=10 sh tests/run_all.sh`.
- Aran is the only person in the new doll style. The others, the monsters and the rooms still have the old look.

## Next: the game is too slow on a real phone

First real phone test, 2026-12-31: vivo V2355, Snapdragon 4 Gen 2 (SM4450, Adreno 613), 8 GB, Android 16, version 29978613.
Only the title screen and standing still in the first room of Chapter 1 were tested.

| Place | Quality | Pictures a second |
|---|---|---|
| Title screen | medium | 60 |
| First room | medium (chosen by the game) | 14 |
| First room | low | 20 |
| **Goal** | | **at least 30** |

Speed test on the same phone, 2027-01-01, first room, medium, torch on. The graphics chip is the limit: 55.6 of 57.5 ms.

| Turned off | Pictures a second |
|---|---|
| Nothing (three times) | 17.4, 17.4, 17.1 |
| All lights | 42.2 |
| Half the pixels | 29.5 |
| Wall pictures, one plain colour | 22.5 |
| Torch | 22.3 |
| Wall bumps | 18.9 |
| Torch shadow | 18.6 |
| Aran | 18.5 |
| Glow, brightness step, fog, dust, dark corners or touch buttons | 17.4 to 18.7 |

After this, very wide floors and walls were cut into pieces (`GreyBox._cut`), so each has only the lamps near it. **Not
measured on the phone yet.** Next: `sh publish_apk.sh --beside`, install it (ask first), title > Speed test, about one minute.
If it is not enough: wall pictures, the torch, and fewer pixels.
Quality levels are in `scripts/systems/settings.gd` (`quality`, `_apply`); glow is in `scripts/systems/chapter.gd`.

Then, in this order:

1. Brighter rooms on phones. The first room is almost black even with brightness 1.4.
2. Camera a little closer on phones. Aran looks small.
3. Touch buttons: TORCH covers a thing in the first room, THROW touches the subtitle, and the stick preview covers part of
   Back in Settings > Touch buttons.
4. Send that as the next update, and see the update question on the phone.
5. Mr. Kael in the doll style. First show the owner a whole-body picture, build after a yes. Then the other people, the
   monsters, one Chapter 1 room in the final style, and the story scenes chapter by chapter.

## Commands

| Job | Command |
|---|---|
| All tests | `JOBS=8 sh tests/run_all.sh` |
| Build the speed test as a separate app | `sh publish_apk.sh --beside` |
| Build the test APK, send nothing | `sh publish_apk.sh` |
| Build it and offer it to every phone | `sh publish_apk.sh --send` (ask the owner first) |
| Build Aran again | `blender --background --factory-startup --python art_source/character_3d/make_aran.py -- characters/aran.glb art_source/character_3d/aran.blend art_source/character_3d/aran_preview.png`, then `godot --headless --path . --import` twice |

The joint heights at the top of `make_aran.py` must match `scripts/player_model.gd`.

## The update question

- The game reads `version.json` from this repository's newest release and offers the APK if its number is higher. Code:
  `scripts/systems/updates.gd` and `scripts/title_screen.gd`. It works only while the repository is public.
- Pushing code does not reach phones. Only a new release does. Releases so far: 29978612 and 29978613.
- For about a minute after a release, GitHub's "latest" link can still give the old files. The game now opens the exact
  version, but **29978613 does not have this fix**. After the next `--send`, wait until the "latest" APK is the new one
  before trying it.
- **Signing key:** test APKs are signed with the Android debug key of the owner's computer (certificate SHA-256 starts with
  `b62747f5`). An APK from another computer has another key, and phones refuse it as an update. Keep a private copy of
  the key. Never put it in this repository.
  The Windows computer used on 2027-01-01 does **not** have this key, so it can only build the separate speed test app.
- Take this feature out before a shop release. See "Test app with updates" in [Plan/RELEASE.md](Plan/RELEASE.md).

## Working with the owner's phone

- Ask before installing or taking pictures. Take a picture only while the game is the open app: check before and after,
  and delete it unseen if anything else was open.
- Never remove the game before the save is copied and checked. Test builds allow
  `adb exec-out run-as com.example.thecastleschool cat files/story.save`.
- Speed: `adb shell dumpsys SurfaceFlinger --latency '<the game's SurfaceView (BLAST) layer>'`.

## Keep

- Next to the project folder on the owner's computer: `class hunter-backup-2026-12-31` (first Plan folder) and
  `class hunter-phone-save-2026-12-31` (story and settings from the phone).
- The look: dark handmade dolls, cold blue with a small warm light, red scarf. Copy nothing from other games.
- Menus, logo, icon and shop pictures must not give away the ending.

## Not checked yet

- The update question, download and install on a real phone. It was tested only on a PC with a local server.
- Walking, touch buttons, sound and every other chapter on a real phone. Any second phone.
- `run_long.sh` with the new Aran.
- The new Aran sitting, in the boat, in hiding places, and in most story scenes.

## Small known faults

- Settings: "Further from the side" touches its slider.
- The single-colour Android icon is missing.
- The sliding ladder in Chapter 5 has bars but no side poles.
- A little of Aran's knee shows through the shirt when he sits. His hair and scarf ends are smaller than in the picture.
- The voices of Aran and Nila were recorded for age sixteen, and Aran is now 13. The owner has not decided on new ones.
