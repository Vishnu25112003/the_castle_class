# The Castle School: status

Update this after every work session. Rules are in [CONTROL.md](CONTROL.md), tasks in [PLAN.md](PLAN.md).

| | |
|---|---|
| Last updated | 2027-01-01 |
| Current phase | Phase 22: Full testing by people. Everything a computer can build and test alone is done. Phases 1 to 21 are not closed: they wait for people and a phone |
| Next task | Make the game fast enough on a phone: 14 pictures a second now, at least 30 needed. Everything else is in [HANDOFF.md](../HANDOFF.md) |
| Story document | [The Castle School](story/The%20Castle%20School%20game%20story.md) |
| Test phone | vivo V2355, Android 16, 8 GB |
| Release date | No fixed date. As soon as possible |

## Phases

Use only: not started, in progress, blocked, review, done.

| Phase | Name | Who | Status | Story read before | Story compared after | Finished on |
|---|---|---|---|---|---|---|
| 1 | Story | | in progress | by Claude only | by Claude only | |
| 2 | Project base | | blocked | yes | no | |
| 3 | Player and camera | | review | yes | no | |
| 4 | Story and horror systems | | review | yes | no | |
| 5 | Chapter 1 in grey, locked classroom | | review | yes | yes, by Claude | |
| 6 | Chapter 2 in grey, endless corridor | | review | yes | yes, by Claude | |
| 7 | Chapter 3 in grey, giant library | | review | yes | yes, by Claude | |
| 8 | Chapter 4 in grey, exam hall | | review | yes | yes, by Claude | |
| 9 | Chapter 5 in grey, night playground | | review | yes | yes, by Claude | |
| 10 | Chapter 6 in grey, science lab | | review | yes | yes, by Claude | |
| 11 | Chapter 7 in grey, school hostel | | review | yes | yes, by Claude | |
| 12 | Chapter 8 in grey, principal's tower | | review | yes | yes, by Claude | |
| 13 | Chapter 9 in grey, hidden castle | | review | yes | yes, by Claude | |
| 14 | Chapter 10 in grey, control room | | review | yes | yes, by Claude | |
| 15 | Ending in grey | | review | yes | yes, by Claude | |
| 16 | Look | | in progress | yes | no | |
| 17 | Characters | | in progress | yes | no | |
| 18 | Final art | | in progress | yes | no | |
| 19 | Sound, music and voices | | in progress | yes | no | |
| 20 | Menus and settings | | in progress | yes | no | |
| 21 | Speed and size | | in progress | yes | no | |
| 22 | Full testing | | in progress | no | no | |
| 23 | Release | | blocked | yes | no | |

## Team

One team member does all the areas, in phase order.

| Work area | Name | Main phases |
|---|---|---|
| Game code | | 2 to 15, 21 |
| Level and puzzle building | | 5 to 15 |
| 3D art and animation | | 16 to 18 |
| Sound and music | | 19 |
| Menus | | 20 |
| Testing and release | | 22, 23, and the end of every phase |

## Questions for the owner

A suggested answer is not a decision. Write the real answer in the last column.

