# The Castle School: full game plan

A single-player 2.5D **horror** story game. A boy wakes in a dark castle that looks like a school, with no
memory. He solves its puzzles, escapes sudden horror attacks, recovers his memory and beats the enemy who locked him inside.

| | |
|---|---|
| Story | [The Castle School](story/The%20Castle%20School%20game%20story.md) |
| Type | Horror with puzzles, hiding, chases and sudden attacks. No weapons and no blood |
| Size | 10 chapters and an ending, 43 puzzles, 22 scenes, 30 horror attacks, 10 small scares, about 6 hours 35 minutes |
| Look | About 80% dark. Aran carries a small weak torch |
| Engine | Godot 4.8, GDScript |
| 3D models and animation | Blender 5.3.1 |
| Platforms | Android and PC (Windows, Linux) |
| iOS | Skipped. It needs a Mac and a paid Apple developer account |
| Owner | Makes the plan, answers questions and approves the release. Does not build |
| Team | One person. Builds, tests and releases the game, with Claude Code |
| Target | The complete game, not a demo |

**Files**

- [CONTROL.md](CONTROL.md): the rules. Read first
- [STATUS.md](STATUS.md): where the project stands, and open questions
- [APP_START.md](APP_START.md): app start, story mode and loading screen details
- [STORY_MAP.md](STORY_MAP.md): index of people, monsters, reusable parts and Little Lights
- [SETUP.md](SETUP.md): applications, connections and skills

## The phases

| Phase | Name | Result |
|---|---|---|
| 1 | Story | Story understood and open questions answered |
| 2 | Project base | An empty game that runs on PC and phone |
| 3 | Player and camera | Aran moves, jumps back and uses his torch in a grey room |
| 4 | Story and horror systems | Memory effect, checkpoints, scenes and horror attacks work |
| 5 to 14 | Chapters 1 to 10 in grey | Each chapter playable with plain blocks |
| 15 | Ending in grey | The whole story playable from start to end |
| 16 | Look | Chapter 1 at final quality, which sets the standard |
| 17 | Characters | All final people, monsters and horror characters, with real faces |
| 18 | Final art | Every other chapter at final quality |
| 19 | Sound, music and voices | Complete sound with real voices |
| 20 | Menus and settings | Menus, touch controls, accessibility |
| 21 | Speed and size | Smooth on the test phone |
| 22 | Full testing | No serious bugs |
| 23 | Release | Published on Android and PC |

**Why grey first:** the story document asks for it, and changing a grey room takes far less work
than changing a finished one. Building Chapter 1 first is a private check that the horror and puzzles work.
It is not a demo release.

**Every phase follows the same rule:** read the story first, build, compare with the story, test, fix, save, then go on.
**Every screen follows one more rule:** look at OpenGame GUI references before designing it.

---

## Phase 1: Story

**Goal:** understand the whole story before building.
**Skills:** `game-docs`, `level-design`

- [ ] **Story check before:** the team member reads the whole story document
- [x] Put the story document in the `story` folder
- [x] Create `STORY_MAP.md` from it
- [ ] Watch at least 20 minutes of a Little Nightmares gameplay video on YouTube, in any browser, and write notes on the 7 points in "For the team: do this before building"
- [ ] Compare the notes with "Darkness and light". If they do not match, ask the owner before changing the plan
- [ ] Read `STORY_MAP.md` and correct anything that is wrong
- [x] Owner answers the Phase 1 questions in STATUS.md
- [ ] Team member writes their name in STATUS.md
- [x] Write the answers that fill story gaps into "Owner's additions" in `STORY_MAP.md`
- [x] Decide the type: horror. Fear comes first, with no blood, as the story document says
- [ ] Decide what to simplify first if the game becomes too much work for the team

**Done when**

- [x] Every question marked "Phase 1" in STATUS.md has an answer
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 2: Project base

**Goal:** an empty game that runs on PC and phone.
**Skills:** `router`, `godot-nodes-scenes`, `godot-gdscript`, `input-systems`, `godot-export`

- [x] **Story check before:** read "How the game looks and feels", "Darkness and light" and "Rules of the game"
- [ ] Finish every item in SETUP.md
- [ ] Team member chooses the Android test phone, and writes its name in STATUS.md
- [ ] Start Git with Git LFS, and keep a backup outside this computer
- [x] Create the Godot project in the main `class hunter` folder, beside `Plan`, with the Mobile renderer, so PC and phone look alike
- [x] Create folders: `scenes`, `scripts`, `characters`, `levels`, `props`, `audio`, `ui`, `shaders`, `tests`
- [x] Keep Blender source files in `art_source`, outside the Godot import
- [x] Exclude the story and plan files from every export, to protect the secret
- [x] Input actions for move, run, crouch, jump, jump back, torch, grab, throw and pause, on keyboard, controller and touch
- [x] Collision layers: world, player, monster, movable, hiding place, light, trigger
- [x] One automatic test that runs from the command line
- [x] **App start:** black splash with a temporary logo, then an empty title screen
- [x] Create `CREDITS.md` for outside assets and licences
- [x] Export a test build for Android, Windows and Linux

**Done when**

- [ ] The empty game opens on the PC and on the real test phone
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 3: Player and camera

**Goal:** Aran already feels good to control in a grey room.
**Skills:** `godot-physics`, `physics-tuning`, `platformer`, `camera-systems`, `game-feel`

- [x] **Story check before:** read "Aran", "Darkness and light", "What Aran can do" and "How a horror attack works"
- [x] **OpenGame GUI check:** search `opengame-gui` for touch controls and in-game HUD, before designing
- [x] Grey test room with giant furniture, steps, gaps and depth
- [x] `CharacterBody3D` with left and right movement, plus a little depth
- [x] Walk, run, crouch and jump, with forgiving jump timing
- [x] Climb ledges, ladders, pipes and ropes
- [x] Push and pull heavy objects
- [x] Carry, put down and throw. Heavy objects make him slower and stop high jumps
- [x] Hang and swing, using his weight
- [x] **Jump back:** one button, two steps back at once, with a side jump too. It works while walking, crouching and carrying
- [x] Jump back never sends Aran over an edge unfairly
- [x] **Torch:** in his hand, or clipped to his belt and still shining when he needs both hands. Weak light for three steps around him, on and off button, sometimes shakes and goes out for a moment
- [x] Test room in full darkness: Aran, the floor ahead and hole edges are always visible
- [x] Switch single abilities off and on, needed for Puzzle 42
- [x] Side camera that follows smoothly, with room areas that change its distance and angle
- [x] Walls in front of the camera never hide Aran
- [x] Simple touch controls for phone tests, with a large jump-back button that the thumb always reaches

