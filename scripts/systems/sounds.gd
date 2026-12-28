extends Node
## Autoload "Sounds". Temporary sounds made by code. Real ones come in Phase 19.

const RATE := 22050
const BUSES: Array[StringName] = [&"Music", &"Effects", &"Surroundings", &"Voices"]

var _made := {}
var _music := AudioStreamPlayer.new()
var _noise := AudioStreamPlayer.new()
var _voice := AudioStreamPlayer.new()
var _wind := AudioStreamPlayer.new()
var _low := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for bus in BUSES:
		AudioServer.add_bus()
		AudioServer.set_bus_name(AudioServer.bus_count - 1, bus)
	_music.bus = &"Music"
	_noise.bus = &"Effects"
	_voice.bus = &"Voices"
	_wind.bus = &"Surroundings"
	for player: AudioStreamPlayer in [_music, _noise, _voice, _wind]:
		add_child(player)
	_made = {
		&"noise": _make(0.8, func(_t): return randf_range(-0.35, 0.35), true),
		&"heartbeat": _make(0.9, func(t): return 0.9 * (_thump(t) + 0.7 * _thump(t - 0.28))),
		&"scream": _make(0.9, func(t): return exp(-2.2 * t) * (0.45 * signf(sin(TAU * (900.0 - 420.0 * t) * t))
				+ randf_range(-0.4, 0.4))),
		&"scratch": _make(0.5, func(t): return randf_range(-0.5, 0.5) * maxf(0.0, sin(TAU * 7.0 * t)) ** 3, true),
		&"whispers": _make(1.2, func(t): return randf_range(-0.3, 0.3) * absf(sin(TAU * 3.3 * t)) * absf(sin(TAU * 1.67 * t)), true),
		&"chalk": _make(2.4, func(t): return randf_range(-0.35, 0.35) * maxf(0.0, sin(TAU * 3.0 * t))),
		&"creak": _make(0.7, func(t): return 0.3 * exp(-2.0 * t) * signf(sin(TAU * (70.0 + 30.0 * sin(TAU * 2.0 * t)) * t))),
		&"tick": _make(0.07, func(t): return 0.8 * exp(-70.0 * t) * sin(TAU * 1900.0 * t)),
		&"bell": _make(1.6, func(t): return 0.32 * exp(-2.2 * t) * (sin(TAU * 620.0 * t) + 0.6 * sin(TAU * 1487.0 * t)) * (0.7 + 0.3 * signf(sin(TAU * 14.0 * t)))),
		&"board": _make(0.3, func(t): return 0.6 * exp(-11.0 * t) * signf(sin(TAU * (130.0 - 90.0 * t) * t))),
		&"step": _make(0.45, func(t): return 1.2 * exp(-9.0 * t) * sin(TAU * 41.0 * t)),
		&"breath": _make(2.0, func(t): return randf_range(-0.3, 0.3) * maxf(0.0, sin(TAU * 0.5 * t)), true),
		&"page": _make(0.5, func(t): return randf_range(-0.3, 0.3) * sin(PI * t / 0.5) * absf(sin(TAU * 9.0 * t)), true),
		&"hush": _make(1.3, func(t): return randf_range(-0.22, 0.22) * sin(PI * t / 1.3)),
		&"click": _make(0.12, func(t): return 0.9 * exp(-45.0 * t) * signf(sin(TAU * 820.0 * t))),
		&"toy": _make(2.4, func(t): return 0.25 * exp(-3.5 * fmod(t, 0.4)) * sin(TAU * [880.0, 1047.0, 988.0, 784.0, 880.0, 659.0][int(t / 0.4) % 6] * t), true),
		&"laugh": _make(1.1, func(t): return 0.2 * exp(-9.0 * fmod(t, 0.18)) * exp(-1.2 * t) * sin(TAU * (760.0 - 160.0 * t + 70.0 * sin(TAU * 5.0 * t)) * t)),
		&"chain": _make(0.9, func(t): return 0.25 * exp(-4.0 * t) * sin(TAU * 310.0 * t) * signf(sin(TAU * 13.0 * t))),
		&"clap": _make(0.09, func(t): return randf_range(-0.7, 0.7) * exp(-50.0 * t)),
		&"buzz": _make(0.4, func(t): return 0.25 * exp(-6.0 * t) * signf(sin(TAU * 100.0 * t)) * randf_range(0.3, 1.0)),
		&"bubbles": _make(1.4, func(t): return 0.3 * maxf(0.0, sin(TAU * 4.3 * t)) * sin(TAU * (260.0 + 190.0 * fmod(t * 4.3, 1.0)) * t), true),
		&"glass": _make(0.6, func(t): return 0.5 * exp(-8.0 * t) * (sin(TAU * 2700.0 * t) + sin(TAU * 3910.0 * t) + randf_range(-0.8, 0.8))),
		&"thump": _make(0.6, func(t): return _thump(t)),
		&"wind": _make(3.0, _blow, true),
		&"bird": _make(0.45, func(t): return 0.16 * maxf(0.0, sin(TAU * 7.0 * t)) * sin(TAU * (2900.0 + 700.0 * sin(TAU * 7.0 * t)) * t) * (1.0 - t / 0.45)),
		&"solved": _make(0.7, func(t): return 0.3 * exp(-5.0 * t) * sin(TAU * 523.0 * t)),
	}


