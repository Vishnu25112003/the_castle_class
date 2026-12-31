"""Makes one PDF for each voice actor, with only that actor's lines.

python3 art_source/make_voice_parts.py      (needs Google Chrome for the PDFs)

The PDFs go to build/voice_parts, which is not in Git. The lines come from ui/text.csv,
and the directions below come from the "Acting" parts of the story document.
"""
import csv, html, os, re, subprocess, sys, tempfile

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "build", "voice_parts")

# Lines that the boy thinks aloud, by chapter.
THINK = {
    1: "Thinking aloud. Small, unsure voice.", 2: "Thinking aloud. Unsure, a little curious.",
    3: "Almost a whisper. Somebody is listening.", 4: "Very quiet. He is hiding.",
    5: "Thinking aloud. Cold night, a little breath.", 6: "Thinking aloud. More sure now, he likes to repair things.",
    7: "Very quiet. A giant sleeps near.", 8: "Calm and careful.", 9: "Calm. A little sad.", 10: "Strong and calm. No shaking.",
}
BOY = {
    "C1_S1_HELLO": "He just woke up alone in the dark. Dry mouth, very small voice.",
    "C1_S1_WHO": "He waits for an answer from himself. The fear grows slowly.",
    "C1_S1_STOP": "A sudden strong headache. Breath, pain, not loud.",
    "C1_S1_TORCH": "He finds a small torch. A little relief.",
    "C1_A1_AFTER": "Something jumped at him one second ago. No breath left.",
    "C1_S2_MINE": "Very gentle, with wonder. The question is a whisper.",
    "C2_S3_WHO": "A voice speaks and nobody is there. His breath shakes.",
    "C2_S3_ENEMY": "Starts with fear and becomes anger. Slow, one thought after the other.",
    "C2_S3_FIND": "Not a shout. Quiet and hard.",
    "C2_S4_SUN": "Soft like a small child. A warm memory that goes away.",
    "C3_S6_HEAR": "He swallows. The voice breaks on “hear her”.",
    "C4_S7_CALL": "Wet eyes and anger together. The first time he shouts.",
    "C4_S7_HIDING": "Shouting at every dark corner. After it he breathes hard.",
    "C5_S8_SISTER": "A smile and tears together. The second sentence is louder and happy.",
    "C5_S8_ME_TOO": "Quiet, to the radio. A promise.",
    "C6_S9_NAME": "“Aran” first as a question, then softly, then with a big wet smile. The last words become confused.",
    "C6_S9_KAEL": "The smile disappears slowly. Pain, because he loved this person.",
    "C6_S9_WHY": "Anger and hurt.",
    "C7_NILA": "Slowly. The name comes back.",
    "C7_S11_DRAWING": "A normal day in the past. Friendly and shy.",
    "C7_S11_ARAN": "Sad. The last question is a whisper and becomes hard.",
    "C8_P35_ARAN": "Calm and strong. He does not shout.",
    "C8_REMEMBER": "Slowly, while he writes it on a wall.",
    "C8_S12_TRUE": "After a long silence and one deep breath. Low.",
    "C8_S13_STEAL": "Shocked. He still respects this man, and that hurts more.",
    "C8_S13_PLEASE": "Begging, near tears.",
    "C8_S13_HIDE": "Eyes closed, very weak, with all his strength. Almost only breath.",
    "C8_S13_ME": "He understands it now. Slow, tears, a small smile on “It was me”.",
    "C8_S13_NAME": "Tears, but a calm and strong voice. The strongest moment of the story.",
    "C9_S14": "Soft. Pity, no anger.",
    "C9_KNOWS": "Quiet and sure.",
    "C9_END_ARAN": "A loud call, with hope.",
    "C10_S16_ALIVE": "Gentle. He feels pity.",
    "C10_S16_DELETE": "Quiet and direct. It is a real question.",
    "C10_EVERY_TIME": "Slow and strong.",
    "C10_A30_ARAN": "Quiet. No fear at all.",
    "C10_S17_REST": "Very soft and kind. He is not happy that he won.",
    "END_S18_TARA": "He looks at her for a long time. The voice shakes.",
    "END_S19_NOTHING": "Light and happy. A small laugh.",
    "END_S21_NO": "Starts very quiet, then faster. Real fear.",
    "END_S21_REAL": "Shouting, then the voice breaks on “This is my real life!”.",
    "END_S22_WAS": "Out of breath, confused, just awake.",
}
KAEL = {
    "C2_S3_AWAKE": "Slow and soft, very near to the ear. Almost kind.",
    "C2_S3_SLEEP": "Three short orders, like to a small child at night.",
    "C4_CALL_1": "He calls the chairs in an exam. Cold and exact.", "C4_CALL_2": "The same, exact.", "C4_CALL_3": "The same, exact.",
    "C4_PRESENT": "Short. Satisfied.",
    "C4_S7_FAILED": "Soft and disappointed. Never loud.",
    "C4_S7_CARES": "He believes it.",
    "C4_S7_SHOULD": "The boy said “I am not afraid of you”. This is the answer. Very quiet.",
    "C6_S9_SLEPT": "Calm, almost with love.",
    "C6_S9_ASK": "Calm, like a teacher with a clever student.",
    "C6_S9_BEST": "THE KIND VOICE. An old memory on a TV. Proud and warm, a real smile.",
    "C8_P35_KAEL": "Soft, like good advice.",
    "C8_S12_HANDS": "Quiet and cold. It must hurt.",
    "C8_S13_TIME": "THE KIND VOICE. He gives the boy a watch. Warm, a small smile.",
    "C8_S13_SAVE": "THE KIND VOICE, but he hides something.",
    "C8_S13_SON": "The sadness comes out. Slow. He is almost crying.",
    "C8_S13_BEST": "Sad and sure. He will not stop.",
    "C8_S13_COME": "Very tired and gentle.",
    "C10_S16_DIES": "The mouth shakes on “my son”.",
    "C10_S16_SON": "Honest and tired.",
    "C10_S17_ARJUN": "He breaks completely and cries like a child. The only time.",
}
SISTER = {
    "C5_S8_BROTHER": "Through a radio. Full of hope and fear, near tears.",
    "C5_S8_RADIO": "Fast. She has said this every night.",
    "C5_S8_NEVER": "Loud and strong, with tears.",
    "C9_VOICE_ARJUN": "FALSE VOICE. Like the sister, but the wrong name. Sweet and empty.",
    "C9_VOICE_BROTHER": "Record it two times: warm and real, then sweet and empty.",
    "C9_VOICE_STOP": "FALSE VOICE. Too calm.",
    "C9_VOICE_GO": "Real. Warm and strong.",
    "C9_VOICE_RADIO": "Real. Say only: “Brother! Keep going.” We add the radio noise.",
    "C9_END_TARA": "Real. Shouting through a radio, fast, out of breath.",
    "END_S18_KNOW": "Real. She is afraid that he will not know her.",
    "END_S18_RADIO": "Real. Laughing and crying together.",
    "END_S19_FIRST": "Real. Happy, a normal morning.",
    "END_S22_HURRY": "Real. From the next room. A normal sister who is late.",
    "C9_S15": "FALSE VOICE. A smile that never changes. Every word has the same tone.",
    "C9_TARA_1": "FALSE VOICE. The same tone.", "C9_TARA_2": "FALSE VOICE. The same tone.", "C9_TARA_3": "FALSE VOICE. The same tone, a little slower.",
    "C9_SCREAM": "A monster behind the false face. A real scream. Do it last, to protect your voice.",
}
NILA = {
    "C7_S11_NILA": "Polite, like to a stranger. She tries to remember her name, and her voice becomes lost.",
    "END_S18_NILA_1": "Just awake. Quiet wonder.",
    "END_S18_NILA_2": "Louder and happy. Please record it two times, the second one louder.",
}
MOTHER = {
    "END_S21_CALL_1": "From far away. Calling somebody, nothing more.", "END_S21_CALL_2": "Nearer and louder.", "END_S21_CALL_3": "Very loud. A mother with no patience left.",
    "END_S22_UP": "Busy, a little angry, but kind.", "END_S22_WHAT": "Fast and normal. She is already leaving.",
    "C3_S5_SHHH": "ANOTHER PERSON: a very tall, calm librarian. One “Shhh”, soft, and too long: about four seconds.",
}
WARDEN = {
    "C7_S10_COUNT": "Slow, like a tired father who checks the beds. The end stays open.",
    "C7_TWELVE": "Satisfied and sleepy.",
}
# file, name for the actor, who it is, directions
PARTS = [
    ("1_the_boy", "The boy, Aran", "A real 13-year-old student. Young, light and a little shy. The voice shakes when he is afraid, and becomes stronger during the story.", BOY),
    ("2_mr_kael", "Mr. Kael", "Deep, slow and cold, very close to the ear. He never shouts. In a few old memories he is the same man, but warm and kind.", KAEL),
    ("3_the_sister", "Tara, the sister, and the false voice", "A young woman. Strong and warm, often close to tears. The false voice is her voice too, but too perfect, and always with the same tone.", SISTER),
    ("4_the_warden", "The Warden", "A giant who counts the beds all night. A deep, tired, sleepy voice.", WARDEN),
    ("5_mother_and_librarian", "Mother, and the Librarian", "Mother is normal, busy and loving. The Librarian is another person with one sound.", MOTHER),
    ("6_nila", "Nila", "A classmate. A soft, polite girl, a little lost.", NILA),
]
RULES = [
    "Record each line in its own file, with the file name from the list. WAV, one channel, 48 kHz, 24 bit is best.",
    "Record in a quiet, soft room. No music, no echo and no effects. We add those.",
    "Please give us two or three different tries of each line. Add _2 or _3 to the name of the other tries.",
    "Act with your whole body. Keep breathing, swallowing and small stops.",
    "Every word must be clear.",
    "Leave half a second of silence before and after each line.",
    "Please keep the story secret until the game is out.",
]
STYLE = """@page{size:A4;margin:16mm 14mm}body{font:11pt/1.4 'Noto Sans','DejaVu Sans',sans-serif;color:#1b2230}
h1{font-size:20pt;margin:0}h2{font-size:12.5pt;margin:6mm 0 2mm}p{margin:1.5mm 0}ol{margin:0;padding-left:6mm}
table{border-collapse:collapse;width:100%}tr{break-inside:avoid}td,th{text-align:left;vertical-align:top;padding:2mm;border-bottom:.3mm solid #c9ced8}
th{font-size:9pt;color:#5a6373}td:nth-child(1){width:7mm;color:#5a6373}td:nth-child(2){font-size:12pt}td:nth-child(3){width:58mm;font-size:9.5pt;color:#3d4657}
code{font:9pt 'Liberation Mono','DejaVu Sans Mono',monospace;color:#5a6373}thead{display:table-header-group}"""