**Done when**

- [ ] The room is comfortable to cross with keyboard, controller and touch
- [ ] Jump back starts at once on the phone, with no delay the player can feel
- [ ] Judging depth is easy. If not, limit depth movement
- [ ] Aran moves like a thin, clever boy, not a strong hero
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 4: Story and horror systems

**Goal:** the parts every chapter needs.
**Skills:** `save-systems`, `dialogue-systems`, `godot-shaders`, `godot-signals-groups`, `godot-resources`

- [x] **Story check before:** read "The horror characters", "Rules of the game", "How the characters show feelings" and Scenes 1 and 2
- [x] **OpenGame GUI check:** search `opengame-gui` for HUD, dialogue and subtitles, before designing
- [x] Old TV effect: shaking, grey dots, and a picture that gets clearer each time
- [x] Reduced flashing version of the TV effect, built now and not later
- [x] Memory number in the corner, which can rise and fall
- [x] Scene player: talking, small subtitles that can be turned off, skip, and scenes where the player can still walk
- [x] Scene camera: moves slowly to the face without a cut, and moves back at the end
- [x] Speaker names that change: "Boy" to "Aran", "Voice" to "Mr. Kael", "Girl" to "Tara", and "Woman" to "Mother"
- [x] All text in translation files from the start
- [x] Caught: scream, TV noise, dark, then the last checkpoint. No blood
- [x] **Big checkpoint** after every puzzle: slow fade, 2 to 3 seconds of dark, one heartbeat, then the next place. Load the next place during the dark
- [x] **Silent checkpoint** just before every horror attack, with no sign on screen
- [x] Automatic saving, with the previous save kept as a backup
- [x] Clue after 5 minutes without progress
- [x] Little Lights that follow Aran and are saved
- [x] Puzzle base: start, solved, reset and saved states
- [x] **Horror attack system:** one shared part for all 30 attacks, with settings for character, warning, direction, reaction time and ending
- [x] Attack order: calm, warning, scream, half the screen filled, jump back or be caught, then it leaves
- [x] Reaction time: 1.5 seconds in Chapters 1 to 5, 1.2 in 6 and 7, 1 second in 8 to 10
- [x] "More time" setting for attacks, off by default
- [x] All music stops before an attack
- [x] Special attack forms: two jumps in a row, sideways jump, and an edge behind Aran
- [x] **Small scare system:** events that never hurt Aran
- [x] Aran after an attack: fast breath and shaking hands for ten seconds
- [x] Test attack in a grey room, using a plain block with a white face
- [x] **App start:** full order from `APP_START.md` with plain art: splash, loading, first-time page, title screen
- [x] **Story mode:** Start Story, Continue Story and New Story, connected to saving
- [x] **Loading screen:** background loading with real progress, chapter name and help line
- [x] **Loading screen:** failure page with Try again and Main menu
- [x] Automatic tests for story mode buttons, failed loading and repeated taps

**Done when**

- [x] A small test scene plays from start to end with subtitles
- [ ] Closing and reopening the game continues at the checkpoint
- [ ] App start and loading screen: run the test list in `APP_START.md`, using a small test chapter
- [ ] The test attack can be escaped and failed on PC and phone, and the reaction time is exact at 30 and 60 frames per second
- [ ] Being caught never loses more than one puzzle
- [x] Automatic tests cover saving, a damaged save, puzzle reset, both checkpoints and attack timing
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 5: Chapter 1 in grey, locked classroom

**Goal:** prove that the horror and puzzles work, about 25 minutes.
**Skills:** `level-design`, `puzzle`, `game-feel`, `godot-gdscript-headless-testing`, `godot-physics`

- [x] **Story check before:** read Chapter 1 completely
- [x] Build the rooms with plain blocks at giant size
- [x] Add a big checkpoint after every puzzle, a silent checkpoint before every attack, and the 5-minute clues
- [x] Light test: 85% dark, one or two real lights in each room, as written in the chapter's "Light" part
- [x] Place the two Little Lights: school bag, dustbin
- [x] Add temporary sounds where a puzzle depends on hearing

**New parts to build**

- [x] Moonlight beam that reflects from a shiny object
- [x] Lock with number wheels
- [x] Blind string that reacts to weight

**Puzzles**

- [x] Puzzle 1, Climb to the window: book, chair, desk, jump to the string
- [x] Puzzle 2, The moonlight code: turn the lid, find the shapes, set 3, 4, 5
- [x] Puzzle 3, The door too high: drawer stairs, tipping cupboard, swing on the key

**Horror attacks**

- [x] Attack 1, Scratcher, The Scratcher in the cupboard: slow time and "JUMP BACK!" on screen, this one time only
- [x] Attack 2, Hands, The hands at the door: five arms from the wall

**Small scare**

- [x] Chalk writes “SIT DOWN” on the blackboard by itself. It never hurts Aran

**Scenes**

- [x] Scene 1, Waking up: the player walks for most of it, and finds the torch
- [x] Scene 2, The broken watch: Memory 0.5%
- [x] Start Story goes through the loading screen into Scene 1, with TV noise heard here for the first time

**Done when**

- [x] Everything happens in the order written in `STORY_MAP.md`
- [ ] Every attack can be escaped by a new player who notices the warning, and none feels like a repeat
- [ ] **Horror check:** alone in a giant dark room, then the Scratcher's first attack changes everything
- [ ] Three friends played it, and where they got stuck is written in STATUS.md
- [ ] Testers felt alone and uneasy. If not, improve darkness, sound and timing before Chapter 2
- [x] The chapter can be finished three times in a row without a serious bug
- [ ] No puzzle can become impossible to finish
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 6: Chapter 2 in grey, endless corridor

