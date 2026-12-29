# Voices

**Decision of the owner, 2026-12-29:** there are no voice actors, so all lines are spoken by a free computer voice,
Qwen3-TTS (Apache 2.0, allowed in a sold game). It runs on our own PC, so the story is not sent to anybody.
The websites were not used: the free plan of ElevenLabs, for example, forbids use in anything that is sold.

- `art_source/voice_moods.py`: how each person sounds, and in which moods. To change a voice, change the words there.
- `art_source/make_ai_voices.py`: makes the lines. Its first lines explain the steps.
- To make one line again: delete its tries in `~/.local/share/castle-voice-tools/takes`, then `speak`, `choose`, `finish`.
- `python3 art_source/add_voices.py FOLDER` puts finished lines into the game.

The rest of this page is for later, if real actors speak some of the lines. A recording with the same name
replaces the computer voice.

# Finding the voice actors

**Nothing is sent or paid until the owner says yes to each actor and each price.**

## Six people can do all 147 lines

| Actor | Lines | File for the actor |
|---|---|---|
| The boy | 84 | `1_the_boy.pdf` |
| Mr. Kael, also the Teacher on TV | 22 | `2_mr_kael.pdf` |
| Tara and False Tara | 18 | `3_the_sister.pdf` |
| The Warden | 14 | `4_the_warden.pdf` |
| Mother and the Librarian | 6 | `5_mother_and_librarian.pdf` |
| Nila | 3 | `6_nila.pdf` |

`python3 art_source/make_voice_parts.py` makes these files in `build/voice_parts`.
Send a file only after the actor is chosen and has promised silence. The boy's file and the mother's file tell the ending.

An adult who sounds 16 is easier for the boy. An actor under 18 needs written permission from a parent.

## Message to actors (tells nothing important)

> Hello! We are making **The Castle School**, a dark story and puzzle game for phones and PC. We are looking
> for real voices, in clear and simple English. No blood, no bad language.
>
> **Parts**
> 1. **The boy, about 16** (84 short lines). Young, a little shy, afraid at first and stronger later.
>    *"Hello? Is anybody here? Who am I? What is my name?"*
> 2. **The voice, a man** (22 lines). Deep, slow, soft and cold. Never shouts. A few warm lines too.
>    *"Do not walk. Do not think. Sleep, and forget."*
> 3. **A young woman** (18 lines). Strong and warm, close to tears. One scream.
>    *"I will not stop looking for you! Do you hear? I will never stop!"*
> 4. **A tired giant** (14 very short lines). Deep and sleepy. He counts.
>    *"One. Two. Three. Four..."*
> 5. **A busy, loving woman, and one long "Shhh"** (6 lines).
> 6. **A soft, polite girl** (3 lines).
>    *"Thank you. Sorry... who are you?"*
>
> **Please send us**
> - the part that you want
> - the sample line above, recorded two times in different ways (a phone is fine for this test)
> - your price for the whole part, with one round of corrections
> - where you record, and when you have time
>
> We need a written permission to use the recordings in a game that is sold, and in its trailer.
> Your name will be in the credits, if you like.

## What to listen for

- Do you believe the person? This is more important than a beautiful voice.
- Is every word clear, also when it is quiet?
- Is the room quiet, with no echo?
- Can the actor say the same line in a new way when you ask?

## Permission (first draft, let somebody who knows the law read it)

> I, *(name)*, recorded the voice of *(part)* for the game The Castle School. I allow *(owner)* to use, change and
> sell these recordings as a part of the game, its updates and its advertising, everywhere and without an end date.
> I was paid *(amount)*, and no more payment is needed. My recordings may not be used to make a computer copy
> of my voice. I keep the story secret until the game is out.
>
> Name in the credits: ______  Date: ______  Signature: ______

## When the recordings come

1. Put them in one folder and run `python3 art_source/add_voices.py FOLDER`. It checks the names, cuts the silence,
   makes all lines equally loud and shows what is missing.
2. Listen to every line in the game.
3. Write each actor in `CREDITS.md`, with the permission.