| Question | Suggested answer | Needed before | Answer |
|---|---|---|---|
| The story is called The Castle School, and the project Class Hunter. Which is the game's title? | The Castle School fits the story better | Phase 1 | The Castle School |
| Are the scenes spoken by voice actors, or shown as text? | Text first, voices later if there is money | Phase 1 | Changed: real voices are compulsory, subtitles are optional |
| Which languages? | English first | Phase 1 | English |
| What age group? | 12 and older | Phase 1 | Changed: horror comes first. The stores decide the age rating |
| Is there a target release date? | Decide after Chapter 1 is built, when the real speed is known | Phase 5 | No fixed date. Finish as soon as possible |
| Which Android phone is the test phone? | A normal, mid-price phone that a team member has | Phase 2 | The team member decides and writes it here when Phase 2 starts |
| Puzzle 6: what time does the stopped clock show? | 9 o'clock, so two full turns are needed | Phase 6 | 9 o'clock |
| Puzzle 8: can Aran reach the highest red book from the lowest one? The order is lowest, highest, middle | Place the books so he can | Phase 7 | Yes, place the books so he can |
| Puzzle 25: the watch lies on the first tray, but Aran jumps to the second. How does he get it back? | The first tray stops beside the exit, and he takes it there | Phase 10 | The first tray also stops near the exit, and he takes the watch |
| Puzzle 36: all lines say "I will forget", which has no word starting with A, R or N. What do the four special lines say? | Write four slightly different lines with a big A, R, A and N | Phase 12 | I will forget All. I will not Remember. I will never Ask. I will forget my Name |
| If the game becomes too much work, what do we simplify first? | Background art and the number of different objects. Keep all puzzles, scenes, attacks and voices | Phase 1 | |
| Puzzle 7: the torch dies, but the story also says it never runs out. When does it work again? | It comes back on at the end of Scene 4, in the library | Phase 6 | Not answered. The suggestion is built for now, and is easy to change |
| Puzzle 28: Aran climbs down out of the sleeping room, but Puzzles 30 and 31 need beds again. Where are they? | A second, smaller sleeping room downstairs, with the four students' beds and lockers | Phase 11 | The owner was asked and wrote "next". Built as suggested |
| Some Little Lights can be missed, such as under the stage before the ink flood. Can players go back? | Yes, by replaying a chapter from the menu | Phase 5 | Yes, by replaying a chapter from the menu |
| Whose names go into the credits? The game shows only its title, the engine and "Thank you for playing" now | The names or studio name that the owner writes here | Phase 20 | |

## Phase test record

One row each time a phase is closed.

| Phase | Date | Automatic tests | Played on PC | Played on phone | Old chapters still work | Old save opens | Bugs fixed | Git mark | Backup opened |
|---|---|---|---|---|---|---|---|---|---|

## Playtest notes

| Date | Chapter | Player | Where they got stuck | Fixed |
|---|---|---|---|---|

## Blocked

| What | Why | Who can fix it | Since |
|---|---|---|---|
| All phone tests, collected in [PHONE_TEST.md](PHONE_TEST.md) | A test phone is there since 2026-12-31, but the game is too slow on it | Team member | 2026-12-26 |
| Mobile renderer on the building PC | `vulkan-intel` is not installed, so Godot uses OpenGL instead | Team member, needs the password | 2026-12-26 |

## Decisions

| Decision | Date |
|---|---|
| 2.5D story game in Godot | 2026-12-26 |
| Android only, no PC version. The owner decided this. It replaces "Android and PC". The PC is used only to build and test | 2027-01-01 |
| iOS skipped because it needs a Mac and a paid Apple account | 2026-12-26 |
| The owner makes the plan. One team member builds the game | 2026-12-26 |
| Go through all the phases without asking between them. Public release, money and accounts still need the owner | 2026-12-28 |
| Build the next phases one after another without waiting. Tests that need people or a phone are done later, and stay open here | 2026-12-26 |
| Puzzles 6, 8, 25 and 36: gaps filled, see "Owner's additions" in STORY_MAP.md | 2026-12-26 |
| Build the complete game, not a demo | 2026-12-26 |
| The title is The Castle School. The project folder stays `class hunter` | 2026-12-26 |
| There are no voice actors. A free and realistic computer voice is used for now. This changes "real voice actors" in the story's recording rules; the other voice rules stay. Real actors can replace any line later | 2026-12-29 |
| There is no phone now. Phone tests are done later, with [PHONE_TEST.md](PHONE_TEST.md) | 2026-12-29 |
| Real voices are compulsory before release, in English. Subtitles are optional. Text is used only while building in grey | 2026-12-26 |
| Torch clips to the belt. "More time" setting, off by default. Attack 12 breaks a different small lamp | 2026-12-26 |
| New story version added: 30 horror attacks, 8 horror characters, torch, darkness, checkpoints, acting and voices. It replaces the old story | 2026-12-26 |
| The game is horror. Fear comes first, with no blood, as the story says. This replaces "mild fear for all ages" | 2026-12-26 |
| The horror and puzzles must work in Chapter 1 before Chapter 2 starts. No waiting for the owner | 2026-12-26 |
| Players can replay finished chapters to find missed Little Lights | 2026-12-26 |
| OpenGame GUI must be installed, and used before designing any screen | 2026-12-26 |
| Add app start, story mode and loading screen, as written in APP_START.md | 2026-12-26 |
| Test, fix, save and record each phase, then go to the next without waiting. Only publishing waits for the owner | 2026-12-26 |