**Goal:** the first danger, about 30 minutes.
**Skills:** `level-design`, `puzzle`, `game-feel`, `godot-gdscript-headless-testing`, `game-ai`, `camera-systems`

- [x] **Story check before:** read Chapter 2 completely
- [x] Build the rooms with plain blocks at giant size
- [x] Add a big checkpoint after every puzzle, a silent checkpoint before every attack, and the 5-minute clues
- [x] Light test: 80% dark, one or two real lights in each room, as written in the chapter's "Light" part
- [x] Add this chapter to the loading screen, story mode and chapter list, then test loading from the chapter before it
- [x] Place the two Little Lights: last locker, behind the huge clock
- [x] Add temporary sounds where a puzzle depends on hearing

**New parts to build**

- [x] Bell that swaps doors
- [x] Watch that ticks near the right door
- [x] Noise meter for the floor, and quiet mats
- [x] Lockers to hide in. A hiding locker is always safe, and looks different from the zombie's locker
- [x] The giant shoes, never showing the person

**Puzzles**

- [x] Puzzle 4, The ticking door: three rounds, each faster
- [x] Puzzle 5, The noisy floor: two mats, three noises bring the shoes
- [x] Puzzle 6, The late clock: walk the long hand from 9 to 11 o'clock
- [x] Puzzle 7, Run from the dark: the torch dies, trolley, bell rope, new door

**Horror attacks**

- [x] Attack 3, Zombies, The zombie in the locker: a mop falls first, then the zombie
- [x] Attack 4, Spider, The spider above the lamp: thread on the shoulder, drops from above

**Small scare**

- [x] All the scratched faces in the photos turn to look at Aran. It never hurts Aran

**Scenes**

- [x] Scene 3, The voice
- [x] Scene 4, A sunny day: Memory 2%

**Done when**

- [x] Everything happens in the order written in `STORY_MAP.md`
- [ ] Every attack can be escaped by a new player who notices the warning, and none feels like a repeat
- [ ] **Horror check:** shoes that are heard but never explained, a voice with no body, and the dark closing in
- [x] The ticking also has a visible sign, for players who cannot hear it
- [ ] The chase is fair on touch controls
- [x] The chapter can be finished three times in a row without a serious bug
- [ ] No puzzle can become impossible to finish
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 7: Chapter 3 in grey, giant library

**Goal:** the first full monster, about 40 minutes.
**Skills:** `level-design`, `puzzle`, `game-feel`, `godot-gdscript-headless-testing`, `game-ai`, `godot-animation`

- [x] **Story check before:** read Chapter 3 completely
- [x] Build the rooms with plain blocks at giant size
- [x] Add a big checkpoint after every puzzle, a silent checkpoint before every attack, and the 5-minute clues
- [x] Light test: 80% dark, one or two real lights in each room, as written in the chapter's "Light" part
- [x] Add this chapter to the loading screen, story mode and chapter list, then test loading from the chapter before it
- [x] Place the two Little Lights: open book, under the Librarian's chair
- [x] Add temporary sounds where a puzzle depends on hearing

**New parts to build**

- [x] Shared monster base: notice, search, chase, catch, return
- [x] Librarian: hears quick steps, always puts books back
- [x] Balance lift that compares weights
- [x] Rolling ladder

**Puzzles**

- [x] Puzzle 8, Red book, blue book: lowest, highest, middle
- [x] Puzzle 9, Drop and run: 15 seconds of distraction
- [x] Puzzle 10, The story of a tree: seed, plant, tree, fruit
- [x] Puzzle 11, The book lift: three small books
- [x] Puzzle 12, Falling shelves: chase, then hundreds of tiny books

**Horror attacks**

- [x] Attack 5, Hands, The hands between the books: ten arms, with an edge behind Aran
- [x] Attack 6, Spider, The spider in the paper snow: comes from the side, not above
- [x] Attack 7, Scratcher, The Scratcher on the rope: climbs the rope, falls with the basket

**Small scare**

- [x] A white face looks through a gap in the books, and then it is gone. It never hurts Aran

**Scenes**

- [x] Scene 5, The Librarian: teaches her habit
- [x] Scene 6, The girl with no voice: Memory 10%

**Done when**

- [x] Everything happens in the order written in `STORY_MAP.md`
- [ ] Every attack can be escaped by a new player who notices the warning, and none feels like a repeat
- [ ] **Horror check:** the Librarian is close and listening. Every sound the player makes feels dangerous
- [ ] A new player understands the Librarian's habit without being told
- [ ] The falling books use a cheap effect that a phone can handle
- [x] The chapter can be finished three times in a row without a serious bug
- [ ] No puzzle can become impossible to finish
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 8: Chapter 4 in grey, exam hall

**Goal:** timing and hiding, about 40 minutes.
**Skills:** `level-design`, `puzzle`, `game-feel`, `godot-gdscript-headless-testing`, `game-ai`, `physics-tuning`

- [x] **Story check before:** read Chapter 4 completely
- [x] Build the rooms with plain blocks at giant size
- [x] Add a big checkpoint after every puzzle, a silent checkpoint before every attack, and the 5-minute clues
- [x] Light test: 75% dark, one or two real lights in each room, as written in the chapter's "Light" part
- [x] Add this chapter to the loading screen, story mode and chapter list, then test loading from the chapter before it
- [x] Place the two Little Lights: empty ink bottle, under the teacher's stage
- [x] Add temporary sounds where a puzzle depends on hearing

**New parts to build**

- [x] Watcher: left, centre, right, centre, moving on every fourth tick
- [x] The Watcher sees the torch, so Aran must turn it off
- [x] Early-turn warning click, with a visible sign
- [x] Heavy-object chairs
- [x] Rising ink and a floating box
- [x] Chalk cloud that blocks sight for five seconds

