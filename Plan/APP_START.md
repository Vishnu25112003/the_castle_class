# The Castle School: app start, story mode and loading screen

Everything that happens from tapping the icon until the player controls the boy.
Tasks are in [PLAN.md](PLAN.md), rules in [CONTROL.md](CONTROL.md), and the scenes in the
[story document](story/The%20Castle%20School%20game%20story.md).

## The order

**First time the app opens**

1. **Splash:** plain black with the game logo. It appears at once, so the app never looks frozen.
2. **Start loading screen:** loads the menu and prepares shaders.
3. **First-time page:** warning for flashing and sudden screams, with a "Less flashing" switch, plus brightness and volume.
   Brightness matters, because about 80% of the game is dark.
4. **Title screen:** the name The Castle School and one main button, **Start Story**.
5. **Chapter loading screen:** loads Chapter 1.
6. **Scene 1, Waking up:** black screen, then TV noise, then the boy opens his eyes. The player soon walks.

**Every later time**

1. Splash, then start loading screen
2. Title screen with **Continue Story** first, then New Story, Chapters, Settings, Credits and Quit
3. Chapter loading screen, then the last safe place

## Story mode

Story mode is the whole game: Chapters 1 to 10 and the ending, in order.

| Button | What it does |
|---|---|
| Start Story | Shown when there is no save. Starts Scene 1 |
| Continue Story | Shown when a save exists. Opens the last safe place |
| New Story | Asks first, because it replaces the main save. Keeps settings |
| Chapters | Replays a finished chapter. The main save does not change. New Little Lights are kept |

- No extra opening film. **Scene 1 is the opening**, as the story document says.
- Nothing before Scene 1 says who the boy is, who the enemy is, or that anything is a dream.
- The first screen text in the story calls him "Boy".
- If the save is damaged, use the backup save and tell the player in one simple sentence.

## Loading screen

**Feeling:** quiet and uneasy, never cheerful. Something may be behind the door, but nothing jumps out.

**Look:** a dark blue castle corridor with a closed classroom door at the far end. A thin line of warm
yellow light shines under the door, like the light in Scene 1. As loading moves forward, the door opens
and the light grows. At 100% the picture fades to black.

| Part | Detail |
|---|---|
| Progress | The door shows the real progress. A small bar and number show it clearly too |
| Text | Chapter number and place, such as "Chapter 1: The locked classroom" |
| Help line | One short control tip, such as "Hold crouch to walk quietly". Only for actions already learned. Never mention jumping back or attacks: the story shows "JUMP BACK!" only once |
| Sound | Quiet wind. It fades out before the scene begins |
| Movement | Slow dust in the light. Still picture when "less motion" is on |
| Screen shapes | Door stays in the centre. Text stays inside the safe area on every phone |

**Never use TV noise on the splash, loading or title screens.** The story uses that noise for the first
second of the game and again in Scene 21. Using it elsewhere would spoil that moment.

**Where it is used**

| When | What the player sees |
|---|---|
| App start | Loading screen without a chapter name |
| Start, continue, or change chapter | Full loading screen |
| After a puzzle, inside a chapter | No loading screen. The big checkpoint hides it: slow fade, 2 to 3 seconds of dark, one heartbeat |
| Before a horror attack | Nothing. The silent checkpoint must not show any sign, and the attack is already loaded |
| After being caught | No loading screen. Scream, TV noise, dark, then the last checkpoint |

## How it must work

- Load in the background with Godot's `ResourceLoader.load_threaded_request`, so the picture never freezes.
- Progress never goes backwards, and never stops at 100%.
- Do not add fake waiting time. If loading is very fast, show only a short fade.
- Release the old chapter from memory before loading the next one on phones.
- If loading fails, show "Something went wrong" with **Try again** and **Main menu**. Never stay stuck.
- If a call or another app interrupts, continue correctly after returning.
- Ignore repeated taps, so one tap never starts loading twice.
- Loading never writes over the save. Save first, then load.

**Targets on the test phone** (goals, to be measured):

| Moment | Target |
|---|---|
| Icon to splash | Under 1 second |
| Icon to title screen | Under 10 seconds |
| Chapter loading | Under 10 seconds |
| Return to the last safe place after being caught | Under 2 seconds |

## Test list

Run it in every phase that changes the start or loading. Write the result in STATUS.md.

- [ ] First start on a new install follows the first-time order
- [ ] Second start shows Continue Story
- [ ] Start Story opens Scene 1, and Continue Story opens the last safe place
- [ ] New Story asks first, and cancel keeps the save
- [ ] Replaying a chapter does not change the main save
- [ ] Every chapter loads, and its name is correct
- [ ] Loading failure shows Try again, and it works
- [ ] Damaged save opens the backup
- [ ] Leaving and returning during loading works
- [ ] Fast repeated taps start only one load
- [ ] Ten chapter loads in a row do not keep increasing memory use
- [ ] Small phone, wide phone and PC layouts are correct
- [ ] Big checkpoint dark time stays between 2 and 3 seconds on the test phone
- [ ] Nothing on screen gives away a silent checkpoint
- [ ] No TV noise before Scene 1, and no spoiler anywhere

## Record

Fill this while building.

| Date | Phase | What was built or changed | Phone and PC used | Start time | Chapter load time | Bugs found and fixed |
|---|---|---|---|---|---|---|
| 2026-12-26 | 4 | Splash, first-time page, title, story mode, loading and failure page, with plain art and a test chapter | PC only, automatic tests. No phone yet | not measured on a phone | not measured on a phone | A damaged save with extra bytes was accepted. Fixed |
| 2026-12-30 | 22 | New test: leaving and returning during loading. The automatic tests also cover first and second start, New Story, replay, loading failure, damaged save, fast taps, ten loads and five screen shapes | PC only, automatic tests. No phone yet | not measured on a phone | not measured on a phone | None |