def belongs(key, number, words):
    if number == 3:
        return key.startswith("C7_COUNT_")
    return number == 0 and key.endswith("_CLUE")


def main():
    with open(os.path.join(ROOT, "ui", "text.csv"), encoding="utf-8") as file:
        game = {row[0]: row[1] for row in csv.reader(file) if row}
    with open(os.path.join(ROOT, "Plan", "VOICE_LINES.md"), encoding="utf-8") as file:
        text = {name.upper(): line for name, line in re.findall(r"^\| `(\w+)\.ogg` \| (.*?) \|", file.read(), re.M)}
    text.update({key: game[key] for key in text if key in game})
    needed = list(text)
    used = []
    os.makedirs(OUT, exist_ok=True)
    for number, (title, name, who, words) in enumerate(PARTS):
        rows = []
        order = list(words)
        for key in (sorted(needed, key=lambda one: order.index(one) if one in order else 999) if number in (1, 2) else needed):
            if key not in words and not belongs(key, number, words):
                continue
            used.append(key)
            note = words.get(key)
            if note is None:
                note = "One number, slow and sleepy." if number == 3 else THINK[int(re.match(r"C(\d+)", key).group(1))]
            line = text[key].replace("(radio noise) ", "")
            rows.append(f"<tr><td>{len(rows) + 1}</td><td>{html.escape(line)}<br><code>{key.lower()}.wav</code></td><td>{html.escape(note)}</td></tr>")
        page = (f"<!doctype html><meta charset=utf-8><title>{html.escape(name)}</title><style>{STYLE}</style><h1>{html.escape(name)}</h1>"
                f"<p>The Castle School, a story game. {len(rows)} lines, in English. <b>Private: please do not share.</b></p>"
                f"<h2>Who it is</h2><p>{html.escape(who)}</p><h2>How to record</h2><ol>{''.join('<li>' + r for r in RULES)}</ol>"
                f"<h2>The lines, in the order of the story</h2><table><thead><tr><th><th>Line and file name<th>How to say it</thead><tbody>{''.join(rows)}</tbody></table>")
        with tempfile.TemporaryDirectory() as folder:
            source = os.path.join(folder, "part.html")
            with open(source, "w", encoding="utf-8") as file:
                file.write(page)
            subprocess.run(["google-chrome-stable", "--headless", "--disable-gpu", f"--user-data-dir={folder}/chrome", "--no-pdf-header-footer",
                            f"--print-to-pdf={OUT}/{title}.pdf", "file://" + source], check=True, capture_output=True, timeout=50)
        print(f"{title}.pdf: {len(rows)} lines")
    missing, twice = set(needed) - set(used), len(used) - len(set(used))
    print(f"all: {len(used)} of {len(needed)}")
    if missing or twice:
        sys.exit(f"Not given to anybody: {sorted(missing)}. Given two times: {twice}")


if __name__ == "__main__":
    main()
