class_name Memories
## Very simple pictures for the old TV, until the final memory pictures in Phase 18.


static func _paper(back: Color) -> Image:
	var image := Image.create_empty(160, 90, false, Image.FORMAT_RGB8)
	image.fill(back)
	return image


static func _disc(image: Image, center: Vector2i, radius: int, color: Color) -> void:
	for y in range(maxi(0, center.y - radius), mini(90, center.y + radius + 1)):
		for x in range(maxi(0, center.x - radius), mini(160, center.x + radius + 1)):
			if Vector2(x - center.x, y - center.y).length() <= radius:
				image.set_pixel(x, y, color)


## A hand gives somebody a watch.
static func watch_gift() -> Texture2D:
	var image := _paper(Color(0.12, 0.13, 0.16))
	var sleeve := Color(0.34, 0.35, 0.38)
	var skin := Color(0.66, 0.52, 0.42)
	image.fill_rect(Rect2i(0, 30, 46, 22), sleeve)
	image.fill_rect(Rect2i(46, 33, 26, 16), skin)
	image.fill_rect(Rect2i(108, 48, 52, 14), Color(0.8, 0.81, 0.84))
	image.fill_rect(Rect2i(88, 49, 20, 12), skin)
	image.fill_rect(Rect2i(76, 28, 5, 30), Color(0.28, 0.17, 0.1))
	_disc(image, Vector2i(78, 43), 9, Color(0.75, 0.68, 0.42))
	_disc(image, Vector2i(78, 43), 6, Color(0.95, 0.95, 0.9))
	return ImageTexture.create_from_image(image)


## A tall dark shape. Nothing is clear.
static func tall_shape() -> Texture2D:
	var image := _paper(Color(0.1, 0.1, 0.12))
	image.fill_rect(Rect2i(68, 24, 24, 66), Color(0.03, 0.03, 0.04))
	_disc(image, Vector2i(80, 18), 9, Color(0.03, 0.03, 0.04))
	return ImageTexture.create_from_image(image)


## Sunlight, a school ground and children.
static func sunny_day() -> Texture2D:
	var image := _paper(Color(0.62, 0.78, 0.9))
	image.fill_rect(Rect2i(0, 58, 160, 32), Color(0.55, 0.66, 0.34))
	image.fill_rect(Rect2i(14, 30, 52, 28), Color(0.85, 0.76, 0.6))
	_disc(image, Vector2i(134, 18), 11, Color(1.0, 0.92, 0.55))
	for i in 5:
		var x := 74 + i * 15
		_disc(image, Vector2i(x, 58 + (i % 2) * 5), 3, Color(0.5, 0.35, 0.25))
		image.fill_rect(Rect2i(x - 2, 61 + (i % 2) * 5, 5, 10), Color(0.95, 0.95, 0.95))
	return ImageTexture.create_from_image(image)


## The older girl, very near. She is shouting and crying, with no sound.
static func shouting_girl() -> Texture2D:
	var image := _paper(Color(0.16, 0.16, 0.18))
	_disc(image, Vector2i(80, 44), 34, Color(0.12, 0.09, 0.08))
	_disc(image, Vector2i(80, 48), 27, Color(0.62, 0.48, 0.4))
	for side: int in [-1, 1]:
		_disc(image, Vector2i(80 + side * 11, 41), 4, Color(0.75, 0.42, 0.4))
		_disc(image, Vector2i(80 + side * 11, 41), 2, Color(0.08, 0.05, 0.05))
		image.fill_rect(Rect2i(79 + side * 12, 46, 2, 17), Color(0.78, 0.82, 0.88))
	_disc(image, Vector2i(80, 62), 8, Color(0.08, 0.03, 0.03))
	return ImageTexture.create_from_image(image)