**Puzzles**

- [x] Puzzle 13, The Watcher's eye: desk to desk, moving cover
- [x] Puzzle 14, The exam with one question: write nothing, join the map, row 4 desk 2
- [x] Puzzle 15, Who is present?: two bags and Aran, three calls
- [x] Puzzle 16, The ink flood: three bottles, boat, three chalk clouds

**Horror attacks**

- [x] Attack 8, Broken Doll, The student who sits still: jump back while staying hidden from the Watcher
- [x] Attack 9, Zombies, The zombies under the floor: three seconds of nothing, then three zombies
- [x] Attack 10, Ghost Girl, The Ghost Girl in the window: fourth window, on the narrow path

**Small scare**

- [x] All the empty chairs move back together, as if a class stood up. It never hurts Aran

**Scenes**

- [x] Scene 7, The boy shouts back: memory stays at 10%

**Done when**

- [x] Everything happens in the order written in `STORY_MAP.md`
- [ ] Every attack can be escaped by a new player who notices the warning, and none feels like a repeat
- [ ] **Horror check:** the feeling of being watched, with only the ticking to trust
- [ ] Being seen always feels fair
- [x] The ink is a simple rising surface, not a real liquid simulation
- [x] The chapter can be finished three times in a row without a serious bug
- [ ] No puzzle can become impossible to finish
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 9: Chapter 5 in grey, night playground

**Goal:** light against Shadows, then friendship, about 40 minutes.
**Skills:** `level-design`, `puzzle`, `game-feel`, `godot-gdscript-headless-testing`, `game-ai`, `godot-shaders`

- [x] **Story check before:** read Chapter 5 completely
- [x] Build the rooms with plain blocks at giant size
- [x] Add a big checkpoint after every puzzle, a silent checkpoint before every attack, and the 5-minute clues
- [x] Light test: 75% dark, one or two real lights in each room, as written in the chapter's "Light" part
- [x] Add this chapter to the loading screen, story mode and chapter list, then test loading from the chapter before it
- [x] Place the two Little Lights: top of the slide, small shadow's gift
- [x] Add temporary sounds where a puzzle depends on hearing

**New parts to build**

- [x] Shadows that cannot enter light circles. The small torch does not stop them
- [x] Lamps that turn, and mirrors on wheels
- [x] Lantern with 60 seconds of light, and fire bowls
- [x] Swing that gains height
- [x] Copy-my-jumps game

**Puzzles**

- [x] Puzzle 17, The first lamp: joined circles of light
- [x] Puzzle 18, The mirror road: start near the lamp, finish near the bridge
- [x] Puzzle 19, The giant swing: lantern and four good pushes
- [x] Puzzle 20, Play with us: rounds of three, four and five jumps
- [x] Puzzle 21, Repair the radio: battery, wire, speaker, antenna

**Horror attacks**

- [x] Attack 11, Stone Giant, The Stone Giant's hand: giant hand hits the sand
- [x] Attack 12, Ghost Girl, The Ghost Girl in the mirror: reflection takes one extra step. A different small lamp breaks, and the strong lamp keeps lighting the bridge
- [x] Attack 13, Scratcher, The Scratcher behind you: comes from behind, small shadow points

**Small scare**

- [x] One swing moves, stops suddenly and turns toward Aran. It never hurts Aran

**Scenes**

- [x] Scene 8, The sister: Memory 25%

**Done when**

- [x] Everything happens in the order written in `STORY_MAP.md`
- [ ] Every attack can be escaped by a new player who notices the warning, and none feels like a repeat
- [ ] **Horror check:** laughing children who are not there, and shadows that pull Aran into the ground
- [x] Light safety uses game rules, not measured screen brightness, so it is the same at every quality setting
- [ ] Players feel that the Shadows were lonely
- [x] The chapter can be finished three times in a row without a serious bug
- [ ] No puzzle can become impossible to finish
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 10: Chapter 6 in grey, science lab

**Goal:** two joined rooms, about 50 minutes.
**Skills:** `level-design`, `puzzle`, `game-feel`, `godot-gdscript-headless-testing`, `camera-systems`

- [x] **Story check before:** read Chapter 6 completely
- [x] Build the rooms with plain blocks at giant size
- [x] Add a big checkpoint after every puzzle, a silent checkpoint before every attack, and the 5-minute clues
- [x] Light test: 70% dark, one or two real lights in each room, as written in the chapter's "Light" part
- [x] Add this chapter to the loading screen, story mode and chapter list, then test loading from the chapter before it
- [x] Place the two Little Lights: frozen in the ice, behind the last TV
- [x] Add temporary sounds where a puzzle depends on hearing

**New parts to build**

- [x] Split view that shows both labs
- [x] Link that lets one lab change the other
- [x] Heat machine with freezing and melting
- [x] Moving magnets and metal trays
- [x] TVs that can be carried and joined

**Puzzles**

- [x] Puzzle 22, One battery, two doors: chair in the door
- [x] Puzzle 23, Green and orange: share the yellow
- [x] Puzzle 24, Hot room, cold room: ice steps, key, melted lid
- [x] Puzzle 25, The flying tray: change trays in the middle, then take the watch from the first tray at the exit
- [x] Puzzle 26, Six TVs: classroom, clapping, watch, stairs, dark machine, bright machine

**Horror attacks**

- [x] Attack 14, Zombies, The zombie in the tank: third tank breaks
- [x] Attack 15, Bone Man, The Bone Man copies you: copies steps, jumps through the missing glass
- [x] Attack 16, Ghost Girl, The Ghost Girl in the dark TV: reflection in the switched-off TV

**Small scare**

- [x] A hand hits the glass wall from the other side. It never hurts Aran

**Scenes**

- [x] Scene 9, My name is Aran: Memory 50%, names change on screen, Mr. Kael seen for the first time

**Done when**

