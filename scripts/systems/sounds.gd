extends Node
## Autoload "Sounds". Every sound and all music. The files are made by
## art_source/make_sounds.py; recorded voices go in audio/voices.

const BUSES: Array[StringName] = [&"Music", &"Effects", &"Surroundings", &"Voices"]
const FOLDER := "res://audio/"
## These repeat until something stops them.
const LOOPS: Array[StringName] = [&"noise", &"radio", &"scratch", &"whispers", &"breath", &"bubbles", &"wind", &"toy",
	&"zombie_warning", &"spider_warning", &"hands_warning", &"ghost_warning", &"giant_warning", &"bone_warning",
	&"song_home", &"song_fight"]
const EFFECTS: Array[StringName] = [&"noise", &"radio", &"heartbeat", &"scream", &"scratch", &"whispers", &"chalk", &"creak",
	&"tick", &"bell", &"board", &"step", &"breath", &"page", &"hush", &"click", &"toy", &"laugh", &"chain", &"clap", &"buzz",
	&"bubbles", &"glass", &"thump", &"wind", &"bird", &"solved", &"thunder", &"song_box", &"song_back",
	&"foot_stone_0", &"foot_stone_1", &"foot_stone_2", &"foot_wood_0", &"foot_wood_1", &"foot_wood_2",
	&"foot_sand_0", &"foot_sand_1", &"foot_sand_2", &"watcher_breath",
	&"zombie_warning", &"zombie_scream", &"spider_warning", &"spider_scream", &"hands_warning", &"hands_scream",
	&"ghost_warning", &"ghost_scream", &"giant_warning", &"giant_scream", &"bone_warning", &"bone_scream", &"doll_scream"]
## How big each place sounds, from a small room to a great hall. The first is the title.
const ECHO: Array[float] = [0.1, 0.12, 0.22, 0.3, 0.32, 0.05, 0.18, 0.16, 0.3, 0.14, 0.34, 0.0]
const PLACE_DB := -15.0
const QUIET_DB := -36.0
const NOWHERE := -1

## True from the warning of a horror attack until it is gone. No music may start.
var silent := false

var _made := {}
var _place := NOWHERE
var _place_tween: Tween
var _echoes: Array[AudioEffectReverb] = []
var _music := AudioStreamPlayer.new()
var _noise := AudioStreamPlayer.new()
var _voice := AudioStreamPlayer.new()
var _around := AudioStreamPlayer.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in BUSES:
		AudioServer.add_bus()
		var index := AudioServer.bus_count - 1
		AudioServer.set_bus_name(index, bus)
		if bus == &"Effects" or bus == &"Voices":
			var echo := AudioEffectReverb.new()
			echo.hipass = 0.2
			AudioServer.add_bus_effect(index, echo)
			_echoes.append(echo)
	# A scream is loud, but never painful on headphones.
	var limit := AudioEffectHardLimiter.new()
	limit.ceiling_db = -1.5
	AudioServer.add_bus_effect(0, limit)
	_music.bus = &"Music"
	_noise.bus = &"Effects"
	_voice.bus = &"Voices"
	_around.bus = &"Surroundings"
	for player: AudioStreamPlayer in [_music, _noise, _voice, _around]:
		add_child(player)
	for sound in EFFECTS:  # Ready before they are needed, so an attack never waits for a file.
		stream(sound)
	_use_volumes()
	Settings.changed.connect(_use_volumes)


func _use_volumes() -> void:
	for bus in BUSES:
		var part: float = Settings.read("volume_" + bus.to_lower())
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(maxf(part, 0.0001)))


func stream(sound: StringName) -> AudioStream:
	if not _made.has(sound):
		var file: AudioStreamOggVorbis = load(FOLDER + sound + ".ogg")
		file.loop = sound in LOOPS or sound.begins_with("place_")
		_made[sound] = file
	return _made[sound]


func play(sound: StringName, volume_db := 0.0, pitch := 1.0) -> void:
	var player := AudioStreamPlayer.new()
	var once: AudioStreamOggVorbis = stream(sound)
	if once.loop:  # Loops are only for things that stop them.
		once = once.duplicate()
		once.loop = false
	player.stream = once
	player.bus = &"Effects"
	player.volume_db = volume_db
	player.pitch_scale = pitch
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()


## One of Aran's steps. `ground` is stone, wood, sand or paint.
func foot(ground: StringName, volume_db: float) -> void:
	if ground == &"paint":
		ground = &"stone"
	play("foot_%s_%d" % [ground, randi() % 3], volume_db, randf_range(0.93, 1.07))


## The pause menu stops every sound.
func pause(paused: bool) -> void:
	for player in get_children():
		if player is AudioStreamPlayer:
			player.stream_paused = paused


# --- Surroundings --------------------------------------------------------------------------------

## The quiet sound of a chapter. 0 is only wind, for the title and loading.
func start_place(number: int) -> void:
	if number == _place:
		return
	_place = number
	if number != NOWHERE:
		for echo in _echoes:
			echo.wet = ECHO[number]
			echo.room_size = 0.25 + 2.0 * ECHO[number]
	_fade_place(-60.0, 0.5)
	_place_tween.tween_callback(func():
		_around.stop()
		if number != NOWHERE:
			_around.stream = stream(&"wind" if number == 0 else StringName("place_%d" % number))
			_around.play())
	if number != NOWHERE:
		_place_tween.tween_property(_around, "volume_db", _place_db(), 1.4)


func stop_place() -> void:
	start_place(NOWHERE)


func _place_db() -> float:
	return QUIET_DB if silent else PLACE_DB


func _fade_place(volume_db: float, seconds: float) -> void:
	if _place_tween:
		_place_tween.kill()
	_place_tween = create_tween().set_ignore_time_scale()
	_place_tween.tween_property(_around, "volume_db", volume_db, seconds)


## Silence is the best warning. Used before every horror attack.
func start_silence() -> void:
	silent = true
	stop_music()
	if _around.playing:
		_fade_place(QUIET_DB, 0.35)


func end_silence() -> void:
	if not silent:
		return
	silent = false
	if _around.playing:
		_fade_place(PLACE_DB, 2.5)


# --- Noise, music and voices ---------------------------------------------------------------------------

func start_noise(volume_db := -8.0, sound: StringName = &"noise") -> void:
	_noise.volume_db = volume_db
	if _noise.stream != stream(sound):
		_noise.stop()
		_noise.stream = stream(sound)
	if not _noise.playing:
		_noise.play()


func stop_noise() -> void:
	_noise.stop()


func play_music(music: AudioStream, volume_db := -6.0) -> void:
	_music.stream = music
	_music.volume_db = volume_db
	_music.play()


func stop_music() -> void:
	_music.stop()


func music_is_playing() -> bool:
	return _music.playing


## A few piano notes of his song, when a memory comes back.
func remember() -> void:
	if not silent and not _music.playing:
		play_music(stream(&"song_memory"), -9.0)


## Plays the recorded line if it exists, and returns its length. 0 means no voice yet.
func speak(line: String) -> float:
	var path := FOLDER + "voices/%s.ogg" % line.to_lower()
	if not ResourceLoader.exists(path):
		return 0.0
	_voice.stream = load(path)
	_voice.play()
	return _voice.stream.get_length()


func stop_speaking() -> void:
	_voice.stop()
