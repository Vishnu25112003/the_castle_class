extends Control
## First screen of the app: plain black, and the logo appears at once.
## Then the first-time page on a new install, or the title screen.

const FIRST_TIME := "res://scenes/first_time.tscn"
const FADE_SECONDS := 0.4
const SHOWN_SECONDS := 1.4

@onready var _logo: TextureRect = $Logo


func _ready() -> void:
	_logo.modulate.a = 0.0
	var tween := create_tween()
	tween.tween_property(_logo, "modulate:a", 1.0, FADE_SECONDS)
	tween.tween_interval(SHOWN_SECONDS)
	tween.tween_callback(func():
		Loader.go(Loader.TITLE if Settings.read("first_time_done") else FIRST_TIME))