- [x] Everything happens in the order written in `STORY_MAP.md`
- [ ] Every attack can be escaped by a new player who notices the warning, and none feels like a repeat
- [ ] **Horror check:** Mr. Kael was behind the glass the whole time. Give small signs that players may notice
- [ ] Both labs are readable on a small phone
- [x] The watch cannot be lost in Puzzle 25
- [x] Green and orange can be told apart without seeing colour
- [x] The chapter can be finished three times in a row without a serious bug
- [ ] No puzzle can become impossible to finish
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 11: Chapter 7 in grey, school hostel

**Goal:** a monster hunts during the puzzles, about 40 minutes.
**Skills:** `level-design`, `puzzle`, `game-feel`, `godot-gdscript-headless-testing`, `game-ai`, `godot-animation`

- [x] **Story check before:** read Chapter 7 completely
- [x] Build the rooms with plain blocks at giant size
- [x] Add a big checkpoint after every puzzle, a silent checkpoint before every attack, and the 5-minute clues
- [x] Light test: 90% dark, one or two real lights in each room, as written in the chapter's "Light" part
- [x] Add this chapter to the loading screen, story mode and chapter list, then test loading from the chapter before it
- [x] Place the two Little Lights: inside a pillow, Sam's locker
- [x] Add temporary sounds where a puzzle depends on hearing

**New parts to build**

- [x] Warden: counts, searches, lifts beds, hears steps
- [x] Beds that can be empty, filled or uncovered
- [x] Rope made from sheets
- [x] Steam that shows writing
- [x] Shoelaces that can be tied

**Puzzles**

- [x] Puzzle 27, Twelve in bed: four pillows and Aran
- [x] Puzzle 28, The sheet rope: swap three curtains for three sheets
- [x] Puzzle 29, Names in the steam: NILA
- [x] Puzzle 30, Four lockers: Nila, Ravi, Leela, Sam
- [x] Puzzle 31, Tie his shoes

**Horror attacks**

- [x] Attack 17, Broken Doll, The doll in the thirteenth bed: count the beds to thirteen
- [x] Attack 18, Zombies, The zombies in the clothes: an empty uniform is the distraction
- [x] Attack 19, Ghost Girl, Behind the steam: "BEHIND YOU" on the mirror
- [x] Attack 20, Scratcher, The Scratcher in the fifth locker: its noise starts the Warden chase

**Small scare**

- [x] A sleeping child sits up, points behind Aran and lies down again. It never hurts Aran

**Scenes**

- [x] Scene 10, The shoes: the player recognises the sound from Chapter 2
- [x] Scene 11, Nila forgets: Memory 60%

**Done when**

- [x] Everything happens in the order written in `STORY_MAP.md`
- [ ] Every attack can be escaped by a new player who notices the warning, and none feels like a repeat
- [ ] **Horror check:** counting in the dark, faceless children, and lying still while the Warden looks
- [ ] The Warden is frightening, but gives enough time to think
- [x] Shoelaces and sheets use animation, not real cloth simulation
- [x] The chapter can be finished three times in a row without a serious bug
- [ ] No puzzle can become impossible to finish
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 12: Chapter 8 in grey, principal's tower

**Goal:** join old ideas, first fight, full truth, about 50 minutes.
**Skills:** `level-design`, `puzzle`, `game-feel`, `godot-gdscript-headless-testing`, `game-ai`, `godot-animation`

- [x] **Story check before:** read Chapter 8 completely
- [x] Build the rooms with plain blocks at giant size
- [x] Add a big checkpoint after every puzzle, a silent checkpoint before every attack, and the 5-minute clues
- [x] Light test: 85% dark, one or two real lights in each room, as written in the chapter's "Light" part
- [x] Add this chapter to the loading screen, story mode and chapter list, then test loading from the chapter before it
- [x] Place the two Little Lights: behind the third mirror, under the wet cloth bucket
- [x] Add temporary sounds where a puzzle depends on hearing

**New parts to build**

- [x] Tower stairs with four floors
- [x] Lamp that opens and closes
- [x] Mr. Kael: noise waves, false copies, darkness
- [x] Waves that mirrors send back
- [x] Wall of one hundred lines that can be cleaned

**Puzzles**

- [x] Puzzle 32, The moving stairs: mats, bell and watch
- [x] Puzzle 33, Light and eye: dark for the eye, light for Shadows
- [x] Puzzle 34, The melting lift: ice last, 40 seconds
- [x] Puzzle 35, First fight with Mr. Kael: three mirrors
- [x] Puzzle 36, The wall of lines: All, Remember, Ask, Name

**Horror attacks**

- [x] Attack 21, Scratcher, The Scratcher jumps two times: two jumps in a row
- [x] Attack 22, Spider, The spider and the lamp: there when the lamp opens
- [x] Attack 23, Stone Giant, The Stone Giant opens the lift: jump back out of the lift, which is crushed
- [x] Attack 24, Hands, The wall does not let go: more than twenty hands from the floor

**Small scare**

- [x] Lightning shows the beast on the window. The next flash shows nothing. It never hurts Aran

**Scenes**

- [x] Scene 12, You helped me: Memory 70%
- [x] Scene 13, The full memory: Memory 100%, seven parts in 5 minutes, including the hidden pieces and the second chair

**Done when**

- [x] Everything happens in the order written in `STORY_MAP.md`
- [ ] Every attack can be escaped by a new player who notices the warning, and none feels like a repeat
- [ ] **Horror check:** Mr. Kael himself: false copies, then a fight in darkness with only the watch to hear
- [x] The fight is won by thinking, with no weapon
- [ ] Scene 13 holds attention for 5 minutes, or parts of it are playable
- [x] The chapter can be finished three times in a row without a serious bug
- [ ] No puzzle can become impossible to finish
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 13: Chapter 9 in grey, hidden castle

**Goal:** understand Mr. Kael and refuse the false home, about 45 minutes.
**Skills:** `level-design`, `puzzle`, `game-feel`, `godot-gdscript-headless-testing`, `dialogue-systems`, `godot-physics`

