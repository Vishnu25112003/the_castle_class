class_name Speakers
## The name on the screen changes when Aran learns who somebody is.

const NAMES := {
	&"aran": ["NAME_BOY", "NAME_ARAN"],
	&"kael": ["NAME_VOICE", "NAME_KAEL"],
	&"tara": ["NAME_GIRL", "NAME_TARA"],
	&"mother": ["NAME_WOMAN", "NAME_MOTHER"],
}


static func label(speaker: StringName, known: Array) -> String:
	if not NAMES.has(speaker):
		return "NAME_" + String(speaker).to_upper()
	return NAMES[speaker][1 if String(speaker) in known else 0]
