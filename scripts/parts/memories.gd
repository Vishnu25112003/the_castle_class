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
