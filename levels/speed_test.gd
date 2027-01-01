extends Node
## Finds out what makes a picture slow. Shows the first room of Chapter 1, turns one thing off at a time,
## and measures each for a moment. Takes about one minute. Only in test builds, from the title.
## The story save and the settings are never written. The result is also in user://speed_test.txt.

const ROOM := preload("res://levels/chapter_1.tscn")
const RESULT := "user://speed_test.txt"
## Seconds to wait after each change, because a new look must be prepared first, and then to measure.
const SETTLE := 0.8
const MEASURE := 2.2
## Medium quality, which the game chooses on a phone. See Settings._apply.
const SCALE := 0.85
const SHADOWS := 2048

var _room: Chapter
var _path := ""
var _vsync := DisplayServer.VSYNC_ENABLED
var _stopped := false
var _words := Label.new()
var _lines: PackedStringArray = []


func _ready() -> void:
	_path = Game.path
	Game.path = "user://speed_test.save"  # A Little Light that he touches must not reach the real story.
	Game.now = Game.EMPTY.duplicate(true)
	Game.now["place"] = [0.0, 0.05, 0.4]
	Game.now["seen"] = ["c1_scene_1b"]  # He has his torch.
	Game.saved = Game.now.duplicate(true)
	_room = ROOM.instantiate()
	add_child(_room)
	Game.busy = true  # No pause menu, no checkpoint, and nothing can catch him.
	_room.player.control = false
	_room.player.torch.is_on = true
	_room.player.torch.flickers = false
	_vsync = DisplayServer.window_get_vsync_mode()
	DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_DISABLED)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), true)

	var layer := CanvasLayer.new()
	layer.layer = 50
	add_child(layer)
	_words.add_theme_font_size_override("font_size", 26)
	_words.position = Vector2(60, 30)
	layer.add_child(_words)
	_run(layer)


func _exit_tree() -> void:
	Game.path = _path
	Game.busy = false
	get_viewport().disable_3d = false
	DisplayServer.window_set_vsync_mode(_vsync)
	RenderingServer.viewport_set_measure_render_time(get_viewport().get_viewport_rid(), false)
	Settings._apply()
	SaveStore.erase("user://speed_test.save")


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_PAUSED or (what == NOTIFICATION_APPLICATION_FOCUS_OUT and OS.has_feature("mobile")):
		_stopped = true
	elif what == NOTIFICATION_WM_GO_BACK_REQUEST:
		_leave()


func _leave() -> void:
	_stopped = true
	Game.busy = false
	Game.to_title()