- [x] **Story check before:** read Chapter 9 completely
- [x] Build the rooms with plain blocks at giant size
- [x] Add a big checkpoint after every puzzle, a silent checkpoint before every attack, and the 5-minute clues
- [x] Light test: 80% dark, one or two real lights in each room, as written in the chapter's "Light" part
- [x] Add this chapter to the loading screen, story mode and chapter list, then test loading from the chapter before it
- [x] Place the two Little Lights: toy train, kitchen cupboard
- [x] Add temporary sounds where a puzzle depends on hearing

**New parts to build**

- [x] Room that turns upside down, with safe object movement
- [x] 60-second sand clock
- [x] Home walls that become grey dots
- [x] Memory number that falls while eating

**Puzzles**

- [x] Puzzle 37, Arjun's room: six toys, three wheels
- [x] Puzzle 38, The upside-down classroom: four turns
- [x] Puzzle 39, Five mistakes: the last is heard
- [x] Puzzle 40, Three voices: three rounds

**Horror attacks**

- [x] Attack 25, Broken Doll, The doll under the bed: after the sad scene, ball rolls out
- [x] Attack 26, Scratcher, The Scratcher and the old cupboard: the cupboard is empty, it comes from the desk
- [x] Attack 27, Broken Doll, That is not Tara: False Tara breaks open, the doll ends here
- [x] Attack 28, Stone Giant, The giant's foot: stone foot, then run to the door

**Small scare**

- [x] A ball rolls out from under the bed by itself. It never hurts Aran

**Scenes**

- [x] Scene 14, A father
- [x] Scene 15, The false home

**Done when**

- [x] Everything happens in the order written in `STORY_MAP.md`
- [ ] Every attack can be escaped by a new player who notices the warning, and none feels like a repeat
- [ ] **Horror check:** the false home is warm but wrong. Fear without any monster
- [ ] The room turn does not make players feel sick, and has a reduced-motion version
- [x] Voice clues also appear in the subtitles, including the radio noise
- [ ] An object in the wrong place can always be recovered
- [x] The chapter can be finished three times in a row without a serious bug
- [ ] No puzzle can become impossible to finish
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 14: Chapter 10 in grey, control room

**Goal:** the final fight in three parts, about 35 minutes.
**Skills:** `level-design`, `puzzle`, `game-feel`, `godot-gdscript-headless-testing`, `game-ai`, `godot-animation`, `performance-optimization`

- [x] **Story check before:** read Chapter 10 completely
- [x] Build the rooms with plain blocks at giant size
- [x] Add a big checkpoint after every puzzle, a silent checkpoint before every attack, and the 5-minute clues
- [x] Light test: 75% dark, one or two real lights in each room, as written in the chapter's "Light" part
- [x] Add this chapter to the loading screen, story mode and chapter list, then test loading from the chapter before it
- [x] No Little Lights are placed here. Use the ones already found, and test with 0, 9 and 18
- [x] Add temporary sounds where a puzzle depends on hearing

**New parts to build**

- [x] Faster versions of all four monsters
- [x] Abilities taken away one by one, then returned
- [x] Hundreds of jars, drawn cheaply
- [x] Wall of TV noise and four wires
- [x] Little Lights that hold Mr. Kael

**Puzzles**

- [x] Puzzle 41, Fear: Librarian, Watcher, Warden, Shadows
- [x] Puzzle 42, Forgetting: radio, paper bird, exam paper, write ARAN. Jump back still works, or no attack comes
- [x] Puzzle 43, Remembering: four jars, last mirror, main switch

**Horror attacks**

- [x] Attack 29, Bone Man, Ten skeletons: ten copies, the tenth attacks from behind
- [x] Attack 30, Scratcher, The Scratcher's last jump: back, back, then sideways. Watch and light give the hint

**Small scare**

- [x] All the lights in the jars go out for three seconds. It never hurts Aran

**Scenes**

- [x] Scene 16, Teacher and student
- [x] Scene 17, The last light: the castle falls

**Done when**

- [x] Everything happens in the order written in `STORY_MAP.md`
- [ ] Every attack can be escaped by a new player who notices the warning, and none feels like a repeat
- [ ] **Horror check:** every old fear returns, and Aran loses his abilities one by one
- [ ] Every old idea is recognised without new teaching
- [x] Winning is possible with no Little Lights
- [x] The chapter can be finished three times in a row without a serious bug
- [ ] No puzzle can become impossible to finish
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 15: Ending in grey

**Goal:** the whole story can be played from start to end.
**Skills:** `dialogue-systems`, `playtesting:playtest`

- [x] **Story check before:** read "The ending", then the rule about the secret
- [x] Scene 18, Free: normal-size secret room, two chairs, Tara with the radio, four students, Mr. Kael and the police
- [x] Scene 19, The walk home: 3 minutes of walking in a normal, small school at sunrise
- [x] Scene 20, Home: the player believes the game is over
- [x] Scene 21, Not again: the TV noise returns
- [x] Scene 22, Good morning: the truth, Tara's voice, the clear school photo, Mr. Kael's kind note, and the picture closes like an old TV
- [x] Credits only after Scene 22, never before
- [x] Add the ending to story mode and the loading screen, with no chapter name or tip that spoils it
- [x] The ending is bright with normal colours, so the dark in Scene 21 is a shock
- [x] No horror attack in the ending
- [x] Play the whole game in one saved run (robot player, `-- 1 whole`)
- [ ] Ask at least three new people to play it all, and watch without helping
- [ ] Fix rooms that are boring, confusing or too long

**Done when**

- [ ] **Horror check:** a calm, safe ending, broken when the TV noise returns
- [x] The full game can be finished
- [ ] No tester guessed the dream because of something the game showed
- [ ] Testers can explain the story in their own words
- [ ] Layouts are approved and will not change during art work
- [x] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 16: Look

**Goal:** Chapter 1 at final quality. Every other chapter copies its standard.
**Skills:** `game-visuals`, `godot-3d-essentials`, `godot-shaders`, `create-game-assets`