func _thump(t: float) -> float:
	return exp(-16.0 * t) * sin(TAU * 52.0 * t) if t >= 0.0 else 0.0


func _make(seconds: float, wave: Callable, looping := false) -> AudioStreamWAV:
	var count := int(seconds * RATE)
	var bytes := PackedByteArray()
	bytes.resize(count * 2)
	for i in count:
		bytes.encode_s16(i * 2, int(clampf(wave.call(float(i) / RATE), -1.0, 1.0) * 26000.0))
	var stream := AudioStreamWAV.new()
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = RATE
	stream.data = bytes
	if looping:
		stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
		stream.loop_end = count
	return stream


## A soft, slow tune. Made only when it is needed.
func soft_music() -> AudioStream:
	if not _made.has(&"soft"):
		var notes := [262.0, 330.0, 392.0, 330.0, 220.0, 262.0, 330.0, 262.0]
		_made[&"soft"] = _make(8.0, func(t):
			var note: float = notes[int(t) % 8]
			var part := fmod(t, 1.0)
			return 0.2 * minf(part * 12.0, 1.0) * exp(-1.6 * part) * (sin(TAU * note * t) + 0.35 * sin(TAU * note * 2.0 * t)) \
					+ 0.06 * sin(TAU * notes[int(t / 4.0) * 4] * 0.5 * t) * sin(PI * fmod(t, 4.0) / 4.0), true)
	return _made[&"soft"]


func stream(sound: StringName) -> AudioStream:
	return _made[sound]


func play(sound: StringName, volume_db := 0.0) -> void:
	var player := AudioStreamPlayer.new()
	var once: AudioStreamWAV = _made[sound]
	if once.loop_mode != AudioStreamWAV.LOOP_DISABLED:  # Loops are only for things that stop them.
		once = once.duplicate()
		once.loop_mode = AudioStreamWAV.LOOP_DISABLED
	player.stream = once
	player.bus = &"Effects"
	player.volume_db = volume_db
	player.finished.connect(player.queue_free)
	add_child(player)
	player.play()


func _blow(t: float) -> float:
	_low = lerpf(_low, randf_range(-1.0, 1.0), 0.03)
	return _low * (1.3 + 0.6 * sin(TAU * t / 3.0))


func start_wind() -> void:
	_wind.stream = _made[&"wind"]
	_wind.volume_db = -16.0
	if not _wind.playing:
		_wind.play()


func stop_wind() -> void:
	_wind.stop()


func start_noise(volume_db := -8.0) -> void:
	_noise.stream = _made[&"noise"]
	_noise.volume_db = volume_db
	if not _noise.playing:
		_noise.play()


func stop_noise() -> void:
	_noise.stop()


func play_music(music: AudioStream) -> void:
	_music.stream = music
	_music.play()


## Silence is the best warning. Used before every horror attack.
func stop_music() -> void:
	_music.stop()


func music_is_playing() -> bool:
	return _music.playing


## Plays the recorded line if it exists, and returns its length. 0 means no voice yet.
func speak(line: String) -> float:
	var path := "res://audio/voices/%s.ogg" % line.to_lower()
	if not ResourceLoader.exists(path):
		return 0.0
	_voice.stream = load(path)
	_voice.play()
	return _voice.stream.get_length()


func stop_speaking() -> void:
	_voice.stop()