## The girl holds his hand. They run in the rain, and both are laughing.
static func running_in_rain() -> Texture2D:
	var image := _paper(Color(0.36, 0.42, 0.5))
	image.fill_rect(Rect2i(0, 70, 160, 20), Color(0.24, 0.27, 0.3))
	for person: Array in [[62, 10, Color(0.75, 0.5, 0.2)], [96, 0, Color(0.85, 0.86, 0.9)]]:
		var x: int = person[0]
		var y: int = 40 - person[1]
		_disc(image, Vector2i(x, y), 7, Color(0.62, 0.46, 0.36))
		image.fill_rect(Rect2i(x - 6, y + 7, 12, 63 - y - 7), person[2])
		image.fill_rect(Rect2i(x - 7, 62, 4, 11), Color(0.15, 0.15, 0.2))
		image.fill_rect(Rect2i(x + 4, 60, 4, 9), Color(0.15, 0.15, 0.2))
		image.fill_rect(Rect2i(x - 3, y + 3, 6, 1), Color(0.95, 0.95, 0.9))
	image.fill_rect(Rect2i(68, 50, 23, 3), Color(0.62, 0.46, 0.36))
	image.fill_rect(Rect2i(90, 47, 12, 3), Color(0.8, 0.07, 0.08))
	for i in 60:
		image.fill_rect(Rect2i((i * 53) % 160, (i * 37) % 84, 1, 5), Color(0.7, 0.76, 0.84))
	return ImageTexture.create_from_image(image)


static func _person(image: Image, x: int, feet: int, height: int, clothes: Color) -> void:
	_disc(image, Vector2i(x, feet - height), maxi(3, height / 7), Color(0.62, 0.46, 0.36))
	image.fill_rect(Rect2i(x - height / 8, feet - height + height / 7, height / 4, height - height / 7), clothes)


## A classroom in the morning. The sun is low in the window.
static func morning_classroom() -> Texture2D:
	var image := _paper(Color(0.86, 0.8, 0.62))
	image.fill_rect(Rect2i(8, 10, 44, 34), Color(0.7, 0.86, 0.97))
	_disc(image, Vector2i(30, 34), 8, Color(1.0, 0.9, 0.45))
	image.fill_rect(Rect2i(70, 12, 78, 30), Color(0.18, 0.32, 0.25))
	image.fill_rect(Rect2i(0, 74, 160, 16), Color(0.6, 0.48, 0.32))
	for i in 4:
		image.fill_rect(Rect2i(14 + i * 36, 60, 24, 4), Color(0.45, 0.3, 0.18))
		image.fill_rect(Rect2i(16 + i * 36, 64, 3, 14), Color(0.45, 0.3, 0.18))
	return ImageTexture.create_from_image(image)


## At noon a teacher claps for a student. The boy wears no watch yet.
static func clapping() -> Texture2D:
	var image := _paper(Color(0.74, 0.76, 0.7))
	image.fill_rect(Rect2i(60, 4, 40, 26), Color(0.8, 0.93, 1.0))
	image.fill_rect(Rect2i(0, 76, 160, 14), Color(0.5, 0.42, 0.32))
	_person(image, 46, 80, 62, Color(0.36, 0.37, 0.41))
	image.fill_rect(Rect2i(54, 42, 14, 4), Color(0.62, 0.46, 0.36))
	image.fill_rect(Rect2i(66, 38, 4, 12), Color(0.62, 0.46, 0.36))
	_person(image, 110, 80, 40, Color(0.95, 0.95, 0.95))
	for i in 3:
		image.fill_rect(Rect2i(74 + i * 4, 32 + i * 7, 5, 2), Color(1, 0.9, 0.4))
	return ImageTexture.create_from_image(image)


## In the evening a boy with a watch goes down the stairs under a school.
static func stairs_down() -> Texture2D:
	var image := _paper(Color(0.3, 0.2, 0.2))
	image.fill_rect(Rect2i(0, 0, 50, 26), Color(0.85, 0.42, 0.2))
	for i in 7:
		image.fill_rect(Rect2i(10 + i * 20, 34 + i * 8, 150, 56), Color(0.24 - i * 0.03, 0.2 - i * 0.025, 0.22 - i * 0.025))
	_person(image, 40, 42, 32, Color(0.8, 0.8, 0.82))
	image.fill_rect(Rect2i(44, 28, 8, 3), Color(0.62, 0.46, 0.36))
	_disc(image, Vector2i(51, 29), 3, Color(1.0, 0.85, 0.4))
	return ImageTexture.create_from_image(image)


