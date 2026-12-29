"""The voices of the game: how each person sounds, and in which moods. Used by make_ai_voices.py.

Every person has one main sample. The other moods are made from the same description, and the try that is
nearest to the main sample is used. The sentences here are not from the story.
"""
BOY = "A shy sixteen-year-old boy, not a child: his voice has already changed. A light, soft, slightly breathy young male tenor voice, medium-low pitch, neutral accent."
KAEL = "A tall man of fifty with a very deep, slow, soft voice, speaking very close to the microphone. He never shouts."
TARA = "An adult woman of twenty-five with a low, warm, full alto voice, strong and clear, never high or girlish, neutral accent."
ACTING = " Natural film acting, not reading aloud. Clean recording in a quiet room. "

# voice -> (lowest and highest pitch in Hz, what it is, {mood: (sentence, how)}). The first mood is the main one.
VOICES = {
    "boy": ((115, 195), BOY, {
        "calm": ("I think the bus stops near the old bridge. If I walk slowly, I can still be there before it rains.", "Thinking aloud, calm, a little unsure."),
        "quiet": ("I should be careful here. Somebody left the window open, and the floor is still wet.", "Almost a whisper, hiding, somebody could hear him."),
        "afraid": ("Wait... what is that? I heard something behind the door. Please, is somebody there?", "Very afraid. The voice shakes, short breaths."),
        "angry": ("Leave it alone! You had no right to touch my things! Tell me why you did it!", "Raised voice, angry and hurt. Still the same soft tenor voice, from the chest, not high."),
        "tears": ("I looked for it everywhere. I thought it was gone, and nobody told me. I miss that house.", "Near tears, the voice breaks a little, slow."),
        "strong": ("I made my choice. I will walk to the end of this road, and nobody is going to stop me.", "Quiet, slow, strong and sure. No fear."),
        "happy": ("You really came! I can't believe it. We can eat together, and then we can play outside!", "Happy, relieved, a small laugh."),
    }),
    "kael": ((60, 112), KAEL, {
        "cold": ("The garden is closed now. Put down the lamp, and go back to your room. There is nothing for you outside.", "Cold, slow and soft, almost whispering. Frightening because he is so calm."),
        "kind": ("Come in, my friend. You did good work today, and I am proud of you. Sit down and have some tea.", "Warm, kind and gentle, with a smile, like a good teacher."),
        "sad": ("I kept his chair at the window. Every evening I look at it, and I still wait for him to come home.", "Very sad and tired, almost crying, the voice shakes."),
    }),
    "tara": ((165, 260), TARA, {
        "warm": ("Good morning! I made some tea, and there is bread on the table. Tell me when you are ready.", "Warm, normal and friendly."),
        "tears": ("Please, tell me that you are safe. I waited the whole night, and I was so worried about you.", "Full of fear and hope, near tears."),
        "strong": ("Listen to me! Take the left road, and don't look back! I am right here, and I will wait for you!", "Loud, strong, fast and out of breath."),
        "false": ("Everything is very nice here. The table is ready. The room is warm. You do not need to go outside.", "Too perfect: calm and smiling, every sentence with exactly the same tone, no real feeling."),
    }),
    "warden": ((38, 85), "A huge old man with an extremely deep, rough, tired and sleepy voice. Very slow.", {
        "sleepy": ("Close the window. It is late, and I am tired. One more hour, and then I can lie down.", "Sleepy, slow, heavy breath."),
    }),
    "mother": ((165, 260), "A woman of forty-two with a normal, busy, loving mother's voice of medium pitch, neutral accent.", {
        "busy": ("Did you take your lunch? The bus comes in five minutes, and your shoes are still in the kitchen!", "Busy, a little angry, but kind."),
    }),
    "nila": ((185, 280), "A soft, polite, quiet sixteen-year-old girl with a gentle voice, neutral accent.", {
        "soft": ("Excuse me, is this seat free? I think I took the wrong bus, and I don't know this street.", "Polite, quiet and a little lost."),
        "happy": ("I found it! It was in my bag the whole time! Look, everything is still here!", "Very happy and surprised."),
    }),
}

QUIET = {"3", "4", "7"}  # Chapters where somebody could hear his thoughts.
MOODS = {
    "afraid": "C1_S1_HELLO C1_S1_WHO C1_S1_STOP C1_A1_AFTER C2_S3_WHO C2_S3_ENEMY END_S21_NO END_S22_WAS C6_S9_KAEL C8_S13_STEAL",
    "angry": "C4_S7_CALL C4_S7_HIDING C6_S9_WHY END_S21_REAL C9_END_ARAN",
    "tears": "C2_S4_SUN C3_S6_HEAR C7_S11_ARAN C8_S13_PLEASE C8_S13_HIDE C8_S13_ME C9_S14 END_S18_TARA C10_S17_REST",
    "strong": "C2_S3_FIND C5_S8_ME_TOO C8_P35_ARAN C8_REMEMBER C8_S12_TRUE C8_S13_NAME C9_KNOWS C10_S16_ALIVE C10_S16_DELETE C10_EVERY_TIME C10_A30_ARAN C10_P41_CLUE C10_P42_CLUE C10_P43_CLUE",
    "happy": "C5_S8_SISTER C6_S9_NAME END_S19_NOTHING END_S18_NILA_1 END_S18_NILA_2",
    "kind": "C6_S9_BEST C8_S13_TIME C8_S13_SAVE",
    "sad": "C8_S13_SON C8_S13_BEST C8_S13_COME C10_S16_DIES C10_S16_SON C10_S17_ARJUN",
}
TARA_MOODS = {
    "tears": "C5_S8_BROTHER C5_S8_RADIO END_S18_KNOW END_S18_RADIO",
    "strong": "C5_S8_NEVER C9_VOICE_BROTHER C9_VOICE_GO C9_VOICE_RADIO C9_END_TARA",
    "false": "C9_VOICE_ARJUN C9_VOICE_STOP C9_S15 C9_TARA_1 C9_TARA_2 C9_TARA_3",
}


def voice_and_mood(key, person):
    voice = {"kael_kind": "kael", "false_tara": "tara"}.get(person, person)
    for mood, keys in (TARA_MOODS if voice == "tara" else MOODS).items():
        if key in keys.split():
            return voice, mood
    if voice == "boy" and key[1:2] in QUIET and key[2] == "_":
        return voice, "quiet"
    return voice, next(iter(VOICES[voice][2]))
