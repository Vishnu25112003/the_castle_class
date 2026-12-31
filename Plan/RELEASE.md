# The Castle School: release

What is ready, and what only the owner can do. The tasks are in [PLAN.md](PLAN.md), Phase 23.

## The owner decides or does

| What | Why only the owner | Suggestion |
|---|---|---|
| Yes to the computer voices, after listening to them | Only a person can hear if a voice has real feeling. The game may not be released without voices | Listen to every line. Weak lines are made again. Real actors can still replace any line, see [VOICE_ACTORS.md](VOICE_ACTORS.md) |
| Telling the shops about computer-made voices | Some shops ask about it in their forms, and the answer must be true | Say: "The voices are made with a text-to-speech program." Read the rules of each shop just before the release |
| Price | Money | Free first chapter, then one price for the whole game |
| Shops | Accounts in the owner's name | itch.io first, because it is quick. Then Google Play, then Steam |
| Android name of the app, now `com.example.thecastleschool` | It can never change after the first release | `com.<studio name>.thecastleschool` |
| Android signing key | A lost key means no more updates | Make it on the owner's computer, with two copies in two places. Never in Git |
| Age rating forms | A legal answer | Suggested answers are below |
| Privacy policy page | It needs a contact address and a web page | The text is below |
| Title check by law | A search is not a legal check | On 2026-12-28 one web search found no game called "The Castle School" on Steam, itch.io or Google Play. Similar names: Castle Forbidden, The Castle Mystery |

## Google Play rules, read on 2026-12-28

- New personal accounts (made after 13 November 2023) need a closed test: at least 12 testers, for 14 days
  without a break, and then an application. Source: Google Play Console Help, answer 14151465.
- New apps must be made for Android 16 (API level 36) or higher since 31 August 2026.
  Source: Google Play Console Help, answer 11926878.
- Google Play wants an Android App Bundle (`.aab`). Godot makes one with the "Gradle build" option.
- Read these rules again just before the release.

## Store text

Only from Chapters 1 to 3, so nothing important is told.

**Short (under 80 letters):** A boy wakes up alone in a giant dark school. Find out who he is.

**Long:**

> A boy wakes up on the floor of a classroom. The desks are as tall as houses. The door is locked.
> He does not know where he is. He does not know his own name.
>
> The Castle School is a dark puzzle and horror story, seen from the side. Climb giant drawers. Cross a
> corridor that has no end. Walk without a sound in a library where somebody is listening.
>
> - Ten chapters and one long story
> - More than forty puzzles, made from normal school things
> - Horror that comes when it is quiet. Listen: when the sound stops, be ready to jump back
> - No fighting and no blood
> - Settings for less flashing, less motion, more time, large subtitles and your own buttons
>
> Warning: darkness, flashing pictures and sudden screams.

**Words for the search:** horror, puzzle, story, dark, school, castle, side view, single player.

**Pictures:** `art_source/store/`, all from the real game, Chapters 1 to 3.

**Trailer:** not made. It should wait for the voices.

## Suggested answers for the age rating

The shop decides the real rating. It is a horror game, so do not list it as made for children.

| Question | Answer |
|---|---|
| Fear and horror | Yes: monsters, darkness, sudden screams |
| Violence | Monsters jump at a teenage boy and catch him. No blood, no wounds, no weapons |
| A child in danger | Yes, in the story |
| Bad language, sex, drugs, alcohol, gambling | No |
| Talking with other players, sharing a place, buying inside the game, advertising | No |
| Flashing pictures | Yes, with a warning at the first start and a setting |

## Privacy policy (text to check)

> The Castle School does not collect any information about you. It does not need an account and it does not
> use the internet. Your saved story and your settings stay on your own device. When you delete the
> game, they are deleted too. The game asks for one permission on phones: vibration.
>
> Questions: *(address of the owner)*

## Test app with updates (temporary)

The Android test app asks GitHub for a newer version when the title screen opens, like Notespace.

- `sh publish_apk.sh` builds the APK with a new number. `sh publish_apk.sh --send` also puts it on the public page
  `Vishnu25112003/the_castle_class`, under Releases. Phones can read it only while that page is public.
- Always build on the same computer, with the same key. Android refuses an update with another key.
- **Take it out before a shop release.** Google Play does not allow an app that updates itself, and the privacy text
  above says that the game does not use the internet. In `export_presets.cfg`, remove `github_updates` and
  `permissions/internet=true`.

## Order on the release day

0. The test updates are taken out (see above).
1. All boxes of Phases 1 to 22 are ticked by people, not only by the test robot.
2. New number in `project.godot` and in `export_presets.cfg`.
3. `sh tests/run_all.sh` and `sh tests/run_long.sh` (about 10 minutes) pass, and `sh tests/run_build.sh` passes for the Linux and the Windows file.
4. Release builds for Android, Windows and Linux. Check that no plan, story or test file is inside.
5. Install from the test page of each shop, and finish Chapter 1.
6. The owner says yes. Publish. Mark the version in Git.
