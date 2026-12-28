# The Castle School: control rules

These rules apply to every person and every AI agent working on this project.
See also [PLAN.md](PLAN.md), [STATUS.md](STATUS.md), [STORY_MAP.md](STORY_MAP.md), [APP_START.md](APP_START.md) and [SETUP.md](SETUP.md).

## The main rule: story first

**Before starting any phase, read the story document again. After finishing it, compare the
result with the story document.** A phase that was not compared is not done.

- The story document is always right. If the plan and the story disagree, stop and ask the owner.
- Never invent characters, scenes or endings to fill a gap. Write a question in STATUS.md.
- Use only `story/The Castle School game story.md`. The `old version` folder is a backup, not for building.
- Only the owner changes the story document. After a change, update `STORY_MAP.md` too.

## Who does what

- **Owner:** makes the plan, answers questions, approves the release. The owner does not build.
- **Team:** builds, tests and releases the game by following PLAN.md.
- Write your name beside a phase or task in STATUS.md before starting it. One task, one person.
- If something is unclear, add it to "Questions for the owner" in STATUS.md, and work on another task until it is answered.
- Only one person edits a Godot scene or Blender file at a time. These files are hard to join together.

## Horror first

This is a horror game. When a choice is not clear, choose the one that builds more fear and still fits the story.

- **Fear comes from:** darkness, sound, silence, giant size, being hunted, being watched, and not knowing.
- **Dark:** about 80% of the castle is black, but Aran, the floor ahead and hole edges are always visible.
- **30 sudden attacks:** each one has its own warning, and none comes the same way twice. Follow "How a horror attack works" in the story.
- **Small scares between attacks**, so the player never knows which one is real.
- **Show less:** monsters are heard first, then partly seen, then fully seen.
- **Quiet before danger:** calm moments make the next fear stronger. Do not frighten the player all the time.
- **Silence is the best warning:** all music stops before an attack. Never add extra attacks that are not in the story.
- **Fair:** monsters give a few seconds to escape. Horror attacks give 1.5, 1.2 or 1 second, as the story says.
- **No blood.** Being caught is a scream, TV noise and dark, then the last checkpoint.
- **No jokes or bright, playful style** in menus, tips, sounds or art. The only light moments are those in the story.

## Acting and voices

- Story scenes are acted with face, eyes, body, breath, voice and silence. They are never only text.
- Follow the "Acting" part of each scene.
- **Voices are compulsory. Subtitles are optional**, and the player can turn them off.
- Text and simple poses are enough while building in grey. Final faces come in Phases 17 and 18, and real voices in Phase 19.

## The secret

Nothing may tell the player that the story is a dream before Scene 22. This covers the game, menus,
chapter names, achievements, store page, trailer, and files inside the released game.

## Every work session

1. Read STATUS.md to find the current phase and task.
2. Read that phase in PLAN.md, and the matching part of the story document.
3. Load the skills listed for that phase.
4. Build one task.
5. Run the game and test it. Test on the phone too when it affects controls, look or speed.
6. Tick the task in PLAN.md only when it works in the running game.
7. Save the work in Git with a clear message.
8. Update STATUS.md.

## Phase order

- Work on one phase at a time, in order. Inside a phase, team members may take different tasks.
- Artists may prepare designs for Phases 16 and 17 early, but final art waits until the grey layouts are approved.
- Do not start Chapter 2 until the horror and puzzles work in Chapter 1 in grey. Never build several chapters together.
- Build shared parts once. Check "Build once, use again" in STORY_MAP.md before making a new system.
- When every "Done when" box is ticked and the phase is closed, go to the next phase without waiting.
- Only publishing (Phase 23) waits for the owner's yes.
- If a later phase shows a problem in an earlier one, fix the earlier one first.
- New ideas go to "Ideas for later" in STATUS.md, not straight into the game.

## Closing a phase

Whoever builds the phase, person or Claude, does this without being asked.

1. **Test:** run all automatic tests, then play the new part in the running game on PC and phone.
2. **Test the old parts:** play the earlier chapters' main path quickly, so nothing old is broken.
3. **Fix:** find the real cause of every bug and fix it. Then repeat steps 1 and 2 until they pass.
4. **If a bug cannot be fixed:** write it in STATUS.md. Do not close the phase if it stops the game or loses data.
5. **Check saves:** a save from the previous phase must still open, or be changed safely to the new form.
6. **Save the work:** commit to Git, mark it with the phase name, and copy it to the backup outside this computer.
7. **Check the backup:** open the backup copy once, to be sure it works.
8. **Record:** fill the phase test record in STATUS.md with real results. Never write "passed" for a test that was not run.
9. **Go on:** start the next phase.

Phases before the game exists (Phase 1) check the documents instead of the game.

**No data loss**

- Never delete or replace finished work without a saved copy in Git.
- Never use Git commands that throw away unsaved work, or force changes over the backup.
- Before a large change, save the current working version first.
- If a phase goes wrong, return to the last marked phase. Do not start again from nothing.

## Access

The owner gives full access to create, edit, run and test files inside this project folder.
These need the owner's yes each time:

- publishing or uploading the game anywhere
- spending money, including paid AI models, assets and cloud services
- creating accounts, or using the owner's accounts
- deleting finished work, or changing the story document
- changing the engine version

## OpenGame GUI is compulsory for screens

Before building anything the player sees on screen (menus, HUD, touch buttons, subtitles, memory number,
clues, settings), search **OpenGame GUI** (`opengame-gui`) for that kind of screen.

1. Look at three or more references for the same screen type.
2. Write which ones were used in the work record in STATUS.md.
3. Design our own version that fits the story, then build it in Godot.

Do not copy a reference picture, or put one in the game. If the connection does not work, use the website.
Do not send the story, passwords or private details in a search.

## Our own work only

- Little Nightmares is a mood reference. Watch gameplay videos, official trailers, store pages and public talks only.
- Do not download unofficial copies of it, or take its models, sounds, code, characters or levels.
- Our characters, rooms, music, puzzles and story must be clearly different.
- Record the source and licence of every outside asset in `CREDITS.md` on the day it is added.

## Files

- Plan files stay in the `Plan` folder. The Godot project and game files go beside it, in the main `class hunter` folder.
- Keep `Plan/.gdignore`. It stops Godot from importing the plan and story.
- Plain names, with no numbers in file names.
- Godot files use lowercase with underscores, such as `player_camera.gd`.
- Large files (models, textures, sounds) go through Git LFS.
- Never put passwords or the Android signing key in Git.

## Message to give Claude

> All plan files are in the `Plan` folder. Read `Plan/CONTROL.md` and `Plan/STATUS.md`. Open the current phase in `PLAN.md`. Read the story
> document and `STORY_MAP.md` before building. Load the skills listed for the phase. Before
> building any menu, HUD or other screen, search `opengame-gui` for references. Build one
> unticked task at a time: test it in the running game, compare it with the story, tick it, update
> `STATUS.md`, then take the next one. For app start and loading, follow `APP_START.md`. When a phase is finished,
> follow "Closing a phase": test, fix bugs, save, back up and record, then start the next phase.
> This is a horror game: pass the phase's "Horror check". Stop for my yes only before publishing. If the story is unclear, ask me. Do not guess.