func _run(layer: CanvasLayer) -> void:
	var look := _room.environment
	var player := _room.player
	var dust: Node3D = _room.air._dust
	var corners: CanvasLayer = _room.air.get_children().filter(func(each): return each is CanvasLayer)[0]
	var touch := _room.find_children("*", "TouchControls", true, false)
	var aran := player.model.find_children("*", "MeshInstance3D", true, false)
	var lights := _room.find_children("*", "Light3D", true, false).filter(func(each): return each.visible)
	var materials := _materials()
	var plain := func(off: bool):
		for each: StandardMaterial3D in materials:
			each.albedo_texture = null if off else materials[each][0]
			each.normal_enabled = not off and materials[each][1]
			each.uv1_triplanar = not off and materials[each][2]
	var flat := func(off: bool):
		for each: StandardMaterial3D in materials:
			each.normal_enabled = not off and materials[each][1]
	var glow := func(off: bool): look.glow_enabled = not off
	var shade := func(off: bool): look.adjustment_enabled = not off
	var fog := func(off: bool): look.fog_enabled = not off
	var shadow := func(off: bool): player.torch.light.shadow_enabled = not off
	# The torch sets its own light in every picture, so it is turned off at the torch.
	var torch := func(off: bool): player.torch.is_on = not off
	var all := func(_off: bool): pass
	var tests: Array[Array] = [
		["Everything on", all],
		["No glow", glow],
		["No brightness step", shade],
		["No glow, no brightness step", func(off: bool): glow.call(off); shade.call(off)],
		["No fog", fog],
		["No torch shadow", shadow],
		["No torch", torch],
		["No lights", func(off: bool):
			torch.call(off)
			for each: Light3D in lights:
				if each != player.torch.light:
					each.visible = not off],
		["Everything on, again", all],
		["Walls without bumps", flat],
		["Walls in one plain colour", plain],
		["No dust", func(off: bool): dust.visible = not off],
		["No dark corners", func(off: bool): corners.visible = not off],
		["No touch buttons", func(off: bool):
			for each in touch:
				each.visible = not off],
		["No Aran", func(off: bool):
			for each: MeshInstance3D in aran:
				each.layers = 0 if off else PlayerModel.LAYER],
		["Half the pixels", func(off: bool): get_viewport().scaling_3d_scale = SCALE * (sqrt(0.5) if off else 1.0)],
		["No 3D at all", func(off: bool): get_viewport().disable_3d = off],
		["No glow, step, fog, shadow or bumps", func(off: bool):
			for each: Callable in [glow, shade, fog, shadow, flat]:
				each.call(off)],
		["Everything on, last", all],
	]
	get_viewport().scaling_3d_scale = SCALE
	get_viewport().positional_shadow_atlas_size = SHADOWS
	look.glow_enabled = true
	var screen := DisplayServer.window_get_size()
	_lines = ["%s, %s, %s, %d x %d" % [OS.get_model_name(), RenderingServer.get_video_adapter_name(),
			RenderingServer.get_video_adapter_api_version(), screen.x, screen.y],
			"test | pictures a second | ms, middle | ms, slow | graphics chip ms | drawn pieces | triangles"]
	await _seconds(2.0)
	for i in tests.size():
		if _stopped:
			break
		_words.text = "Speed test %d of %d\nPlease do not touch the phone." % [i + 1, tests.size()]
		tests[i][1].call(true)
		await _seconds(SETTLE)
		var line: String = await _measure(tests[i][0])
		tests[i][1].call(false)
		if not is_inside_tree():
			return
		_lines.append(line)
		print("SPEED ", line)
	if not is_inside_tree():
		return
	if _stopped:
		_lines.append("STOPPED: another app was opened. Please start the test again.")
	var file := FileAccess.open(RESULT, FileAccess.WRITE)
	if file:
		file.store_string("\n".join(_lines) + "\n")
		file.close()
	print("SPEED finished, stopped: ", _stopped)
	_words.text = "\n".join(_lines)
	var back := Button.new()
	back.theme = Style.theme()
	back.text = "MAIN_MENU"
	back.custom_minimum_size = Vector2(420, 90)
	layer.add_child(back)
	back.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT, Control.PRESET_MODE_MINSIZE, 50)
	back.pressed.connect(_leave)
	back.grab_focus()


func _seconds(seconds: float) -> void:
	await get_tree().create_timer(seconds, true, false, true).timeout


## All pictures of a short time. The middle one is the result, so one slow picture changes nothing.
func _measure(title: String) -> String:
	var view := get_viewport().get_viewport_rid()
	var times: Array[float] = []
	var chip: Array[float] = []
	var pieces: Array[int] = []
	var triangles: Array[int] = []
	var info := func(what: RenderingServer.ViewportRenderInfo) -> int:
		return RenderingServer.viewport_get_render_info(view, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_VISIBLE, what) \
				+ RenderingServer.viewport_get_render_info(view, RenderingServer.VIEWPORT_RENDER_INFO_TYPE_SHADOW, what)
	var start := Time.get_ticks_usec()
	var last := start
	while last - start < MEASURE * 1000000.0 and not _stopped:
		await get_tree().process_frame
		if not is_inside_tree():
			return ""
		var now := Time.get_ticks_usec()
		times.append((now - last) / 1000.0)
		chip.append(RenderingServer.viewport_get_measured_render_time_gpu(view))
		pieces.append(info.call(RenderingServer.VIEWPORT_RENDER_INFO_DRAW_CALLS_IN_FRAME))
		triangles.append(info.call(RenderingServer.VIEWPORT_RENDER_INFO_PRIMITIVES_IN_FRAME))
		last = now
	if times.is_empty():
		return title + " | stopped"
	times.sort()
	chip.sort()
	pieces.sort()
	triangles.sort()
	var middle := times[times.size() / 2]
	return "%s | %.1f | %.2f | %.2f | %.2f | %d | %d" % [title, 1000.0 / middle, middle, times[int(times.size() * 0.95)],
			chip[chip.size() / 2], pieces[pieces.size() / 2], triangles[triangles.size() / 2]]


## Every surface with a picture on it, and how it was.
func _materials() -> Dictionary:
	var found := {}
	for visual: GeometryInstance3D in _room.find_children("*", "GeometryInstance3D", true, false):
		if _room.player.is_ancestor_of(visual):
			continue
		var look := visual.material_override as StandardMaterial3D
		if look and look.uv1_triplanar:
			found[look] = [look.albedo_texture, look.normal_enabled, look.uv1_triplanar]
	return found