## Night. A big machine. It is dark first, and later all its lights are on.
static func machine(bright: bool) -> Texture2D:
	var image := _paper(Color(0.13, 0.15, 0.22) if bright else Color(0.05, 0.05, 0.08))
	image.fill_rect(Rect2i(56, 10, 80, 68), Color(0.3, 0.33, 0.4) if bright else Color(0.13, 0.14, 0.18))
	for i in 12:
		var lamp := Color(1.0, 0.85, 0.35) if bright else Color(0.07, 0.07, 0.09)
		_disc(image, Vector2i(66 + (i % 4) * 20, 22 + (i / 4) * 20), 5, lamp)
	if bright:
		_person(image, 32, 84, 40, Color(0.9, 0.9, 0.92))
		image.fill_rect(Rect2i(36, 62, 20, 3), Color(0.62, 0.46, 0.36))
		_disc(image, Vector2i(48, 63), 3, Color(1.0, 0.85, 0.4))
	return ImageTexture.create_from_image(image)


## A normal school day. A girl sits alone and looks at her notebook of birds.
static func nila() -> Texture2D:
	var image := _paper(Color(0.72, 0.74, 0.68))
	image.fill_rect(Rect2i(96, 6, 52, 36), Color(0.85, 0.93, 0.98))
	image.fill_rect(Rect2i(0, 72, 160, 18), Color(0.55, 0.45, 0.33))
	_disc(image, Vector2i(56, 26), 10, Color(0.1, 0.08, 0.07))
	_disc(image, Vector2i(57, 29), 8, Color(0.62, 0.46, 0.36))
	image.fill_rect(Rect2i(46, 38, 22, 30), Color(0.93, 0.93, 0.95))
	image.fill_rect(Rect2i(30, 60, 76, 5), Color(0.42, 0.29, 0.18))
	image.fill_rect(Rect2i(68, 54, 24, 6), Color(0.98, 0.97, 0.9))
	for i in 3:
		image.fill_rect(Rect2i(71 + i * 7, 55 + i % 2, 4, 2), [Color(0.8, 0.2, 0.2), Color(0.2, 0.4, 0.8), Color(0.9, 0.7, 0.1)][i])
	return ImageTexture.create_from_image(image)


## After class a teacher and a boy repair a radio. Both smile.
static func radio_lesson() -> Texture2D:
	var image := _paper(Color(0.8, 0.66, 0.42))
	image.fill_rect(Rect2i(104, 8, 46, 34), Color(1.0, 0.8, 0.5))
	image.fill_rect(Rect2i(0, 72, 160, 18), Color(0.5, 0.36, 0.24))
	_person(image, 44, 80, 62, Color(0.36, 0.37, 0.41))
	_person(image, 96, 80, 42, Color(0.95, 0.95, 0.95))
	image.fill_rect(Rect2i(50, 60, 46, 5), Color(0.42, 0.29, 0.18))
	image.fill_rect(Rect2i(62, 46, 24, 14), Color(0.55, 0.2, 0.15))
	_disc(image, Vector2i(69, 53), 4, Color(0.9, 0.85, 0.7))
	image.fill_rect(Rect2i(84, 32, 1, 14), Color(0.8, 0.8, 0.8))
	return ImageTexture.create_from_image(image)


## A teacher holds a photo of a small boy before his face. A student stands at the door.
static func sad_teacher() -> Texture2D:
	var image := _paper(Color(0.2, 0.17, 0.22))
	image.fill_rect(Rect2i(120, 14, 30, 70), Color(0.5, 0.42, 0.34))
	_person(image, 135, 84, 42, Color(0.9, 0.9, 0.92))
	_person(image, 52, 88, 58, Color(0.36, 0.37, 0.41))
	image.fill_rect(Rect2i(38, 18, 30, 26), Color(0.92, 0.9, 0.82))
	_disc(image, Vector2i(53, 27), 5, Color(0.62, 0.46, 0.36))
	image.fill_rect(Rect2i(48, 32, 10, 11), Color(0.3, 0.5, 0.75))
	return ImageTexture.create_from_image(image)