- [x] **Story check before:** read "The colours", "Darkness and light" and Chapter 1
- [x] One size standard: one Blender metre is one Godot metre
- [x] Black, dark blue and grey castle. Small warm yellow light only for important things
- [x] Follow the five darkness rules: black corners, one or two real lights, dust in the light, Aran and edges always visible, weak torch
- [x] Aran's red scarf is always visible
- [x] Limits for triangles, texture size and lights in each room
- [ ] Shared set of school objects: desks, chairs, books, doors, lockers, lamps
- [ ] Mostly baked light, with a few moving lights
- [x] Dust, fog and dark foreground shapes for depth
- [ ] Final art for all of Chapter 1
- [x] Final loading screen: dark corridor, door that opens with progress, warm yellow light
- [x] Final splash and title screen, matching the castle
- [x] Write the rules in `ART_GUIDE.md`
- [ ] Write the time it took in STATUS.md, to judge the remaining chapters

**Done when**

- [ ] Chapter 1 runs smoothly on the test phone
- [ ] Playable in a bright room on a phone, and dark enough at night on a PC
- [ ] A lost player looks at the yellow light first
- [ ] It does not look like a copy of Little Nightmares
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 17: Characters

**Goal:** final people and monsters replace the grey shapes.
**Skills:** `create-game-assets`, `godot-animation`, `game-feel`

- [x] **Story check before:** read "The people in the story", "The monsters", "The horror characters" and "How the characters show feelings"
- [x] Design each one by its outline first
- [x] Aran: model, rig and all movements, including jump back, headache, hanging, swinging, sitting and writing
- [x] Aran's face: moving eyes, eyebrows and mouth, wet eyes and tears, for the seven feelings in the story
- [x] Aran in normal play: looks behind him in the dark, relaxes near lamps, shakes after attacks, stands straighter as memory grows
- [x] Librarian: tall, paper skin, huge ears, crying
- [x] Watcher: one big eye, clock neck, hand
- [x] Shadows: one model with variations, and the small friendly one
- [x] Warden: giant, heavy shoes, lantern, long coat, falling
- [ ] Mr. Kael: normal, false copies, TV-screen eyes, younger version. His face hardly moves, except at the name Arjun
- [x] **Scratcher:** thin black body, four long legs, white face with no eyes, chalk claws. Grows with the memory number
- [x] **Zombies:** torn old uniforms, dust from their mouths
- [x] **Spider:** as big as a car, eight red eyes, thread
- [x] **Hands:** one long grey arm, repeated many times
- [x] **Ghost Girl:** long wet hair, feet above the floor, comes out of glass
- [x] **Stone Giant:** only the hand, the eye and the foot
- [x] **Bone Man:** skeleton with wires, falls into loose bones
- [x] **Broken Doll:** cracked face, one eye, also inside False Tara
- [x] Nobody looks like a Little Nightmares character
- [x] Tara, with full face movement, and False Tara, whose smile never changes and who never blinks
- [x] Nila, Ravi, Leela and Sam on one shared student body
- [ ] Arjun, Mother, faceless children and police, kept simple
- [ ] Connect animations with `AnimationTree`

**Done when**

- [ ] Every person, monster and horror character in `STORY_MAP.md` is in the game
- [ ] With no sound and no words, a viewer understands what Aran feels
- [ ] Aran still controls as well as in Phase 3
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 18: Final art

**Goal:** every other chapter at final quality, one at a time.
**Skills:** `level-design`, `game-visuals`, `create-game-assets`

- [ ] **Story check before:** re-read each chapter just before starting it
- [ ] For each chapter: reuse shared objects first, make only what is missing, keep the approved layout, then test on the phone
- [x] Chapter 2: green walls, lockers, scratched photos, huge clock
- [x] Chapter 3: tower-high shelves, falling paper, ladder
- [x] Chapter 4: rows of desks, teacher's stage, ink, chalk
- [x] Chapter 5: giant swings, slide, moon, lamps, mirrors
- [x] Chapter 6: two labs, bottles, pipes, magnets, TVs
- [x] Chapter 7: twelve beds, washroom, lockers, laundry hole
- [x] Chapter 8: tower stairs, painted rules, lightning, round room, wall of lines
- [x] Chapter 9: Arjun's bedroom, broken classroom, false home, dark road
- [x] Chapter 10: stadium-size room, machine, hundreds of jars
- [ ] Ending: normal-size school, Aran's home, his bedroom
- [x] Memory pictures: each one clearer than the last
- [ ] For each scene: two people act it for a phone camera first, then copy their faces, pauses and hands
- [ ] Final version of all 22 scenes, following each scene's "Acting" part
- [ ] Final version of all 30 horror attacks and 10 small scares

**Done when**

- [ ] The full game can be finished with final art
- [ ] No grey block remains
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 19: Sound, music and voices

**Goal:** sound carries fear, clues and story.
**Skills:** `audio-design`, `godot-audio`

- [ ] **Story check before:** read "Voices and music", the "Sounds" line of every chapter and all dialogue
- [x] Separate volume for music, effects, surroundings and voices
- [x] Quiet wind for loading and title screens, with no TV noise
- [x] Background sound for every chapter, from its "Sounds" line
- [x] Footsteps for each floor, and the Warden's shoes the same in Chapters 2 and 7
- [x] The watch, the bell and the Watcher's click: clear and never hidden by music
- [x] One TV noise, the same in the first second and in Scene 21
- [x] Radio noise, the same in Puzzles 21 and 40
- [x] One tune of about eight notes, Arjun's music box song: slow and wrong near the doll, piano for memories, full in the final fight, calm in Scene 20
- [x] Almost no music in dark places
- [x] All music stops before a horror attack
- [x] Use silence before danger, and let monsters be heard before they are seen
- [x] The music box song backwards, for Puzzle 37
- [ ] **Voices are compulsory. The game is not released without them**
- [x] Decided by the owner on 2026-12-29: no actors, a free and realistic computer voice. See [VOICE_ACTORS.md](VOICE_ACTORS.md)
- [ ] Owner has listened to the voices and says yes
- [ ] Real voices for Aran, Mr. Kael (enemy and kind), Tara, Nila, False Tara, Mother and the Teacher on TV. No flat computer voice
- [ ] Aran sounds like a real 16-year-old, and becomes stronger during the game
- [ ] Mr. Kael always soft, never shouting, with a low whisper under his enemy voice
- [ ] Keep breathing, swallowing and pauses. Every word is clear
- [x] Echo in big halls, close sound in small places
- [x] The licence of the voices allows a sold game (Apache 2.0). If an actor records a line later: written permission first
- [x] One sound set for each of the 8 horror characters and 3 speaking or breathing monsters
- [x] One warning sound or sign for each horror character, always the same
- [x] Licences for every outside sound in `CREDITS.md`