## Known bugs

| Bug | Phase | How serious | Fixed |
|---|---|---|---|

## Ideas for later

-

## Work record

Newest first.

| Date | What was done | Tested on | Next |
|---|---|---|---|
| 2027-01-01 | **Android only:** the Windows and Linux build settings and the PC tasks are out. **Speed:** new "Speed test" button in test builds (`levels/speed_test.gd`). It turns one thing off at a time and measures it, and never touches the story save. `sh publish_apk.sh --beside` builds it as a separate app. On the phone the lights cost the most, see [HANDOFF.md](../HANDOFF.md). Very wide floors and walls are now drawn in pieces of about 6 m, so that each has only the lamps near it. Chapter 1 had one floor of 94 m and one wall of 76 m | Speed test on the phone before the pieces. With the pieces: all 54 test groups on PC (7,176 checks), and the first room looks the same. **Not measured on the phone yet: nobody knows if the pieces help** | Run the speed test on the phone again |
| 2026-12-30 | Phases 18 and 22, the part a computer can do. **Long tests** (`sh tests/run_long.sh`): the game is closed and opened again at every checkpoint, every attack catches him first and then he escapes, every scene is watched and skipped, calm settings, three complete runs. Fixed: the spider of Attack 22 never came if the lamp stayed open, so the player was stuck; Aran fell through Sam's lift basket in Chapter 10. **Scenes:** faces follow the "Acting" parts, with tears and sweat; near scenes show his face; Scenes 1 and 22 begin very close to his eyes; arms can bend. New test: leaving and returning while the game loads. To check: in Scene 22 he touches the bed and his face, but not the wall, because the wall is too far from the bed. Mr. Kael's reflection in Scene 9 is mostly his glasses, and he is small in Scene 17 | `run_all.sh` and `run_long.sh` passed. New Linux and Windows builds, and the robot finished both, on Linux without picture or sound. Pictures of Scenes 1, 2, 4, 7, 8, 9, 17, 18 and 22 were looked at on PC; the changed faces of the other scenes were not. No new Android build. One failure not explained: Chapter 10, checkpoint 5 did not open in 1 run, and 30 more runs passed. The GitHub backup (now private) was opened as a new copy, and all 11 chapters passed from it. It needs `git lfs install` first, see SETUP.md | The owner plays the game and looks at the scenes |
| 2026-12-30 | Phase 19, second round of voices: 33 lines have a new recording. Aran's first three frightened lines are nearer to his normal voice. The 41 lines made with the small voice model were made again with the large one: 30 new ones are used, and 11 old ones stayed because they fit the person better. New check `sh tests/run_build.sh FILE`: the robot plays all 11 chapters from a finished PC build | All 53 test groups pass. New Android, Linux and Windows builds. The robot finishes the Linux and the Windows build, on Linux, without picture or sound. The words were checked by a listening program; no person has judged the feeling yet | The owner listens to the voices |
| 2026-12-29 | Phase 19, voices: all 147 lines are spoken in the game. 146 with Qwen3-TTS on our own PC (three tries for each line, the best one chosen), and the "Shhh" made from sound. One designed voice for each person, in 18 moods; False Tara and the kind Mr. Kael use the same voices as the real ones; radio noise, a second whisper under Mr. Kael, a deeper Warden. The first 105 lines were made with the large model, the others with the small one, because the PC had too little memory. Fixed: False Tara's scream and "I will remember" had no voice, "Twelve" was cut, and the words of a short line could disappear too early. New page [PHONE_TEST.md](PHONE_TEST.md) | A second program heard the right words in all 146 lines, with small differences in 4 of them ("100", "I'm coming", and "Aran" as "Iran" two times). All 53 test groups passed with the voices; after the last small fixes Chapters 7, 8, 9 and the menus passed again. No person has judged the feeling of the voices yet | The owner listens |
| 2026-12-29 | Phases 20 and 21, checks. Fixed: controller buttons A and B did nothing in the menus, so nobody could start the game with only a controller; with keys or a controller, the choice could move to hidden buttons behind the settings; back did not leave the credits. New test groups `buttons` (real keys, controller, mouse and touch on every page) and `layout` (five shapes of screen) | All 53 test groups pass. All 11 chapters also pass at 30 and at 20 pictures a second. All menu text was read: nothing tells the ending. No real controller or phone was used | People try a real controller and a phone |
| 2026-12-29 | Phase 19, preparation for the voices: `Plan/VOICE_ACTORS.md` (six people for all lines, message to actors, first draft of the permission), one PDF for each actor with directions (`art_source/make_voice_parts.py`), and a tool that checks recordings and puts them into the game (`art_source/add_voices.py`). Corrected: the Teacher on TV is Mr. Kael with his kind voice, not a news reader | All 147 lines are given to one actor, each one time. The tool was tried with made-up sounds, and the game played one of them. **No voice is recorded, and nobody was contacted or paid** | The owner checks and sends the message |
| 2026-12-28 | Phases 17 and 18, leftovers. The 27 memory pictures are new: small stages with the people of the game (`art_source/make_memories.gd` makes them), and each memory has less grey than the one before. Aran writes with his hand (exam, wall of lines, his name in Chapter 10). Broken monsters leave the right things: bones, broken china or grey dust. Real shapes for jars, levers, the main switch, bucket, ink and pen, exam tables and bags | The robot played the whole game in one run: 650 checks, none failed. All 51 test groups pass. Looked at in pictures of the running game. No person has seen them yet | People play with PLAYTEST.md |
| 2026-12-28 | Phase 23, preparation only: `Plan/RELEASE.md` (what the owner must decide, store text, privacy text, suggested age answers, Google Play rules, order on the release day), five draft store pictures from Chapters 1 to 3 in `art_source/store`, release builds for Windows and Linux. **Nothing is published, no account is made and no signing key exists** | No plan, story or test file found inside the builds. The Linux release build starts. The Windows one was not started: there is no Windows computer here | The owner reads RELEASE.md |
| 2026-12-28 | Phase 22, the part a computer can test. A robot stood still for 25 seconds at every one of the 147 checkpoints of the game. Fixed: the Watcher could catch him 2.7 seconds after a restart, also at a big checkpoint; the eye of the tower could catch him during the warning of the spider; the Librarian and the dark began to hunt before he could move. Now nothing hunts him for 2 seconds after a restart, or until he moves. `Plan/PLAYTEST.md` is a sheet for real players | The robot played the whole game in one run, from the first scene to the credits: 652 checks, none failed. All 51 test groups pass. **No person has played it yet, on any device**, so none of the boxes for players and phones is ticked | People play with PLAYTEST.md |
| 2026-12-28 | Phase 21, speed and size, the part that needs no phone. `joiner.gd` makes one shape of the still parts of a monster or person: Chapter 6 went from 431 to 248 drawn pieces at its heaviest place, Chapter 4 from 305 to 197, the ending from 395 to 294. Every monster of the attacks is drawn once in the dark while loading: the three zombies needed 79 ms for their first picture, now 5 ms. Three picture qualities. New debug builds: Android 32 MB, Linux 81 MB, Windows 103 MB, with no plan or story file inside the Android one | All 51 test groups pass. On this PC each chapter loads in about 1 second. Chapters 1, 4, 5, 8, 9 and 10 ran for 30 minutes of game time with nobody playing: memory does not grow. **Not measured on a phone:** frames per second, heat, battery and loading there are unknown | Phase 22 |
| 2026-12-28 | Phase 20, menus: pause menu (continue, last safe place, settings, main menu), settings in six groups, changeable keys and controller buttons, chapter list with the Little Lights of each chapter, credits from the title, touch buttons with size and position, subtitle size and dark box, warning sounds as words, vibration, picture quality. A phone call or another app opens the pause menu; the last checkpoint is always saved already, so nothing is saved in the middle of danger. OpenGame GUI used: Nacre Lock Survey (pause), Hallway Radio Loop (load menu and settings), Archive Camera Route (options). **Fixed an old serious bug: a player who stood still at the start of Chapter 4 was caught again and again without end.** The Watcher never starts by looking at Aran now, and the door is outside his view. Not done: only English exists, so the language button is hidden until there is a second language | All 51 test groups pass, with new checks for pause, settings, chapter list, credits and keys. Pictures of all menus checked on PC. Standing still for 40 seconds at the start of Chapters 1 to 10: not caught. Not tried with a real controller, a real phone, or a real phone call | Phase 21 |
| 2026-12-28 | Phase 19, all sounds and music, without the voices. `art_source/make_sounds.py` makes 67 files: own work, no outside sounds. Every chapter has its surroundings from the story, his steps sound different on stone, wood and sand, and each horror character has one warning and one scream (the attack number decides it). The song of eight notes: slow and wrong near the doll, a few piano notes when the memory number grows, drums and strings in the final fight, calm in Scene 20. The last note is missing everywhere before Scene 20, because the story says it is complete there for the first time. Before an attack the music stops and the surroundings almost stop. Big halls have an echo. Four separate volumes are saved; their sliders come in Phase 20. `Plan/VOICE_LINES.md` lists all 147 spoken lines for the actors, and a recorded file plays by itself when it is put in `audio/voices` | All 51 test groups pass, with new checks for attack sounds, surroundings, silence and volumes. Every clue was measured with only the high sounds a phone speaker can play. **Nobody has listened to the sounds yet:** they were made and checked by numbers only. No voice is recorded: the owner must choose the actors and the cost | Phase 20 |
| 2026-12-28 | Phase 18, final art for Chapters 2 to 10: one shared background layer (`scenery.gd`) with castle arches, shelves of giant books, hundreds of far desks, castle towers, lab pipes and bottles, wallpaper, the dark road and the pillars of the control room. It keeps every place free where a clue is. Real shapes for doors, beds, TVs, radio, mirrors, lamps, fires, jars, buttons and all things Aran carries. No solid part was moved. Not done: memory pictures are still the first simple ones, nobody has acted the scenes for a phone camera, and some small blocks inside puzzles are still plain | Pictures of all chapters checked on PC with OpenGL. All 51 test groups pass (before the last change of the fires and the moon, which was checked with Chapter 5 only). Not seen on a phone | Phase 19 |
| 2026-12-28 | Phase 17, characters: one shared face with moving eyes, eyebrows, eyelids and mouth, that speaks in story scenes; new bodies for Aran and all people; all big monsters and the eight horror characters built new by their outlines (`creatures.gd`); the Scratcher grows with the memory number; Mr. Kael's mouth shakes at the name Arjun; Aran looks behind him in the dark, relaxes near lamps and stands straighter as he remembers. Movements are made in code, not with `AnimationTree`. Fixed: stripes in the walls far from the start of a map (the early depth pass is now off), cracked walls in the clean rooms of the ending, Aran floating over his bed. Not done: a writing movement, the Bone Man falling into loose bones (he breaks into plain pieces), the younger Mr. Kael as a model, and Arjun as a model (both are only in memory pictures) | Pictures of 17 characters and 6 attacks checked on PC with OpenGL. All 51 test groups pass. Not seen on a phone, and no viewer test with the sound off | Phase 18 |
| 2026-12-28 | Phase 16, first part: stone, wood and paint surfaces for the whole game, soft edges, dark blue fog, dust in the light, dark corners, a soft shine, shared school objects in Chapter 1, black shapes near the camera, the castle picture behind the title, and ART_GUIDE.md. Everything is made by our own scripts, with no outside pictures. Aran is lit by his own weak light, because the torch burned his shirt white. Not done: baked light, the limits are only a first guess, lockers and lamps in the shared set, and the last art of Chapter 1 (outside the door, the lunch box, the metal box, the dustbin). OpenGame GUI: Dread Vessel and Forest Crate Crossing (title screens) | Pictures of Chapters 1, 5 and 8 checked on PC with OpenGL. All 51 test groups pass. Not seen on a phone | Finish Chapter 1, then Phase 17 |
| 2026-12-28 | Phase 15 built: the ending in grey, Scenes 18 to 22, the walk home, the picture that closes like an old TV, "The end." and the credits. The ending is a chapter with no name and no tip. Building choices to check: Aran has no torch and no Little Lights in real life; small stops at the lockers, the door and the sun happen by themselves; the sun rises while he walks; Nila says her name three times, as the acting part asks; after the end, Continue Story opens Scene 20 again. Left for the art phases: Tara's bag, the student looking at her hands, sweat, and Aran touching the bed, the wall and his face. OpenGame GUI has no credits screens, so title and message screens were looked at: Dread Vessel, Boxspan Finale, Signal Ruins and Forest Crate Crossing | A robot player walks home in 167 seconds and reaches the title, also when every scene is skipped. He also played all 10 chapters and the ending in one saved run (650 checks). Pictures checked on PC. Not played by a person or on a phone: the horror check, and whether testers guess the secret, are open | Phase 16 |
| 2026-12-28 | The project is on GitHub (github.com/Vishnu25112003/the_castle_class), the first backup outside this computer. The Git history was started again that day, so commits before it are gone. No files are missing. The repository is public, and holds the whole story | All 33 test groups passed on the pushed code | Make the repository private |
| 2026-12-28 | Phase 14 built: Chapter 10 in grey, with Puzzles 41 to 43, Attacks 29 and 30, Scenes 16 and 17 and the small scare. 1300 jars are drawn in two calls. Building choices to check: the chalk cloud moves slowly and Aran walks inside it; the Warden runs exactly where Aran ran; while Aran forgets, a searching light crosses the room and he hides at the jar racks; the noise waves from the first fight are Mr. Kael's attack in Puzzle 43; Sam's wire joins by itself at the top of the lift; Mr. Kael is held for 10 seconds, and 0.6 more for each Little Light. The game goes to the title after Scene 17 until the ending is built | A robot player finishes the chapter with button presses three times in a row, and the last part with 0, 9 and 18 Little Lights. Tested mistakes: waiting until the Librarian has finished, walking without the cloud, and letting the heat come back. All older chapters pass again. Pictures checked on PC. Speed on a phone was not measured. Not played by a person | Phase 15 |
| 2026-12-28 | Phase 13 built: Chapter 9 in grey, with Puzzles 37 to 40, Attacks 25 to 28, Scenes 14 and 15, the turning classroom, the false home, the road of three voices and both lights. Changed for the whole game: an empty place no longer stops Aran from taking a thing beside it. Building choices to check: without the curtain Aran only falls and wakes up beside it; a key that falls on the wide cracks goes back to the ceiling; False Tara's first two answers repeat her words from Scene 15; a falling stone catches Aran, and a light ring shows the place 1.35 seconds before; after the first foot he has 7.5 seconds to reach the door. With "less motion" the room turns in the dark | A robot player finishes the chapter with button presses, three times in a row, and won the road 24 of 24 times. A turn without the curtain, a lost key and eating too long were tested too. All older chapters pass again. Pictures checked on PC. The "less motion" turn was not tested on its own. Not played by a person or on a phone | Phase 14 |
| 2026-12-28 | Phase 12 built: Chapter 8 in grey, with Puzzles 32 to 36, Attacks 21 to 24, Scenes 12 and 13, lightning, the first fight and both lights. Building choices to check: too much noise on the stairs brings Aran back to the start of that floor; the pillars are low, so the lamp must stand on the floor behind one; after Attack 22 the lamp hangs on his back; Mr. Kael stands on three high places. Four short rules on the walls were written by Claude, because the story gives no words: DO NOT SPEAK, DO NOT BE LATE, DO NOT ASK, DO NOT CRY. Mr. Kael talking from many speakers is not built: the story gives no words for it. Scene 13 is one long scene with simple pictures, and is not playable in parts yet | A robot player finishes the chapter with button presses, three times in a row, and won the fight 16 of 16 times. Mistakes on the stairs and with the ice were tested too. All older chapters pass again. Pictures checked on PC. Not played by a person or on a phone | Phase 13 |
| 2026-12-26 | Phase 11 built: Chapter 7 in grey, with Puzzles 27 to 31, Attacks 17 to 20, Scenes 10 and 11, the Warden, the giant beds and both lights. Changed for the whole game: grab now always takes the nearest thing, and the game also saves silently after an escaped attack, so the same scare never comes twice. Building choices to check: the Warden walks behind the beds, he hears but does not see in the washroom, Puzzle 28 uses the same beds as Puzzle 27, and Aran slides down the sheet rope by himself | A robot player finishes the chapter with button presses, three times in a row, and is caught once by the Warden. All older chapters pass again. Pictures checked on PC. Not played by a person or on a phone: "is there enough time to think?" and the horror check are open | Phase 12 |
| 2026-12-26 | Phase 10 built: Chapter 6 in grey, with Puzzles 22 to 26, Attacks 14 to 16, Scene 9, Mr. Kael and both lights. Fixed on the way: the battery, the key or Aran himself could be locked away for ever, the TVs fell down after he was caught, and the second flying tray left too quickly. Building choices to check: both electric doors of Puzzle 22 stand one after the other on the right, with coloured cables, and the exit of Puzzle 24 is the dark checkpoint itself. Attack 16's reflection was not seen in a picture yet | A robot player finishes the chapter with button presses, three times in a row, and is caught once by the eye. Pictures checked on PC. Not played by a person or on a phone: "are both labs readable on a small phone?" and the horror check are open | Answer about the beds, then Phase 11 |
| 2026-12-26 | Phase 9 built: Chapter 5 in grey, with Puzzles 17 to 21, Attacks 11 to 13, Scene 8, the Shadows, the turning swing and both lights. Fixed on the way: a player who pushed the giant swing four times before hanging the lantern could never finish, the Shadows were too dark to see, and the Stone Giant's hand hid Aran. The test robot now checks that a chapter really opened, and waits for loading in real seconds | A robot player finishes the chapter with button presses, three times in a row, also with the swing pushed first, and is caught once by a Shadow. Pictures checked on PC. Not played by a person or on a phone: "do players feel the Shadows were lonely?" and the horror check are open. Left for the art phases: Aran's white breath before Attack 12 is only a sound now, and laughing, tears and the scarf in Scene 8 are simple poses | Phase 10 |
| 2026-12-26 | Phase 8 built: Chapter 4 in grey, with Puzzles 13 to 16, Attacks 8 to 10, Scene 7, the Watcher, the moving chairs and both lights. Fixed on the way: it was hard to see where the Watcher looks, the ink could be seen through, and the angry Watcher was behind the wall | A robot player finishes the chapter with button presses, three times in a row, and is seen once by the Watcher. Pictures checked on PC. Not played by a person or on a phone: "does being seen feel fair?" and the horror check are open | Phase 9 |
| 2026-12-26 | Phase 7 built: Chapter 3 in grey, with Puzzles 8 to 12, Attacks 5 to 7, Scenes 5 and 6, the Librarian, the white face and both lights. Fixed on the way: warning sounds played once never stopped (also in Chapter 2, Scene 3), the first book blocked the lift basket, and the Librarian ignored books thrown far left | A robot player finishes the chapter with button presses, three times in a row, and is caught once by the Librarian. Pictures checked on PC. Not played by a person or on a phone: "does a new player understand her habit?", the horror check and the falling books' speed on a phone are open | Phase 8 |
| 2026-12-26 | Phase 6 built: Chapter 2 in grey, with Puzzles 4 to 7, Attacks 3 and 4, Scenes 3 and 4, the photos and both lights. Fixed on the way: one grab press put Aran back into the locker, mats under his feet were out of reach, he was hidden behind the clock, the timetable was too dark, and chase obstacles could not be seen | A robot player finishes the chapter with button presses, three times in a row, and is caught once by the dark. Pictures checked on PC. Not played by a person or on a phone: "is the chase fair on touch?" and the horror check are open | Phase 7 |
| 2026-12-26 | Phase 5 built: Chapter 1 in grey, all scenes, puzzles, attacks, the small scare and both lights, in story order. Owner asked to go on to each next phase automatically. Found and fixed by the robot player: a missing way up to the chair, the wrong drawer being taken, flat things out of reach | A robot player finishes the chapter with button presses, three times in a row. Pictures checked on PC. Not played by a person: the three friends' test and "is it frightening?" are open | Phase 6 |
| 2026-12-26 | Phase 4 built, asked for by the user before Phases 1 to 3 were closed: saving with a backup, big and silent checkpoints, being caught, attack system, small scares, puzzle base with clues, Little Lights, story scenes, old TV effect, memory number, loading screen, first-time page, title buttons, a simple settings page and a test chapter. "More time" gives 1.6 times longer: this number is a first guess. Sounds are temporary and made by code. OpenGame GUI used: Frostline Rangers and Fold Logic (dialogue), Nacre Lock Survey and Ash Blade (loading), Hallway Radio Loop (settings), Saltwind Passage (menu) | 349 checks pass on PC without a screen (`tests/run_all.sh`), with attack timing at 30 and 60 frames per second. Pictures checked on PC with OpenGL. Not played by a person, and not tested on a phone | Play the test chapter on PC and phone |
| 2026-12-26 | Phase 3 built, asked for by the user before Phases 1 and 2 were closed: movement, jump back, side jump, ledges, ladder, pipe, swing, pushing, carrying, throwing, torch, camera, touch controls and a grey test room. OpenGame GUI used: Dread Vessel (two gameplay screens) and Marshlight Garden (gameplay). The game skills in SETUP.md are not installed and were not used | 92 movement checks and the base checks pass on PC without a screen. Pictures checked on PC with OpenGL. Not played by a person, and not tested on a phone or with a real controller | Play the test room on PC and phone |
| 2026-12-26 | Phase 2 built: Git with LFS, Godot 4.8 project, input, layers, app start, tests, and debug builds for Android, Windows and Linux. No story or plan file is inside the builds. OpenGame GUI used: Dread Vessel, Saltwind Passage and Hallway Radio Loop (title screens) | Start screens on PC. The Linux build starts without errors. The Windows and Android builds were not opened | Phone, graphics driver, backup |
| 2026-12-26 | Phase 1: Claude read the whole story and compared it with `STORY_MAP.md` and the chapter phases in `PLAN.md`. Counts, order, attacks, darkness and Little Lights match. Corrected when Tara, Nila, Ravi, Leela, Sam, Arjun and Mother first appear, and two missing speaker names in Phase 4. Added three questions for the owner | Documents only | Team member reads the story, watches the video and writes their name. Owner answers the new Phase 1 question |
| 2026-12-26 | New story version added. Plan, story map, rules and app start rewritten to match. Old story kept as a backup | Links and counts checked | Team member reads the new story |
| 2026-12-26 | Story added and read. Plan, control, status, setup and story map written | Nothing to test yet | Owner answers the Phase 1 questions |