## A classroom row. One chair more is empty each time.
static func empty_chairs(empty: int) -> Texture2D:
	var image := _paper(Color(0.5, 0.52, 0.5))
	image.fill_rect(Rect2i(0, 74, 160, 16), Color(0.4, 0.34, 0.27))
	for i in 4:
		var x := 24 + i * 38
		if i >= empty:
			_person(image, x, 72, 36, Color(0.9, 0.9, 0.92))
		image.fill_rect(Rect2i(x - 12, 56, 3, 26), Color(0.35, 0.22, 0.13))
		image.fill_rect(Rect2i(x - 12, 66, 24, 4), Color(0.35, 0.22, 0.13))
	return ImageTexture.create_from_image(image)


## Four students sleep, joined to the machine by wires.
static func sleeping_students() -> Texture2D:
	var image := _paper(Color(0.06, 0.08, 0.13))
	image.fill_rect(Rect2i(56, 6, 48, 36), Color(0.26, 0.29, 0.36))
	for i in 4:
		var x := 6 + i * 39
		image.fill_rect(Rect2i(x, 70, 32, 6), Color(0.3, 0.33, 0.38))
		image.fill_rect(Rect2i(x + 8, 63, 24, 7), Color(0.85, 0.86, 0.9))
		_disc(image, Vector2i(x + 4, 66), 4, Color(0.62, 0.46, 0.36))
		for k in 24:
			image.set_pixel(int(lerpf(x + 4, 80, k / 24.0)), int(lerpf(62, 42, k / 24.0)), Color(0.9, 0.7, 0.3))
	return ImageTexture.create_from_image(image)


## Inside the machine: small lights. Every light is a stolen memory.
static func stolen_lights() -> Texture2D:
	var image := _paper(Color(0.03, 0.04, 0.08))
	for i in 34:
		_disc(image, Vector2i((i * 47 + 9) % 158, (i * 29 + 7) % 88), 1 + i % 3, Color(1.0, 0.86, 0.5).lerp(Color(0.6, 0.8, 1.0), (i % 5) / 5.0))
	return ImageTexture.create_from_image(image)


## The chair of the machine, and a teacher who does not stop.
static func the_chair(sparks: bool) -> Texture2D:
	var image := _paper(Color(0.05, 0.06, 0.1))
	image.fill_rect(Rect2i(62, 30, 6, 52), Color(0.35, 0.37, 0.42))
	image.fill_rect(Rect2i(62, 60, 34, 6), Color(0.35, 0.37, 0.42))
	_person(image, 78, 66, 32, Color(0.9, 0.9, 0.92))
	image.fill_rect(Rect2i(72, 24, 13, 5), Color(0.75, 0.75, 0.8))
	if sparks:
		for i in 4:
			_disc(image, Vector2i(104 + i * 14, 34 - i * 8 + (i % 2) * 16), 3, Color(1.0, 0.88, 0.5))
	else:
		_person(image, 128, 86, 66, Color(0.3, 0.31, 0.35))
		image.fill_rect(Rect2i(92, 40, 32, 4), Color(0.3, 0.31, 0.35))
	return ImageTexture.create_from_image(image)


## A second chair beside the first. The teacher sits in it with the same metal cap.
static func second_chair() -> Texture2D:
	var image := _paper(Color(0.04, 0.05, 0.08))
	for i in 2:
		var x := 50 + i * 56
		image.fill_rect(Rect2i(x - 14, 26, 5, 58), Color(0.35, 0.37, 0.42))
		image.fill_rect(Rect2i(x - 14, 62, 32, 5), Color(0.35, 0.37, 0.42))
		_person(image, x, 68, 32 + i * 10, Color(0.9, 0.9, 0.92) if i == 0 else Color(0.3, 0.31, 0.35))
		image.fill_rect(Rect2i(x - 7, 27 - i * 10, 14, 5), Color(0.75, 0.75, 0.8))
	return ImageTexture.create_from_image(image)


## A young father with a small boy on his shoulders. Both laugh.
static func happy_father() -> Texture2D:
	var image := _paper(Color(0.95, 0.82, 0.55))
	_disc(image, Vector2i(128, 22), 12, Color(1.0, 0.94, 0.7))
	image.fill_rect(Rect2i(0, 74, 160, 16), Color(0.5, 0.62, 0.34))
	_person(image, 72, 84, 54, Color(0.35, 0.45, 0.6))
	_person(image, 72, 32, 20, Color(0.3, 0.5, 0.75))
	image.fill_rect(Rect2i(60, 20, 24, 3), Color(0.62, 0.46, 0.36))
	image.fill_rect(Rect2i(69, 33, 7, 2), Color(1, 1, 0.95))
	return ImageTexture.create_from_image(image)


