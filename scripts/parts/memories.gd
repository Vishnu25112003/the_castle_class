class_name Memories
## The memory pictures. They are made by art_source/make_memories.gd, with the
## people of the game.


static func _picture(title: String) -> Texture2D:
	return load("res://props/memories/%s.png" % title)


## A hand gives somebody a watch.
static func watch_gift() -> Texture2D:
	return _picture("watch_gift")


## A tall dark shape. Nothing is clear.
static func tall_shape() -> Texture2D:
	return _picture("tall_shape")


## Sunlight, a school ground and children.
static func sunny_day() -> Texture2D:
	return _picture("sunny_day")


## The older girl, very near. She is shouting and crying, with no sound.
static func shouting_girl() -> Texture2D:
	return _picture("shouting_girl")


## The girl holds his hand. They run in the rain, and both are laughing.
static func running_in_rain() -> Texture2D:
	return _picture("running_in_rain")


## A classroom in the morning. The sun is low in the window.
static func morning_classroom() -> Texture2D:
	return _picture("morning_classroom")


## At noon a teacher claps for a student. The boy wears no watch yet.
static func clapping() -> Texture2D:
	return _picture("clapping")


## In the evening a boy with a watch goes down the stairs under a school.
static func stairs_down() -> Texture2D:
	return _picture("stairs_down")


## A normal school day. A girl sits alone and looks at her notebook of birds.
static func nila() -> Texture2D:
	return _picture("nila")


## After class a teacher and a boy repair a radio. Both smile.
static func radio_lesson() -> Texture2D:
	return _picture("radio_lesson")


## A teacher holds a photo of a small boy before his face. A student stands at the door.
static func sad_teacher() -> Texture2D:
	return _picture("sad_teacher")


## Four students sleep, joined to the machine by wires.
static func sleeping_students() -> Texture2D:
	return _picture("sleeping_students")


## Inside the machine: small lights. Every light is a stolen memory.
static func stolen_lights() -> Texture2D:
	return _picture("stolen_lights")


## A second chair beside the first. The teacher sits in it with the same metal cap.
static func second_chair() -> Texture2D:
	return _picture("second_chair")


## A young father with a small boy on his shoulders. Both laugh.
static func happy_father() -> Texture2D:
	return _picture("happy_father")


## The same room later. The bed is empty.
static func empty_bed() -> Texture2D:
	return _picture("empty_bed")


## The school photo: Nila, Ravi, Leela and Sam. Every face is clear.
static func school_photo() -> Texture2D:
	return _picture("school_photo")


## Night. A big machine. It is dark first, and later all its lights are on.
static func machine(bright: bool) -> Texture2D:
	return _picture("machine_on" if bright else "machine_off")


## A classroom row. One chair more is empty each time, from 1 to 4.
static func empty_chairs(empty: int) -> Texture2D:
	return _picture("empty_chairs_%d" % empty)


## The chair of the machine, and a teacher who does not stop. Later small sparks fly away.
static func the_chair(sparks: bool) -> Texture2D:
	return _picture("the_chair_sparks" if sparks else "the_chair")


## The funny show: a round man runs after his hat.
static func funny_show(second: bool) -> Texture2D:
	return _picture("funny_show_2" if second else "funny_show_1")
