extends Control
## First screen of the app: plain black with the logo, at once.
## Then the first-time page on a new install, or the title screen.

const FIRST_TIME := "res://scenes/first_time.tscn"
const LIGHT_SECONDS := 0.4

@onready var _logo: DoorLightLogo = $Logo


func _ready() -> void:
	_logo.light = 0.0
	var tween := create_tween()
	tween.tween_property(_logo, "light", 1.0, LIGHT_SECONDS)
	tween.tween_callback(func():
		Loader.go(Loader.TITLE if Settings.read("first_time_done") else FIRST_TIME))