## The same room later. The bed is empty.
static func empty_bed() -> Texture2D:
	var image := _paper(Color(0.16, 0.18, 0.26))
	image.fill_rect(Rect2i(100, 10, 36, 30), Color(0.32, 0.38, 0.52))
	image.fill_rect(Rect2i(26, 54, 84, 14), Color(0.55, 0.58, 0.66))
	image.fill_rect(Rect2i(30, 47, 20, 8), Color(0.8, 0.82, 0.88))
	image.fill_rect(Rect2i(22, 38, 5, 42), Color(0.35, 0.25, 0.18))
	image.fill_rect(Rect2i(109, 50, 5, 30), Color(0.35, 0.25, 0.18))
	return ImageTexture.create_from_image(image)


## The funny show: a round man chases his hat.
static func funny_show(second: bool) -> Texture2D:
	var image := _paper(Color(0.98, 0.85, 0.35))
	image.fill_rect(Rect2i(0, 66, 160, 24), Color(0.35, 0.7, 0.4))
	_disc(image, Vector2i(26, 18), 9, Color(1.0, 0.98, 0.85))
	var x := 58 if second else 50
	var y := 50 if second else 56
	_disc(image, Vector2i(x, y), 15, Color(0.85, 0.25, 0.25))
	_disc(image, Vector2i(x + 3, y - 20), 10, Color(0.95, 0.75, 0.6))
	_disc(image, Vector2i(x + 7, y - 22), 2, Color.BLACK)
	_disc(image, Vector2i(x + 13, y - 18), 3, Color(0.9, 0.3, 0.3))
	image.fill_rect(Rect2i(x + 10, y - 4, 20, 4), Color(0.95, 0.75, 0.6))
	for i in 2:
		image.fill_rect(Rect2i(x - 9 + i * 12 + (3 if second else 0), y + 13, 5, 11), Color(0.2, 0.25, 0.6))
	var hat := Vector2i(118, 22 if second else 34)
	image.fill_rect(Rect2i(hat.x - 15, hat.y + 11, 30, 4), Color(0.15, 0.15, 0.4))
	image.fill_rect(Rect2i(hat.x - 9, hat.y - 4, 18, 15), Color(0.15, 0.15, 0.4))
	return ImageTexture.create_from_image(image)


## The school photo: Nila, Ravi, Leela and Sam. Every face is clear.
static func school_photo() -> Texture2D:
	var image := _paper(Color(0.72, 0.86, 0.95))
	image.fill_rect(Rect2i(0, 62, 160, 28), Color(0.55, 0.7, 0.4))
	for i in 4:
		var x := 25 + i * 37
		var girl := i % 2 == 0
		var hair: Color = [Color(0.07, 0.06, 0.06), Color(0.07, 0.06, 0.06), Color(0.24, 0.13, 0.07), Color(0.14, 0.09, 0.06)][i]
		if girl:
			image.fill_rect(Rect2i(x - 14, 34, 28, 28), hair)
		image.fill_rect(Rect2i(x - 14, 56, 28, 34), Color(0.95, 0.95, 0.97))
		_disc(image, Vector2i(x, 34), 14, hair)
		_disc(image, Vector2i(x, 38), 12, Color(0.7, 0.51, 0.39))
		for side: int in [-1, 1]:
			_disc(image, Vector2i(x + side * 5, 36), 2, Color.WHITE)
			_disc(image, Vector2i(x + side * 5, 36), 1, Color(0.1, 0.06, 0.05))
		for k in range(-5, 6):  # A wide smile.
			image.fill_rect(Rect2i(x + k, 45 - absi(k * k) / 9, 1, 2), Color(0.98, 0.98, 0.95))
			image.set_pixel(x + k, 47 - absi(k * k) / 9, Color(0.6, 0.2, 0.2))
	return ImageTexture.create_from_image(image)