**Done when**

- [ ] Every sound clue works on phone speakers and has a visible sign
- [ ] Attack screams are frightening but not painfully loud on headphones
- [ ] Every spoken line in the story has a finished real voice
- [ ] The story can be followed with subtitles off
- [ ] Every sound may legally be used in a sold game
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 20: Menus and settings

**Goal:** everything around the game is complete.
**Skills:** `game-ui-ux`, `godot-ui-control`, `input-systems`

- [ ] **Story check before:** read "Rules of the game" and the rule about the secret
- [x] **OpenGame GUI check:** search `opengame-gui` for title screen, main menu, save and load, pause, settings, and level select, before designing
- [x] Main menu: Start or Continue Story, New Story, chapters, settings, credits, quit
- [x] Finish the first-time page and all story mode buttons from `APP_START.md`
- [ ] Finish the loading screen, then run the test list in `APP_START.md`
- [x] Chapter list shows only reached chapters, and Little Lights found in each
- [x] Replay a finished chapter without losing the main save. Newly found Little Lights are kept
- [x] Ask before a new game replaces a save
- [x] Pause menu
- [ ] Settings: volume, quality, brightness, language, vibration
- [x] Touch controls with adjustable size and position
- [x] Changeable keyboard and controller buttons
- [x] Subtitles on or off, on at the first start, with size and background
- [x] "More time" switch for horror attacks, off by default
- [x] Less flashing, less shaking and less motion
- [x] Warning for flashing and sudden screams at the first start
- [x] Brightness page with a simple picture: "Move until you can just see the shape"
- [x] Optional subtitles for warning sounds, such as "the scratching stops"
- [ ] Safe layout on small phones, wide phones and PC
- [x] Pause and save when a call or another app interrupts

**Done when**

- [x] Every menu works with touch, mouse, keyboard and controller
- [x] No menu text reveals the ending
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 21: Speed and size

**Goal:** smooth on a normal phone.
**Skills:** `performance-optimization`, `godot-export`

- [ ] **Story check before:** list the heaviest places: Puzzles 12, 16 and 26, Attacks 24 and 29, and Chapter 10
- [ ] Target: 60 frames per second on PC, and at least a steady 30 on the test phone
- [x] Measure first, then fix the slowest thing
- [x] Reduce lights, shadows, see-through effects and draw calls
- [x] Load each horror character before its attack, so the attack never stutters
- [ ] Simpler distant models
- [x] Compress textures and sounds
- [x] Prepare shaders early, to avoid the first-time stutter
- [ ] Measure app start and chapter loading against the targets in `APP_START.md`
- [x] Low, medium and high quality
- [x] Check the app size against the current Google Play limits
- [ ] Play for 30 minutes, and check memory, heat and battery

**Done when**

- [ ] Every chapter reaches its target on the test phone
- [ ] No frame drop during any of the 30 attacks
- [x] Puzzles and attack timing behave the same at 30 and 60 frames per second
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 22: Full testing

**Goal:** the complete game works for other people.
**Skills:** `playtesting:playtest`, `godot-gdscript-headless-testing`

- [ ] **Story check before:** play the whole game with the story document beside it
- [ ] Finish the game on Android, Windows and Linux
- [ ] App start and loading: run the test list in `APP_START.md` on every test device
- [ ] Test at least three different Android phones
- [ ] Test all 43 puzzles for wrong order, quitting halfway and being caught halfway
- [ ] Test all 22 scenes: watch, skip and quit
- [ ] Test all 30 attacks: escape, be caught, and return to the silent checkpoint
- [ ] Test every big checkpoint by closing the game right after it
- [ ] Test darkness on different phones, at low and high screen brightness
- [ ] Finish with 0 and with 18 Little Lights
- [ ] Finish with sound off, and with less flashing and motion on
- [ ] At least five new players finish the game
- [ ] Ask each player where they felt most afraid, and where the fear was lost. Fix the weak places
- [ ] Compare real playing time with 6 hours 35 minutes
- [ ] Fix every bug that stops the game or is serious
- [x] Check all text, and every licence in `CREDITS.md`

**Done when**

- [ ] Nobody was stuck only because it was too dark
- [ ] Three complete runs in a row without a serious bug
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Phase 23: Release

**Goal:** the complete game is available to players.
**Skills:** `godot-export`, `steam-publish`, `itch-publish`

- [x] **Story check before:** write the store text from Chapters 1 to 3 only, so the secret stays safe
- [ ] Check that the title The Castle School is free to use
- [ ] Choose the price, or free
- [ ] Choose Steam, itch.io or both for PC
- [ ] Icon, pictures and trailer from the real game, with no spoiler
- [ ] Privacy policy and age rating forms. The stores decide the final rating, and a horror game should not be listed as made for children
- [ ] Android signing key with two safe backups, never in Git
- [x] Read Google Play's current testing rules early. New personal accounts may need a closed test first
- [ ] Signed Android App Bundle
- [x] Windows and Linux builds
- [x] Confirm that no story or plan file is inside any build
- [ ] Install from each store's test channel and finish Chapter 1
- [ ] Owner approves, then publish
- [ ] Watch crash reports and reviews

**Done when**

- [ ] A stranger can install and finish the game on Android and PC
- [ ] The released version is marked in Git
- [ ] **Story check after:** compared with the story document, with no difference left unexplained
- [ ] **Phase close:** tested, bugs fixed, saved and backed up, following "Closing a phase" in CONTROL.md

---

## Later, only if wanted

- iOS, when a Mac, an Apple developer account and an iPhone are available
- More languages
